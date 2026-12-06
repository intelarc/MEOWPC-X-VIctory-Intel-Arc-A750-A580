//! Intel XeSS Super Resolution in place of the title's FidelityFX upscaler:
//! the fourth answer of [`crate::dlss`] ([`crate::dlss::XESS`]), beside
//! DLSS, FSR and DittoSR, whose four entry points pass a context made for
//! XeSS here.
//!
//! XeSS is Intel's `libxess.dll`, loaded at run time from the folder
//! `LARP_XESS_PATH` names, else `xess\` beside `larp.exe`. Nothing of
//! Intel's is part of this program. It runs on any card with Shader Model
//! 6.4 (on Intel's Arc cards with their matrix units, elsewhere by DP4a).
//!
//! Ported from Arc 4 All (`victory-gpu/src/xess.rs`, lezmox, after
//! djesseazy/VIctory-INTEL 3854620). There the title's upscalings came by
//! VIctory's own FidelityFX module; here they come by larp's, so what is
//! larp's is kept: the render size is the upscaler mode's (the settings'
//! `upscaler_mode`, [`crate::dlss::render_size`]), the inputs are made
//! readable as for DLSS ([`crate::dlss::input_resource`]), the layer's
//! sharpening and frame generation follow as they follow DLSS.
//!
//! A dispatch is an XeSS execution recorded into the title's host list
//! where the dispatch stands, from the same colour, depth, motion vectors,
//! exposure and reactive mask into the same output:
//! - motion vectors: FidelityFX's and XeSS's both point from the current
//!   pixel to the previous one; FidelityFX's scale into render pixels is
//!   XeSS's velocity scale (`LARP_XESS_MV`, two multipliers `x,y`, if a sign
//!   is off);
//! - jitter: both in render pixels and applied to the projection the same
//!   way (`LARP_XESS_JITTER`, two multipliers);
//! - the context's FidelityFX flags become XeSS's: inverted depth,
//!   display-resolution motion vectors, motion vectors with the jitter in
//!   them, low dynamic range colour, auto exposure or an exposure texture, a
//!   reactive mask.
//!
//! The XeSS mode is the one whose input range holds the render size, of
//! those the nearest to it by its optimal size
//! (`xessGetOptimalInputResolution`). The XeSS context is made again when
//! the output, the flags or a render size out of the mode's range ask it;
//! the title's context and every list that recorded an execution hold it.

use std::ffi::c_void;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering::Relaxed};
use std::sync::{Arc, Mutex, OnceLock};

use windows::Win32::Graphics::Direct3D12::ID3D12Resource;
use windows::core::Interface;

use crate::object::This;

const DLL: &str = "libxess.dll";

// The SDK's types (`xess.h`, `xess_d3d12.h`; packed to 8 bytes, which is
// Rust's own layout for these fields).
type Handle = *mut c_void;
type XessResult = i32;
const SUCCESS: XessResult = 0;

#[repr(C)]
#[derive(Clone, Copy, Default, Debug, PartialEq, Eq)]
struct Size2 {
    x: u32,
    y: u32,
}

const QUALITY_ULTRA_PERFORMANCE: i32 = 100;
const QUALITY_PERFORMANCE: i32 = 101;
const QUALITY_BALANCED: i32 = 102;
const QUALITY_QUALITY: i32 = 103;
const QUALITY_ULTRA_QUALITY: i32 = 104;
const QUALITY_ULTRA_QUALITY_PLUS: i32 = 105;
const QUALITY_AA: i32 = 106;
const QUALITIES: [(i32, &str); 7] = [
    (QUALITY_AA, "native AA"),
    (QUALITY_ULTRA_QUALITY_PLUS, "ultra quality plus"),
    (QUALITY_ULTRA_QUALITY, "ultra quality"),
    (QUALITY_QUALITY, "quality"),
    (QUALITY_BALANCED, "balanced"),
    (QUALITY_PERFORMANCE, "performance"),
    (QUALITY_ULTRA_PERFORMANCE, "ultra performance"),
];

const FLAG_HIGH_RES_MV: u32 = 1 << 0;
const FLAG_INVERTED_DEPTH: u32 = 1 << 1;
const FLAG_EXPOSURE_SCALE_TEXTURE: u32 = 1 << 2;
const FLAG_RESPONSIVE_PIXEL_MASK: u32 = 1 << 3;
const FLAG_LDR_INPUT_COLOR: u32 = 1 << 6;
const FLAG_JITTERED_MV: u32 = 1 << 7;
const FLAG_ENABLE_AUTOEXPOSURE: u32 = 1 << 8;

// FidelityFX's context flags (`ffx_upscale.h`), as `crate::dlss` reads them.
const FFX_HDR: u32 = 1 << 0;
const FFX_DISPLAY_RESOLUTION_MV: u32 = 1 << 1;
const FFX_MV_JITTERED: u32 = 1 << 2;
const FFX_DEPTH_INVERTED: u32 = 1 << 3;
const FFX_AUTO_EXPOSURE: u32 = 1 << 5;
const FFX_OK: u32 = 0;
const FFX_ERROR: u32 = 1;

#[repr(C)]
struct InitParams {
    output: Size2,
    quality: i32,
    flags: u32,
    creation_node_mask: u32,
    visible_node_mask: u32,
    temp_buffer_heap: *mut c_void,
    buffer_heap_offset: u64,
    temp_texture_heap: *mut c_void,
    texture_heap_offset: u64,
    pipeline_library: *mut c_void,
}

#[repr(C)]
struct ExecuteParams {
    color: *mut c_void,
    velocity: *mut c_void,
    depth: *mut c_void,
    exposure_scale: *mut c_void,
    responsive_mask: *mut c_void,
    output: *mut c_void,
    jitter_x: f32,
    jitter_y: f32,
    exposure_scale_value: f32,
    reset_history: u32,
    input_width: u32,
    input_height: u32,
    input_color_base: Size2,
    input_motion_vector_base: Size2,
    input_depth_base: Size2,
    input_responsive_mask_base: Size2,
    reserved0: Size2,
    output_color_base: Size2,
    descriptor_heap: *mut c_void,
    descriptor_heap_offset: u32,
}

const _: () = assert!(std::mem::size_of::<InitParams>() == 64);
const _: () = assert!(std::mem::size_of::<ExecuteParams>() == 136);

type CreateContext = unsafe extern "C" fn(device: *mut c_void, context: *mut Handle) -> XessResult;
type Init = unsafe extern "C" fn(context: Handle, params: *const InitParams) -> XessResult;
type Execute = unsafe extern "C" fn(context: Handle, list: *mut c_void, params: *const ExecuteParams) -> XessResult;
type OptimalInput = unsafe extern "C" fn(
    context: Handle,
    output: *const Size2,
    quality: i32,
    optimal: *mut Size2,
    min: *mut Size2,
    max: *mut Size2,
) -> XessResult;
type SetScale = unsafe extern "C" fn(context: Handle, x: f32, y: f32) -> XessResult;
type DestroyContext = unsafe extern "C" fn(context: Handle) -> XessResult;
type GetVersion = unsafe extern "C" fn(version: *mut [u16; 4]) -> XessResult;

struct Functions {
    create_context: CreateContext,
    init: Init,
    execute: Execute,
    optimal_input: OptimalInput,
    set_velocity_scale: SetScale,
    set_jitter_scale: SetScale,
    destroy_context: DestroyContext,
}

static FUNCTIONS: OnceLock<Functions> = OnceLock::new();
static VERSION: OnceLock<String> = OnceLock::new();

/// Executions recorded and failed, dispatches with nothing recorded (no
/// host list or resource), since the last report; contexts made, since the
/// start.
static EVALUATED: AtomicU64 = AtomicU64::new(0);
static FAILED: AtomicU64 = AtomicU64::new(0);
static SKIPPED: AtomicU64 = AtomicU64::new(0);
static MADE: AtomicU64 = AtomicU64::new(0);

fn wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(Some(0)).collect()
}

/// The DLL to load: in `LARP_XESS_PATH`, else in `xess\` beside `larp.exe`.
fn library_path() -> Result<String, String> {
    let folder = match std::env::var("LARP_XESS_PATH").ok().filter(|p| !p.trim().is_empty()) {
        Some(folder) => folder,
        None => {
            let exe = std::env::current_exe().map_err(|e| format!("the executable's folder is not known ({e})"))?;
            exe.parent().map(|d| d.join("xess")).ok_or("the executable has no folder")?.display().to_string()
        }
    };
    Ok(format!(r"{}\{DLL}", folder.trim_end_matches(['\\', '/'])))
}

/// Loads XeSS and makes a context on the host device once, to see that it
/// runs there. Ok: the line to print; Err: why it is not there. Calling
/// again returns the first answer.
pub fn prepare() -> Result<String, String> {
    static ANSWER: OnceLock<Result<String, String>> = OnceLock::new();
    ANSWER.get_or_init(load).clone()
}

/// XeSS can answer in this run ([`prepare`] said so).
pub fn ready() -> bool {
    FUNCTIONS.get().is_some()
}

/// The version of the loaded `libxess.dll`.
pub fn version() -> Option<String> {
    VERSION.get().cloned()
}

fn load() -> Result<String, String> {
    use windows_sys::Win32::System::LibraryLoader::{GetProcAddress, LOAD_WITH_ALTERED_SEARCH_PATH, LoadLibraryExW};
    let host = crate::host::host().ok_or("no host D3D12 device")?;
    let path = library_path()?;
    if !std::path::Path::new(&path).is_file() {
        return Err(format!("no {path}"));
    }
    let w = wide(&path);
    // SAFETY: a terminated path; the altered search finds what the DLL
    // loads from its own folder.
    let module = unsafe { LoadLibraryExW(w.as_ptr(), std::ptr::null_mut(), LOAD_WITH_ALTERED_SEARCH_PATH) };
    if module.is_null() {
        return Err(format!("{path} could not be loaded ({})", std::io::Error::last_os_error()));
    }
    let find = |name: &std::ffi::CStr| -> Result<usize, String> {
        // SAFETY: a loaded module and a terminated name.
        match unsafe { GetProcAddress(module, name.as_ptr().cast()) } {
            Some(f) => Ok(f as usize),
            None => Err(format!("{DLL} has no {}", name.to_string_lossy())),
        }
    };
    // SAFETY: the SDK's exports, of these signatures (`xess.h`,
    // `xess_d3d12.h`).
    let f = unsafe {
        Functions {
            create_context: std::mem::transmute::<usize, CreateContext>(find(c"xessD3D12CreateContext")?),
            init: std::mem::transmute::<usize, Init>(find(c"xessD3D12Init")?),
            execute: std::mem::transmute::<usize, Execute>(find(c"xessD3D12Execute")?),
            optimal_input: std::mem::transmute::<usize, OptimalInput>(find(c"xessGetOptimalInputResolution")?),
            set_velocity_scale: std::mem::transmute::<usize, SetScale>(find(c"xessSetVelocityScale")?),
            set_jitter_scale: std::mem::transmute::<usize, SetScale>(find(c"xessSetJitterScale")?),
            destroy_context: std::mem::transmute::<usize, DestroyContext>(find(c"xessDestroyContext")?),
        }
    };
    let mut version = [0u16; 4];
    if let Ok(get) = find(c"xessGetVersion") {
        // SAFETY: the SDK's signature; three u16 and a reserved one.
        unsafe { std::mem::transmute::<usize, GetVersion>(get)(&mut version) };
    }
    let version = format!("{}.{}.{}", version[0], version[1], version[2]);
    // A context on the host device and gone again: XeSS refuses a device
    // it cannot run on here, not at the title's first upscaling.
    let mut probe: Handle = std::ptr::null_mut();
    // SAFETY: a live device and a handle to fill.
    let code = unsafe { (f.create_context)(host.device.as_raw(), &mut probe) };
    if code != SUCCESS || probe.is_null() {
        return Err(format!("XeSS {version} ({path}) makes no context on this device ({code})"));
    }
    // SAFETY: the context just made.
    unsafe { (f.destroy_context)(probe) };
    let _ = VERSION.set(version.clone());
    let _ = FUNCTIONS.set(f);
    Ok(format!("XeSS {version} {path}"))
}

/// `"x,y"` multipliers from `name` (1, 1 when unset or not two numbers).
fn pair(name: &str) -> [f32; 2] {
    let parsed = std::env::var(name).ok().and_then(|v| {
        let (x, y) = v.split_once(',')?;
        Some([x.trim().parse().ok()?, y.trim().parse().ok()?])
    });
    parsed.unwrap_or([1.0, 1.0])
}

/// A made XeSS context, for one output size, set of flags and mode.
pub(crate) struct Made {
    handle: Handle,
    output: Size2,
    flags: u32,
    /// The mode's input range.
    range: (Size2, Size2),
}

impl Made {
    fn fits(&self, output: Size2, render: Size2, flags: u32) -> bool {
        self.output == output
            && self.flags == flags
            && (self.range.0.x..=self.range.1.x).contains(&render.x)
            && (self.range.0.y..=self.range.1.y).contains(&render.y)
    }
}

impl Drop for Made {
    fn drop(&mut self) {
        if let Some(f) = FUNCTIONS.get() {
            // SAFETY: a context we made; nothing holds it any more (the
            // lists that recorded with it hold it until their run is done).
            unsafe { (f.destroy_context)(self.handle) };
        }
    }
}

// SAFETY: an XeSS context, used under its title context's lock only and
// destroyed by the last holder.
unsafe impl Send for Made {}
// SAFETY: as above.
unsafe impl Sync for Made {}

/// The XeSS side of a title's FidelityFX context ([`crate::dlss`]).
pub(crate) struct Context {
    made: Mutex<Option<Arc<Made>>>,
    /// What the last context that could not be made was asked for (output,
    /// render, flags): not tried again as long as the title asks the same.
    refused: Mutex<Option<(Size2, Size2, u32)>>,
}

impl Context {
    pub(crate) fn new() -> Self {
        Self { made: Mutex::new(None), refused: Mutex::new(None) }
    }
}

/// What a title's dispatch gives XeSS, read by [`crate::dlss::dispatch`].
pub(crate) struct Dispatch {
    pub color: This,
    pub depth: This,
    pub vectors: This,
    pub exposure: This,
    pub reactive: This,
    pub output: This,
    pub jitter: [f32; 2],
    pub vectors_scale: [f32; 2],
    pub render: [u32; 2],
    pub upscale: [u32; 2],
    pub reset: bool,
    pub planes: [f32; 2],
    pub fov: f32,
}

fn flags_of(ffx: u32, exposure: bool, reactive: bool) -> u32 {
    let mut flags = 0;
    if ffx & FFX_DEPTH_INVERTED != 0 {
        flags |= FLAG_INVERTED_DEPTH;
    }
    if ffx & FFX_DISPLAY_RESOLUTION_MV != 0 {
        flags |= FLAG_HIGH_RES_MV;
    }
    if ffx & FFX_MV_JITTERED != 0 {
        flags |= FLAG_JITTERED_MV;
    }
    if ffx & FFX_HDR == 0 {
        flags |= FLAG_LDR_INPUT_COLOR;
    }
    if exposure {
        flags |= FLAG_EXPOSURE_SCALE_TEXTURE;
    } else {
        // With no exposure texture XeSS finds the exposure, as DLSS does.
        flags |= FLAG_ENABLE_AUTOEXPOSURE;
    }
    if reactive {
        flags |= FLAG_RESPONSIVE_PIXEL_MASK;
    }
    flags
}

/// A new XeSS context for `output`, `render` and `flags`, in the mode whose
/// range holds `render` and whose optimal size is nearest it.
fn make(f: &Functions, output: Size2, render: Size2, flags: u32) -> Result<Made, String> {
    let host = crate::host::host().ok_or("no host device")?;
    let mut handle: Handle = std::ptr::null_mut();
    // SAFETY: a live device and a handle to fill.
    let code = unsafe { (f.create_context)(host.device.as_raw(), &mut handle) };
    if code != SUCCESS || handle.is_null() {
        return Err(format!("xessD3D12CreateContext failed ({code})"));
    }
    // From here on dropped, it is destroyed.
    let mut made = Made { handle, output, flags, range: (Size2::default(), Size2::default()) };
    let mut chosen: Option<(i32, &str, Size2)> = None;
    for (quality, name) in QUALITIES {
        let (mut optimal, mut min, mut max) = (Size2::default(), Size2::default(), Size2::default());
        // SAFETY: a made context and structures to fill.
        let code = unsafe { (f.optimal_input)(handle, &output, quality, &mut optimal, &mut min, &mut max) };
        if code != SUCCESS || !(min.x..=max.x).contains(&render.x) || !(min.y..=max.y).contains(&render.y) {
            continue;
        }
        let nearer = chosen.is_none_or(|(_, _, best)| optimal.x.abs_diff(render.x) < best.x.abs_diff(render.x));
        if nearer {
            chosen = Some((quality, name, optimal));
            made.range = (min, max);
        }
    }
    let Some((quality, name, optimal)) = chosen else {
        return Err(format!("no XeSS mode takes a {}x{} render for a {}x{} output", render.x, render.y, output.x, output.y));
    };
    let params = InitParams {
        output,
        quality,
        flags,
        creation_node_mask: 0,
        visible_node_mask: 0,
        temp_buffer_heap: std::ptr::null_mut(),
        buffer_heap_offset: 0,
        temp_texture_heap: std::ptr::null_mut(),
        texture_heap_offset: 0,
        pipeline_library: std::ptr::null_mut(),
    };
    // SAFETY: a made context and filled parameters.
    let code = unsafe { (f.init)(handle, &params) };
    if code != SUCCESS {
        return Err(format!("xessD3D12Init failed ({code})"));
    }
    let jitter = pair("LARP_XESS_JITTER");
    // SAFETY: an initialised context.
    unsafe { (f.set_jitter_scale)(handle, jitter[0], jitter[1]) };
    MADE.fetch_add(1, Relaxed);
    tracing::info!(
        output = format_args!("{}x{}", output.x, output.y),
        render = format_args!("{}x{}", render.x, render.y),
        mode = name,
        optimal = format_args!("{}x{}", optimal.x, optimal.y),
        range = format_args!("{}x{}..{}x{}", made.range.0.x, made.range.0.y, made.range.1.x, made.range.1.y),
        flags = format_args!("{flags:#x}"),
        "XeSS: context made"
    );
    Ok(made)
}

fn once_failed(why: &str) {
    FAILED.fetch_add(1, Relaxed);
    static SAID: AtomicBool = AtomicBool::new(false);
    if !SAID.swap(true, Relaxed) {
        tracing::error!(why, "XeSS: the upscaled picture is not written (said once; counted)");
    }
}

/// A title's dispatch on an XeSS context: XeSS executed into the title's
/// host list where the dispatch stands.
pub(crate) fn dispatch(ctx: &Context, ctx_flags: u32, d: &Dispatch, title_list: This) -> u32 {
    let _zone = larp_tracy::zone!("upscaler: XeSS execute");
    let Some(f) = FUNCTIONS.get() else { return FFX_ERROR };
    let mut code = FFX_ERROR;
    let mut ran = false;
    crate::list::with_state(title_list, |list, state| {
        ran = true;
        let found = (
            crate::dlss::input_resource(list, d.color),
            crate::dlss::input_resource(list, d.depth),
            crate::dlss::input_resource(list, d.vectors),
            crate::dlss::output_resource(list, d.output),
        );
        let (Some(color), Some(depth), Some(vectors), Some(out)) = found else {
            SKIPPED.fetch_add(1, Relaxed);
            static SAID: AtomicBool = AtomicBool::new(false);
            if !SAID.swap(true, Relaxed) {
                tracing::warn!(
                    colour = found.0.is_some(),
                    depth = found.1.is_some(),
                    motion_vectors = found.2.is_some(),
                    output = found.3.is_some(),
                    "XeSS: a dispatch recorded nothing; a resource the title named has no host copy (false), and the \
                     output keeps what it had (said once; counted)"
                );
            }
            return;
        };
        let exposure = (ctx_flags & FFX_AUTO_EXPOSURE == 0)
            .then(|| crate::dlss::input_resource(list, d.exposure))
            .flatten();
        let reactive = crate::dlss::input_resource(list, d.reactive);
        let output = Size2 { x: d.upscale[0], y: d.upscale[1] };
        let render = Size2 { x: d.render[0], y: d.render[1] };
        let flags = flags_of(ctx_flags, exposure.is_some(), reactive.is_some());
        let made = {
            let mut slot = ctx.made.lock().unwrap_or_else(|e| e.into_inner());
            match slot.as_ref() {
                Some(m) if m.fits(output, render, flags) => Some(m.clone()),
                _ => {
                    let asked = (output, render, flags);
                    let mut refused = ctx.refused.lock().unwrap_or_else(|e| e.into_inner());
                    if *refused == Some(asked) {
                        None
                    } else {
                        // The old context goes with the last list that ran
                        // it ([`Made`]'s drop).
                        let made = make(f, output, render, flags).map(Arc::new);
                        if let Err(why) = &made {
                            once_failed(why);
                        }
                        *refused = made.is_err().then_some(asked);
                        let made = made.ok();
                        *slot = made.clone();
                        made
                    }
                }
            }
        };
        let Some(made) = made else { return };
        let mv = pair("LARP_XESS_MV");
        let scale = d.vectors_scale.map(|s| if s == 0.0 { 1.0 } else { s });
        // SAFETY: an initialised context.
        unsafe { (f.set_velocity_scale)(made.handle, scale[0] * mv[0], scale[1] * mv[1]) };
        let raw = |r: Option<&ID3D12Resource>| r.map_or(std::ptr::null_mut(), ID3D12Resource::as_raw);
        let params = ExecuteParams {
            color: color.as_raw(),
            velocity: vectors.as_raw(),
            depth: depth.as_raw(),
            exposure_scale: raw(exposure),
            responsive_mask: raw(reactive),
            output: out.as_raw(),
            jitter_x: d.jitter[0],
            jitter_y: d.jitter[1],
            exposure_scale_value: 1.0,
            reset_history: u32::from(d.reset),
            input_width: render.x,
            input_height: render.y,
            input_color_base: Size2::default(),
            input_motion_vector_base: Size2::default(),
            input_depth_base: Size2::default(),
            input_responsive_mask_base: Size2::default(),
            reserved0: Size2::default(),
            output_color_base: Size2::default(),
            descriptor_heap: std::ptr::null_mut(),
            descriptor_heap_offset: 0,
        };
        // SAFETY: an open host list, live host resources in the states the
        // title's view of them gives (shader read, unordered access for the
        // output), an initialised context.
        let result = unsafe { (f.execute)(made.handle, list.list.as_raw(), &params) };
        // XeSS left the list in a state of its own (its heaps, root
        // signature, pipeline).
        state.after_foreign(list);
        // The list's run needs the context: destroyed only after it.
        list.hold(Box::new(made));
        if result != SUCCESS {
            once_failed(&format!("xessD3D12Execute failed ({result})"));
            return;
        }
        EVALUATED.fetch_add(1, Relaxed);
        static FIRST: AtomicBool = AtomicBool::new(true);
        if FIRST.swap(false, Relaxed) {
            tracing::info!(
                render = format_args!("{}x{}", render.x, render.y),
                output = format_args!("{}x{}", output.x, output.y),
                jitter = format_args!("{} {}", d.jitter[0], d.jitter[1]),
                motion_scale = format_args!("{} {}", scale[0], scale[1]),
                exposure_texture = exposure.is_some(),
                reactive_mask = reactive.is_some(),
                reset = d.reset,
                "XeSS: the first upscaling recorded in place of the title's FidelityFX"
            );
        }
        code = FFX_OK;
        crate::sharpen::record(list, state, out.as_raw(), ctx_flags & FFX_HDR != 0);
        // The frame's depth, motion vectors and camera, for the frame
        // generated at its present.
        crate::dlssfg::dispatched(
            list,
            title_list,
            &crate::dlssfg::Dispatched {
                depth: d.depth,
                vectors: d.vectors,
                render: d.render,
                upscale: d.upscale,
                vectors_scale: d.vectors_scale,
                jitter: d.jitter,
                reset: d.reset,
                planes: d.planes,
                fov: d.fov,
                depth_inverted: ctx_flags & FFX_DEPTH_INVERTED != 0,
                vectors_jittered: ctx_flags & FFX_MV_JITTERED != 0,
                vectors_at_output: ctx_flags & FFX_DISPLAY_RESOLUTION_MV != 0,
            },
        );
    });
    if !ran {
        SKIPPED.fetch_add(1, Relaxed);
    }
    code
}

/// The XeSS part of the upscaler's report line (diagnostics builds).
#[cfg(feature = "diagnostics")]
pub(crate) fn report(frames: f64) -> String {
    let per = |v: &AtomicU64| v.swap(0, Relaxed) as f64 / frames;
    format!(
        "XeSS {:.2} executed, {:.2} failed, {:.2} with nothing recorded, {} contexts made since the start",
        per(&EVALUATED),
        per(&FAILED),
        per(&SKIPPED),
        MADE.load(Relaxed)
    )
}
