//! Intel XeSS 3 Frame Generation (`libxess_fg.dll` >= 1.3 + `libxell.dll` >= 1.3).
//!
//! Proxy swapchain path: creates an XeSS-FG proxy `IDXGISwapChain3` backed by a XeLL context,
//! tags copied depth + motion vectors (`D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE`,
//! `RV_ONLY_NOW`) and left-handed camera matrices right before `Present`, and toggles 2x/3x/4x
//! multi-frame generation live from F10 / `settings.ini` (`frame_generator = xess`).

use std::ffi::{CStr, c_char, c_void};
use std::path::PathBuf;
use std::sync::atomic::{AtomicBool, AtomicI32, AtomicU32, AtomicU64, AtomicUsize, Ordering::*};
use std::sync::{Mutex, OnceLock};
use std::time::Instant;

use windows::Win32::Foundation::HWND;
use windows::Win32::Graphics::Direct3D12::*;
use windows::Win32::Graphics::Dxgi::Common::*;
use windows::Win32::Graphics::Dxgi::*;
use windows::core::Interface;

use super::abi::{load_xess_dll, proc_addr};
use super::fg_abi as abi;
use crate::host::HostList;

const FG_LIBRARY: &str = "libxess_fg.dll";
const XELL_LIBRARY: &str = "libxell.dll";
const TITLE_FLAGS: u32 = abi::INIT_INVERTED_DEPTH;
const INPUT_STATE: u32 = D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE.0 as u32;
const LOG_LEVEL: i32 = if cfg!(feature = "diagnostics") { abi::LOG_DEBUG } else { abi::LOG_WARNING };

struct FgLib {
    _fg: usize,
    _xell: usize,
    fg_path: PathBuf,
    version: abi::Version,
    xell_version: abi::Version,
    tag_constants: abi::TagFrameConstants,
    set_enabled: abi::SetEnabled,
    set_present_id: abi::SetPresentId,
    last_present_status: abi::GetLastPresentStatus,
    set_logging: abi::SetLoggingCallback,
    destroy: abi::Destroy,
    set_latency_reduction: abi::SetLatencyReduction,
    set_interpolated: abi::SetNumInterpolatedFrames,
    create: abi::D3d12CreateContext,
    init: abi::D3d12InitFromSwapChainDesc,
    swap_chain: abi::D3d12GetSwapChainPtr,
    tag_resource: abi::D3d12TagFrameResource,
    init_params: abi::D3d12GetInitializationParameters,
    xell_create: abi::XellD3d12CreateContext,
    xell_sleep_mode: abi::XellSetSleepMode,
    xell_sleep: abi::XellSleep,
    xell_marker: abi::XellAddMarkerData,
    xell_logging: abi::XellSetLoggingCallback,
}

// SAFETY: process-global loaded DLL function pointers; mutable context calls are serialized by `STATE`.
unsafe impl Send for FgLib {}
unsafe impl Sync for FgLib {}

static LIB: OnceLock<Result<FgLib, String>> = OnceLock::new();

struct Live {
    handle: abi::Handle,
    flags: u32,
    max: u32,
    count: u32,
    enabled: bool,
}

struct State {
    xell: abi::Xell,
    live: Option<Live>,
    refused: bool,
    refused_reason: Option<String>,
    mismatch: bool,
    present_id: u32,
    slept: Option<u32>,
    presenting: bool,
    used_reflex: bool,
    last_present: Option<Instant>,
}

// SAFETY: handles are accessed exclusively under `STATE`.
unsafe impl Send for State {}

static STATE: Mutex<State> = Mutex::new(State {
    xell: std::ptr::null_mut(),
    live: None,
    refused: false,
    refused_reason: None,
    mismatch: false,
    present_id: 0,
    slept: None,
    presenting: false,
    used_reflex: false,
    last_present: None,
});

fn state() -> std::sync::MutexGuard<'static, State> {
    STATE.lock().unwrap_or_else(|e| e.into_inner())
}

static LIVE: AtomicBool = AtomicBool::new(false);
static XELL_ON: AtomicBool = AtomicBool::new(false);
static XELL_HANDLE: AtomicUsize = AtomicUsize::new(0);
static ON: AtomicBool = AtomicBool::new(false);
static LAST_SHOWN: AtomicU32 = AtomicU32::new(1);
static MAX_INTERPOLATED: AtomicU32 = AtomicU32::new(0);
static SWAPCHAIN_BUFFERS: AtomicU32 = AtomicU32::new(2);
static PRESENTS_ON: AtomicU64 = AtomicU64::new(0);
static PRESENTS_OFF: AtomicU64 = AtomicU64::new(0);
static SHOWN: AtomicU64 = AtomicU64::new(0);
static DISABLED_SDK: AtomicU64 = AtomicU64::new(0);
static FAILED: AtomicU64 = AtomicU64::new(0);
static LAST_ERR: AtomicI32 = AtomicI32::new(0);

pub(crate) fn buffers() -> u32 {
    4
}

macro_rules! once {
    ($level:ident, $($arg:tt)*) => {{
        static ONCE: std::sync::Once = std::sync::Once::new();
        ONCE.call_once(|| tracing::$level!($($arg)*));
    }};
}

fn env_override() -> Option<bool> {
    static OVERRIDE: OnceLock<Option<bool>> = OnceLock::new();
    *OVERRIDE.get_or_init(|| {
        let raw = std::env::var("LARP_XESS_FG").ok()?;
        match raw.trim().to_ascii_lowercase().as_str() {
            "0" | "off" | "false" | "no" => Some(false),
            "1" | "on" | "true" | "yes" => Some(true),
            _ => None,
        }
    })
}

fn sleep_on() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        std::env::var("LARP_XELL_SLEEP").map_or(true, |v| {
            !matches!(v.trim().to_ascii_lowercase().as_str(), "0" | "off" | "false")
        })
    })
}

fn parse_flags(value: Option<&str>) -> Option<u32> {
    let v = value?.trim();
    match v.strip_prefix("0x").or_else(|| v.strip_prefix("0X")) {
        Some(hex) => u32::from_str_radix(hex, 16).ok(),
        None => v.parse().ok(),
    }
}

pub(crate) fn start_flags() -> u32 {
    parse_flags(std::env::var("LARP_XESS_FG_FLAGS").ok().as_deref()).unwrap_or(TITLE_FLAGS)
}

/// Whether XeSS-FG should attempt to own the swapchain on this machine/config.
/// Avoids allocating ~700 MiB of proxy swapchain/FG buffers while `frame_generation = off`
/// unless explicitly forced with `LARP_XESS_FG=1`.
pub(crate) fn wanted_for_swapchain() -> bool {
    if crate::slfg::backend_streamline() {
        return false;
    }
    match env_override() {
        Some(false) => return false,
        Some(true) => return true,
        None => {}
    }
    if crate::dlssfg::asked_count() == 0 {
        return false;
    }
    let asked_gen = crate::dlssfg::asked_generator();
    if asked_gen == crate::dlssfg::GENERATOR_XESS {
        return true;
    }
    asked_gen == 0 && crate::host::host_if_initialized().is_some_and(|h| h.is_intel())
}

/// Whether the user's current `frame_generator` selection routes to XeSS-FG.
pub(crate) fn selected() -> bool {
    if crate::slfg::live() {
        return false;
    }
    if env_override() == Some(false) {
        return false;
    }
    let asked_gen = crate::dlssfg::asked_generator();
    if asked_gen == crate::dlssfg::GENERATOR_XESS {
        return true;
    }
    if asked_gen != 0 {
        return false;
    }
    env_override() == Some(true)
        || (LIVE.load(Acquire) && crate::host::host_if_initialized().is_some_and(|h| h.is_intel()))
}

fn load_lib() -> Result<&'static FgLib, String> {
    LIB.get_or_init(|| {
        let Some((xell_mod, xell_path)) = load_xess_dll(XELL_LIBRARY) else {
            return Err(format!("{XELL_LIBRARY} not found (place XeSS SDK 3.x DLLs in xess\\)"));
        };
        let Some((fg_mod, fg_path)) = load_xess_dll(FG_LIBRARY) else {
            return Err(format!("{FG_LIBRARY} not found (place XeSS SDK 3.x DLLs in xess\\)"));
        };
        macro_rules! get {
            ($module:expr, $library:expr, $name:literal) => {
                // SAFETY: loaded DLL exporting the C ABI symbol with matching signature.
                unsafe { proc_addr($module, $name) }
                    .ok_or_else(|| format!("{} missing {}", $library, $name.to_string_lossy()))?
            };
        }
        let fg_version: abi::GetVersion = get!(fg_mod, FG_LIBRARY, c"xefgSwapChainGetVersion");
        let xell_version: abi::XellGetVersion = get!(xell_mod, XELL_LIBRARY, c"xellGetVersion");
        let (mut version, mut xv) = (abi::Version::default(), abi::Version::default());
        // SAFETY: valid output pointers.
        let codes = unsafe { (fg_version(&mut version), xell_version(&mut xv)) };
        if !abi::ok(codes.0) || !abi::ok(codes.1) {
            return Err(format!("version query failed ({}, {})", codes.0, codes.1));
        }
        if (version.major, version.minor) < (1, 3) || (xv.major, xv.minor) < (1, 3) {
            return Err(format!(
                "{FG_LIBRARY} {}.{}.{} / {XELL_LIBRARY} {}.{}.{} too old (requires >= 1.3 from XeSS SDK 3.x)",
                version.major, version.minor, version.patch, xv.major, xv.minor, xv.patch
            ));
        }
        let lib = FgLib {
            _fg: fg_mod as usize,
            _xell: xell_mod as usize,
            fg_path: fg_path.clone(),
            version,
            xell_version: xv,
            tag_constants: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainTagFrameConstants"),
            set_enabled: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainSetEnabled"),
            set_present_id: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainSetPresentId"),
            last_present_status: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainGetLastPresentStatus"),
            set_logging: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainSetLoggingCallback"),
            destroy: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainDestroy"),
            set_latency_reduction: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainSetLatencyReduction"),
            set_interpolated: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainSetNumInterpolatedFrames"),
            create: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainD3D12CreateContext"),
            init: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainD3D12InitFromSwapChainDesc"),
            swap_chain: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainD3D12GetSwapChainPtr"),
            tag_resource: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainD3D12TagFrameResource"),
            init_params: get!(fg_mod, FG_LIBRARY, c"xefgSwapChainD3D12GetInitializationParameters"),
            xell_create: get!(xell_mod, XELL_LIBRARY, c"xellD3D12CreateContext"),
            xell_sleep_mode: get!(xell_mod, XELL_LIBRARY, c"xellSetSleepMode"),
            xell_sleep: get!(xell_mod, XELL_LIBRARY, c"xellSleep"),
            xell_marker: get!(xell_mod, XELL_LIBRARY, c"xellAddMarkerData"),
            xell_logging: get!(xell_mod, XELL_LIBRARY, c"xellSetLoggingCallback"),
        };
        tracing::info!(
            fg = %fg_path.display(),
            xell = %xell_path.display(),
            xess_fg = format_args!("{}.{}.{}", version.major, version.minor, version.patch),
            xell_ver = format_args!("{}.{}.{}", xv.major, xv.minor, xv.patch),
            "XeSS-FG: loaded libxess_fg.dll and libxell.dll"
        );
        Ok(lib)
    })
    .as_ref()
    .map_err(Clone::clone)
}

pub(crate) fn prepare_line() -> String {
    if !wanted_for_swapchain() {
        return "frame generation by XeSS not enabled (set frame_generator = xess or LARP_XESS_FG=1)".to_owned();
    }
    match load_lib() {
        Ok(lib) => format!(
            "frame generation by XeSS loaded ({} {}.{}.{}, XeLL {}.{}.{}; proxy swapchain created on first present)",
            lib.fg_path.display(),
            lib.version.major,
            lib.version.minor,
            lib.version.patch,
            lib.xell_version.major,
            lib.xell_version.minor,
            lib.xell_version.patch,
        ),
        Err(why) => format!("frame generation by XeSS not there: {why}"),
    }
}

/// True when XeSS-FG will own the XeLL context, so standalone `xess::xell` should yield.
pub(crate) fn will_own_xell() -> bool {
    if LIVE.load(Acquire) {
        return true;
    }
    if !wanted_for_swapchain() {
        return false;
    }
    if state().refused {
        return false;
    }
    load_lib().is_ok()
}

pub(crate) fn live() -> bool {
    LIVE.load(Acquire)
}

pub(crate) fn active_for_inputs() -> bool {
    live() && selected()
}

#[allow(dead_code)]
pub(crate) fn low_latency() -> bool {
    LIVE.load(Relaxed) && XELL_ON.load(Relaxed)
}

/// True when XeSS-FG owns (or will own) the Intel XeLL context so `crate::reflex`
/// can drive `xellSleep` on the update thread and correlate frame IDs into `before_present`.
pub(crate) fn xell_ready() -> bool {
    XELL_HANDLE.load(Acquire) != 0 || will_own_xell()
}

pub(crate) fn xell_set_mode(on: bool) -> i32 {
    let raw = XELL_HANDLE.load(Acquire);
    if raw == 0 {
        return 0;
    }
    let Ok(fg) = load_lib() else { return -1 };
    let mode = abi::SleepParams { minimum_interval_us: 0, bits: if on { abi::SLEEP_LOW_LATENCY } else { 0 } };
    // SAFETY: process-lifetime XeLL context handle; valid sleep params.
    let code = unsafe { (fg.xell_sleep_mode)(raw as abi::Xell, &mode) };
    if abi::ok(code) {
        XELL_ON.store(on, Relaxed);
        0
    } else {
        code
    }
}

pub(crate) fn xell_sleep(frame: u64) -> i32 {
    if !sleep_on() {
        return 0;
    }
    let raw = XELL_HANDLE.load(Acquire);
    if raw == 0 {
        return 0;
    }
    let Ok(fg) = load_lib() else { return -1 };
    // SAFETY: process-lifetime XeLL context; invoked without holding `STATE` so Present is never blocked.
    let code = unsafe { (fg.xell_sleep)(raw as abi::Xell, frame as u32) };
    if abi::ok(code) { 0 } else { code }
}

pub(crate) fn xell_marker(frame: u64, kind: u32) -> i32 {
    let raw = XELL_HANDLE.load(Acquire);
    if raw == 0 {
        return 0;
    }
    let Ok(fg) = load_lib() else { return -1 };
    // SAFETY: process-lifetime XeLL context handle.
    let code = unsafe { (fg.xell_marker)(raw as abi::Xell, frame as u32, kind) };
    if kind == abi::SIMULATION_START {
        // SAFETY: stamp input sampling right after simulation begins on the update thread.
        unsafe {
            let _ = (fg.xell_marker)(raw as abi::Xell, frame as u32, abi::INPUT_SAMPLE);
        }
    }
    if abi::ok(code) { 0 } else { code }
}

pub(crate) fn shown_per_frame() -> u32 {
    if LIVE.load(Relaxed) && ON.load(Relaxed) {
        LAST_SHOWN.load(Relaxed).max(1)
    } else {
        1
    }
}

pub(crate) fn status() -> Option<String> {
    if !selected() {
        return None;
    }
    if let Err(why) = load_lib() {
        return Some(format!("XeSS-FG: {why}."));
    }
    let s = state();
    if let Some(why) = &s.refused_reason {
        return Some(format!("XeSS-FG: {why}."));
    }
    if s.mismatch {
        return Some("XeSS-FG: off (upscaler init flags mismatched swapchain; set LARP_XESS_FG_FLAGS).".to_owned());
    }
    let Some(live) = s.live.as_ref() else {
        return Some("XeSS-FG: restart after turning frame generation on (saves ~700 MiB VRAM while off).".to_owned());
    };
    let max = live.max.max(1);
    let asked = crate::dlssfg::asked_count();
    let mut said = if live.enabled {
        format!("XeSS-FG: {}x (shown {}x).", live.count + 1, LAST_SHOWN.load(Relaxed).max(1))
    } else {
        "XeSS-FG: off (on at next frame with upscaler inputs).".to_owned()
    };
    if asked > max {
        said.push_str(&format!(" (max {}x on this GPU/driver)", max + 1));
    }
    Some(said)
}

fn log_line(target: &str, message: *const c_char, level: i32) {
    if message.is_null() {
        return;
    }
    // SAFETY: NUL-terminated log string from Intel SDK for the duration of callback.
    let text = unsafe { CStr::from_ptr(message) }.to_string_lossy();
    match level {
        abi::LOG_ERROR => tracing::error!(target: "xess", "{target}: {text}"),
        abi::LOG_WARNING => tracing::warn!(target: "xess", "{target}: {text}"),
        abi::LOG_INFO => tracing::info!(target: "xess", "{target}: {text}"),
        _ => tracing::debug!(target: "xess", "{target}: {text}"),
    }
}

unsafe extern "C" fn fg_log(message: *const c_char, level: i32, _user: *mut c_void) {
    log_line("XeSS-FG", message, level);
}

unsafe extern "C" fn xell_log(message: *const c_char, level: i32) {
    log_line("XeLL", message, level);
}

pub(crate) fn init_flags(depth_inverted: bool, high_res_mv: bool, jittered_mv: bool) -> u32 {
    let mut flags = abi::INIT_NONE;
    if depth_inverted {
        flags |= abi::INIT_INVERTED_DEPTH;
    }
    if high_res_mv {
        flags |= abi::INIT_HIGH_RES_MV;
    }
    if jittered_mv {
        flags |= abi::INIT_JITTERED_MV;
    }
    flags
}

pub(crate) fn interpolated(asked: u32, max: u32) -> Option<u32> {
    (asked != 0).then(|| asked.clamp(1, max.max(1)))
}

/// World-to-view matrix, row-major for row vectors, left-handed (+Z forward).
pub(crate) fn view_matrix(axes: Option<[[f32; 3]; 4]>) -> [f32; 16] {
    let Some([r, u, f, pos]) = axes else {
        return [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0];
    };
    let dot = |a: [f32; 3], b: [f32; 3]| a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    [
        r[0], u[0], f[0], 0.0,
        r[1], u[1], f[1], 0.0,
        r[2], u[2], f[2], 0.0,
        -dot(r, pos), -dot(u, pos), -dot(f, pos), 1.0,
    ]
}

/// Left-handed (+Z forward) row-major perspective matrix matching XeSS-FG's convention.
pub(crate) fn projection_matrix(near: f32, far: f32, fov_y: f32, aspect: f32, depth_inverted: bool) -> [f32; 16] {
    let near = near.max(1e-4);
    let infinite = !far.is_finite() || far <= near;
    let fov = if fov_y > 0.0 && fov_y < std::f32::consts::PI { fov_y } else { std::f32::consts::FRAC_PI_3 };
    let aspect = if aspect.is_finite() && aspect > 0.05 { aspect } else { 16.0 / 9.0 };
    let y = 1.0 / (fov * 0.5).tan();
    let x = y / aspect;
    let (a, b) = match (depth_inverted, infinite) {
        (false, false) => (far / (far - near), -near * far / (far - near)),
        (true, false) => (near / (near - far), -near * far / (near - far)),
        (false, true) => (1.0, -near),
        (true, true) => (0.0, near),
    };
    [
        x, 0.0, 0.0, 0.0,
        0.0, y, 0.0, 0.0,
        0.0, 0.0, a, 1.0,
        0.0, 0.0, b, 0.0,
    ]
}

fn make_xell(fg: &FgLib, device: &ID3D12Device) -> Result<abi::Xell, String> {
    let mut xell: abi::Xell = std::ptr::null_mut();
    // SAFETY: live device pointer and output handle.
    let code = unsafe { (fg.xell_create)(device.as_raw(), &mut xell) };
    if !abi::ok(code) || xell.is_null() {
        return Err(format!("xellD3D12CreateContext: {} ({code})", abi::result_name(code)));
    }
    let mode = abi::SleepParams { minimum_interval_us: 0, bits: abi::SLEEP_LOW_LATENCY };
    // SAFETY: newly created context, static callback, valid params.
    let (logging, slept) = unsafe { ((fg.xell_logging)(xell, LOG_LEVEL, xell_log), (fg.xell_sleep_mode)(xell, &mode)) };
    if !abi::ok(slept) {
        tracing::warn!(code = slept, result = abi::result_name(slept), logging, "XeLL: low latency mode refused");
    }
    XELL_ON.store(abi::ok(slept), Relaxed);
    tracing::info!(sleep = sleep_on(), "XeSS-FG: XeLL context created");
    Ok(xell)
}

#[allow(clippy::too_many_arguments)]
fn make_swapchain(
    fg: &FgLib,
    xell: abi::Xell,
    factory: &IDXGIFactory2,
    device: &ID3D12Device,
    queue: &ID3D12CommandQueue,
    hwnd: HWND,
    desc: &DXGI_SWAP_CHAIN_DESC1,
    flags: u32,
) -> Result<(Live, IDXGISwapChain3), String> {
    let mut handle: abi::Handle = std::ptr::null_mut();
    // SAFETY: live D3D12 device and output handle.
    let code = unsafe { (fg.create)(device.as_raw(), &mut handle) };
    if !abi::ok(code) || handle.is_null() {
        return Err(format!("xefgSwapChainD3D12CreateContext: {} ({code})", abi::result_name(code)));
    }
    let fail = |why: String| {
        // SAFETY: freshly created context with no external references.
        unsafe { (fg.destroy)(handle) };
        why
    };
    let mut init = abi::InitParams::new(flags);
    // On <=10 GiB GPUs (e.g. Arc A580 8 GB), allocate only the requested interpolation depth
    // (1 for 2x instead of 3 for 4x) to avoid pushing VRAM past the WDDM budget.
    if let Ok(raw) = std::env::var("LARP_XESS_FG_MAX")
        && let Ok(n) = raw.trim().parse::<u32>()
        && (1..=3).contains(&n)
    {
        init.max_interpolated_frames = n;
    } else if crate::cardmem::small_card() {
        init.max_interpolated_frames = crate::dlssfg::asked_count().clamp(1, 3);
    }
    // SAFETY: live D3D12/DXGI objects, XeLL context, and static log callback.
    let code = unsafe {
        let _ = (fg.set_logging)(handle, LOG_LEVEL, fg_log, std::ptr::null_mut());
        let reduced = (fg.set_latency_reduction)(handle, xell);
        if !abi::ok(reduced) {
            return Err(fail(format!("xefgSwapChainSetLatencyReduction: {} ({reduced})", abi::result_name(reduced))));
        }
        tracing::info!(flags = format_args!("{flags:#x}"), "XeSS-FG: initializing proxy swapchain");
        (fg.init)(
            handle,
            hwnd.0,
            std::ptr::from_ref(desc).cast(),
            std::ptr::null(),
            queue.as_raw(),
            factory.as_raw(),
            &init,
        )
    };
    if !abi::ok(code) {
        return Err(fail(format!("xefgSwapChainD3D12InitFromSwapChainDesc: {} ({code})", abi::result_name(code))));
    }
    let mut used = init;
    // SAFETY: initialized context and valid output struct.
    let asked = unsafe { (fg.init_params)(handle, &mut used) };
    let max = if abi::ok(asked) && (1..=8).contains(&used.max_interpolated_frames) {
        used.max_interpolated_frames
    } else {
        1
    };
    let mut made: *mut c_void = std::ptr::null_mut();
    // SAFETY: initialized context and output COM pointer.
    let code = unsafe { (fg.swap_chain)(handle, &IDXGISwapChain3::IID, &mut made) };
    if !abi::ok(code) || made.is_null() {
        return Err(fail(format!("xefgSwapChainD3D12GetSwapChainPtr: {} ({code})", abi::result_name(code))));
    }
    // SAFETY: XeSS-FG returned an AddRef'd IDXGISwapChain3 proxy pointer.
    let swap_chain = unsafe { IDXGISwapChain3::from_raw(made) };
    Ok((Live { handle, flags, max, count: max, enabled: false }, swap_chain))
}

pub(crate) fn swap_chain(
    factory: &IDXGIFactory2,
    device: &ID3D12Device,
    queue: &ID3D12CommandQueue,
    hwnd: HWND,
    desc: &DXGI_SWAP_CHAIN_DESC1,
) -> Option<IDXGISwapChain3> {
    if !wanted_for_swapchain() {
        return None;
    }
    let fg = match load_lib() {
        Ok(fg) => fg,
        Err(why) => {
            once!(info, "XeSS-FG: {why}; using plain DXGI swapchain");
            return None;
        }
    };
    let mut s = state();
    if s.refused || s.live.is_some() {
        return None;
    }
    if desc.Format == DXGI_FORMAT_R16G16B16A16_FLOAT {
        let why = format!("FP16 swapchain format {} is unsupported by XeSS-FG", desc.Format.0);
        tracing::warn!("XeSS-FG: {why}");
        s.refused = true;
        s.refused_reason = Some(why);
        return None;
    }
    if s.xell.is_null() {
        match make_xell(fg, device) {
            Ok(xell) => {
                s.xell = xell;
                XELL_HANDLE.store(xell as usize, Release);
            }
            Err(why) => {
                tracing::warn!("XeSS-FG: {why}; frame generation stays off");
                s.refused = true;
                s.refused_reason = Some(why);
                return None;
            }
        }
    }
    let flags = start_flags();
    match make_swapchain(fg, s.xell, factory, device, queue, hwnd, desc, flags) {
        Ok((live, swap_chain)) => {
            let max = live.max;
            tracing::info!(
                width = desc.Width,
                height = desc.Height,
                format = desc.Format.0,
                buffers = desc.BufferCount,
                flags = format_args!("{flags:#x}"),
                max_x = max + 1,
                "XeSS-FG: proxy swapchain active (up to {}x)",
                max + 1
            );
            SWAPCHAIN_BUFFERS.store(desc.BufferCount, Relaxed);
            MAX_INTERPOLATED.store(max, Relaxed);
            s.live = Some(live);
            LIVE.store(true, Release);
            Some(swap_chain)
        }
        Err(why) => {
            tracing::warn!(flags = format_args!("{flags:#x}"), "XeSS-FG: {why}; falling back to plain DXGI swapchain");
            s.refused = true;
            s.refused_reason = Some(why);
            None
        }
    }
}

pub(crate) fn disable() {
    let Ok(fg) = load_lib() else { return };
    let mut s = state();
    if let Some(live) = s.live.as_mut()
        && live.enabled
    {
        // SAFETY: initialized XeSS-FG handle.
        let _ = unsafe { (fg.set_enabled)(live.handle, 0) };
        live.enabled = false;
        ON.store(false, Relaxed);
        LAST_SHOWN.store(1, Relaxed);
    }
}

pub(crate) fn resizing() {
    if !live() {
        return;
    }
    disable();
}

pub(crate) fn window_destroyed() {
    let Ok(fg) = load_lib() else { return };
    let mut s = state();
    if let Some(live) = s.live.take() {
        // SAFETY: caller dropped the proxy swapchain COM reference before calling this.
        let _ = unsafe { (fg.destroy)(live.handle) };
        LIVE.store(false, Release);
        ON.store(false, Relaxed);
        LAST_SHOWN.store(1, Relaxed);
        s.presenting = false;
    }
}

/// Records XeSS-FG input copies (`RV_ONLY_NOW`) into `copy` before `copy.close()` and `Present`.
pub(crate) fn before_present(copy: &HostList, reflex_frame: u64) {
    let Ok(fg) = load_lib() else { return };
    let mut s = state();
    if s.live.is_none() {
        return;
    }
    let want_fg = selected();
    let count_asked = if want_fg { crate::dlssfg::asked_count() } else { 0 };
    let fresh = if want_fg && count_asked != 0 { crate::dlssfg::for_streamline() } else { None };
    if let Some(inputs) = &fresh
        && !s.mismatch
        && let Some(made) = s.live.as_ref().map(|l| l.flags)
    {
        let flags = init_flags(
            inputs.depth_inverted(),
            inputs.vectors_size != inputs.render,
            inputs.vectors_jittered(),
        );
        if flags != made {
            s.mismatch = true;
            tracing::warn!(
                wanted = format_args!("{flags:#x}"),
                made = format_args!("{made:#x}"),
                "XeSS-FG: upscaler flags mismatch proxy swapchain; set LARP_XESS_FG_FLAGS={flags:#x}"
            );
        }
    }
    let frame_ms = s
        .last_present
        .replace(Instant::now())
        .map_or(0.0, |t| t.elapsed().as_secs_f32() * 1000.0);
    let mismatch = s.mismatch;
    let State { xell, live, present_id, slept, presenting, used_reflex, .. } = &mut *s;
    let Some(live) = live.as_mut() else { return };
    let xell = *xell;
    let id = if reflex_frame != 0 {
        *used_reflex = true;
        *present_id = reflex_frame as u32;
        reflex_frame as u32
    } else {
        *used_reflex = false;
        let id = *present_id;
        let mark = |m: u32| {
            // SAFETY: live XeLL context.
            unsafe { (fg.xell_marker)(xell, id, m) };
        };
        if *slept != Some(id) {
            if sleep_on() {
                // SAFETY: live XeLL context.
                unsafe { (fg.xell_sleep)(xell, id) };
            }
            *slept = Some(id);
            mark(abi::SIMULATION_START);
        }
        mark(abi::SIMULATION_END);
        mark(abi::RENDERSUBMIT_START);
        mark(abi::RENDERSUBMIT_END);
        id
    };
    let count = interpolated(count_asked, live.max);
    let on = match (fresh, count) {
        (Some(inputs), Some(_)) if !mismatch => match tag(fg, live.handle, copy, id, inputs, frame_ms) {
            Ok(()) => true,
            Err(why) => {
                FAILED.fetch_add(1, Relaxed);
                once!(warn, "XeSS-FG: {why}; frame generation off for such presents");
                false
            }
        },
        _ => false,
    };
    if let Some(count) = count.filter(|&c| on && c != live.count) {
        // SAFETY: initialized context under `STATE`.
        let code = unsafe { (fg.set_interpolated)(live.handle, count) };
        if abi::ok(code) {
            tracing::info!(shown = count + 1, "XeSS-FG: {}x", count + 1);
            live.count = count;
        } else {
            once!(warn, code, result = abi::result_name(code), "XeSS-FG: xefgSwapChainSetNumInterpolatedFrames failed");
        }
    }
    if on != live.enabled {
        // SAFETY: initialized context under `STATE`.
        let code = unsafe { (fg.set_enabled)(live.handle, u32::from(on)) };
        if abi::ok(code) {
            live.enabled = on;
            if ON.swap(on, Relaxed) != on {
                tracing::info!(on, present = id, "XeSS-FG switched");
            }
        } else {
            once!(warn, code, result = abi::result_name(code), "XeSS-FG: xefgSwapChainSetEnabled failed");
        }
    }
    // SAFETY: initialized context.
    unsafe { (fg.set_present_id)(live.handle, id) };
    if !*used_reflex {
        // SAFETY: live XeLL context (when `reflex` is active, `present_begin` already stamped `PRESENT_START`).
        unsafe { (fg.xell_marker)(xell, id, abi::PRESENT_START) };
    }
    *presenting = true;
    (if live.enabled { &PRESENTS_ON } else { &PRESENTS_OFF }).fetch_add(1, Relaxed);
}

fn tag(
    fg: &FgLib,
    handle: abi::Handle,
    copy: &HostList,
    id: u32,
    inputs: crate::dlssfg::ForStreamline,
    frame_ms: f32,
) -> Result<(), String> {
    if inputs.render != inputs.vectors_size {
        return Err(format!(
            "motion vectors {:?} != depth {:?}: XeSS-FG requires matching sizes",
            inputs.vectors_size, inputs.render
        ));
    }
    let list = &copy.list;
    for (kind, resource) in [(abi::RES_DEPTH, &inputs.depth), (abi::RES_MOTION_VECTOR, &inputs.vectors)] {
        let data = abi::ResourceData {
            kind,
            validity: abi::RV_ONLY_NOW,
            base: abi::Size::default(),
            size: abi::Size { x: inputs.render[0], y: inputs.render[1] },
            resource: resource.as_raw(),
            incoming_state: INPUT_STATE,
        };
        // SAFETY: open command list and live D3D12 resource in `INPUT_STATE`.
        let code = unsafe { (fg.tag_resource)(handle, list.as_raw(), id, &data) };
        if !abi::ok(code) {
            return Err(format!("xefgSwapChainD3D12TagFrameResource ({kind}): {} ({code})", abi::result_name(code)));
        }
    }
    let scale = |v: f32| if v == 0.0 { 1.0 } else { v };
    let (near, far, fov, aspect) = inputs.projection_params();
    let mv_scale = inputs.vectors_scale();
    let jitter = inputs.jitter();
    let constants = abi::FrameConstants {
        view: view_matrix(inputs.view_axes()),
        projection: projection_matrix(near, far, fov, aspect, inputs.depth_inverted()),
        jitter_x: jitter[0],
        jitter_y: jitter[1],
        motion_vector_scale_x: scale(mv_scale[0]),
        motion_vector_scale_y: scale(mv_scale[1]),
        reset_history: u32::from(inputs.reset()),
        frame_render_time: if frame_ms.is_finite() && frame_ms > 0.0 { frame_ms } else { 0.0 },
    };
    // SAFETY: initialized context and filled constants.
    let code = unsafe { (fg.tag_constants)(handle, id, &constants) };
    if !abi::ok(code) {
        return Err(format!("xefgSwapChainTagFrameConstants: {} ({code})", abi::result_name(code)));
    }
    // Keep the depth/MV copy textures alive until this present command list finishes on GPU.
    copy.hold(inputs.keep);
    once!(
        info,
        render = ?inputs.render,
        near,
        far,
        fov,
        aspect,
        jitter = ?jitter,
        mvec_scale = ?[constants.motion_vector_scale_x, constants.motion_vector_scale_y],
        camera = inputs.camera,
        "XeSS-FG: first frame tagged"
    );
    Ok(())
}

pub(crate) fn after_present() {
    let Ok(fg) = load_lib() else { return };
    let mut s = state();
    let State { xell, live, present_id, slept, presenting, used_reflex, .. } = &mut *s;
    let Some(live) = live.as_ref() else { return };
    if !std::mem::take(presenting) {
        return;
    }
    let xell = *xell;
    let reflex_driven = *used_reflex;
    if !reflex_driven {
        // SAFETY: live XeLL context.
        unsafe { (fg.xell_marker)(xell, *present_id, abi::PRESENT_END) };
    }
    let mut status = abi::PresentStatus::default();
    // SAFETY: initialized context.
    let code = unsafe { (fg.last_present_status)(live.handle, &mut status) };
    if abi::ok(code) {
        SHOWN.fetch_add(u64::from(status.frames_presented), Relaxed);
        LAST_SHOWN.store(
            if status.is_frame_gen_enabled != 0 { status.frames_presented.max(1) } else { 1 },
            Relaxed,
        );
        if live.enabled && status.is_frame_gen_enabled == 0 {
            DISABLED_SDK.fetch_add(1, Relaxed);
        }
        if live.enabled && !abi::ok(status.frame_gen_result) {
            FAILED.fetch_add(1, Relaxed);
            LAST_ERR.store(status.frame_gen_result, Relaxed);
            once!(
                warn,
                code = status.frame_gen_result,
                result = abi::result_name(status.frame_gen_result),
                "XeSS-FG: interpolation failed"
            );
        }
    }
    if !reflex_driven {
        *present_id = present_id.wrapping_add(1);
        let next = *present_id;
        if sleep_on() {
            // SAFETY: live XeLL context.
            unsafe { (fg.xell_sleep)(xell, next) };
        }
        *slept = Some(next);
        // SAFETY: live XeLL context.
        unsafe { (fg.xell_marker)(xell, next, abi::SIMULATION_START) };
    }
}

pub(crate) fn line(frames: f64) {
    if !live() {
        return;
    }
    let [on, off, shown, disabled, failed] =
        [&PRESENTS_ON, &PRESENTS_OFF, &SHOWN, &DISABLED_SDK, &FAILED].map(|c| c.swap(0, Relaxed));
    if on + off == 0 {
        return;
    }
    let denom = frames.max(1.0);
    let err = LAST_ERR.swap(0, Relaxed);
    tracing::info!(
        "  XeSS-FG (bufs={}, max {}x): {:.2} on, {:.2} off, {:.2} shown/frame, {:.2} sdk_disabled, {:.2} failed (last_err={} {})",
        SWAPCHAIN_BUFFERS.load(Relaxed),
        MAX_INTERPOLATED.load(Relaxed) + 1,
        on as f64 / denom,
        off as f64 / denom,
        shown as f64 / denom,
        disabled as f64 / denom,
        failed as f64 / denom,
        err,
        abi::result_name(err),
    );
}

#[cfg(test)]
mod tests {
    use super::*;

    fn depth(m: &[f32; 16], z: f32) -> f32 {
        (z * m[10] + m[14]) / (z * m[11] + m[15])
    }

    #[test]
    fn flags_and_interpolated_clamp() {
        assert_eq!(init_flags(true, false, false), abi::INIT_INVERTED_DEPTH);
        assert_eq!(
            init_flags(true, true, true),
            abi::INIT_INVERTED_DEPTH | abi::INIT_HIGH_RES_MV | abi::INIT_JITTERED_MV
        );
        assert_eq!(parse_flags(Some("0x11")), Some(abi::INIT_INVERTED_DEPTH | abi::INIT_JITTERED_MV));
        assert_eq!(parse_flags(Some("5")), Some(abi::INIT_INVERTED_DEPTH | abi::INIT_HIGH_RES_MV));
        assert_eq!(parse_flags(Some("nope")), None);
        assert_eq!(interpolated(0, 3), None);
        assert_eq!(interpolated(1, 3), Some(1));
        assert_eq!(interpolated(3, 3), Some(3));
        assert_eq!(interpolated(5, 3), Some(3));
        assert_eq!(interpolated(3, 1), Some(1));
    }

    #[test]
    fn left_handed_projection_and_view_matrices() {
        let inv = projection_matrix(0.15, 10000.0, 1.0, 16.0 / 9.0, true);
        assert!((depth(&inv, 0.15) - 1.0).abs() < 1e-4);
        assert!(depth(&inv, 10000.0).abs() < 1e-4);
        let std = projection_matrix(0.15, 10000.0, 1.0, 16.0 / 9.0, false);
        assert!(depth(&std, 0.15).abs() < 1e-4);
        assert!((depth(&std, 10000.0) - 1.0).abs() < 1e-4);
        let inf = projection_matrix(0.15, f32::INFINITY, 1.0, 16.0 / 9.0, true);
        assert!((depth(&inf, 0.15) - 1.0).abs() < 1e-4);
        assert!(depth(&inf, 1e9) < 1e-6);

        assert_eq!(view_matrix(None)[0..4], [1.0, 0.0, 0.0, 0.0]);
        let pos = [20.0, 40.0, -10.0];
        let m = view_matrix(Some([[0.0, 1.0, 0.0], [-1.0, 0.0, 0.0], [0.0, 0.0, -1.0], pos]));
        let apply = |p: [f32; 3]| -> [f32; 3] {
            std::array::from_fn(|c| p[0] * m[c] + p[1] * m[4 + c] + p[2] * m[8 + c] + m[12 + c])
        };
        assert_eq!(apply(pos), [0.0, 0.0, 0.0]);
        assert_eq!(apply([20.0 - 1.0, 40.0 + 2.0, -10.0 - 5.0]), [2.0, 1.0, 5.0]);
    }
}
