//! Intel Xe Low Latency (XeLL) runtime (`libxell.dll`), called as fallback from `crate::reflex`
//! when NVIDIA Reflex is not present.

use std::sync::atomic::{AtomicU32, Ordering::Relaxed};
use std::sync::{Mutex, OnceLock};

use windows::core::Interface;

use super::abi::{
    XELL_RESULT_SUCCESS, XeLLLib, XellContextHandle, XellFrameReport, XellLatencyMarkerType,
    XellResult, XellSleepParams, load_xell,
};

struct XeLLRuntime {
    lib: &'static XeLLLib,
    ctx: XellContextHandle,
    sleep_mode_result: XellResult,
    sim_frame: u32,
    render_frame: u32,
    sim_open: bool,
    submit_open: bool,
}

// SAFETY: guarded exclusively by `Mutex<XeLLRuntime>`.
unsafe impl Send for XeLLRuntime {}

impl Drop for XeLLRuntime {
    fn drop(&mut self) {
        if !self.ctx.is_null() {
            // SAFETY: live XeLL context handle.
            let _ = unsafe { (self.lib.destroy_context)(self.ctx) };
            self.ctx = std::ptr::null_mut();
        }
    }
}

static RUNTIME: OnceLock<Option<Mutex<XeLLRuntime>>> = OnceLock::new();
static NEXT_FRAME: AtomicU32 = AtomicU32::new(1);

fn configured_min_interval_us() -> u32 {
    static US: OnceLock<u32> = OnceLock::new();
    *US.get_or_init(|| {
        std::env::var("LARP_XESS_FPS_CAP")
            .ok()
            .and_then(|v| v.trim().parse::<f64>().ok())
            .filter(|fps| (10.0..=1000.0).contains(fps))
            .map_or(0, |fps| (1_000_000.0 / fps).round() as u32)
    })
}

fn runtime() -> Option<&'static Mutex<XeLLRuntime>> {
    if !super::xell_enabled() || super::fg::will_own_xell() {
        return None;
    }
    RUNTIME
        .get_or_init(|| {
            let lib = load_xell()?;
            let host = crate::host::host()?;
            let mut ctx: XellContextHandle = std::ptr::null_mut();
            // SAFETY: live ID3D12Device pointer and valid output handle.
            let res = unsafe { (lib.d3d12_create_context)(host.device.as_raw(), &mut ctx) };
            if res != XELL_RESULT_SUCCESS || ctx.is_null() {
                tracing::warn!(result = res, "xell: xellD3D12CreateContext failed");
                return None;
            }
            let min_interval_us = configured_min_interval_us();
            let params = XellSleepParams::new(min_interval_us, true);
            // SAFETY: live XeLL context and valid sleep params.
            let sleep_mode_result = unsafe { (lib.set_sleep_mode)(ctx, &params) };
            if sleep_mode_result == XELL_RESULT_SUCCESS {
                tracing::info!(min_interval_us, "xell: Intel Xe Low Latency sleep mode enabled");
            } else {
                tracing::warn!(
                    result = sleep_mode_result,
                    "xell: xellSetSleepMode refused; latency markers remain active"
                );
            }
            Some(Mutex::new(XeLLRuntime {
                lib,
                ctx,
                sleep_mode_result,
                sim_frame: 0,
                render_frame: 0,
                sim_open: false,
                submit_open: false,
            }))
        })
        .as_ref()
}

pub(crate) fn on_tick_begin() {
    let Some(lock) = runtime() else { return };
    let frame_id = NEXT_FRAME.fetch_add(1, Relaxed).max(1);
    let mut rt = lock.lock().unwrap_or_else(|e| e.into_inner());
    let should_sleep = rt.sleep_mode_result == XELL_RESULT_SUCCESS;
    if rt.sim_open && rt.sim_frame != 0 {
        // SAFETY: live XeLL context.
        unsafe {
            let _ = (rt.lib.add_marker_data)(
                rt.ctx,
                rt.sim_frame,
                XellLatencyMarkerType::SimulationEnd as u32,
            );
        }
        rt.sim_open = false;
    }
    let (ctx, lib) = (rt.ctx, rt.lib);
    rt.sim_frame = frame_id;
    drop(rt);
    // SAFETY: live XeLL context; lock dropped across sleep.
    unsafe {
        if should_sleep {
            let _ = (lib.sleep)(ctx, frame_id);
        }
        let _ = (lib.add_marker_data)(ctx, frame_id, XellLatencyMarkerType::SimulationStart as u32);
        let _ = (lib.add_marker_data)(ctx, frame_id, XellLatencyMarkerType::InputSample as u32);
    }
    let mut rt = lock.lock().unwrap_or_else(|e| e.into_inner());
    if rt.sim_frame == frame_id {
        rt.sim_open = true;
    }
}

pub(crate) fn on_tick_end() {
    let Some(lock) = runtime() else { return };
    let mut rt = lock.lock().unwrap_or_else(|e| e.into_inner());
    if rt.sim_open && rt.sim_frame != 0 {
        // SAFETY: live XeLL context.
        unsafe {
            let _ = (rt.lib.add_marker_data)(
                rt.ctx,
                rt.sim_frame,
                XellLatencyMarkerType::SimulationEnd as u32,
            );
        }
        rt.sim_open = false;
    }
}

pub(crate) fn on_submit_begin() {
    let Some(lock) = runtime() else { return };
    let mut rt = lock.lock().unwrap_or_else(|e| e.into_inner());
    if rt.submit_open {
        return;
    }
    let fid = if rt.sim_frame != 0 {
        rt.sim_frame
    } else {
        NEXT_FRAME.load(Relaxed).max(1)
    };
    rt.render_frame = fid;
    // SAFETY: live XeLL context.
    unsafe {
        if rt.sim_open && rt.sim_frame == fid {
            let _ = (rt.lib.add_marker_data)(
                rt.ctx,
                fid,
                XellLatencyMarkerType::SimulationEnd as u32,
            );
            rt.sim_open = false;
        }
        let _ = (rt.lib.add_marker_data)(
            rt.ctx,
            fid,
            XellLatencyMarkerType::RenderSubmitStart as u32,
        );
    }
    rt.submit_open = true;
}

pub(crate) fn on_present_begin() -> u32 {
    let Some(lock) = runtime() else { return 0 };
    let mut rt = lock.lock().unwrap_or_else(|e| e.into_inner());
    let fid = if rt.render_frame != 0 {
        rt.render_frame
    } else if rt.sim_frame != 0 {
        rt.sim_frame
    } else {
        NEXT_FRAME.fetch_add(1, Relaxed).max(1)
    };
    rt.render_frame = fid;
    // SAFETY: live XeLL context.
    unsafe {
        if rt.sim_open && rt.sim_frame == fid {
            let _ = (rt.lib.add_marker_data)(
                rt.ctx,
                fid,
                XellLatencyMarkerType::SimulationEnd as u32,
            );
            rt.sim_open = false;
        }
        if rt.submit_open {
            let _ = (rt.lib.add_marker_data)(
                rt.ctx,
                fid,
                XellLatencyMarkerType::RenderSubmitEnd as u32,
            );
            rt.submit_open = false;
        }
        let _ = (rt.lib.add_marker_data)(rt.ctx, fid, XellLatencyMarkerType::PresentStart as u32);
    }
    fid
}

pub(crate) fn on_present_end(frame: u32) {
    if frame == 0 {
        return;
    }
    let Some(lock) = runtime() else { return };
    let mut rt = lock.lock().unwrap_or_else(|e| e.into_inner());
    // SAFETY: live XeLL context.
    unsafe {
        let _ = (rt.lib.add_marker_data)(rt.ctx, frame, XellLatencyMarkerType::PresentEnd as u32);
    }
    if rt.render_frame == frame {
        rt.render_frame = 0;
    }
}

pub(crate) fn log_telemetry() {
    let Some(lock) = RUNTIME.get().and_then(Option::as_ref) else {
        return;
    };
    let rt = lock.lock().unwrap_or_else(|e| e.into_inner());
    let Some(get_reports) = rt.lib.get_frames_reports else {
        return;
    };
    let mut reports = [XellFrameReport::default(); 64];
    // SAFETY: live context and 64-element output buffer per `xell.h`.
    if unsafe { get_reports(rt.ctx, reports.as_mut_ptr()) } != XELL_RESULT_SUCCESS {
        return;
    }
    let (mut sim_ns, mut sub_ns, mut pres_ns, mut total_ns, mut count) = (0u64, 0u64, 0u64, 0u64, 0u64);
    for r in &reports {
        if r.frame_id == 0 || r.sim_start_ts == 0 || r.present_end_ts <= r.sim_start_ts {
            continue;
        }
        sim_ns = sim_ns.saturating_add(r.sim_end_ts.saturating_sub(r.sim_start_ts));
        sub_ns = sub_ns.saturating_add(r.render_submit_end_ts.saturating_sub(r.render_submit_start_ts));
        pres_ns = pres_ns.saturating_add(r.present_end_ts.saturating_sub(r.present_start_ts));
        total_ns = total_ns.saturating_add(r.present_end_ts.saturating_sub(r.sim_start_ts));
        count += 1;
    }
    if count > 0 {
        let n = count as f64;
        tracing::info!(
            "xell latency ({count} frames): sim {:.2} ms, render_submit {:.2} ms, present {:.2} ms, total {:.2} ms",
            sim_ns as f64 / 1e6 / n,
            sub_ns as f64 / 1e6 / n,
            pres_ns as f64 / 1e6 / n,
            total_ns as f64 / 1e6 / n,
        );
    }
}
