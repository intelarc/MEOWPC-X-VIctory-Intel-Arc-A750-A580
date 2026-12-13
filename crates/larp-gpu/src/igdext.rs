//! Dynamic loader for Intel Graphics Extensions (`igdext64.dll`):
//! - Write-only CPU-Visible VRAM (`Kind::IntelCvv` in `host.rs::card_mapped_buffer_as`)
//!   on Windows 10 where native `D3D12_HEAP_TYPE_GPU_UPLOAD` is unavailable.
//! - Fast Stage-1 / Stage-2 PSO cached blob extraction (`_INTC_D3D12_GetCachedBlob`).
//! - Hardware capability probing (`XMXEnabled` for Intel XeSS-SR XMX offload).
//!
//! Never bundles or redistributes `igdext64.dll`: discovers it dynamically next to the
//! loaded Intel D3D12 UMD driver (or in `DriverStore` / `System32` / `LARP_IGDEXT_PATH`).
//! ABI definitions match Intel `GameTechDev/d3dext-sdk` `sdk/include/igdext.h` and were
//! verified against Intel Arc driver `32.0.101.9175`.

use std::ffi::{CStr, c_void};
use std::path::{Path, PathBuf};
use std::sync::{Mutex, OnceLock};

use windows::Win32::Graphics::Direct3D::ID3DBlob;
use windows::Win32::Graphics::Direct3D12::*;
use windows::core::{GUID, HRESULT, Interface};
use windows_sys::Win32::Foundation::{GetLastError, HMODULE};
use windows_sys::Win32::System::LibraryLoader::{
    GetModuleFileNameW, GetModuleHandleW, GetProcAddress, LOAD_WITH_ALTERED_SEARCH_PATH,
    LoadLibraryExW, LoadLibraryW,
};
use windows_sys::Win32::System::ProcessStatus::EnumProcessModules;
use windows_sys::Win32::System::Threading::GetCurrentProcess;

/// Minimum total CPU-Visible VRAM (`1 GiB`) required to confirm ReBAR is active.
const MIN_REBAR_TOTAL_BYTES: u64 = 1 << 30;
/// Minimum free CPU-Visible VRAM headroom kept before allocating (`256 MiB`).
const MIN_REBAR_FREE_HEADROOM: u64 = 256 << 20;

const INTEL_VENDOR_ID: u32 = 0x8086;

#[repr(C)]
pub(crate) struct IntcExtensionContext {
    _opaque: [u8; 0],
}

#[repr(C)]
#[derive(Debug, Default, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub(crate) struct IntcExtensionVersion {
    pub(crate) hw_feature_level: u32,
    pub(crate) api_version: u32,
    pub(crate) revision: u32,
}

#[repr(C)]
#[derive(Clone, Copy)]
pub(crate) struct IntcDeviceInfo {
    pub(crate) gpu_max_freq: u32,
    pub(crate) gpu_min_freq: u32,
    pub(crate) gt_generation: u32,
    pub(crate) eu_count: u32,
    pub(crate) package_tdp: u32,
    pub(crate) max_fill_rate: u32,
    pub(crate) gt_generation_name: [u16; 64],
}

impl Default for IntcDeviceInfo {
    fn default() -> Self {
        // SAFETY: plain POD integer array.
        unsafe { std::mem::zeroed() }
    }
}

#[repr(C)]
#[derive(Clone, Copy)]
pub(crate) struct IntcDeviceInfo1 {
    pub(crate) base: IntcDeviceInfo,
    pub(crate) gmd_id: u32,
    pub(crate) xe_cores_count: u32,
}

impl Default for IntcDeviceInfo1 {
    fn default() -> Self {
        // SAFETY: plain POD fields.
        unsafe { std::mem::zeroed() }
    }
}

#[repr(C)]
pub(crate) struct IntcExtensionInfo {
    pub(crate) requested_extension_version: IntcExtensionVersion,
    pub(crate) intel_device_info: IntcDeviceInfo,
    pub(crate) device_driver_desc: *const u16,
    pub(crate) device_driver_version: *const u16,
    pub(crate) device_driver_build_number: u32,
}

impl Default for IntcExtensionInfo {
    fn default() -> Self {
        // SAFETY: plain POD fields + null pointers.
        unsafe { std::mem::zeroed() }
    }
}

#[repr(C)]
pub(crate) struct IntcExtensionInfo1 {
    pub(crate) requested_extension_version: IntcExtensionVersion,
    pub(crate) intel_device_info: IntcDeviceInfo1,
    pub(crate) device_driver_desc: *const u16,
    pub(crate) device_driver_version: *const u16,
    pub(crate) device_driver_build_number: u32,
}

impl Default for IntcExtensionInfo1 {
    fn default() -> Self {
        // SAFETY: plain POD fields + null pointers.
        unsafe { std::mem::zeroed() }
    }
}

#[repr(C)]
#[derive(Default, Clone, Copy)]
pub(crate) struct IntcAppInfoVersion {
    pub(crate) major: u32,
    pub(crate) minor: u32,
    pub(crate) patch: u32,
    pub(crate) reserved: u32,
}

#[repr(C)]
pub(crate) struct IntcExtensionAppInfo1 {
    pub(crate) application_name: *const u16,
    pub(crate) application_version: IntcAppInfoVersion,
    pub(crate) engine_name: *const u16,
    pub(crate) engine_version: IntcAppInfoVersion,
}

/// MSVC x64 C++ inheritance layout (`INTC_D3D12_RESOURCE_DESC_0002`, 32 bytes).
#[repr(C)]
pub(crate) struct IntcD3d12ResourceDesc {
    pub(crate) d3d12_desc: *const D3D12_RESOURCE_DESC,
    pub(crate) texture2d_array_mip_pack: i32,
}

#[repr(C)]
pub(crate) struct IntcD3d12ResourceDesc0001 {
    pub(crate) base: IntcD3d12ResourceDesc,
    pub(crate) emulated_typed_64bit_atomics: i32,
}

#[repr(C)]
pub(crate) struct IntcD3d12ResourceDesc0002 {
    pub(crate) base: IntcD3d12ResourceDesc0001,
    pub(crate) resource_flag_cpu_visible_video_memory: i32,
}

pub(crate) const INTC_D3D12_FEATURE_D3D12_OPTIONS1: u32 = 0;

#[repr(C)]
#[derive(Default, Clone, Copy)]
pub(crate) struct IntcD3d12FeatureDataOptions1 {
    pub(crate) xmx_enabled: i32,
    pub(crate) dl_boost_enabled: i32,
    pub(crate) emulated_typed_64bit_atomics: i32,
}

pub(crate) const INTC_CACHED_BLOB_FLAG_NONE: u32 = 0;
pub(crate) const INTC_CACHED_BLOB_FLAG_STAGE_2: u32 = 1;
pub(crate) const INTC_CACHED_BLOB_FLAG_WAIT_FOR_READY: u32 = 2;

const _: () = assert!(size_of::<IntcExtensionVersion>() == 12);
const _: () = assert!(size_of::<IntcDeviceInfo>() == 152);
const _: () = assert!(size_of::<IntcDeviceInfo1>() == 160);
const _: () = assert!(size_of::<IntcExtensionInfo>() == 192);
const _: () = assert!(size_of::<IntcExtensionInfo1>() == 200);
const _: () = assert!(size_of::<IntcExtensionAppInfo1>() == 48);
const _: () = assert!(size_of::<IntcD3d12ResourceDesc>() == 16);
const _: () = assert!(size_of::<IntcD3d12ResourceDesc0001>() == 24);
const _: () = assert!(size_of::<IntcD3d12ResourceDesc0002>() == 32);
const _: () = assert!(
    std::mem::offset_of!(IntcD3d12ResourceDesc0002, resource_flag_cpu_visible_video_memory) == 24
);
const _: () = assert!(size_of::<IntcD3d12FeatureDataOptions1>() == 12);

type FnGetSupportedVersions = unsafe extern "system" fn(
    device: *const c_void,
    versions: *mut IntcExtensionVersion,
    count: *mut u32,
) -> HRESULT;
type FnCreateContext1 = unsafe extern "system" fn(
    device: *const c_void,
    out_ctx: *mut *mut IntcExtensionContext,
    info: *mut IntcExtensionInfo,
    app_info: *const IntcExtensionAppInfo1,
) -> HRESULT;
type FnCreateContext2 = unsafe extern "system" fn(
    device: *const c_void,
    out_ctx: *mut *mut IntcExtensionContext,
    info: *mut IntcExtensionInfo1,
    app_info: *const IntcExtensionAppInfo1,
) -> HRESULT;
type FnDestroyContext = unsafe extern "system" fn(ctx: *mut *mut IntcExtensionContext) -> HRESULT;
type FnQueryCpuVisibleVidmem = unsafe extern "system" fn(
    ctx: *mut IntcExtensionContext,
    total_bytes: *mut u64,
    free_bytes: *mut u64,
);
type FnCreateCommittedResource1 = unsafe extern "system" fn(
    ctx: *mut IntcExtensionContext,
    heap_props: *const D3D12_HEAP_PROPERTIES,
    heap_flags: D3D12_HEAP_FLAGS,
    desc: *const IntcD3d12ResourceDesc0002,
    initial_state: D3D12_RESOURCE_STATES,
    optimized_clear: *const D3D12_CLEAR_VALUE,
    riid: *const GUID,
    out_resource: *mut *mut c_void,
) -> HRESULT;
type FnCheckFeatureSupport = unsafe extern "system" fn(
    ctx: *mut IntcExtensionContext,
    feature: u32,
    data: *mut c_void,
    data_size: u32,
) -> HRESULT;
type FnGetCachedBlob = unsafe extern "system" fn(
    ctx: *mut IntcExtensionContext,
    pso: *const c_void,
    out_blob: *mut *mut c_void,
    flags: u32,
) -> HRESULT;

pub(crate) struct IntelExtensionsLib {
    _module: usize,
    path: PathBuf,
    get_supported_versions: FnGetSupportedVersions,
    create_context1: Option<FnCreateContext1>,
    create_context2: Option<FnCreateContext2>,
    destroy_context: FnDestroyContext,
    query_cpu_visible_vidmem: Option<FnQueryCpuVisibleVidmem>,
    create_committed_resource1: Option<FnCreateCommittedResource1>,
    check_feature_support: Option<FnCheckFeatureSupport>,
    get_cached_blob: Option<FnGetCachedBlob>,
}

// SAFETY: `igdext64.dll` stays loaded for the process lifetime and exports are process-global.
unsafe impl Send for IntelExtensionsLib {}
unsafe impl Sync for IntelExtensionsLib {}

fn wide_z(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(std::iter::once(0)).collect()
}

fn wide_path(p: &Path) -> Vec<u16> {
    use std::os::windows::ffi::OsStrExt;
    p.as_os_str().encode_wide().chain(std::iter::once(0)).collect()
}

fn module_path(module: HMODULE) -> Option<PathBuf> {
    if module.is_null() {
        return None;
    }
    let mut buf = vec![0u16; 1024];
    // SAFETY: valid buffer and module handle.
    let len = unsafe { GetModuleFileNameW(module, buf.as_mut_ptr(), buf.len() as u32) } as usize;
    if len == 0 || len >= buf.len() {
        return None;
    }
    Some(PathBuf::from(String::from_utf16_lossy(&buf[..len])))
}

fn discover_igdext_paths() -> Vec<PathBuf> {
    let mut out = Vec::new();
    if let Ok(explicit) = std::env::var("LARP_IGDEXT_PATH") {
        let trimmed = explicit.trim();
        if !trimmed.is_empty() {
            let p = PathBuf::from(trimmed);
            if p.is_file() {
                out.push(p);
            } else if p.is_dir() {
                let dll = p.join("igdext64.dll");
                if dll.is_file() {
                    out.push(dll);
                }
            }
        }
    }

    const KNOWN_UMDS: [&str; 7] = [
        "igd12umd64.dll",
        "igd12um64xel.dll",
        "igd12um64xe.dll",
        "igd12dxva64.dll",
        "igd10iumd64.dll",
        "igc-default64.dll",
        "igc64.dll",
    ];
    for name in KNOWN_UMDS {
        let w = wide_z(name);
        // SAFETY: null-terminated UTF-16 module name.
        let h = unsafe { GetModuleHandleW(w.as_ptr()) };
        if let Some(p) = module_path(h)
            && let Some(dir) = p.parent()
        {
            let candidate = dir.join("igdext64.dll");
            if candidate.is_file() && !out.contains(&candidate) {
                out.push(candidate);
            }
        }
    }

    let mut mods = vec![std::ptr::null_mut(); 512];
    let mut needed = 0u32;
    // SAFETY: `GetCurrentProcess()` + valid output slice.
    let ok = unsafe {
        EnumProcessModules(
            GetCurrentProcess(),
            mods.as_mut_ptr(),
            (mods.len() * size_of::<HMODULE>()) as u32,
            &mut needed,
        )
    };
    if ok != 0 {
        let count = (needed as usize / size_of::<HMODULE>()).min(mods.len());
        for &m in &mods[..count] {
            if let Some(p) = module_path(m)
                && let Some(fname) = p.file_name().and_then(|n| n.to_str())
            {
                let lower = fname.to_ascii_lowercase();
                if (lower.starts_with("igd12") || lower.starts_with("igc") || lower.starts_with("igdgmm"))
                    && let Some(dir) = p.parent()
                {
                    let candidate = dir.join("igdext64.dll");
                    if candidate.is_file() && !out.contains(&candidate) {
                        out.push(candidate);
                    }
                }
            }
        }
    }

    if let Ok(windir) = std::env::var("SystemRoot").or_else(|_| std::env::var("WINDIR")) {
        let repo = PathBuf::from(windir)
            .join("System32")
            .join("DriverStore")
            .join("FileRepository");
        if let Ok(entries) = std::fs::read_dir(&repo) {
            let mut found: Vec<(std::time::SystemTime, PathBuf)> = entries
                .flatten()
                .filter_map(|e| {
                    let name = e.file_name().to_string_lossy().to_ascii_lowercase();
                    if !name.starts_with("iigd") {
                        return None;
                    }
                    let dll = e.path().join("igdext64.dll");
                    let meta = std::fs::metadata(&dll).ok()?;
                    let mtime = meta.modified().unwrap_or(std::time::UNIX_EPOCH);
                    Some((mtime, dll))
                })
                .collect();
            found.sort_by_key(|b| std::cmp::Reverse(b.0));
            for (_, dll) in found {
                if !out.contains(&dll) {
                    out.push(dll);
                }
            }
        }
    }
    out
}

unsafe fn proc_addr<T>(module: HMODULE, symbol: &'static CStr) -> Option<T> {
    // SAFETY: `module` is live and `symbol` is a valid C string; `T` is a fn pointer.
    let raw = unsafe { GetProcAddress(module, symbol.as_ptr().cast()) }?;
    Some(unsafe { std::mem::transmute_copy::<_, T>(&raw) })
}

pub(crate) fn igdext_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        std::env::var_os("LARP_IGDEXT").is_none_or(|v| v != "0")
    })
}

pub(crate) fn cpu_visible_vram_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        std::env::var_os("LARP_INTEL_CVV").is_none_or(|v| v != "0")
    })
}

pub(crate) fn load_extensions_library(vendor_id: u32) -> Option<&'static IntelExtensionsLib> {
    if !igdext_enabled() || (vendor_id != 0 && vendor_id != INTEL_VENDOR_ID) {
        return None;
    }
    static LIB: OnceLock<Option<IntelExtensionsLib>> = OnceLock::new();
    LIB.get_or_init(|| {
        let mut handle: HMODULE = std::ptr::null_mut();
        let mut loaded_path = PathBuf::new();
        for path in discover_igdext_paths() {
            let w = wide_path(&path);
            // SAFETY: null-terminated path to installed Intel driver DLL.
            let h = unsafe {
                LoadLibraryExW(w.as_ptr(), std::ptr::null_mut(), LOAD_WITH_ALTERED_SEARCH_PATH)
            };
            if !h.is_null() {
                handle = h;
                loaded_path = path;
                break;
            }
        }
        if handle.is_null() {
            let w = wide_z("igdext64.dll");
            // SAFETY: standard DLL search fallback.
            let h = unsafe { LoadLibraryW(w.as_ptr()) };
            if !h.is_null() {
                handle = h;
                loaded_path = module_path(h).unwrap_or_else(|| PathBuf::from("igdext64.dll"));
            }
        }
        if handle.is_null() {
            // SAFETY: thread-local Win32 error code.
            let err = unsafe { GetLastError() };
            tracing::info!(win32_error = err, "igdext64.dll not loaded; using standard D3D12 paths");
            return None;
        }
        // SAFETY: `handle` is a valid loaded `igdext64.dll`.
        unsafe {
            let get_supported_versions =
                proc_addr::<FnGetSupportedVersions>(handle, c"_INTC_D3D12_GetSupportedVersions")?;
            let destroy_context =
                proc_addr::<FnDestroyContext>(handle, c"_INTC_DestroyDeviceExtensionContext")?;
            let create_context2 =
                proc_addr::<FnCreateContext2>(handle, c"_INTC_D3D12_CreateDeviceExtensionContext2");
            let create_context1 =
                proc_addr::<FnCreateContext1>(handle, c"_INTC_D3D12_CreateDeviceExtensionContext1");
            if create_context2.is_none() && create_context1.is_none() {
                tracing::warn!(path = %loaded_path.display(), "igdext64.dll missing CreateDeviceExtensionContext");
                return None;
            }
            let query_cpu_visible_vidmem =
                proc_addr::<FnQueryCpuVisibleVidmem>(handle, c"_INTC_D3D12_QueryCpuVisibleVidmem");
            let create_committed_resource1 = proc_addr::<FnCreateCommittedResource1>(
                handle,
                c"_INTC_D3D12_CreateCommittedResource1",
            );
            let check_feature_support =
                proc_addr::<FnCheckFeatureSupport>(handle, c"_INTC_D3D12_CheckFeatureSupport");
            let get_cached_blob =
                proc_addr::<FnGetCachedBlob>(handle, c"_INTC_D3D12_GetCachedBlob");
            tracing::info!(
                path = %loaded_path.display(),
                has_ctx2 = create_context2.is_some(),
                has_cpu_visible_vram = query_cpu_visible_vidmem.is_some() && create_committed_resource1.is_some(),
                has_cached_blob = get_cached_blob.is_some(),
                "loaded Intel igdext64.dll dynamically"
            );
            Some(IntelExtensionsLib {
                _module: handle as usize,
                path: loaded_path,
                get_supported_versions,
                create_context1,
                create_context2,
                destroy_context,
                query_cpu_visible_vidmem,
                create_committed_resource1,
                check_feature_support,
                get_cached_blob,
            })
        }
    })
    .as_ref()
}

const MODE_UNPROBED: u8 = 0;
const MODE_UPLOAD: u8 = 1;
const MODE_CUSTOM_L0_WC: u8 = 2;
const MODE_CUSTOM_L1_WC: u8 = 3;
const MODE_DISABLED: u8 = 255;

struct RawExtCtx(*mut IntcExtensionContext);

// SAFETY: `IntelExtContext::ctx` wraps `RawExtCtx` in a `Mutex`.
unsafe impl Send for RawExtCtx {}

pub(crate) struct IntelExtContext {
    device: ID3D12Device,
    lib: &'static IntelExtensionsLib,
    ctx: Mutex<RawExtCtx>,
    rebar_ready: bool,
    cpu_visible_total_bytes: u64,
    xmx_enabled: bool,
    alloc_mode: OnceLock<u8>,
}

impl Drop for IntelExtContext {
    fn drop(&mut self) {
        let raw = self.ctx.get_mut().unwrap_or_else(|e| e.into_inner());
        if !raw.0.is_null() {
            // SAFETY: exclusive `&mut self` on drop; valid context handle.
            let _ = unsafe { (self.lib.destroy_context)(&mut raw.0) };
            raw.0 = std::ptr::null_mut();
        }
    }
}

fn wide_ptr_to_string(ptr: *const u16) -> String {
    if ptr.is_null() {
        return String::new();
    }
    let mut len = 0usize;
    // SAFETY: NUL-terminated UTF-16 string from driver, capped at 512 chars.
    unsafe {
        while len < 512 && *ptr.add(len) != 0 {
            len += 1;
        }
        String::from_utf16_lossy(std::slice::from_raw_parts(ptr, len))
    }
}

impl IntelExtContext {
    pub(crate) fn new(device: &ID3D12Device, vendor_id: u32) -> Option<Self> {
        let lib = load_extensions_library(vendor_id)?;
        let raw_dev = device.as_raw();

        let mut count = 0u32;
        // SAFETY: two-step count + fill query per `igdext.h`.
        let hr = unsafe { (lib.get_supported_versions)(raw_dev, std::ptr::null_mut(), &mut count) };
        if hr.is_err() || count == 0 {
            return None;
        }
        let mut versions = vec![IntcExtensionVersion::default(); count as usize];
        // SAFETY: `versions` has room for `count` elements.
        let hr = unsafe { (lib.get_supported_versions)(raw_dev, versions.as_mut_ptr(), &mut count) };
        if hr.is_err() || count == 0 {
            return None;
        }
        versions.truncate(count as usize);
        let chosen = versions
            .iter()
            .copied()
            .max_by_key(|v| (v.hw_feature_level, v.api_version, v.revision))?;

        let app_name = wide_z("larp-Arc");
        let engine_name = wide_z("larp-D3D12X");
        let app_info = IntcExtensionAppInfo1 {
            application_name: app_name.as_ptr(),
            application_version: IntcAppInfoVersion { major: 1, minor: 1, patch: 11, reserved: 0 },
            engine_name: engine_name.as_ptr(),
            engine_version: IntcAppInfoVersion { major: 1, minor: 0, patch: 0, reserved: 0 },
        };

        let mut ctx: *mut IntcExtensionContext = std::ptr::null_mut();
        let mut xe_cores = 0u32;
        let mut gmd_id = 0u32;
        let mut driver_build = 0u32;
        let mut driver_ver = String::new();
        let mut used_ctx2 = false;

        if let Some(create2) = lib.create_context2 {
            let mut info = IntcExtensionInfo1 {
                requested_extension_version: chosen,
                ..Default::default()
            };
            // SAFETY: valid device and sized `IntcExtensionInfo1`.
            let hr = unsafe { create2(raw_dev, &mut ctx, &mut info, &app_info) };
            if hr.is_ok() && !ctx.is_null() {
                used_ctx2 = true;
                xe_cores = info.intel_device_info.xe_cores_count;
                gmd_id = info.intel_device_info.gmd_id;
                driver_build = info.device_driver_build_number;
                driver_ver = wide_ptr_to_string(info.device_driver_version);
            } else {
                ctx = std::ptr::null_mut();
            }
        }
        if ctx.is_null()
            && let Some(create1) = lib.create_context1
        {
            let mut info = IntcExtensionInfo {
                requested_extension_version: chosen,
                ..Default::default()
            };
            // SAFETY: valid device and sized `IntcExtensionInfo`.
            let hr = unsafe { create1(raw_dev, &mut ctx, &mut info, &app_info) };
            if hr.is_ok() && !ctx.is_null() {
                driver_build = info.device_driver_build_number;
                driver_ver = wide_ptr_to_string(info.device_driver_version);
            } else {
                ctx = std::ptr::null_mut();
            }
        }
        if ctx.is_null() {
            return None;
        }

        let (mut total, mut free) = (0u64, 0u64);
        if let Some(query) = lib.query_cpu_visible_vidmem {
            // SAFETY: live context and valid output pointers.
            unsafe { query(ctx, &mut total, &mut free) };
        }
        let rebar_ready = cpu_visible_vram_enabled()
            && lib.create_committed_resource1.is_some()
            && total >= MIN_REBAR_TOTAL_BYTES
            && free >= MIN_REBAR_FREE_HEADROOM;

        let mut xmx_enabled = false;
        if let Some(check) = lib.check_feature_support {
            let mut o1 = IntcD3d12FeatureDataOptions1::default();
            // SAFETY: live context and sized options struct.
            if unsafe {
                check(
                    ctx,
                    INTC_D3D12_FEATURE_D3D12_OPTIONS1,
                    (&raw mut o1).cast(),
                    size_of::<IntcD3d12FeatureDataOptions1>() as u32,
                )
            }
            .is_ok()
            {
                xmx_enabled = o1.xmx_enabled != 0;
            }
        }

        tracing::info!(
            path = %lib.path.display(),
            ctx_api = if used_ctx2 { "Context2" } else { "Context1" },
            ext_version = format_args!("{}.{}.{}", chosen.hw_feature_level, chosen.api_version, chosen.revision),
            xe_cores,
            gmd_id = format_args!("{gmd_id:#x}"),
            driver = %driver_ver,
            driver_build,
            xmx_enabled,
            cached_blob = lib.get_cached_blob.is_some(),
            cpu_visible_total_mib = total >> 20,
            cpu_visible_free_mib = free >> 20,
            rebar_ready,
            "Intel D3D12 extension context initialized"
        );

        let alloc_mode = OnceLock::new();
        if !rebar_ready {
            let _ = alloc_mode.set(MODE_DISABLED);
        }
        Some(Self {
            device: device.clone(),
            lib,
            ctx: Mutex::new(RawExtCtx(ctx)),
            rebar_ready,
            cpu_visible_total_bytes: total,
            xmx_enabled,
            alloc_mode,
        })
    }

    /// Returns true once the underlying D3D12 device is removed/hung.
    /// `igdext64.dll` dereferences null pointers internally if queried after removal.
    fn device_removed(&self) -> bool {
        // SAFETY: read-only status query on a live D3D12 device reference.
        unsafe { self.device.GetDeviceRemovedReason() }.is_err()
    }

    pub(crate) fn rebar_ready(&self) -> bool {
        self.rebar_ready && self.alloc_mode.get().copied().unwrap_or(MODE_UNPROBED) != MODE_DISABLED
    }

    pub(crate) fn cpu_visible_total_bytes(&self) -> u64 {
        self.cpu_visible_total_bytes
    }

    pub(crate) fn supports_cached_blob(&self) -> bool {
        self.lib.get_cached_blob.is_some()
    }

    #[allow(dead_code)]
    pub(crate) fn xmx_enabled(&self) -> bool {
        self.xmx_enabled
    }

    pub(crate) fn get_cached_blob(
        &self,
        pso: &ID3D12PipelineState,
        flags: u32,
    ) -> windows::core::Result<Vec<u8>> {
        if self.device_removed() {
            return Err(windows::core::Error::from_hresult(
                windows::Win32::Graphics::Dxgi::DXGI_ERROR_DEVICE_REMOVED,
            ));
        }
        let Some(get_blob) = self.lib.get_cached_blob else {
            return Err(windows::core::Error::from_hresult(
                windows::Win32::Foundation::E_NOINTERFACE,
            ));
        };
        let mut raw_blob: *mut c_void = std::ptr::null_mut();
        let hr = {
            let guard = self.ctx.lock().unwrap_or_else(|e| e.into_inner());
            if guard.0.is_null() {
                return Err(windows::core::Error::from_hresult(
                    windows::Win32::Foundation::E_FAIL,
                ));
            }
            // SAFETY: serialized live extension context and live PSO.
            unsafe { get_blob(guard.0, pso.as_raw(), &mut raw_blob, flags) }
        };
        if hr.is_err() || raw_blob.is_null() {
            return Err(windows::core::Error::from_hresult(hr));
        }
        // SAFETY: owned COM `ID3DBlob` returned by `_INTC_D3D12_GetCachedBlob`.
        let blob = unsafe { ID3DBlob::from_raw(raw_blob) };
        // SAFETY: valid buffer pointer/size for the lifetime of `blob`.
        unsafe {
            let ptr = blob.GetBufferPointer().cast::<u8>();
            let len = blob.GetBufferSize();
            if ptr.is_null() || len == 0 {
                return Err(windows::core::Error::from_hresult(
                    windows::Win32::Foundation::E_FAIL,
                ));
            }
            Ok(std::slice::from_raw_parts(ptr, len).to_vec())
        }
    }

    fn query_cpu_visible_vidmem_locked(&self, ctx: *mut IntcExtensionContext) -> (u64, u64) {
        let (mut total, mut free) = (0u64, 0u64);
        if !ctx.is_null()
            && let Some(query) = self.lib.query_cpu_visible_vidmem
        {
            // SAFETY: caller holds `self.ctx` mutex and `ctx` is live.
            unsafe { query(ctx, &mut total, &mut free) };
        }
        (total, free)
    }

    /// Creates a write-only buffer in CPU-Visible VRAM via `_INTC_D3D12_CreateCommittedResource1`.
    pub(crate) fn create_cpu_visible_buffer(
        &self,
        size: u64,
        allow_uav: bool,
    ) -> windows::core::Result<ID3D12Resource> {
        if self.device_removed() {
            return Err(windows::core::Error::from_hresult(
                windows::Win32::Graphics::Dxgi::DXGI_ERROR_DEVICE_REMOVED,
            ));
        }
        let Some(create_fn) = self.lib.create_committed_resource1 else {
            return Err(windows::core::Error::from_hresult(
                windows::Win32::Foundation::E_NOINTERFACE,
            ));
        };
        if !self.rebar_ready() {
            return Err(windows::core::Error::from_hresult(
                windows::Win32::Foundation::E_FAIL,
            ));
        }
        let aligned = size.max(512).next_multiple_of(512);

        let try_mode = |ctx: *mut IntcExtensionContext, mode: u8| -> windows::core::Result<ID3D12Resource> {
            let (heap_props, initial_state, flags) = match mode {
                MODE_UPLOAD => {
                    if allow_uav {
                        return Err(windows::core::Error::from_hresult(
                            windows::Win32::Foundation::E_INVALIDARG,
                        ));
                    }
                    (
                        D3D12_HEAP_PROPERTIES { Type: D3D12_HEAP_TYPE_UPLOAD, ..Default::default() },
                        D3D12_RESOURCE_STATE_GENERIC_READ,
                        D3D12_RESOURCE_FLAG_NONE,
                    )
                }
                MODE_CUSTOM_L0_WC => (
                    D3D12_HEAP_PROPERTIES {
                        Type: D3D12_HEAP_TYPE_CUSTOM,
                        CPUPageProperty: D3D12_CPU_PAGE_PROPERTY_WRITE_COMBINE,
                        MemoryPoolPreference: D3D12_MEMORY_POOL_L0,
                        CreationNodeMask: 1,
                        VisibleNodeMask: 1,
                    },
                    D3D12_RESOURCE_STATE_COMMON,
                    if allow_uav { D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS } else { D3D12_RESOURCE_FLAG_NONE },
                ),
                MODE_CUSTOM_L1_WC => (
                    D3D12_HEAP_PROPERTIES {
                        Type: D3D12_HEAP_TYPE_CUSTOM,
                        CPUPageProperty: D3D12_CPU_PAGE_PROPERTY_WRITE_COMBINE,
                        MemoryPoolPreference: D3D12_MEMORY_POOL_L1,
                        CreationNodeMask: 1,
                        VisibleNodeMask: 1,
                    },
                    D3D12_RESOURCE_STATE_COMMON,
                    if allow_uav { D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS } else { D3D12_RESOURCE_FLAG_NONE },
                ),
                _ => {
                    return Err(windows::core::Error::from_hresult(
                        windows::Win32::Foundation::E_FAIL,
                    ));
                }
            };
            let d3d_desc = D3D12_RESOURCE_DESC {
                Dimension: D3D12_RESOURCE_DIMENSION_BUFFER,
                Width: aligned,
                Height: 1,
                DepthOrArraySize: 1,
                MipLevels: 1,
                SampleDesc: windows::Win32::Graphics::Dxgi::Common::DXGI_SAMPLE_DESC {
                    Count: 1,
                    Quality: 0,
                },
                Layout: D3D12_TEXTURE_LAYOUT_ROW_MAJOR,
                Flags: flags,
                ..Default::default()
            };
            let ext_desc = IntcD3d12ResourceDesc0002 {
                base: IntcD3d12ResourceDesc0001 {
                    base: IntcD3d12ResourceDesc {
                        d3d12_desc: &d3d_desc,
                        texture2d_array_mip_pack: 0,
                    },
                    emulated_typed_64bit_atomics: 0,
                },
                resource_flag_cpu_visible_video_memory: 1,
            };
            let mut raw_res: *mut c_void = std::ptr::null_mut();
            // SAFETY: caller holds `self.ctx` mutex; valid descriptors and `ID3D12Resource::IID`.
            let hr = unsafe {
                create_fn(
                    ctx,
                    &heap_props,
                    D3D12_HEAP_FLAG_NONE,
                    &ext_desc,
                    initial_state,
                    std::ptr::null(),
                    &ID3D12Resource::IID,
                    &mut raw_res,
                )
            };
            if hr.is_err() || raw_res.is_null() {
                return Err(windows::core::Error::from_hresult(hr));
            }
            // SAFETY: owned COM `ID3D12Resource` from `CreateCommittedResource1`.
            Ok(unsafe { ID3D12Resource::from_raw(raw_res) })
        };

        let guard = self.ctx.lock().unwrap_or_else(|e| e.into_inner());
        if guard.0.is_null() {
            return Err(windows::core::Error::from_hresult(
                windows::Win32::Foundation::E_FAIL,
            ));
        }
        let (_, free_before) = self.query_cpu_visible_vidmem_locked(guard.0);
        if free_before < aligned.saturating_add(MIN_REBAR_FREE_HEADROOM) {
            return Err(windows::core::Error::from_hresult(
                windows::Win32::Foundation::E_OUTOFMEMORY,
            ));
        }

        if let Some(&cached) = self.alloc_mode.get() {
            if cached == MODE_DISABLED {
                return Err(windows::core::Error::from_hresult(
                    windows::Win32::Foundation::E_FAIL,
                ));
            }
            if !allow_uav || cached != MODE_UPLOAD {
                return try_mode(guard.0, cached);
            }
            return try_mode(guard.0, MODE_CUSTOM_L0_WC)
                .or_else(|_| try_mode(guard.0, MODE_CUSTOM_L1_WC));
        }

        // Prefer `CUSTOM` WC L0/L1 (COMMON initial state, supports UAV + Enhanced Barriers),
        // falling back to `UPLOAD` for non-UAV write-only streams.
        let order: &[u8] = if allow_uav {
            &[MODE_CUSTOM_L0_WC, MODE_CUSTOM_L1_WC]
        } else {
            &[MODE_CUSTOM_L0_WC, MODE_CUSTOM_L1_WC, MODE_UPLOAD]
        };
        let mut last_err = windows::core::Error::from_hresult(windows::Win32::Foundation::E_FAIL);
        let mut saw_oom = false;
        for &mode in order {
            match try_mode(guard.0, mode) {
                Ok(made) => {
                    if !allow_uav {
                        let _ = self.alloc_mode.set(mode);
                    }
                    let (_, free_after) = self.query_cpu_visible_vidmem_locked(guard.0);
                    drop(guard);
                    tracing::info!(
                        mode,
                        size = aligned,
                        free_before_mib = free_before >> 20,
                        free_after_mib = free_after >> 20,
                        "Intel CPU-Visible VRAM buffer path verified"
                    );
                    return Ok(made);
                }
                Err(e) => {
                    saw_oom |= e.code() == windows::Win32::Foundation::E_OUTOFMEMORY;
                    tracing::debug!(mode, error = %e, "Intel CPU-Visible VRAM candidate mode declined");
                    last_err = e;
                }
            }
        }
        if !allow_uav && !saw_oom {
            let _ = self.alloc_mode.set(MODE_DISABLED);
            drop(guard);
            tracing::info!(error = %last_err, "Intel CPU-Visible VRAM unavailable; falling back to standard upload");
        }
        Err(last_err)
    }
}
