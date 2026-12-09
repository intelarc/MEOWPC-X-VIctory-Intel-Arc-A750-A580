//! Pre-XeSS HDR FP16 input sanitizer (`LARP_XESS_SANITIZE`, default on).
//! Clamps NaN, +/-Inf, negative channels, and >65000 values before `xessD3D12Execute`
//! so isolated invalid texels cannot poison 4x4/8x8 XMX blocks.

use std::collections::HashMap;
use std::sync::OnceLock;

use windows::Win32::Graphics::Direct3D::Fxc::D3DCompile;
use windows::Win32::Graphics::Direct3D::ID3DBlob;
use windows::Win32::Graphics::Direct3D12::*;
use windows::Win32::Graphics::Dxgi::Common::*;
use windows::core::{Error, Interface, Result, s};

use crate::host::{HostList, host, transition};

const SOURCE: &str = r#"
#define RS "DescriptorTable(SRV(t0), UAV(u0)), RootConstants(num32BitConstants=5, b0)"
Texture2D<float4> src : register(t0);
RWTexture2D<float4> dst : register(u0);
cbuffer Extent : register(b0) { uint width; uint height; uint tex_w; uint tex_h; float hdr_cap; }

bool is_nonfinite_rgb(float3 rgb) {
    uint3 b = asuint(rgb);
    return any((b & 0x7F800000u) == 0x7F800000u);
}

bool is_firefly_rgb(float3 rgb, float cap) {
    if (is_nonfinite_rgb(rgb)) return true;
    float mx = max(rgb.x, max(rgb.y, rgb.z));
    float mn = max(0.0, min(rgb.x, min(rgb.y, rgb.z)));
    if (mx > 1024.0) return true;
    if (mx > cap && mx > mn * 8.0 + 16.0) return true;
    return false;
}

float3 clamp_hdr(float3 rgb, float cap) {
    rgb = max(rgb, 0.0.xxx);
    float mx = max(rgb.x, max(rgb.y, rgb.z));
    if (mx > cap) {
        rgb *= (cap / mx);
    }
    return rgb;
}

[RootSignature(RS)]
[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID) {
    if (id.x >= tex_w || id.y >= tex_h) return;
    if (id.x >= width || id.y >= height) {
        dst[id.xy] = float4(0.0, 0.0, 0.0, 1.0);
        return;
    }
    float4 c = src.Load(int3(id.xy, 0));
    uint a_bits = asuint(c.w);
    float a = ((a_bits & 0x7F800000u) != 0x7F800000u) ? clamp(c.w, 0.0, 1.0) : 1.0;
    bool nonfin = is_nonfinite_rgb(c.xyz);
    float3 rgb;
    if (nonfin || is_firefly_rgb(c.xyz, hdr_cap)) {
        float3 sum = 0.0.xxx;
        float cnt = 0.0;
        int2 p = int2(id.xy);
        int2 lim = int2(width - 1, height - 1);
        int2 offs[4] = { int2(-1, 0), int2(1, 0), int2(0, -1), int2(0, 1) };
        [unroll]
        for (int i = 0; i < 4; ++i) {
            int2 q = clamp(p + offs[i], int2(0, 0), lim);
            float3 n = src.Load(int3(q, 0)).xyz;
            if (!is_firefly_rgb(n, hdr_cap)) {
                sum += clamp_hdr(n, hdr_cap);
                cnt += 1.0;
            }
        }
        if (nonfin) {
            if (cnt > 0.0) {
                rgb = sum / cnt;
            } else {
                float3 fsum = 0.0.xxx;
                float fcnt = 0.0;
                [unroll]
                for (int i = 0; i < 4; ++i) {
                    int2 q = clamp(p + offs[i], int2(0, 0), lim);
                    float3 n = src.Load(int3(q, 0)).xyz;
                    if (!is_nonfinite_rgb(n)) {
                        fsum += clamp_hdr(n, hdr_cap);
                        fcnt += 1.0;
                    }
                }
                rgb = (fcnt > 0.0) ? (fsum / fcnt) : 0.0.xxx;
            }
        } else if (cnt >= 3.0) {
            rgb = sum / cnt;
        } else {
            rgb = clamp_hdr(c.xyz, hdr_cap);
        }
    } else {
        rgb = clamp_hdr(c.xyz, hdr_cap);
    }
    dst[id.xy] = float4(rgb, a);
}
"#;

fn hdr_cap() -> f32 {
    static CAP: OnceLock<f32> = OnceLock::new();
    *CAP.get_or_init(|| {
        std::env::var("LARP_XESS_HDR_MAX")
            .ok()
            .and_then(|v| v.trim().parse::<f32>().ok())
            .filter(|v| v.is_finite() && *v > 0.0)
            .unwrap_or(64.0)
    })
}

pub(crate) fn enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        !matches!(
            std::env::var("LARP_XESS_SANITIZE")
                .ok()
                .map(|v| v.trim().to_ascii_lowercase())
                .as_deref(),
            Some("0" | "off" | "false")
        )
    })
}

struct Pipeline {
    root: ID3D12RootSignature,
    pipeline: ID3D12PipelineState,
}

// SAFETY: immutable D3D12 root signature and compute PSO are free-threaded.
unsafe impl Send for Pipeline {}
unsafe impl Sync for Pipeline {}

fn pipeline() -> Option<&'static Pipeline> {
    static PIPELINE: OnceLock<Option<Pipeline>> = OnceLock::new();
    PIPELINE
        .get_or_init(|| match make_pipeline() {
            Ok(p) => Some(p),
            Err(error) => {
                tracing::warn!(%error, "xess-sr: could not create HDR color sanitizer pipeline");
                None
            }
        })
        .as_ref()
}

fn compile_shader() -> Result<ID3DBlob> {
    let mut code: Option<ID3DBlob> = None;
    let mut errors: Option<ID3DBlob> = None;
    // SAFETY: static HLSL source string and valid output blob pointers.
    let res = unsafe {
        D3DCompile(
            SOURCE.as_ptr().cast(),
            SOURCE.len(),
            s!("xess-sanitize"),
            None,
            None,
            s!("main"),
            s!("cs_5_1"),
            0,
            0,
            &mut code,
            Some(&mut errors),
        )
    };
    if let Err(error) = res {
        if let Some(errors) = errors {
            // SAFETY: compiler error blob owns its bytes.
            let text = unsafe {
                std::slice::from_raw_parts(errors.GetBufferPointer().cast(), errors.GetBufferSize())
            };
            tracing::warn!(message = %String::from_utf8_lossy(text), "xess-sr: sanitizer shader compile failed");
        }
        return Err(error);
    }
    code.ok_or_else(Error::empty)
}

fn make_pipeline() -> Result<Pipeline> {
    let device = &host().ok_or_else(Error::empty)?.device;
    let code = compile_shader()?;
    // SAFETY: valid compiled root signature + CS bytecode.
    unsafe {
        let bytes =
            std::slice::from_raw_parts(code.GetBufferPointer().cast(), code.GetBufferSize());
        let root: ID3D12RootSignature = device.CreateRootSignature(0, bytes)?;
        let pipeline = device.CreateComputePipelineState(&D3D12_COMPUTE_PIPELINE_STATE_DESC {
            pRootSignature: std::mem::transmute_copy(&root),
            CS: D3D12_SHADER_BYTECODE {
                pShaderBytecode: bytes.as_ptr().cast(),
                BytecodeLength: bytes.len(),
            },
            ..Default::default()
        })?;
        Ok(Pipeline { root, pipeline })
    }
}

pub(crate) fn hdr_srv_format(fmt: DXGI_FORMAT) -> Option<DXGI_FORMAT> {
    match fmt {
        DXGI_FORMAT_R16G16B16A16_FLOAT | DXGI_FORMAT_R16G16B16A16_TYPELESS => {
            Some(DXGI_FORMAT_R16G16B16A16_FLOAT)
        }
        DXGI_FORMAT_R11G11B10_FLOAT => Some(DXGI_FORMAT_R11G11B10_FLOAT),
        DXGI_FORMAT_R32G32B32A32_FLOAT | DXGI_FORMAT_R32G32B32A32_TYPELESS => {
            Some(DXGI_FORMAT_R32G32B32A32_FLOAT)
        }
        _ => None,
    }
}

struct CachedHeap {
    input: ID3D12Resource,
    heap: ID3D12DescriptorHeap,
}

const MAX_CACHED_HEAPS: usize = 16;

pub(crate) struct Scratch {
    tex: ID3D12Resource,
    width: u32,
    height: u32,
    heaps: HashMap<(usize, i32), CachedHeap>,
}

impl Scratch {
    fn allocate(width: u32, height: u32) -> Result<Self> {
        let device = &host().ok_or_else(Error::empty)?.device;
        let desc = D3D12_RESOURCE_DESC {
            Dimension: D3D12_RESOURCE_DIMENSION_TEXTURE2D,
            Width: u64::from(width),
            Height: height,
            DepthOrArraySize: 1,
            MipLevels: 1,
            Format: DXGI_FORMAT_R16G16B16A16_FLOAT,
            SampleDesc: DXGI_SAMPLE_DESC { Count: 1, Quality: 0 },
            Flags: D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,
            ..Default::default()
        };
        let heap = D3D12_HEAP_PROPERTIES {
            Type: D3D12_HEAP_TYPE_DEFAULT,
            ..Default::default()
        };
        let mut tex: Option<ID3D12Resource> = None;
        // SAFETY: valid 2D UAV resource created directly in UNORDERED_ACCESS.
        unsafe {
            device.CreateCommittedResource(
                &heap,
                D3D12_HEAP_FLAG_NONE,
                &desc,
                D3D12_RESOURCE_STATE_UNORDERED_ACCESS,
                None,
                &mut tex,
            )?;
        }
        Ok(Self {
            tex: tex.ok_or_else(Error::empty)?,
            width,
            height,
            heaps: HashMap::new(),
        })
    }

    fn heap_for(
        &mut self,
        device: &ID3D12Device,
        input: &ID3D12Resource,
        srv_fmt: DXGI_FORMAT,
    ) -> Result<&CachedHeap> {
        let key = (input.as_raw() as usize, srv_fmt.0);
        if !self.heaps.contains_key(&key) {
            if self.heaps.len() >= MAX_CACHED_HEAPS {
                self.heaps.clear();
            }
            // SAFETY: 2-descriptor shader-visible heap for [SRV(src), UAV(dst)].
            let heap: ID3D12DescriptorHeap = unsafe {
                device.CreateDescriptorHeap(&D3D12_DESCRIPTOR_HEAP_DESC {
                    Type: D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV,
                    NumDescriptors: 2,
                    Flags: D3D12_DESCRIPTOR_HEAP_FLAG_SHADER_VISIBLE,
                    ..Default::default()
                })?
            };
            let srv_desc = D3D12_SHADER_RESOURCE_VIEW_DESC {
                Format: srv_fmt,
                ViewDimension: D3D12_SRV_DIMENSION_TEXTURE2D,
                Shader4ComponentMapping: D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING,
                Anonymous: D3D12_SHADER_RESOURCE_VIEW_DESC_0 {
                    Texture2D: D3D12_TEX2D_SRV { MipLevels: 1, ..Default::default() },
                },
            };
            // SAFETY: live 2D textures matching view descriptors.
            unsafe {
                let step = device
                    .GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV);
                let at = heap.GetCPUDescriptorHandleForHeapStart();
                device.CreateShaderResourceView(input, Some(&srv_desc), at);
                device.CreateUnorderedAccessView(
                    &self.tex,
                    None,
                    None,
                    D3D12_CPU_DESCRIPTOR_HANDLE { ptr: at.ptr + step as usize },
                );
            }
            self.heaps.insert(key, CachedHeap { input: input.clone(), heap });
        }
        Ok(&self.heaps[&key])
    }
}

pub(crate) fn record_color<'a>(
    list: &HostList,
    slot: &'a mut Option<Scratch>,
    color_tex: &ID3D12Resource,
    render_size: [u32; 2],
) -> Option<&'a ID3D12Resource> {
    if !enabled() {
        return None;
    }
    let pipe = pipeline()?;
    let device = &host()?.device;
    // SAFETY: live D3D12 color texture resource.
    let desc = unsafe { color_tex.GetDesc() };
    if desc.Dimension != D3D12_RESOURCE_DIMENSION_TEXTURE2D || desc.SampleDesc.Count != 1 {
        return None;
    }
    let srv_fmt = hdr_srv_format(desc.Format)?;
    let tex_w = desc.Width as u32;
    let tex_h = desc.Height;
    let dispatch_w = render_size[0].min(tex_w);
    let dispatch_h = render_size[1].min(tex_h);
    if dispatch_w == 0 || dispatch_h == 0 {
        return None;
    }

    let needs_alloc = slot
        .as_ref()
        .is_none_or(|s| s.width != tex_w || s.height != tex_h);
    if needs_alloc {
        match Scratch::allocate(tex_w, tex_h) {
            Ok(new_scratch) => *slot = Some(new_scratch),
            Err(error) => {
                static WARNED: std::sync::Once = std::sync::Once::new();
                WARNED.call_once(|| {
                    tracing::warn!(%error, tex_w, tex_h, "xess-sr: sanitizer scratch allocation failed");
                });
                return None;
            }
        }
    }

    let scratch = slot.as_mut()?;
    let heap = match scratch.heap_for(device, color_tex, srv_fmt) {
        Ok(entry) => {
            list.keep(&entry.input);
            entry.heap.clone()
        }
        Err(error) => {
            tracing::warn!(%error, "xess-sr: sanitizer descriptor heap creation failed");
            return None;
        }
    };

    list.keep(&scratch.tex);
    list.keep(&heap);

    let constants = [dispatch_w, dispatch_h, tex_w, tex_h, hdr_cap().to_bits()];
    crate::cardzones::own(list, "layer: xess sanitize");
    // SAFETY: open host command list; `scratch.tex` enters in UNORDERED_ACCESS.
    unsafe {
        let l = &list.list;
        l.SetDescriptorHeaps(&[Some(heap.clone())]);
        l.SetComputeRootSignature(&pipe.root);
        l.SetPipelineState(&pipe.pipeline);
        l.SetComputeRootDescriptorTable(0, heap.GetGPUDescriptorHandleForHeapStart());
        l.SetComputeRoot32BitConstants(1, 5, constants.as_ptr().cast(), 0);
        l.Dispatch(tex_w.div_ceil(8), tex_h.div_ceil(8), 1);
        l.ResourceBarrier(&[transition(
            &scratch.tex,
            D3D12_RESOURCE_STATE_UNORDERED_ACCESS,
            D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE,
        )]);
    }

    Some(&scratch.tex)
}

pub(crate) fn restore_uav(list: &HostList, tex: &ID3D12Resource) {
    // SAFETY: `tex` was transitioned to NON_PIXEL_SHADER_RESOURCE by `record_color`.
    unsafe {
        list.list.ResourceBarrier(&[transition(
            tex,
            D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE,
            D3D12_RESOURCE_STATE_UNORDERED_ACCESS,
        )]);
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn sanitize_hlsl_compiles() {
        super::compile_shader().expect("xess sanitize HLSL must compile");
    }
}
