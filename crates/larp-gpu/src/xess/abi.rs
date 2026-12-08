//! `#[repr(C)]` ABI bindings and dynamic DLL loaders for Intel XeSS 2 (`libxess.dll`, `libxell.dll`).

#![allow(dead_code)]

use std::ffi::{CStr, c_void};
use std::path::{Path, PathBuf};
use std::sync::{Mutex, OnceLock};

use windows_sys::Win32::Foundation::{GetLastError, HMODULE};
use windows_sys::Win32::System::LibraryLoader::{
    AddDllDirectory, GetProcAddress, LOAD_LIBRARY_SEARCH_DEFAULT_DIRS,
    LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR, LOAD_WITH_ALTERED_SEARCH_PATH, LoadLibraryExW, LoadLibraryW,
};

pub(crate) type XessContextHandle = *mut c_void;
pub(crate) type XessResult = i32;

pub(crate) const XESS_RESULT_SUCCESS: XessResult = 0;
pub(crate) const XESS_RESULT_WARNING_OLD_DRIVER: XessResult = 2;

#[repr(C)]
#[derive(Debug, Default, Clone, Copy, PartialEq, Eq)]
pub(crate) struct XessVersion {
    pub(crate) major: u16,
    pub(crate) minor: u16,
    pub(crate) patch: u16,
    pub(crate) reserved: u16,
}

#[repr(C)]
#[derive(Debug, Default, Clone, Copy, PartialEq, Eq)]
pub(crate) struct Xess2d {
    pub(crate) x: u32,
    pub(crate) y: u32,
}

#[repr(u32)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum XessQualitySetting {
    UltraPerformance = 100,
    Performance = 101,
    Balanced = 102,
    Quality = 103,
    UltraQuality = 104,
    UltraQualityPlus = 105,
    Aa = 106,
}

pub(crate) const XESS_INIT_FLAG_NONE: u32 = 0;
pub(crate) const XESS_INIT_FLAG_HIGH_RES_MV: u32 = 1 << 0;
pub(crate) const XESS_INIT_FLAG_INVERTED_DEPTH: u32 = 1 << 1;
pub(crate) const XESS_INIT_FLAG_EXPOSURE_SCALE_TEXTURE: u32 = 1 << 2;
pub(crate) const XESS_INIT_FLAG_RESPONSIVE_PIXEL_MASK: u32 = 1 << 3;
pub(crate) const XESS_INIT_FLAG_USE_NDC_VELOCITY: u32 = 1 << 4;
pub(crate) const XESS_INIT_FLAG_EXTERNAL_DESCRIPTOR_HEAP: u32 = 1 << 5;
pub(crate) const XESS_INIT_FLAG_LDR_INPUT_COLOR: u32 = 1 << 6;
pub(crate) const XESS_INIT_FLAG_JITTERED_MV: u32 = 1 << 7;
pub(crate) const XESS_INIT_FLAG_ENABLE_AUTOEXPOSURE: u32 = 1 << 8;

#[repr(C)]
#[derive(Debug, Default, Clone, Copy)]
pub(crate) struct XessProperties {
    pub(crate) required_descriptor_count: u32,
    pub(crate) temp_buffer_heap_size: u64,
    pub(crate) temp_texture_heap_size: u64,
}

#[repr(C)]
#[derive(Clone, Copy)]
pub(crate) struct XessD3d12InitParams {
    pub(crate) output_resolution: Xess2d,
    pub(crate) quality_setting: u32,
    pub(crate) init_flags: u32,
    pub(crate) creation_node_mask: u32,
    pub(crate) visible_node_mask: u32,
    pub(crate) temp_buffer_heap: *mut c_void,
    pub(crate) buffer_heap_offset: u64,
    pub(crate) temp_texture_heap: *mut c_void,
    pub(crate) texture_heap_offset: u64,
    pub(crate) pipeline_library: *mut c_void,
}

impl Default for XessD3d12InitParams {
    fn default() -> Self {
        // SAFETY: plain integers and null pointers.
        unsafe { std::mem::zeroed() }
    }
}

#[repr(C)]
#[derive(Clone, Copy)]
pub(crate) struct XessD3d12ExecuteParams {
    pub(crate) color_texture: *mut c_void,
    pub(crate) velocity_texture: *mut c_void,
    pub(crate) depth_texture: *mut c_void,
    pub(crate) exposure_scale_texture: *mut c_void,
    pub(crate) responsive_pixel_mask_texture: *mut c_void,
    pub(crate) output_texture: *mut c_void,
    pub(crate) jitter_offset_x: f32,
    pub(crate) jitter_offset_y: f32,
    pub(crate) exposure_scale: f32,
    pub(crate) reset_history: u32,
    pub(crate) input_width: u32,
    pub(crate) input_height: u32,
    pub(crate) input_color_base: Xess2d,
    pub(crate) input_motion_vector_base: Xess2d,
    pub(crate) input_depth_base: Xess2d,
    pub(crate) input_responsive_mask_base: Xess2d,
    pub(crate) reserved0: Xess2d,
    pub(crate) output_color_base: Xess2d,
    pub(crate) descriptor_heap: *mut c_void,
    pub(crate) descriptor_heap_offset: u32,
}

impl Default for XessD3d12ExecuteParams {
    fn default() -> Self {
        // SAFETY: plain integers, floats, and null pointers.
        unsafe { std::mem::zeroed() }
    }
}

pub(crate) type XellContextHandle = *mut c_void;
pub(crate) type XellResult = i32;

pub(crate) const XELL_RESULT_SUCCESS: XellResult = 0;

#[repr(u32)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum XellLatencyMarkerType {
    SimulationStart = 0,
    SimulationEnd = 1,
    RenderSubmitStart = 2,
    RenderSubmitEnd = 3,
    PresentStart = 4,
    PresentEnd = 5,
    InputSample = 6,
}

#[repr(C)]
#[derive(Debug, Default, Clone, Copy)]
pub(crate) struct XellSleepParams {
    pub(crate) minimum_interval_us: u32,
    pub(crate) mode_bits: u32,
}

impl XellSleepParams {
    pub(crate) fn new(minimum_interval_us: u32, low_latency_mode: bool) -> Self {
        Self {
            minimum_interval_us,
            mode_bits: u32::from(low_latency_mode),
        }
    }
}

#[repr(C)]
#[derive(Debug, Default, Clone, Copy)]
pub(crate) struct XellFrameReport {
    pub(crate) frame_id: u32,
    pub(crate) sim_start_ts: u64,
    pub(crate) sim_end_ts: u64,
    pub(crate) render_submit_start_ts: u64,
    pub(crate) render_submit_end_ts: u64,
    pub(crate) present_start_ts: u64,
    pub(crate) present_end_ts: u64,
    pub(crate) reserved1: u64,
    pub(crate) reserved2: u64,
    pub(crate) reserved3: u64,
    pub(crate) reserved4: u64,
    pub(crate) reserved5: u64,
}

const _: () = assert!(size_of::<XessVersion>() == 8);
const _: () = assert!(size_of::<Xess2d>() == 8);
const _: () = assert!(size_of::<XessProperties>() == 24);
const _: () = assert!(size_of::<XessD3d12InitParams>() == 64);
const _: () = assert!(size_of::<XessD3d12ExecuteParams>() == 136);
const _: () = assert!(size_of::<XellSleepParams>() == 8);
const _: () = assert!(size_of::<XellFrameReport>() == 96);

pub(crate) struct XeSSLib {
    _module: usize,
    pub(crate) path: PathBuf,
    pub(crate) version: XessVersion,
    pub(crate) get_xefx_version:
        Option<unsafe extern "C" fn(XessContextHandle, *mut XessVersion) -> XessResult>,
    pub(crate) is_optimal_driver: Option<unsafe extern "C" fn(XessContextHandle) -> XessResult>,
    pub(crate) get_properties: Option<
        unsafe extern "C" fn(XessContextHandle, *const Xess2d, *mut XessProperties) -> XessResult,
    >,
    pub(crate) set_velocity_scale:
        Option<unsafe extern "C" fn(XessContextHandle, f32, f32) -> XessResult>,
    pub(crate) set_jitter_scale:
        Option<unsafe extern "C" fn(XessContextHandle, f32, f32) -> XessResult>,
    pub(crate) destroy_context: unsafe extern "C" fn(XessContextHandle) -> XessResult,
    pub(crate) d3d12_create_context:
        unsafe extern "C" fn(*mut c_void, *mut XessContextHandle) -> XessResult,
    pub(crate) d3d12_build_pipelines:
        Option<unsafe extern "C" fn(XessContextHandle, *mut c_void, bool, u32) -> XessResult>,
    pub(crate) d3d12_init:
        unsafe extern "C" fn(XessContextHandle, *const XessD3d12InitParams) -> XessResult,
    pub(crate) d3d12_execute: unsafe extern "C" fn(
        XessContextHandle,
        *mut c_void,
        *const XessD3d12ExecuteParams,
    ) -> XessResult,
}

// SAFETY: loaded DLL stays resident for process lifetime and exports are process-global.
unsafe impl Send for XeSSLib {}
unsafe impl Sync for XeSSLib {}

pub(crate) struct XeLLLib {
    _module: usize,
    pub(crate) path: PathBuf,
    pub(crate) version: XessVersion,
    pub(crate) d3d12_create_context:
        unsafe extern "C" fn(*mut c_void, *mut XellContextHandle) -> XellResult,
    pub(crate) destroy_context: unsafe extern "C" fn(XellContextHandle) -> XellResult,
    pub(crate) set_sleep_mode:
        unsafe extern "C" fn(XellContextHandle, *const XellSleepParams) -> XellResult,
    pub(crate) sleep: unsafe extern "C" fn(XellContextHandle, u32) -> XellResult,
    pub(crate) add_marker_data: unsafe extern "C" fn(XellContextHandle, u32, u32) -> XellResult,
    pub(crate) get_frames_reports:
        Option<unsafe extern "C" fn(XellContextHandle, *mut XellFrameReport) -> XellResult>,
}

// SAFETY: process-global loaded DLL function table.
unsafe impl Send for XeLLLib {}
unsafe impl Sync for XeLLLib {}

fn wide_z(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(std::iter::once(0)).collect()
}

fn normalize_win_path(p: &Path) -> PathBuf {
    let abs = std::fs::canonicalize(p).unwrap_or_else(|_| p.to_path_buf());
    let s = abs.to_string_lossy();
    if let Some(unc) = s.strip_prefix(r"\\?\UNC\") {
        PathBuf::from(format!(r"\\{unc}"))
    } else if let Some(stripped) = s.strip_prefix(r"\\?\") {
        PathBuf::from(stripped)
    } else {
        abs
    }
}

fn wide_path(p: &Path) -> Vec<u16> {
    use std::os::windows::ffi::OsStrExt;
    p.as_os_str()
        .encode_wide()
        .chain(std::iter::once(0))
        .collect()
}

pub(crate) fn discover_xess_dirs() -> Vec<PathBuf> {
    let mut dirs = Vec::new();
    let mut push_unique = |p: PathBuf| {
        if p.is_dir() {
            let norm = normalize_win_path(&p);
            if !dirs.contains(&norm) {
                dirs.push(norm);
            }
        }
    };

    for var in ["LARP_XESS_PATH", "LARP_XESS_DIR"] {
        if let Some(raw) = std::env::var_os(var) {
            let p = PathBuf::from(raw);
            if p.is_file() {
                if let Some(parent) = p.parent() {
                    push_unique(parent.to_path_buf());
                }
            } else {
                push_unique(p);
            }
        }
    }

    if let Ok(exe) = std::env::current_exe()
        && let Some(exe_dir) = exe.parent()
    {
        push_unique(exe_dir.join("xess"));
        push_unique(exe_dir.to_path_buf());
        let mut ancestor = exe_dir.parent();
        for _ in 0..3 {
            let Some(a) = ancestor else { break };
            push_unique(a.join("xess"));
            ancestor = a.parent();
        }
    }

    if let Ok(cwd) = std::env::current_dir() {
        push_unique(cwd.join("xess"));
    }

    dirs
}

fn register_dll_directory(dir: &Path) {
    static REGISTERED: Mutex<Vec<PathBuf>> = Mutex::new(Vec::new());
    let norm = normalize_win_path(dir);
    let mut seen = REGISTERED.lock().unwrap_or_else(|e| e.into_inner());
    if seen.contains(&norm) {
        return;
    }
    let w = wide_path(&norm);
    // SAFETY: valid NUL-terminated absolute directory path.
    let _ = unsafe { AddDllDirectory(w.as_ptr()) };
    seen.push(norm);
}

pub(super) fn load_xess_dll(dll_name: &str) -> Option<(HMODULE, PathBuf)> {
    const SEARCH_FLAGS: u32 = LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS;
    for dir in discover_xess_dirs() {
        let candidate = dir.join(dll_name);
        if !candidate.is_file() {
            continue;
        }
        register_dll_directory(&dir);
        let norm_dll = normalize_win_path(&candidate);
        let w = wide_path(&norm_dll);
        // SAFETY: valid absolute path.
        let mut h = unsafe { LoadLibraryExW(w.as_ptr(), std::ptr::null_mut(), SEARCH_FLAGS) };
        if h.is_null() {
            h = unsafe {
                LoadLibraryExW(
                    w.as_ptr(),
                    std::ptr::null_mut(),
                    LOAD_WITH_ALTERED_SEARCH_PATH,
                )
            };
        }
        if !h.is_null() {
            return Some((h, norm_dll));
        }
        // SAFETY: thread-local Win32 error code.
        let err = unsafe { GetLastError() };
        tracing::warn!(dll = %norm_dll.display(), win32_error = err, "failed to load XeSS SDK DLL");
    }

    let w = wide_z(dll_name);
    // SAFETY: valid NUL-terminated DLL filename.
    let h = unsafe { LoadLibraryW(w.as_ptr()) };
    if !h.is_null() {
        return Some((h, PathBuf::from(dll_name)));
    }
    None
}

pub(super) unsafe fn proc_addr<T>(module: HMODULE, symbol: &'static CStr) -> Option<T> {
    // SAFETY: live module and valid C symbol string; `T` is a pointer-sized fn pointer.
    let raw = unsafe { GetProcAddress(module, symbol.as_ptr().cast()) }?;
    Some(unsafe { std::mem::transmute_copy::<_, T>(&raw) })
}

pub(crate) fn load_xess() -> Result<&'static XeSSLib, String> {
    static LIB: OnceLock<Result<XeSSLib, String>> = OnceLock::new();
    LIB.get_or_init(|| {
        let Some((h, path)) = load_xess_dll("libxess.dll") else {
            return Err("libxess.dll not found (place Intel XeSS SDK DLLs in xess\\ beside larp.exe or set LARP_XESS_PATH)".into());
        };
        // SAFETY: loaded `libxess.dll` exporting Intel XeSS C API symbols.
        unsafe {
            let d3d12_create_context = proc_addr(h, c"xessD3D12CreateContext")
                .ok_or_else(|| format!("{} missing xessD3D12CreateContext", path.display()))?;
            let d3d12_init = proc_addr(h, c"xessD3D12Init")
                .ok_or_else(|| format!("{} missing xessD3D12Init", path.display()))?;
            let d3d12_execute = proc_addr(h, c"xessD3D12Execute")
                .ok_or_else(|| format!("{} missing xessD3D12Execute", path.display()))?;
            let destroy_context = proc_addr(h, c"xessDestroyContext")
                .ok_or_else(|| format!("{} missing xessDestroyContext", path.display()))?;
            let get_version =
                proc_addr::<unsafe extern "C" fn(*mut XessVersion) -> XessResult>(h, c"xessGetVersion");
            let mut version = XessVersion::default();
            if let Some(gv) = get_version {
                let _ = gv(&mut version);
            }
            Ok(XeSSLib {
                _module: h as usize,
                path,
                version,
                get_xefx_version: proc_addr(h, c"xessGetIntelXeFXVersion"),
                is_optimal_driver: proc_addr(h, c"xessIsOptimalDriver"),
                get_properties: proc_addr(h, c"xessGetProperties"),
                set_velocity_scale: proc_addr(h, c"xessSetVelocityScale"),
                set_jitter_scale: proc_addr(h, c"xessSetJitterScale"),
                destroy_context,
                d3d12_create_context,
                d3d12_build_pipelines: proc_addr(h, c"xessD3D12BuildPipelines"),
                d3d12_init,
                d3d12_execute,
            })
        }
    })
    .as_ref()
    .map_err(Clone::clone)
}

pub(crate) fn load_xell() -> Option<&'static XeLLLib> {
    static LIB: OnceLock<Option<XeLLLib>> = OnceLock::new();
    LIB.get_or_init(|| {
        let (h, path) = load_xess_dll("libxell.dll")?;
        // SAFETY: loaded `libxell.dll` exporting Intel XeLL C API symbols.
        unsafe {
            let d3d12_create_context = proc_addr(h, c"xellD3D12CreateContext")?;
            let destroy_context = proc_addr(h, c"xellDestroyContext")?;
            let set_sleep_mode = proc_addr(h, c"xellSetSleepMode")?;
            let sleep = proc_addr(h, c"xellSleep")?;
            let add_marker_data = proc_addr(h, c"xellAddMarkerData")?;
            let get_version =
                proc_addr::<unsafe extern "C" fn(*mut XessVersion) -> XellResult>(h, c"xellGetVersion");
            let mut version = XessVersion::default();
            if let Some(gv) = get_version {
                let _ = gv(&mut version);
            }
            tracing::info!(
                path = %path.display(),
                version = format_args!("{}.{}.{}", version.major, version.minor, version.patch),
                "loaded Intel libxell.dll dynamically"
            );
            Some(XeLLLib {
                _module: h as usize,
                path,
                version,
                d3d12_create_context,
                destroy_context,
                set_sleep_mode,
                sleep,
                add_marker_data,
                get_frames_reports: proc_addr(h, c"xellGetFramesReports"),
            })
        }
    })
    .as_ref()
}
