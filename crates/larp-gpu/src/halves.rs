//! Buffer views a translated program moves 16-bit halves through as
//! unsigned integers (`larp_shader::emit::HostShader::half_views`).
//! The translation reads and writes such a view
//! through an unsigned handle, which an unsigned 16-bit view (the title's
//! `R16G16B16A16_UINT` and `R16_UINT` buffers) carries as it is. A 16-bit
//! float or signed buffer view at such a place is shown to the program as
//! the unsigned format of the same layout ([`twin`], made in a single slot
//! of the stage's list by `crate::draw`, `table_lists`); the title's own
//! slot keeps the title's format for the programs that read it as floats.

#[cfg(feature = "diagnostics")]
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};

use crate::descriptor::View;

/// D3D12's buffer dimension, in a view description's second word (shader
/// resource and unordered access alike) and in a resource description's
/// first.
const BUFFER: u32 = 1;

/// The format of `view` if it is a typed buffer view.
fn buffer_format(view: &View) -> Option<u32> {
    match view {
        View::Shader(_, Some(desc)) | View::Unordered(_, _, Some(desc)) if desc[1] == BUFFER => {
            Some(desc[0])
        }
        View::Placed(_, resource, desc) if resource[0] == BUFFER && desc[1] == BUFFER => Some(desc[0]),
        _ => None,
    }
    .filter(|&f| f != 0)
}

/// The unsigned integer format with the layout of a 16-bit float or signed
/// integer format of one, two or four channels.
fn unsigned_twin(format: u32) -> Option<u32> {
    match format {
        // R16G16B16A16_FLOAT and _SINT: R16G16B16A16_UINT.
        10 | 14 => Some(12),
        // R16G16_FLOAT and _SINT: R16G16_UINT.
        34 | 38 => Some(36),
        // R16_FLOAT and _SINT: R16_UINT.
        54 | 59 => Some(57),
        _ => None,
    }
}

/// The 16-bit unsigned formats, which carry the integers as they are.
const UNSIGNED: [u32; 3] = [12, 36, 57];

/// Converts a typed buffer view (`R32`/`R16`/`RGBA32`/etc., stride 0, non-raw) into an equivalent
/// `R32_TYPELESS` RAW buffer view covering the exact same byte range, for Intel `raw_tables`
/// (where raw accesses through a typed view are truncated to `NumElements` bytes).
pub(crate) fn raw_twin(view: &View) -> Option<View> {
    use windows::Win32::Graphics::Direct3D12::*;
    use windows::Win32::Graphics::Dxgi::Common::{DXGI_FORMAT_R32_TYPELESS, DXGI_FORMAT_UNKNOWN};
    let convert_srv = |words: &mut [u32; 10]| -> bool {
        let mut raw_words = *words;
        raw_words[0] = crate::resource::pc_format(raw_words[0]);
        // SAFETY: 40-byte D3D12_SHADER_RESOURCE_VIEW_DESC layout.
        let mut d: D3D12_SHADER_RESOURCE_VIEW_DESC = unsafe {
            std::ptr::from_ref(&raw_words).cast::<D3D12_SHADER_RESOURCE_VIEW_DESC>().read_unaligned()
        };
        if d.ViewDimension != D3D12_SRV_DIMENSION_BUFFER
            || d.Format == DXGI_FORMAT_UNKNOWN
            || d.Format == DXGI_FORMAT_R32_TYPELESS
        {
            return false;
        }
        // SAFETY: buffer union member when ViewDimension == BUFFER.
        let b = unsafe { d.Anonymous.Buffer };
        if b.StructureByteStride != 0 || (b.Flags.0 & D3D12_BUFFER_SRV_FLAG_RAW.0) != 0 {
            return false;
        }
        let Some((bytes, 1)) = crate::resource::element(d.Format.0 as u32) else {
            return false;
        };
        if bytes < 2 {
            return false;
        }
        let Some(start) = b.FirstElement.checked_mul(bytes) else {
            return false;
        };
        let Some(total) = u64::from(b.NumElements).checked_mul(bytes) else {
            return false;
        };
        if start % 4 != 0 || total < 4 {
            return false;
        }
        let dwords = total.div_ceil(4).min(u64::from(u32::MAX)) as u32;
        d.Format = DXGI_FORMAT_R32_TYPELESS;
        d.Anonymous.Buffer = D3D12_BUFFER_SRV {
            FirstElement: start / 4,
            NumElements: dwords,
            StructureByteStride: 0,
            Flags: D3D12_BUFFER_SRV_FLAG_RAW,
        };
        // SAFETY: same 40-byte representation.
        *words = unsafe { std::ptr::from_ref(&d).cast::<[u32; 10]>().read_unaligned() };
        true
    };
    let convert_uav = |words: &mut [u32; 10]| -> bool {
        let mut raw_words = *words;
        raw_words[0] = crate::resource::pc_format(raw_words[0]);
        // SAFETY: 40-byte D3D12_UNORDERED_ACCESS_VIEW_DESC layout.
        let mut d: D3D12_UNORDERED_ACCESS_VIEW_DESC = unsafe {
            std::ptr::from_ref(&raw_words).cast::<D3D12_UNORDERED_ACCESS_VIEW_DESC>().read_unaligned()
        };
        if d.ViewDimension != D3D12_UAV_DIMENSION_BUFFER
            || d.Format == DXGI_FORMAT_UNKNOWN
            || d.Format == DXGI_FORMAT_R32_TYPELESS
        {
            return false;
        }
        // SAFETY: buffer union member when ViewDimension == BUFFER.
        let b = unsafe { d.Anonymous.Buffer };
        if b.StructureByteStride != 0 || (b.Flags.0 & D3D12_BUFFER_UAV_FLAG_RAW.0) != 0 {
            return false;
        }
        let Some((bytes, 1)) = crate::resource::element(d.Format.0 as u32) else {
            return false;
        };
        if bytes < 2 {
            return false;
        }
        let Some(start) = b.FirstElement.checked_mul(bytes) else {
            return false;
        };
        let Some(total) = u64::from(b.NumElements).checked_mul(bytes) else {
            return false;
        };
        if start % 4 != 0 || total < 4 {
            return false;
        }
        let dwords = total.div_ceil(4).min(u64::from(u32::MAX)) as u32;
        d.Format = DXGI_FORMAT_R32_TYPELESS;
        d.Anonymous.Buffer = D3D12_BUFFER_UAV {
            FirstElement: start / 4,
            NumElements: dwords,
            StructureByteStride: 0,
            CounterOffsetInBytes: 0,
            Flags: D3D12_BUFFER_UAV_FLAG_RAW,
        };
        // SAFETY: same 40-byte representation.
        *words = unsafe { std::ptr::from_ref(&d).cast::<[u32; 10]>().read_unaligned() };
        true
    };
    let mut out = view.clone();
    let ok = match &mut out {
        View::Shader(_, Some(desc)) if desc[1] == BUFFER => convert_srv(desc),
        View::Unordered(_, _, Some(desc)) if desc[1] == BUFFER => convert_uav(desc),
        View::Placed(unordered, resource, desc) if resource[0] == BUFFER && desc[1] == BUFFER => {
            let mut w: [u32; 10] = desc[..10].try_into().ok()?;
            let changed = if *unordered { convert_uav(&mut w) } else { convert_srv(&mut w) };
            if changed {
                desc[..10].copy_from_slice(&w);
            }
            changed
        }
        _ => false,
    };
    ok.then_some(out)
}

/// `view` as a program that moves halves through it is shown it: a buffer
/// view in a 16-bit float or signed format, in the unsigned format of the
/// same layout (the same elements, every 16-bit pattern read and stored as
/// it is). `None` for every other view.
pub(crate) fn twin(view: &View) -> Option<View> {
    let unsigned = unsigned_twin(buffer_format(view)?)?;
    let mut view = view.clone();
    match &mut view {
        View::Shader(_, Some(desc)) | View::Unordered(_, _, Some(desc)) => desc[0] = unsigned,
        View::Placed(_, _, desc) => desc[0] = unsigned,
        _ => return None,
    }
    Some(view)
}

/// What a half place's view is, counted by [`looked`]: a 16-bit unsigned
/// view (used as it is), a view with an unsigned twin, or another view
/// (none at the place, or not a typed buffer view, or of another format:
/// the integers move unconverted, where the console would convert them).
pub(crate) fn looked(view: Option<&View>) -> Option<View> {
    add(N::Looked, 1);
    let format = view.and_then(buffer_format);
    #[cfg(feature = "diagnostics")]
    FORMATS[format.map_or(0, |f| f.min(255)) as usize].fetch_add(1, Relaxed);
    match format {
        Some(f) if UNSIGNED.contains(&f) => None,
        Some(f) => {
            let twin = view.and_then(twin);
            if twin.is_none() {
                add(N::Unhandled, 1);
                once(f);
            }
            twin
        }
        None => {
            if view.is_some() {
                add(N::Unhandled, 1);
                once(0);
            }
            None
        }
    }
}

/// Said once: a program moves halves through a view the integers do not
/// serve as the console's conversion would (`format` 0: not a typed buffer
/// view).
fn once(format: u32) {
    static ONCE: std::sync::Once = std::sync::Once::new();
    ONCE.call_once(|| {
        tracing::warn!(
            format,
            "16-bit halves: a program moves them as unsigned integers through a view that is no 16-bit float, signed \
             or unsigned buffer view (format 0: not a typed buffer view): they are read and written unconverted, \
             where the console converts them by the view's format"
        );
    });
}

/// A translation that moves halves through table places: said once per
/// program, and counted.
pub(crate) fn translated(hash: &str, stage: &str, host: &larp_shader::emit::HostShader) {
    if host.half_views.is_empty() {
        return;
    }
    add(N::Programs, 1);
    add(N::Places, host.half_views.len() as u64);
    add(N::Accesses, u64::from(host.half_accesses));
    tracing::debug!(
        stage,
        hash,
        places = ?host.half_views,
        accesses = host.half_accesses,
        "16-bit halves: the shader moves them through table views as unsigned integers (places: root parameter, \
         dword)"
    );
}

/// Counts: since the start unless said.
#[derive(Clone, Copy)]
pub(crate) enum N {
    /// Programs translated that name half places, their places, their
    /// accesses lowered as unsigned integers.
    Programs,
    Places,
    Accesses,
    /// Per frame: stage binds of such programs, half places looked at,
    /// unsigned twins made, lists made afresh for them (not kept for other
    /// stages).
    Binds,
    Looked,
    Twins,
    Fresh,
    /// Half places whose view no integer handle serves exactly.
    Unhandled,
}
#[cfg(feature = "diagnostics")]
const COUNTS: usize = 8;
#[cfg(feature = "diagnostics")]
static COUNT: [AtomicU64; COUNTS] = [const { AtomicU64::new(0) }; COUNTS];

#[inline]
pub(crate) fn add(_n: N, _by: u64) {
    #[cfg(feature = "diagnostics")]
    COUNT[_n as usize].fetch_add(_by, Relaxed);
}

/// Half places looked at, by the format of their view (0: none, or not a
/// typed buffer view; 255: 255 and above), since the start.
#[cfg(feature = "diagnostics")]
static FORMATS: [AtomicU64; 256] = [const { AtomicU64::new(0) }; 256];

/// The diagnostics report's line.
#[cfg(feature = "diagnostics")]
pub(crate) fn report(frames: f64) {
    let at = |n: N| COUNT[n as usize].load(Relaxed);
    let per_frame = |n: N| COUNT[n as usize].swap(0, Relaxed) as f64 / frames.max(1.0);
    let formats: Vec<String> = FORMATS
        .iter()
        .enumerate()
        .filter_map(|(f, n)| {
            let n = n.load(Relaxed);
            (n > 0).then(|| format!("{f}: {n}"))
        })
        .collect();
    tracing::debug!(
        "  halves through 16-bit views: programs naming half places {} ({} places, {} accesses as unsigned integers); \
         per frame: binds {:.1}, places looked at {:.1}, unsigned twins made {:.1}, lists made afresh {:.1}; views at \
         half places by format since the start (0: none or not a typed buffer view): {}; not served exactly {}",
        at(N::Programs),
        at(N::Places),
        at(N::Accesses),
        per_frame(N::Binds),
        per_frame(N::Looked),
        per_frame(N::Twins),
        per_frame(N::Fresh),
        if formats.is_empty() { "none".into() } else { formats.join(", ") },
        at(N::Unhandled),
    );
}

#[cfg(test)]
mod raw_twin_tests {
    use super::raw_twin;
    use crate::descriptor::View;
    use windows::Win32::Graphics::Direct3D12::*;
    use windows::Win32::Graphics::Dxgi::Common::{
        DXGI_FORMAT_R16_UINT, DXGI_FORMAT_R32_TYPELESS, DXGI_FORMAT_R32G32B32A32_FLOAT,
    };

    #[test]
    fn converts_typed_srv_and_uav_to_raw_preserving_byte_range() {
        let srv = D3D12_SHADER_RESOURCE_VIEW_DESC {
            Format: DXGI_FORMAT_R32G32B32A32_FLOAT,
            ViewDimension: D3D12_SRV_DIMENSION_BUFFER,
            Shader4ComponentMapping: D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING,
            Anonymous: D3D12_SHADER_RESOURCE_VIEW_DESC_0 {
                Buffer: D3D12_BUFFER_SRV { FirstElement: 4, NumElements: 100, StructureByteStride: 0, Flags: D3D12_BUFFER_SRV_FLAG_NONE },
            },
        };
        let words: [u32; 10] = unsafe { std::ptr::from_ref(&srv).cast::<[u32; 10]>().read_unaligned() };
        let Some(View::Shader(_, Some(out))) = raw_twin(&View::Shader(1, Some(words))) else {
            panic!("expected raw SRV twin");
        };
        let d: D3D12_SHADER_RESOURCE_VIEW_DESC = unsafe { std::ptr::from_ref(&out).cast::<D3D12_SHADER_RESOURCE_VIEW_DESC>().read_unaligned() };
        let b = unsafe { d.Anonymous.Buffer };
        assert_eq!(d.Format, DXGI_FORMAT_R32_TYPELESS);
        assert_eq!((b.FirstElement, b.NumElements, b.Flags), (16, 400, D3D12_BUFFER_SRV_FLAG_RAW));
        assert!(raw_twin(&View::Shader(1, Some(out))).is_none(), "already raw");

        let odd_r16 = D3D12_UNORDERED_ACCESS_VIEW_DESC {
            Format: DXGI_FORMAT_R16_UINT,
            ViewDimension: D3D12_UAV_DIMENSION_BUFFER,
            Anonymous: D3D12_UNORDERED_ACCESS_VIEW_DESC_0 {
                Buffer: D3D12_BUFFER_UAV { FirstElement: 1, NumElements: 16, StructureByteStride: 0, CounterOffsetInBytes: 0, Flags: D3D12_BUFFER_UAV_FLAG_NONE },
            },
        };
        let odd_w: [u32; 10] = unsafe { std::ptr::from_ref(&odd_r16).cast::<[u32; 10]>().read_unaligned() };
        assert!(raw_twin(&View::Unordered(1, 0, Some(odd_w))).is_none(), "odd 2-byte start skipped");
    }
}
