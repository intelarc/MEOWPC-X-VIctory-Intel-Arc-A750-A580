//! Intel XeSS Frame Generation (XeSS-FG, XeSS 3) swap chain ABI and Xe Low Latency (XeLL) ABI,
//! matching Intel XeSS SDK 3.0.2 headers (`xefg_swapchain.h`, `xefg_swapchain_d3d12.h`,
//! `xell.h`, `xell_d3d12.h`). Both DLLs (`libxess_fg.dll`, `libxell.dll`) are loaded dynamically
//! at runtime and never bundled.

#![allow(dead_code)]

use std::ffi::{c_char, c_void};

pub type Handle = *mut c_void;
pub type Xell = *mut c_void;

#[repr(C)]
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Version {
    pub major: u16,
    pub minor: u16,
    pub patch: u16,
    pub reserved: u16,
}

#[repr(C)]
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Size {
    pub x: u32,
    pub y: u32,
}

pub const USE_MAX_SUPPORTED_INTERPOLATED_FRAMES: u32 = u32::MAX;

pub const RV_UNTIL_NEXT_PRESENT: u32 = 0;
pub const RV_ONLY_NOW: u32 = 1;

pub const INIT_NONE: u32 = 0;
pub const INIT_INVERTED_DEPTH: u32 = 1 << 0;
pub const INIT_EXTERNAL_DESCRIPTOR_HEAP: u32 = 1 << 1;
pub const INIT_HIGH_RES_MV: u32 = 1 << 2;
pub const INIT_USE_NDC_VELOCITY: u32 = 1 << 3;
pub const INIT_JITTERED_MV: u32 = 1 << 4;
pub const INIT_UITEXTURE_NOT_PREMUL_ALPHA: u32 = 1 << 5;

pub const RES_HUDLESS_COLOR: u32 = 0;
pub const RES_DEPTH: u32 = 1;
pub const RES_MOTION_VECTOR: u32 = 2;
pub const RES_UI: u32 = 3;
pub const RES_BACKBUFFER: u32 = 4;

pub const UI_MODE_AUTO: u32 = 0;

#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct FrameConstants {
    pub view: [f32; 16],
    pub projection: [f32; 16],
    pub jitter_x: f32,
    pub jitter_y: f32,
    pub motion_vector_scale_x: f32,
    pub motion_vector_scale_y: f32,
    pub reset_history: u32,
    pub frame_render_time: f32,
}

#[repr(C)]
#[derive(Clone, Copy, Debug, Default)]
pub struct Properties {
    pub required_descriptor_count: u32,
    pub temp_buffer_heap_size: u64,
    pub temp_texture_heap_size: u64,
    pub constant_buffer_size: u64,
    pub max_supported_interpolations: u32,
}

#[repr(C)]
#[derive(Clone, Copy, Debug, Default)]
pub struct PresentStatus {
    pub frames_presented: u32,
    pub frame_gen_result: i32,
    pub is_frame_gen_enabled: u32,
}

#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct InitParams {
    pub application_swap_chain: *mut c_void,
    pub init_flags: u32,
    pub max_interpolated_frames: u32,
    pub creation_node_mask: u32,
    pub visible_node_mask: u32,
    pub temp_buffer_heap: *mut c_void,
    pub buffer_heap_offset: u64,
    pub temp_texture_heap: *mut c_void,
    pub texture_heap_offset: u64,
    pub pipeline_library: *mut c_void,
    pub ui_mode: u32,
}

impl InitParams {
    pub fn new(flags: u32) -> Self {
        InitParams {
            application_swap_chain: std::ptr::null_mut(),
            init_flags: flags,
            max_interpolated_frames: USE_MAX_SUPPORTED_INTERPOLATED_FRAMES,
            creation_node_mask: 1,
            visible_node_mask: 1,
            temp_buffer_heap: std::ptr::null_mut(),
            buffer_heap_offset: 0,
            temp_texture_heap: std::ptr::null_mut(),
            texture_heap_offset: 0,
            pipeline_library: std::ptr::null_mut(),
            ui_mode: UI_MODE_AUTO,
        }
    }
}

#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct ResourceData {
    pub kind: u32,
    pub validity: u32,
    pub base: Size,
    pub size: Size,
    pub resource: *mut c_void,
    pub incoming_state: u32,
}

#[repr(C)]
#[derive(Clone, Copy, Debug, Default)]
pub struct SleepParams {
    pub minimum_interval_us: u32,
    pub bits: u32,
}

pub const SLEEP_LOW_LATENCY: u32 = 1 << 0;

pub const SIMULATION_START: u32 = 0;
pub const SIMULATION_END: u32 = 1;
pub const RENDERSUBMIT_START: u32 = 2;
pub const RENDERSUBMIT_END: u32 = 3;
pub const PRESENT_START: u32 = 4;
pub const PRESENT_END: u32 = 5;
pub const INPUT_SAMPLE: u32 = 6;

pub const LOG_DEBUG: i32 = 0;
pub const LOG_INFO: i32 = 1;
pub const LOG_WARNING: i32 = 2;
pub const LOG_ERROR: i32 = 3;

const _: () = assert!(size_of::<Version>() == 8);
const _: () = assert!(size_of::<Size>() == 8);
const _: () = assert!(size_of::<FrameConstants>() == 152);
const _: () = assert!(std::mem::offset_of!(FrameConstants, jitter_x) == 128);
const _: () = assert!(std::mem::offset_of!(FrameConstants, reset_history) == 144);
const _: () = assert!(size_of::<Properties>() == 40);
const _: () = assert!(std::mem::offset_of!(Properties, max_supported_interpolations) == 32);
const _: () = assert!(size_of::<PresentStatus>() == 12);
const _: () = assert!(size_of::<InitParams>() == 72);
const _: () = assert!(std::mem::offset_of!(InitParams, temp_buffer_heap) == 24);
const _: () = assert!(std::mem::offset_of!(InitParams, pipeline_library) == 56);
const _: () = assert!(std::mem::offset_of!(InitParams, ui_mode) == 64);
const _: () = assert!(size_of::<ResourceData>() == 40);
const _: () = assert!(std::mem::offset_of!(ResourceData, resource) == 24);
const _: () = assert!(std::mem::offset_of!(ResourceData, incoming_state) == 32);
const _: () = assert!(size_of::<SleepParams>() == 8);

pub const SUCCESS: i32 = 0;
pub const WARNING_OLD_DRIVER: i32 = 2;
pub const WARNING_TOO_FEW_FRAMES: i32 = 3;
pub const WARNING_FRAMES_ID_MISMATCH: i32 = 4;
pub const WARNING_MISSING_PRESENT_STATUS: i32 = 5;
pub const WARNING_RESOURCE_SIZES_MISMATCH: i32 = 6;
pub const ERROR_UNSUPPORTED_DEVICE: i32 = -1;
pub const ERROR_UNSUPPORTED_DRIVER: i32 = -2;
pub const ERROR_UNINITIALIZED: i32 = -3;
pub const ERROR_INVALID_ARGUMENT: i32 = -4;
pub const ERROR_DEVICE_OUT_OF_MEMORY: i32 = -5;
pub const ERROR_DEVICE: i32 = -6;
pub const ERROR_NOT_IMPLEMENTED: i32 = -7;
pub const ERROR_INVALID_CONTEXT: i32 = -8;
pub const ERROR_OPERATION_IN_PROGRESS: i32 = -9;
pub const ERROR_UNSUPPORTED: i32 = -10;
pub const ERROR_CANT_LOAD_LIBRARY: i32 = -11;
pub const ERROR_MISMATCH_INPUT_RESOURCES: i32 = -12;
pub const ERROR_INCORRECT_OUTPUT_RESOURCES: i32 = -13;
pub const ERROR_INCORRECT_INPUT_RESOURCES: i32 = -14;
pub const ERROR_LATENCY_REDUCTION_UNSUPPORTED: i32 = -15;
pub const ERROR_LATENCY_REDUCTION_FUNCTION_MISSING: i32 = -16;
pub const ERROR_HRESULT_FAILURE: i32 = -17;
pub const ERROR_DXGI_INVALID_CALL: i32 = -18;
pub const ERROR_POINTER_STILL_IN_USE: i32 = -19;
pub const ERROR_INVALID_DESCRIPTOR_HEAP: i32 = -20;
pub const ERROR_WRONG_CALL_ORDER: i32 = -21;
pub const ERROR_UNKNOWN: i32 = -1000;

pub fn result_name(code: i32) -> &'static str {
    match code {
        SUCCESS => "success",
        WARNING_OLD_DRIVER => "warning: old driver",
        WARNING_TOO_FEW_FRAMES => "warning: too few frames",
        WARNING_FRAMES_ID_MISMATCH => "warning: frame ids do not match",
        WARNING_MISSING_PRESENT_STATUS => "warning: missing present status",
        WARNING_RESOURCE_SIZES_MISMATCH => "warning: resource sizes do not match",
        ERROR_UNSUPPORTED_DEVICE => "unsupported device (an SM 6.4 GPU is needed)",
        ERROR_UNSUPPORTED_DRIVER => "unsupported driver",
        ERROR_UNINITIALIZED => "uninitialized",
        ERROR_INVALID_ARGUMENT => "invalid argument",
        ERROR_DEVICE_OUT_OF_MEMORY => "out of GPU memory",
        ERROR_DEVICE => "device error",
        ERROR_NOT_IMPLEMENTED => "not implemented",
        ERROR_INVALID_CONTEXT => "invalid context",
        ERROR_OPERATION_IN_PROGRESS => "operation in progress",
        ERROR_UNSUPPORTED => "unsupported in this configuration",
        ERROR_CANT_LOAD_LIBRARY => "cannot load library",
        ERROR_MISMATCH_INPUT_RESOURCES => "input resources do not match",
        ERROR_INCORRECT_OUTPUT_RESOURCES => "incorrect output resources",
        ERROR_INCORRECT_INPUT_RESOURCES => "incorrect input resources",
        ERROR_LATENCY_REDUCTION_UNSUPPORTED => "latency reduction unsupported",
        ERROR_LATENCY_REDUCTION_FUNCTION_MISSING => "latency reduction (XeLL) missing",
        ERROR_HRESULT_FAILURE => "an HRESULT failure",
        ERROR_DXGI_INVALID_CALL => "DXGI invalid call",
        ERROR_POINTER_STILL_IN_USE => "the swap chain is still referenced",
        ERROR_INVALID_DESCRIPTOR_HEAP => "invalid descriptor heap",
        ERROR_WRONG_CALL_ORDER => "wrong call order",
        ERROR_UNKNOWN => "unknown error",
        _ => "?",
    }
}

pub fn ok(code: i32) -> bool {
    code >= 0
}

pub type FgLogCallback = unsafe extern "C" fn(message: *const c_char, level: i32, user: *mut c_void);
pub type XellLogCallback = unsafe extern "C" fn(message: *const c_char, level: i32);

pub type GetVersion = unsafe extern "C" fn(*mut Version) -> i32;
pub type TagFrameConstants = unsafe extern "C" fn(Handle, u32, *const FrameConstants) -> i32;
pub type SetEnabled = unsafe extern "C" fn(Handle, u32) -> i32;
pub type SetPresentId = unsafe extern "C" fn(Handle, u32) -> i32;
pub type GetLastPresentStatus = unsafe extern "C" fn(Handle, *mut PresentStatus) -> i32;
pub type SetLoggingCallback = unsafe extern "C" fn(Handle, i32, FgLogCallback, *mut c_void) -> i32;
pub type Destroy = unsafe extern "C" fn(Handle) -> i32;
pub type SetLatencyReduction = unsafe extern "C" fn(Handle, Xell) -> i32;
pub type SetNumInterpolatedFrames = unsafe extern "C" fn(Handle, u32) -> i32;
pub type D3d12CreateContext = unsafe extern "C" fn(device: *mut c_void, *mut Handle) -> i32;
pub type D3d12InitFromSwapChainDesc = unsafe extern "C" fn(
    Handle,
    hwnd: *mut c_void,
    desc: *const c_void,
    fullscreen: *const c_void,
    queue: *mut c_void,
    factory: *mut c_void,
    *const InitParams,
) -> i32;
pub type D3d12GetSwapChainPtr = unsafe extern "C" fn(Handle, riid: *const windows::core::GUID, *mut *mut c_void) -> i32;
pub type D3d12TagFrameResource = unsafe extern "C" fn(Handle, list: *mut c_void, u32, *const ResourceData) -> i32;
pub type D3d12GetInitializationParameters = unsafe extern "C" fn(Handle, *mut InitParams) -> i32;

pub type XellGetVersion = unsafe extern "C" fn(*mut Version) -> i32;
pub type XellD3d12CreateContext = unsafe extern "C" fn(device: *mut c_void, *mut Xell) -> i32;
pub type XellSetSleepMode = unsafe extern "C" fn(Xell, *const SleepParams) -> i32;
pub type XellSleep = unsafe extern "C" fn(Xell, u32) -> i32;
pub type XellAddMarkerData = unsafe extern "C" fn(Xell, u32, u32) -> i32;
pub type XellSetLoggingCallback = unsafe extern "C" fn(Xell, i32, XellLogCallback) -> i32;

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn warnings_count_as_done_and_errors_do_not() {
        assert!(ok(SUCCESS) && ok(WARNING_RESOURCE_SIZES_MISMATCH));
        assert!(!ok(ERROR_LATENCY_REDUCTION_FUNCTION_MISSING) && !ok(ERROR_UNKNOWN));
        assert_eq!(result_name(ERROR_POINTER_STILL_IN_USE), "the swap chain is still referenced");
    }

    #[test]
    fn init_asks_for_the_most_interpolated_frames_the_card_takes() {
        let init = InitParams::new(INIT_INVERTED_DEPTH);
        assert_eq!(init.max_interpolated_frames, u32::MAX);
        assert_eq!((init.init_flags, init.ui_mode), (INIT_INVERTED_DEPTH, UI_MODE_AUTO));
    }
}
