//! Intel XeSS-SR (XMX) upscaler backend wired into `crate::dlss`.

use std::sync::atomic::{AtomicBool, AtomicU64, Ordering::Relaxed};
use std::sync::{Arc, Mutex, OnceLock, mpsc};

use windows::Win32::Graphics::Direct3D12::*;
use windows::core::Interface;

use crate::ffx;
use crate::object::This;

use super::abi::{
    XESS_INIT_FLAG_ENABLE_AUTOEXPOSURE, XESS_INIT_FLAG_EXPOSURE_SCALE_TEXTURE,
    XESS_INIT_FLAG_EXTERNAL_DESCRIPTOR_HEAP, XESS_INIT_FLAG_HIGH_RES_MV,
    XESS_INIT_FLAG_INVERTED_DEPTH, XESS_INIT_FLAG_JITTERED_MV, XESS_INIT_FLAG_LDR_INPUT_COLOR,
    XESS_INIT_FLAG_NONE, XESS_INIT_FLAG_RESPONSIVE_PIXEL_MASK, XESS_RESULT_SUCCESS,
    XESS_RESULT_WARNING_OLD_DRIVER, XeSSLib, Xess2d, XessContextHandle, XessD3d12ExecuteParams,
    XessD3d12InitParams, XessProperties, XessQualitySetting, XessVersion, load_xess,
};

const FFX_HDR: u32 = 1 << 0;
const FFX_DISPLAY_RESOLUTION_MV: u32 = 1 << 1;
const FFX_MV_JITTERED: u32 = 1 << 2;
const FFX_DEPTH_INVERTED: u32 = 1 << 3;
const FFX_AUTO_EXPOSURE: u32 = 1 << 5;

static PREPARED: OnceLock<Result<String, String>> = OnceLock::new();
static VERSION: OnceLock<String> = OnceLock::new();
static CREATED: AtomicU64 = AtomicU64::new(0);
static EVALUATED: AtomicU64 = AtomicU64::new(0);
static FAILED: AtomicU64 = AtomicU64::new(0);
static SKIPPED: AtomicU64 = AtomicU64::new(0);

type SdkJob = Box<dyn FnOnce() + Send>;

thread_local! {
    static ON_SDK_THREAD: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

fn sdk<R: Send + 'static>(call: impl FnOnce() -> R + Send + 'static) -> R {
    if ON_SDK_THREAD.get() {
        return call();
    }
    static WORKER: OnceLock<mpsc::Sender<SdkJob>> = OnceLock::new();
    let worker = WORKER.get_or_init(|| {
        let (send, receive) = mpsc::channel::<SdkJob>();
        std::thread::Builder::new()
            .name("larp-xess-sr".into())
            .spawn(move || {
                ON_SDK_THREAD.set(true);
                for job in receive {
                    job();
                }
            })
            .expect("XeSS-SR SDK worker");
        send
    });
    let (send, receive) = mpsc::sync_channel(1);
    worker
        .send(Box::new(move || {
            let _ = send.send(call());
        }))
        .expect("XeSS-SR SDK worker stopped");
    receive.recv().expect("XeSS-SR SDK call failed")
}

pub fn prepare() -> Result<String, String> {
    PREPARED
        .get_or_init(|| {
            let lib = load_xess()?;
            let host = crate::host::host().ok_or_else(|| "no host device".to_owned())?;
            let xmx = host.intel_ext().is_some_and(|e| e.xmx_enabled());
            let probe = sdk(move || -> Result<(XessVersion, i32), String> {
                let host = crate::host::host().ok_or_else(|| "no host device".to_owned())?;
                let mut ctx: XessContextHandle = std::ptr::null_mut();
                // SAFETY: live device and valid output pointer.
                let res = unsafe { (lib.d3d12_create_context)(host.device.as_raw(), &mut ctx) };
                if res != XESS_RESULT_SUCCESS || ctx.is_null() {
                    return Err(format!("xessD3D12CreateContext failed (code {res})"));
                }
                // SAFETY: live XeSS probe context.
                let (xefx, optimal) = unsafe {
                    let mut xefx = XessVersion::default();
                    if let Some(f) = lib.get_xefx_version {
                        let _ = f(ctx, &mut xefx);
                    }
                    let optimal = lib.is_optimal_driver.map_or(XESS_RESULT_SUCCESS, |f| f(ctx));
                    let _ = (lib.destroy_context)(ctx);
                    (xefx, optimal)
                };
                Ok((xefx, optimal))
            })?;
            let (xefx, optimal) = probe;
            let ver = format!("{}.{}.{}", lib.version.major, lib.version.minor, lib.version.patch);
            let _ = VERSION.set(ver.clone());
            let backend = if xmx { "XMX" } else { "DP4a" };
            let drv = if optimal == XESS_RESULT_WARNING_OLD_DRIVER {
                ", driver older than optimal"
            } else {
                ""
            };
            Ok(format!(
                "{} (XeSS {ver}, XeFX {}.{}.{}, {backend}{drv})",
                lib.path.display(),
                xefx.major,
                xefx.minor,
                xefx.patch,
            ))
        })
        .clone()
}

pub fn ready() -> bool {
    PREPARED.get().is_some_and(Result::is_ok)
}

pub fn version() -> Option<String> {
    VERSION.get().cloned()
}

struct XeSSGeneration {
    lib: &'static XeSSLib,
    ctx: usize,
    max_upscale: [u32; 2],
    init_flags: u32,
    quality: XessQualitySetting,
    required_descriptor_count: u32,
}

impl Drop for XeSSGeneration {
    fn drop(&mut self) {
        let (lib, ctx) = (self.lib, self.ctx);
        let res = sdk(move || {
            // SAFETY: every recorded list using this generation holds an Arc until GPU completion.
            unsafe { (lib.destroy_context)(ctx as XessContextHandle) }
        });
        if res != XESS_RESULT_SUCCESS {
            tracing::warn!(result = res, "xess-sr: xessDestroyContext failed");
        }
    }
}

struct XeSSInner {
    generation: Option<Arc<XeSSGeneration>>,
    last_mv_scale: Option<[f32; 2]>,
    sanitizer: Option<super::sanitize::Scratch>,
    refused: Option<([u32; 2], u32, XessQualitySetting)>,
    next_dispatch: u64,
    gen_dispatches: u64,
    had_nonzero_jitter: bool,
}

pub(crate) struct Context {
    flags: u32,
    max_render: [u32; 2],
    max_upscale: [u32; 2],
    dispatches: AtomicU64,
    inner: Mutex<XeSSInner>,
}

pub(crate) fn create(flags: u32, max_render: [u32; 2], max_upscale: [u32; 2]) -> Context {
    Context {
        flags,
        max_render,
        max_upscale,
        dispatches: AtomicU64::new(0),
        inner: Mutex::new(XeSSInner {
            generation: None,
            last_mv_scale: None,
            sanitizer: None,
            refused: None,
            next_dispatch: 0,
            gen_dispatches: 0,
            had_nonzero_jitter: false,
        }),
    }
}

fn inverted_depth_override() -> Option<bool> {
    static OVERRIDE: OnceLock<Option<bool>> = OnceLock::new();
    *OVERRIDE.get_or_init(|| {
        match std::env::var("LARP_XESS_INVERTED_DEPTH")
            .ok()
            .map(|v| v.trim().to_ascii_lowercase())
            .as_deref()
        {
            Some("1" | "on" | "true") => Some(true),
            Some("0" | "off" | "false") => Some(false),
            _ => None,
        }
    })
}

fn external_descriptor_heap_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        std::env::var_os("LARP_XESS_EXTERNAL_DESCRIPTOR_HEAP").is_some_and(|v| v == "1")
    })
}

fn mv_scale_sign() -> f32 {
    static SIGN: OnceLock<f32> = OnceLock::new();
    *SIGN.get_or_init(|| {
        std::env::var("LARP_XESS_MV_SCALE_SIGN")
            .ok()
            .and_then(|v| v.trim().parse::<f32>().ok())
            .filter(|&s| s == 1.0 || s == -1.0)
            .unwrap_or(1.0)
    })
}

fn auto_exposure_override() -> Option<bool> {
    static OVERRIDE: OnceLock<Option<bool>> = OnceLock::new();
    *OVERRIDE.get_or_init(|| {
        match std::env::var("LARP_XESS_AUTOEXPOSURE")
            .ok()
            .map(|v| v.trim().to_ascii_lowercase())
            .as_deref()
        {
            Some("1" | "on" | "true") => Some(true),
            Some("0" | "off" | "false") => Some(false),
            _ => None,
        }
    })
}

pub(crate) fn map_ffx_flags_to_xess(
    ffx_flags: u32,
    has_exposure_tex: bool,
    has_reactive_tex: bool,
) -> u32 {
    let mut flags = XESS_INIT_FLAG_NONE;
    if (ffx_flags & FFX_HDR) == 0 {
        flags |= XESS_INIT_FLAG_LDR_INPUT_COLOR;
    }
    if (ffx_flags & FFX_DISPLAY_RESOLUTION_MV) != 0 {
        flags |= XESS_INIT_FLAG_HIGH_RES_MV;
    }
    let inverted = inverted_depth_override().unwrap_or((ffx_flags & FFX_DEPTH_INVERTED) != 0);
    if inverted {
        flags |= XESS_INIT_FLAG_INVERTED_DEPTH;
    }
    if (ffx_flags & FFX_MV_JITTERED) != 0 {
        flags |= XESS_INIT_FLAG_JITTERED_MV;
    }
    let auto_exp = auto_exposure_override().unwrap_or((ffx_flags & FFX_AUTO_EXPOSURE) != 0 || !has_exposure_tex);
    if auto_exp {
        flags |= XESS_INIT_FLAG_ENABLE_AUTOEXPOSURE;
    } else if has_exposure_tex {
        flags |= XESS_INIT_FLAG_EXPOSURE_SCALE_TEXTURE;
    }
    if has_reactive_tex {
        flags |= XESS_INIT_FLAG_RESPONSIVE_PIXEL_MASK;
    }
    flags
}

pub(crate) fn pick_quality(render: [u32; 2], upscale: [u32; 2]) -> XessQualitySetting {
    if let Some(q) = super::configured_quality() {
        return q;
    }
    let ratio = if upscale[0] > 0 {
        render[0] as f32 / upscale[0] as f32
    } else {
        0.6667
    };
    // XeSS 2.x optimal scaling factors (probed via xessGetOptimalInputResolution):
    // Aa=1.0, UltraQualityPlus=1.3x (0.769), UltraQuality=1.5x (0.667),
    // Quality=1.7x (0.588), Balanced=2.0x (0.500), Performance=2.3x (0.435),
    // UltraPerformance=3.0x (0.333).
    if ratio >= 0.90 {
        XessQualitySetting::Aa
    } else if ratio >= 0.72 {
        XessQualitySetting::UltraQualityPlus
    } else if ratio >= 0.625 {
        XessQualitySetting::UltraQuality
    } else if ratio >= 0.54 {
        XessQualitySetting::Quality
    } else if ratio >= 0.465 {
        XessQualitySetting::Balanced
    } else if ratio >= 0.38 {
        XessQualitySetting::Performance
    } else {
        XessQualitySetting::UltraPerformance
    }
}

fn new_generation(
    lib: &'static XeSSLib,
    max_upscale: [u32; 2],
    init_flags: u32,
    quality: XessQualitySetting,
) -> Option<Arc<XeSSGeneration>> {
    sdk(move || {
        let host = crate::host::host()?;
        let mut ctx = std::ptr::null_mut();
        // SAFETY: live device and valid output pointer.
        let res = unsafe { (lib.d3d12_create_context)(host.device.as_raw(), &mut ctx) };
        if res != XESS_RESULT_SUCCESS || ctx.is_null() {
            tracing::warn!(result = res, "xess-sr: xessD3D12CreateContext failed");
            return None;
        }
        let out_res = Xess2d { x: max_upscale[0], y: max_upscale[1] };
        let mut required_descriptor_count = 0u32;
        if let Some(get_props) = lib.get_properties {
            let mut props = XessProperties::default();
            // SAFETY: live context and valid output pointer.
            if unsafe { get_props(ctx, &out_res, &mut props) } == XESS_RESULT_SUCCESS {
                required_descriptor_count = props.required_descriptor_count;
                tracing::info!(
                    output = ?max_upscale,
                    ?quality,
                    temp_buf_mib = props.temp_buffer_heap_size >> 20,
                    temp_tex_mib = props.temp_texture_heap_size >> 20,
                    descriptors = props.required_descriptor_count,
                    "xess-sr: queried internal resource footprint"
                );
            }
        }
        let mut eff_flags = init_flags;
        if external_descriptor_heap_enabled() && required_descriptor_count != 0 {
            eff_flags |= XESS_INIT_FLAG_EXTERNAL_DESCRIPTOR_HEAP;
        }
        if let Some(build) = lib.d3d12_build_pipelines {
            // SAFETY: live context before init.
            let _ = unsafe { build(ctx, std::ptr::null_mut(), false, eff_flags) };
        }
        let params = XessD3d12InitParams {
            output_resolution: out_res,
            quality_setting: quality as u32,
            init_flags: eff_flags,
            ..Default::default()
        };
        let before_vram = host.video_memory().map(|[_, used, ..]| used);
        host.log_video_memory("right before XeSS-SR context init");
        // SAFETY: live context and valid init params.
        let res = unsafe { (lib.d3d12_init)(ctx, &params) };
        host.log_video_memory("right after XeSS-SR context init");
        if res == XESS_RESULT_SUCCESS
            && let (Some(b), Some(a)) = (before_vram, host.video_memory().map(|[_, used, ..]| used))
        {
            tracing::info!(
                dxgi_delta_mib = a.saturating_sub(b) >> 20,
                vram_after_mib = a >> 20,
                "xess-sr: context initialized"
            );
        }
        if res != XESS_RESULT_SUCCESS {
            tracing::error!(
                result = res,
                output = ?max_upscale,
                ?quality,
                init_flags = format_args!("{eff_flags:#x}"),
                "xess-sr: xessD3D12Init failed"
            );
            // SAFETY: clean up failed context.
            unsafe {
                let _ = (lib.destroy_context)(ctx);
            }
            return None;
        }
        CREATED.fetch_add(1, Relaxed);
        Some(Arc::new(XeSSGeneration {
            lib,
            ctx: ctx as usize,
            max_upscale,
            init_flags: eff_flags,
            quality,
            required_descriptor_count,
        }))
    })
}

struct SdkExecute(XessD3d12ExecuteParams);
// SAFETY: synchronous SDK call borrows live pointers owned by the recording thread.
unsafe impl Send for SdkExecute {}

fn read<T: Copy>(desc: *const u8, offset: usize) -> T {
    // SAFETY: caller validated FidelityFX DispatchUpscale descriptor.
    unsafe { desc.add(offset).cast::<T>().read_unaligned() }
}

fn legacy_state(state: u32) -> u32 {
    const MAP: [(u32, u32); 9] = [
        (ffx::STATE_UNORDERED_ACCESS, 0x8),
        (ffx::STATE_COMPUTE_READ, 0x40),
        (1 << 3, 0x80),
        (1 << 4, 0x800),
        (1 << 5, 0x400),
        (1 << 6, 0x200),
        (1 << 8, 0x4),
        (1 << 9, 0x10),
        (1 << 0, 0),
    ];
    MAP.iter().filter(|(bit, _)| state & bit != 0).fold(0, |s, (_, l)| s | l)
}

pub(crate) fn dispatch(ctx: &Context, desc: *const u8, title_list: This) -> u32 {
    let _zone = larp_tracy::zone!("upscaler: XeSS-SR dispatch");
    let Ok(lib) = load_xess() else {
        SKIPPED.fetch_add(1, Relaxed);
        return ffx::ERROR;
    };
    let resource = |offset: usize| read::<usize>(desc, offset) as This;
    let res_state = |offset: usize| read::<u32>(desc, offset + 0x28);
    let (color, depth, vectors, exposure, reactive, out) = (
        resource(0x18),
        resource(0x48),
        resource(0x78),
        resource(0xA8),
        resource(0xD8),
        resource(0x138),
    );
    let states = [
        res_state(0x18),
        res_state(0x48),
        res_state(0x78),
        res_state(0xA8),
        res_state(0xD8),
        res_state(0x138),
    ];
    let named = [color, depth, vectors, exposure, reactive, out];
    let jitter: [f32; 2] = [read(desc, 0x168), read(desc, 0x16C)];
    let scale: [f32; 2] = [read(desc, 0x170), read(desc, 0x174)];
    let render: [u32; 2] = [read(desc, 0x178), read(desc, 0x17C)];
    let upscale: [u32; 2] = [read(desc, 0x180), read(desc, 0x184)];
    let pre_exposure: f32 = read(desc, 0x194);
    let title_reset = read::<u8>(desc, 0x198) != 0;
    let planes: [f32; 2] = [read(desc, 0x19C), read(desc, 0x1A0)];
    let fov: f32 = read(desc, 0x1A4);

    let dispatch_id = ctx.dispatches.fetch_add(1, Relaxed).wrapping_add(1);
    let mut code = ffx::ERROR;
    let mut ran = false;

    crate::list::with_state(title_list, |list, state| {
        ran = true;
        let needs = |i: usize| if i == 5 { ffx::STATE_UNORDERED_ACCESS } else { ffx::STATE_COMPUTE_READ };
        let moved: Vec<(usize, u32, u32)> = (0..6)
            .filter(|&i| !named[i].is_null() && crate::resource::host_side(named[i]).is_some())
            .filter(|&i| states[i] & needs(i) == 0)
            .map(|i| (i, legacy_state(states[i]), legacy_state(needs(i))))
            .collect();
        for &(i, from, to) in &moved {
            crate::barriers::title_transition(list, named[i] as usize, u32::MAX, from, to);
        }
        let restore_moved = |list: &crate::host::HostList| {
            for &(i, from, to) in &moved {
                crate::barriers::title_transition(list, named[i] as usize, u32::MAX, to, from);
            }
        };

        let color_res = crate::dlss::input_resource(list, color);
        let depth_res = crate::dlss::input_resource(list, depth);
        let mv_res = crate::dlss::input_resource(list, vectors);
        let exposure_res = crate::dlss::input_resource(list, exposure);
        let reactive_res = crate::dlss::input_resource(list, reactive);
        let out_res = crate::dlss::output_resource(list, out);

        let (Some(color_tex), Some(mv_tex), Some(out_tex)) = (color_res, mv_res, out_res) else {
            SKIPPED.fetch_add(1, Relaxed);
            restore_moved(list);
            return;
        };

        let mut inner = ctx.inner.lock().unwrap_or_else(|e| e.into_inner());
        let quality = pick_quality(
            if render[0] > 0 { render } else { ctx.max_render },
            if upscale[0] > 0 { upscale } else { ctx.max_upscale },
        );
        let desired_flags =
            map_ffx_flags_to_xess(ctx.flags, exposure_res.is_some(), reactive_res.is_some());
        let key = (upscale, desired_flags, quality);
        let fits = inner.generation.as_ref().is_some_and(|g| {
            g.max_upscale == upscale
                && (g.init_flags & !XESS_INIT_FLAG_EXTERNAL_DESCRIPTOR_HEAP) == desired_flags
                && g.quality == quality
        });
        if !fits {
            if inner.refused == Some(key) {
                drop(inner);
                restore_moved(list);
                return;
            }
            // Drop the previous XeSS generation before creating the new one so
            // quality switches do not transiently double XeSS VRAM on 8 GB cards.
            inner.generation = None;
            let made = new_generation(lib, upscale, desired_flags, quality);
            inner.refused = made.is_none().then_some(key);
            inner.generation = made;
            inner.last_mv_scale = None;
            inner.sanitizer = None;
            inner.next_dispatch = 0;
            inner.gen_dispatches = 0;
            inner.had_nonzero_jitter = false;
        }
        let Some(generation) = inner.generation.clone() else {
            drop(inner);
            restore_moved(list);
            return;
        };

        let descriptor_heap =
            if generation.init_flags & XESS_INIT_FLAG_EXTERNAL_DESCRIPTOR_HEAP != 0 {
                let Some(host) = crate::host::host() else {
                    drop(inner);
                    restore_moved(list);
                    return;
                };
                // SAFETY: dedicated shader-visible heap for this dispatch.
                let heap: windows::core::Result<ID3D12DescriptorHeap> = unsafe {
                    host.device.CreateDescriptorHeap(&D3D12_DESCRIPTOR_HEAP_DESC {
                        Type: D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV,
                        NumDescriptors: generation.required_descriptor_count,
                        Flags: D3D12_DESCRIPTOR_HEAP_FLAG_SHADER_VISIBLE,
                        ..Default::default()
                    })
                };
                match heap {
                    Ok(h) => {
                        list.keep(&h);
                        Some(h)
                    }
                    Err(error) => {
                        tracing::warn!(%error, "xess-sr: external descriptor heap allocation failed");
                        drop(inner);
                        restore_moved(list);
                        return;
                    }
                }
            } else {
                None
            };

        let sign = mv_scale_sign();
        let mv_scale = [
            if scale[0] == 0.0 { 1.0 } else { scale[0] * sign },
            if scale[1] == 0.0 { 1.0 } else { scale[1] * sign },
        ];
        let velocity = (inner.last_mv_scale != Some(mv_scale)).then_some(mv_scale);
        inner.last_mv_scale = Some(mv_scale);

        // Keep history reset across initial zero-jitter black/loading frames and on the first
        // real jittered 3D frame so auto-exposure and temporal buffers never calibrate on black.
        let nonzero_jitter = jitter[0] != 0.0 || jitter[1] != 0.0;
        let jitter_started = nonzero_jitter && !inner.had_nonzero_jitter;
        if nonzero_jitter {
            inner.had_nonzero_jitter = true;
        }
        let reset = title_reset
            || inner.next_dispatch != dispatch_id
            || !inner.had_nonzero_jitter
            || jitter_started;
        let sanitized_tex =
            super::sanitize::record_color(list, &mut inner.sanitizer, color_tex, render);
        let sanitized_used = sanitized_tex.is_some();
        let effective_color = sanitized_tex.unwrap_or(color_tex);
        let hdr = ctx.flags & FFX_HDR != 0;
        let sharpen_src = crate::sharpen::prepare_target(out_tex.as_raw(), hdr);
        let xess_out = sharpen_src.as_ref().map_or(out_tex.as_raw(), |(r, _, _)| {
            list.keep(r);
            r.as_raw()
        });

        let exec_params = XessD3d12ExecuteParams {
            color_texture: effective_color.as_raw(),
            velocity_texture: mv_tex.as_raw(),
            depth_texture: depth_res.map_or(std::ptr::null_mut(), Interface::as_raw),
            exposure_scale_texture: if generation.init_flags & XESS_INIT_FLAG_EXPOSURE_SCALE_TEXTURE != 0 {
                exposure_res.map_or(std::ptr::null_mut(), Interface::as_raw)
            } else {
                std::ptr::null_mut()
            },
            responsive_pixel_mask_texture: if generation.init_flags & XESS_INIT_FLAG_RESPONSIVE_PIXEL_MASK != 0 {
                reactive_res.map_or(std::ptr::null_mut(), Interface::as_raw)
            } else {
                std::ptr::null_mut()
            },
            output_texture: xess_out,
            jitter_offset_x: jitter[0],
            jitter_offset_y: jitter[1],
            exposure_scale: if pre_exposure.is_finite() && pre_exposure > 0.0 {
                pre_exposure
            } else {
                1.0
            },
            reset_history: u32::from(reset),
            input_width: render[0],
            input_height: render[1],
            descriptor_heap: descriptor_heap.as_ref().map_or(std::ptr::null_mut(), Interface::as_raw),
            descriptor_heap_offset: 0,
            ..Default::default()
        };

        crate::cardzones::own(list, "layer: upscaler (XeSS-SR)");
        list.keep(out_tex);
        let command_list = list.list.clone();
        let exec = SdkExecute(exec_params);
        let (gl, gc) = (generation.lib, generation.ctx);
        let res = sdk(move || {
            let exec = exec;
            let gc = gc as XessContextHandle;
            // SAFETY: live XeSS context, open command list, live resources.
            unsafe {
                if let Some([x, y]) = velocity
                    && let Some(set_vel) = gl.set_velocity_scale
                {
                    let _ = set_vel(gc, x, y);
                }
                (gl.d3d12_execute)(gc, command_list.as_raw(), &exec.0)
            }
        });
        if let Some(tex) = sanitized_tex {
            super::sanitize::restore_uav(list, tex);
        }
        inner.next_dispatch = if res == XESS_RESULT_SUCCESS {
            dispatch_id.wrapping_add(1)
        } else {
            0
        };
        inner.gen_dispatches += 1;
        let gen_dispatch = inner.gen_dispatches;
        drop(inner);

        if res == XESS_RESULT_SUCCESS
            && let Some((src, strength, mode)) = sharpen_src
        {
            crate::sharpen::record_from(list, state, &src, out_tex.as_raw(), hdr, strength, mode);
        }

        restore_moved(list);

        state.after_foreign(list);
        list.hold(Box::new(generation.clone()));

        if res == XESS_RESULT_SUCCESS {
            EVALUATED.fetch_add(1, Relaxed);
            code = ffx::OK;
            crate::dlssfg::dispatched(
                list,
                title_list,
                &crate::dlssfg::Dispatched {
                    depth,
                    vectors,
                    render,
                    upscale,
                    vectors_scale: mv_scale,
                    jitter,
                    reset,
                    planes,
                    fov,
                    depth_inverted: ctx.flags & FFX_DEPTH_INVERTED != 0,
                    vectors_jittered: ctx.flags & FFX_MV_JITTERED != 0,
                    vectors_at_output: ctx.flags & FFX_DISPLAY_RESOLUTION_MV != 0,
                },
            );
        } else {
            FAILED.fetch_add(1, Relaxed);
            static SAID: AtomicBool = AtomicBool::new(false);
            if !SAID.swap(true, Relaxed) {
                tracing::error!(
                    result = res,
                    render = ?render,
                    upscale = ?upscale,
                    "xess-sr: xessD3D12Execute failed (said once; counted)"
                );
            }
        }

        if gen_dispatch <= 2 || jitter_started {
            // SAFETY: live D3D12 resources.
            let info = |r: &ID3D12Resource| {
                let d = unsafe { r.GetDesc() };
                (d.Width as u32, d.Height, d.Format.0)
            };
            tracing::info!(
                gen_dispatch,
                render = ?render,
                upscale = ?upscale,
                quality = ?generation.quality,
                result = res,
                mv_scale = ?mv_scale,
                jitter = ?jitter,
                pre_exposure,
                reset,
                init_flags = format_args!("{:#x}", generation.init_flags),
                color = ?info(color_tex),
                depth = ?depth_res.map(info),
                mv = ?info(mv_tex),
                out = ?info(out_tex),
                states = ?states,
                moved_count = moved.len(),
                has_exposure = exposure_res.is_some(),
                has_reactive = reactive_res.is_some(),
                sanitized_color = sanitized_used,
                alias_share = crate::cardmem::share_pool(),
                "xess-sr: Intel XeSS-SR (XMX) dispatch recorded"
            );
        }
    });

    if !ran {
        SKIPPED.fetch_add(1, Relaxed);
    }
    code
}

#[cfg(feature = "diagnostics")]
pub(crate) fn report(frames: f64) -> String {
    let per = |v: &AtomicU64| v.swap(0, Relaxed) as f64 / frames;
    format!(
        "XeSS-SR {:.2} evaluated, {:.2} failed, {:.2} skipped; {} contexts made",
        per(&EVALUATED),
        per(&FAILED),
        per(&SKIPPED),
        CREATED.load(Relaxed),
    )
}
