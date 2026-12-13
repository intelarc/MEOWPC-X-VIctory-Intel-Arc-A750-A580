//! The title's first-person view (`larp_game::hooks::FirstPerson`) and
//! first-person field of view overrides (`first_person_fov` /
//! `first_person_vehicle_fov`).
//!
//! [`install_view_state`] hooks `view_state::Update` (`title+0x42240E0`) right
//! before the native 1P toggle check to drive one-shot transitions through the
//! title's own `SetViewMode` and distance-preset helpers, unlocks and registers
//! the title's native 1P/3P prompt (`0x5596a781`), and suppresses redundant 1P
//! transition blinks queued by camera sub-states while already in first-person
//! view.
//!
//! When a horizontal FOV override is set, an entry/return hook on the
//! first-person camera's finalize routine ([`install_fov`]) replaces the
//! vertical FOV written at `cam + vfov_at` while preserving ADS zoom and sprint
//! FOV scaling proportionally against the title's unzoomed hipfire vertical FOV.

use std::cell::RefCell;
use std::sync::OnceLock;
use std::sync::atomic::{AtomicBool, AtomicU8, AtomicU32, AtomicUsize, Ordering};

/// View contexts (`larp_game::hooks::FirstPerson::view_context`): 0 on foot, 1 to 4 by vehicle class.
const CONTEXTS: usize = 5;

use larp_game::hooks::{FirstPerson as FirstPersonHooks, ViewStateLayout};
use larp_loader::callhook::{self, Regs};

const THIRD_PERSON: u32 = 0;
const FIRST_PERSON: u32 = 2;
const MIN_HFOV_DEG: f32 = 70.0;
const MAX_HFOV_DEG: f32 = 120.0;
const VEH_FOV_FOLLOW: f32 = -1.0;

/// Override mode for first-person FOV inside vehicles.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum VehicleFov {
    /// Follow the main `first_person_fov` setting.
    Follow,
    /// Leave the title's own vehicle FOV unchanged.
    Title,
    /// Use an explicit 16:9 horizontal FOV override (`70..=120`).
    Fixed(f32),
}

const DEFAULT_TP_DIST: u32 = 2;
const NATIVE_FP_PROMPT_HASH: u32 = 0x5596_A781;
const FP_BLINK_LAYER: u32 = 0x11;
// Build 1.0.2.1 prompt-manager fired list offsets (`title+0x42242BA`).
const PROMPT_FIRED_COUNT_AT: usize = 0xE94;
const PROMPT_FIRED_LIST_AT: usize = 0xE98;
// Build 1.0.2.1 `camGameplayDirector` and metadata offsets (`title+0x420F3E0`).
const GP_META_AT: usize = 0x270;
const GP_META_FP_BLINK_AT: usize = 0x190;
const GP_FP_ACTIVE_AT: usize = 0xBEC;
const GP_SWITCHED_TO_TP_AT: usize = 0xBF1;
const GP_SWITCHED_TO_FP_AT: usize = 0xBF2;

const SYNC_NONE: u8 = 0;
const SYNC_OFF: u8 = 1;
const SYNC_ON: u8 = 2;

struct ViewStateRuntime {
    layout: ViewStateLayout,
    after_stub: usize,
    set_view_mode: usize,
    get_pref_dist: usize,
    apply_dist_mode: usize,
    update_presets: usize,
    register_prompt: usize,
    prompt_fired: usize,
    prompt_mgr: usize,
    dominant_director: usize,
    gameplay_director: usize,
    view_context: usize,
}

static ON: AtomicBool = AtomicBool::new(false);
static APPLIED: AtomicBool = AtomicBool::new(false);
/// Pending native-prompt toggle for `settings::menu` (`SYNC_NONE`, `SYNC_OFF`, `SYNC_ON`).
static NATIVE_SYNC: AtomicU8 = AtomicU8::new(SYNC_NONE);
static VS_RT: OnceLock<ViewStateRuntime> = OnceLock::new();

/// Target 1P horizontal FOV in 16:9-equivalent degrees (`0.0` keeps the title's own FOV).
static TARGET_HFOV_BITS: AtomicU32 = AtomicU32::new(0.0f32.to_bits());
/// Target 1P vehicle horizontal FOV (`-1.0` follows `TARGET_HFOV_BITS`, `0.0` keeps title FOV).
static TARGET_VEH_HFOV_BITS: AtomicU32 = AtomicU32::new(VEH_FOV_FOLLOW.to_bits());
/// Observed unzoomed hipfire vertical FOV on foot (`0.0` until sampled).
static HIPFIRE_VFOV_FOOT_BITS: AtomicU32 = AtomicU32::new(0.0f32.to_bits());
/// Observed unzoomed hipfire vertical FOV inside a vehicle (`0.0` until sampled).
static HIPFIRE_VFOV_VEH_BITS: AtomicU32 = AtomicU32::new(0.0f32.to_bits());

static FP_AFTER: AtomicUsize = AtomicUsize::new(0);
static FP_VFOV_AT: AtomicUsize = AtomicUsize::new(0);
static FP_FOV_MULT_AT: AtomicUsize = AtomicUsize::new(0);
static FP_ZOOM_X_AT: AtomicUsize = AtomicUsize::new(0);

thread_local! {
    static FP_CALLS: RefCell<Vec<(u64, u64)>> = const { RefCell::new(Vec::new()) };
    static VS_CALLS: RefCell<Vec<(u64, u64)>> = const { RefCell::new(Vec::new()) };
}

/// Sets the first-person view switch (`crate::settings`).
pub fn set(on: bool) {
    NATIVE_SYNC.store(SYNC_NONE, Ordering::Release);
    ON.store(on, Ordering::Release);
}

pub fn on() -> bool {
    ON.load(Ordering::Acquire)
}

/// larp-on-arc: the pad's View button (camera-cycle prompt B) steps into first
/// person past the farthest third-person distance, and back to the nearest
/// from first person, as the previous game's view cycle does (`fp_view_cycle`).
static VIEW_CYCLE: AtomicBool = AtomicBool::new(true);
/// larp-on-arc: first or third person kept per view context, as the title keeps
/// its third-person distance per context (`fp_per_context`): third person on
/// foot and first person in a car each come back when that context does.
static PER_CONTEXT: AtomicBool = AtomicBool::new(true);
/// Per view context: [`KNOWN`] once seen, [`IN_FP`] when first person was its view.
static BY_CONTEXT: [AtomicU8; CONTEXTS] = [const { AtomicU8::new(0) }; CONTEXTS];
const KNOWN: u8 = 1;
const IN_FP: u8 = 2;
/// The view context of the last tick (`u32::MAX` before the first).
static LAST_CONTEXT: AtomicU32 = AtomicU32::new(u32::MAX);

/// See [`VIEW_CYCLE`].
pub fn set_view_cycle(on: bool) {
    VIEW_CYCLE.store(on, Ordering::Relaxed);
}

pub fn view_cycle() -> bool {
    VIEW_CYCLE.load(Ordering::Relaxed)
}

/// See [`PER_CONTEXT`]. Turned on again, each context starts from the view it has then.
pub fn set_per_context(on: bool) {
    if on && !PER_CONTEXT.load(Ordering::Relaxed) {
        BY_CONTEXT.iter().for_each(|c| c.store(0, Ordering::Relaxed));
    }
    PER_CONTEXT.store(on, Ordering::Relaxed);
}

pub fn per_context() -> bool {
    PER_CONTEXT.load(Ordering::Relaxed)
}

/// Sets the target first-person horizontal FOV in 16:9-equivalent degrees (`None` restores title default).
pub fn set_fov(hfov_deg: Option<f32>) {
    let bits = hfov_deg
        .filter(|v| v.is_finite() && (MIN_HFOV_DEG..=MAX_HFOV_DEG).contains(v))
        .unwrap_or(0.0)
        .to_bits();
    TARGET_HFOV_BITS.store(bits, Ordering::Release);
}

/// Returns the active main first-person horizontal FOV override, or `None` when using the title default.
pub fn fov() -> Option<f32> {
    let v = f32::from_bits(TARGET_HFOV_BITS.load(Ordering::Acquire));
    (MIN_HFOV_DEG..=MAX_HFOV_DEG).contains(&v).then_some(v)
}

/// Sets the vehicle first-person horizontal FOV override (`VehicleFov::Follow` tracks `first_person_fov`).
pub fn set_vehicle_fov(mode: VehicleFov) {
    let raw = match mode {
        VehicleFov::Follow => VEH_FOV_FOLLOW,
        VehicleFov::Title => 0.0,
        VehicleFov::Fixed(v) if v.is_finite() && (MIN_HFOV_DEG..=MAX_HFOV_DEG).contains(&v) => v,
        VehicleFov::Fixed(_) => VEH_FOV_FOLLOW,
    };
    TARGET_VEH_HFOV_BITS.store(raw.to_bits(), Ordering::Release);
}

/// Returns the active vehicle first-person FOV mode.
pub fn vehicle_fov() -> VehicleFov {
    let v = f32::from_bits(TARGET_VEH_HFOV_BITS.load(Ordering::Acquire));
    if v < 0.0 {
        VehicleFov::Follow
    } else if (MIN_HFOV_DEG..=MAX_HFOV_DEG).contains(&v) {
        VehicleFov::Fixed(v)
    } else {
        VehicleFov::Title
    }
}

/// Resolves the target horizontal FOV for the current on-foot or in-vehicle camera.
fn resolve_target_fov(in_vehicle: bool, foot: Option<f32>, vehicle: VehicleFov) -> Option<f32> {
    if !in_vehicle {
        return foot;
    }
    match vehicle {
        VehicleFov::Follow => foot,
        VehicleFov::Title => None,
        VehicleFov::Fixed(v) => Some(v),
    }
}

fn any_fov_override() -> bool {
    fov().is_some() || matches!(vehicle_fov(), VehicleFov::Fixed(_))
}

/// Converts a 16:9 horizontal FOV in degrees into vertical FOV in degrees (Hor+).
fn hfov_16_9_to_vfov(hfov_deg: f32) -> f32 {
    let half_h = (hfov_deg * 0.5).to_radians();
    let tan_v = half_h.tan() * (9.0 / 16.0);
    (2.0 * tan_v.atan()).to_degrees()
}

/// Scales a vertical FOV by multiplying `tan(vfov / 2)` by `scale`.
fn scale_vfov(vfov_deg: f32, scale: f32) -> f32 {
    let half = (vfov_deg * 0.5).to_radians();
    let scaled = (half.tan() * scale).atan() * 2.0;
    scaled.to_degrees().clamp(1.0, 145.0)
}

/// Computes the replacement first-person vertical FOV, preserving ADS zoom and sprint FOV kicks proportionally.
fn compute_fp_vfov(orig_vfov: f32, hipfire_vfov: f32, target_hfov: Option<f32>) -> f32 {
    let Some(hfov) = target_hfov else {
        return orig_vfov;
    };
    let target_vfov = hfov_16_9_to_vfov(hfov);
    let hip = if hipfire_vfov > 10.0 { hipfire_vfov } else { orig_vfov };
    let orig_tan = (orig_vfov.clamp(1.0, 130.0) * 0.5).to_radians().tan();
    let hip_tan = (hip.clamp(20.0, 110.0) * 0.5).to_radians().tan();
    // Preserves both scope zoom-in (down to 16x) and sprint/speed FOV kicks (up to +35%).
    let tan_scale = (orig_tan / hip_tan.max(1e-4)).clamp(1.0 / 16.0, 1.35);
    scale_vfov(target_vfov, tan_scale)
}

/// Consumes a pending toggle triggered by the title's native 1P/3P prompt so
/// `settings::menu` can keep its displayed row and F7 toggle aligned without
/// rewriting `settings.ini`.
pub(crate) fn take_native_sync() -> Option<bool> {
    match NATIVE_SYNC.swap(SYNC_NONE, Ordering::AcqRel) {
        SYNC_OFF => Some(false),
        SYNC_ON => Some(true),
        _ => None,
    }
}

fn ptr_ok(addr: u64) -> bool {
    addr >= 0x10000 && addr < 0x0000_7FFF_FFFF_0000
}

unsafe extern "C" fn fp_finalize_entered(regs: *mut Regs) {
    // SAFETY: `callhook` saved volatile registers and the stack return slot.
    let regs = unsafe { &mut *regs };
    if !any_fov_override() || !ptr_ok(regs.rcx) {
        return;
    }
    FP_CALLS.with(|c| c.borrow_mut().push((regs.ret, regs.rcx)));
    regs.ret = FP_AFTER.load(Ordering::Acquire) as u64;
}

unsafe extern "C" fn fp_finalize_returned(_rax: u64, slot: *mut u64) {
    let Some((ret, cam)) = FP_CALLS.with(|c| c.borrow_mut().pop()) else {
        std::process::abort();
    };
    // SAFETY: `after_stub` stack return slot.
    unsafe { *slot = ret };

    let in_vehicle = crate::vehicle::seat() != crate::vehicle::Seat::None;
    let Some(target) = resolve_target_fov(in_vehicle, fov(), vehicle_fov()) else {
        return;
    };
    let hip_slot = if in_vehicle { &HIPFIRE_VFOV_VEH_BITS } else { &HIPFIRE_VFOV_FOOT_BITS };
    let vfov_at = FP_VFOV_AT.load(Ordering::Acquire);
    let fov_mult_at = FP_FOV_MULT_AT.load(Ordering::Acquire);
    let zoom_x_at = FP_ZOOM_X_AT.load(Ordering::Acquire);
    // SAFETY: `cam` is the live first-person camera whose finalize just wrote `cam + vfov_at`.
    unsafe {
        let p = cam as *mut u8;
        let field = p.add(vfov_at).cast::<f32>();
        let orig_vfov = field.read_unaligned();
        if !orig_vfov.is_finite() || !(1.0..=130.0).contains(&orig_vfov) {
            return;
        }
        let mult_f = p.add(fov_mult_at).cast::<f32>().read_unaligned();
        let zoom_x = p.add(zoom_x_at).cast::<f32>().read_unaligned();
        if mult_f.is_finite()
            && (mult_f - 1.0).abs() < 0.03
            && (!zoom_x.is_finite() || zoom_x >= 0.96)
            && orig_vfov >= 35.0
        {
            hip_slot.store(orig_vfov.clamp(35.0, 95.0).to_bits(), Ordering::Relaxed);
        }
        let hip = f32::from_bits(hip_slot.load(Ordering::Relaxed));
        field.write_unaligned(compute_fp_vfov(orig_vfov, hip, Some(target)));
    }
}

/// Installs the first-person FOV finalize hook on the mapped title image at `base`.
///
/// # Safety
/// `base` is the mapped title image and no title thread runs yet.
pub unsafe fn install_fov(
    base: usize,
    rva: usize,
    entry: &[u8],
    vfov_at: usize,
    fov_mult_at: usize,
    zoom_x_at: usize,
) {
    let Ok(stub) = callhook::after_stub(fp_finalize_returned) else {
        tracing::warn!("first-person FOV: failed to allocate return stub");
        return;
    };
    FP_VFOV_AT.store(vfov_at, Ordering::Release);
    FP_FOV_MULT_AT.store(fov_mult_at, Ordering::Release);
    FP_ZOOM_X_AT.store(zoom_x_at, Ordering::Release);
    FP_AFTER.store(stub, Ordering::Release);
    // SAFETY: caller guarantees mapped image before title threads start; `hook_entry` validates `entry`.
    match unsafe { callhook::hook_entry(base + rva, entry, fp_finalize_entered) } {
        Ok(()) => tracing::debug!(rva = format_args!("{rva:#x}"), "hook: first-person FOV finalize installed"),
        Err(e) => tracing::warn!(error = %e, rva = format_args!("{rva:#x}"), "first-person FOV: hook failed"),
    }
}

struct ViewStateOps {
    set_view_mode: unsafe fn(*mut u8, u32),
    get_pref_dist: unsafe fn(*mut u8) -> u32,
    apply_dist_mode: unsafe fn(*mut u8, u32, u32),
    update_presets: unsafe fn(*mut u8),
    is_gameplay_dominant: fn() -> bool,
    native_fp_pressed: fn() -> bool,
    /// The camera-cycle prompt the pad's View button fires (`CYCLE_PROMPT_B`).
    view_pressed: fn() -> bool,
    /// `view_context()`, clamped below [`CONTEXTS`].
    view_context: fn() -> u32,
}

fn title_native_fp_pressed() -> bool {
    title_prompt_fired(NATIVE_FP_PROMPT_HASH)
}

fn title_view_pressed() -> bool {
    title_prompt_fired(CYCLE_PROMPT_B)
}

fn title_view_context() -> u32 {
    let Some(rt) = VS_RT.get() else {
        return 0;
    };
    // SAFETY: `view_context()` takes no arguments and reads the player's ped, on
    // the update thread this runs on (`title+0xD47B40`).
    let context = unsafe { std::mem::transmute::<usize, extern "C" fn() -> u32>(rt.view_context)() };
    context.min(CONTEXTS as u32 - 1)
}

/// Whether the prompt `hash` fired this tick (`PromptFired`, `title+0x14C9A0`,
/// over the prompt manager's fired list).
fn title_prompt_fired(hash: u32) -> bool {
    let Some(rt) = VS_RT.get() else {
        return false;
    };
    // SAFETY: mapped prompt manager global (`+0xE94` count, `+0xE98` array) and `title+0x14C9A0`.
    unsafe {
        let mgr = (rt.prompt_mgr as *const u64).read_unaligned();
        if !ptr_ok(mgr) {
            return false;
        }
        let count = (mgr as *const u8).add(PROMPT_FIRED_COUNT_AT).cast::<u32>().read_unaligned();
        let list = (mgr as *const u8).add(PROMPT_FIRED_LIST_AT).cast::<u64>().read_unaligned();
        if count == 0 || !ptr_ok(list) {
            return false;
        }
        let f = std::mem::transmute::<usize, extern "C" fn(u32, u64, u32) -> u8>(rt.prompt_fired);
        f(count, list, hash) != 0
    }
}

fn title_is_gameplay_dominant() -> bool {
    let Some(rt) = VS_RT.get() else {
        return false;
    };
    // SAFETY: mapped title globals (`ms_DominantRenderedDirector`, `ms_GameplayDirector`).
    unsafe {
        let dom = (rt.dominant_director as *const u64).read_unaligned();
        let gp = (rt.gameplay_director as *const u64).read_unaligned();
        gp != 0 && dom == gp
    }
}

/// Returns whether a camera-behavior AnimPostFX start is a redundant 1P transition
/// blink fired while the gameplay camera is already settled in first-person view.
fn should_suppress_cam_blink(
    layer: u32,
    fx_hash: u32,
    fp_blink_hash: u32,
    gameplay_dominant: bool,
    gp_fp_active: bool,
    gp_switched_to_tp: bool,
    gp_switched_to_fp: bool,
) -> bool {
    layer == FP_BLINK_LAYER
        && fp_blink_hash != 0
        && fx_hash == fp_blink_hash
        && gameplay_dominant
        && gp_fp_active
        && !gp_switched_to_tp
        && !gp_switched_to_fp
}

unsafe extern "C" fn cam_postfx_start_entered(regs: *mut Regs) {
    // SAFETY: `callhook` saved volatile registers; `rcx` is effect hash, `rdx` is layer.
    let regs = unsafe { &mut *regs };
    let layer = regs.rdx as u32;
    if layer != FP_BLINK_LAYER {
        return;
    }
    let Some(rt) = VS_RT.get() else {
        return;
    };
    // SAFETY: mapped gameplay director global and its metadata pointer (`title+0x420F3E0`).
    let suppress = unsafe {
        let gp = (rt.gameplay_director as *const u64).read_unaligned();
        if !ptr_ok(gp) {
            return;
        }
        let p = gp as *const u8;
        let meta = p.add(GP_META_AT).cast::<u64>().read_unaligned();
        if !ptr_ok(meta) {
            return;
        }
        let fp_blink_hash = (meta as *const u8).add(GP_META_FP_BLINK_AT).cast::<u32>().read_unaligned();
        should_suppress_cam_blink(
            layer,
            regs.rcx as u32,
            fp_blink_hash,
            title_is_gameplay_dominant(),
            p.add(GP_FP_ACTIVE_AT).read() != 0,
            p.add(GP_SWITCHED_TO_TP_AT).read() != 0,
            p.add(GP_SWITCHED_TO_FP_AT).read() != 0,
        )
    };
    if suppress {
        // `title+0xB2CB00` returns immediately without locking when `hash == 0`.
        regs.rcx = 0;
    }
}

unsafe fn title_set_view_mode(vs: *mut u8, mode: u32) {
    if let Some(rt) = VS_RT.get() {
        // SAFETY: `rt.set_view_mode` is `SetViewMode(view_state *, u32)` on the update thread.
        unsafe { std::mem::transmute::<usize, extern "C" fn(*mut u8, u32)>(rt.set_view_mode)(vs, mode) };
    }
}

unsafe fn title_get_pref_dist(vs: *mut u8) -> u32 {
    if let Some(rt) = VS_RT.get() {
        // SAFETY: `rt.get_pref_dist` is `GetPreferredDistance(view_state *) -> u32` on the update thread.
        unsafe { std::mem::transmute::<usize, extern "C" fn(*mut u8) -> u32>(rt.get_pref_dist)(vs) }
    } else {
        DEFAULT_TP_DIST
    }
}

unsafe fn title_apply_dist_mode(vs: *mut u8, dist: u32, fallback_ac: u32) {
    if let Some(rt) = VS_RT.get() {
        // SAFETY: `rt.apply_dist_mode` is `ApplyDistanceMode(view_state *, u32, u32)` on the update thread.
        unsafe { std::mem::transmute::<usize, extern "C" fn(*mut u8, u32, u32)>(rt.apply_dist_mode)(vs, dist, fallback_ac) };
    }
}

unsafe fn title_update_presets(vs: *mut u8) {
    if let Some(rt) = VS_RT.get() {
        // SAFETY: `rt.update_presets` is `UpdatePresets(view_state *)` on the update thread.
        unsafe { std::mem::transmute::<usize, extern "C" fn(*mut u8)>(rt.update_presets)(vs) };
    }
}

/// Applies one-shot native first-person transitions inside `view_state::Update`
/// right where the title's own 1P toggle input runs (after preset restore and
/// `title+0x20B9640`, before override apply and suppression handling).
///
/// # Safety
/// `vs` is the live view-state object matching `layout` on the update thread.
unsafe fn step_view_state(vs: *mut u8, layout: &ViewStateLayout, ops: &ViewStateOps) {
    let context = (ops.view_context)().min(CONTEXTS as u32 - 1);
    let last = LAST_CONTEXT.swap(context, Ordering::Relaxed);
    // A new context (into or out of a vehicle) brings back the view it had last.
    if PER_CONTEXT.load(Ordering::Relaxed) && last != context {
        let kept = BY_CONTEXT[context as usize].load(Ordering::Relaxed);
        let want = kept & IN_FP != 0;
        if kept & KNOWN != 0 && want != on() {
            ON.store(want, Ordering::Release);
            NATIVE_SYNC.store(if want { SYNC_ON } else { SYNC_OFF }, Ordering::Release);
        }
    }
    // SAFETY: as this function's.
    unsafe { step_view_state_in(vs, layout, ops, context) };
    // Whatever changed the view this tick (F7, the menu, D-pad Down + Y, View) is this context's now.
    BY_CONTEXT[context as usize].store(KNOWN | if on() { IN_FP } else { 0 }, Ordering::Relaxed);
}

/// [`step_view_state`] in one view context.
///
/// # Safety
/// As [`step_view_state`].
unsafe fn step_view_state_in(vs: *mut u8, layout: &ViewStateLayout, ops: &ViewStateOps, context: u32) {
    // SAFETY: caller guarantees `vs` is a valid live view-state matching `layout`.
    unsafe {
        let mode_ptr = vs.add(layout.mode_at).cast::<u32>();
        let override_target = vs.add(layout.override_target_at).cast::<i32>().read_unaligned();
        let suppress_frame = vs.add(layout.suppress_frame_at).read();
        let suspended_fp_ptr = vs.add(layout.suspended_fp_at);
        let override_active = vs.add(layout.override_active_at).read();
        let pref_tp_ptr = vs.add(layout.pref_tp_at);
        let ped_forbids_fp = vs.add(layout.ped_forbids_fp_at).read();
        let user_toggled_ptr = vs.add(layout.user_toggled_at);
        let use_pref_dist = vs.add(layout.use_pref_dist_at).read();
        let director_override = vs.add(layout.director_override_at).read();

        let ext_suppress = {
            let owner = vs.add(layout.suppress_owner_at).cast::<u64>().read_unaligned();
            let flag_ptr = vs.add(layout.suppress_flag_ptr_at).cast::<u64>().read_unaligned();
            owner != 0 && ptr_ok(flag_ptr) && (flag_ptr as *const u8).read_unaligned() != 0
        };

        let mode = mode_ptr.read_unaligned();
        let suspended_fp = suspended_fp_ptr.read();
        let gameplay_dominant = (ops.is_gameplay_dominant)();

        let blocked_for_entry = suppress_frame != 0
            || ped_forbids_fp != 0
            || (override_active != 0 && override_target == THIRD_PERSON as i32);
        let suppressed = blocked_for_entry || suspended_fp != 0 || director_override != 0 || ext_suppress;

        // Mirror `view_state::Update`'s native prompt guards before syncing option state,
        // then let the title's own prompt handler apply the toggle right below.
        if (ops.native_fp_pressed)() {
            if director_override == 0 {
                if mode == THIRD_PERSON {
                    if !blocked_for_entry {
                        ON.store(true, Ordering::Release);
                        APPLIED.store(true, Ordering::Relaxed);
                        NATIVE_SYNC.store(SYNC_ON, Ordering::Release);
                    }
                } else {
                    ON.store(false, Ordering::Release);
                    APPLIED.store(false, Ordering::Relaxed);
                    NATIVE_SYNC.store(SYNC_OFF, Ordering::Release);
                }
            }
            return;
        }

        // larp-on-arc: the View button reaches first person. Fired once a press, in
        // first person too (where the title steps nothing: its cycle runs while the
        // mode is third person, `title+0x42243CD`). `+0x84` is how many distances
        // are on offer (3, or 1 where only one is; 0 in first person), `+0xAC` the
        // one in use (0 nearest).
        if VIEW_CYCLE.load(Ordering::Relaxed) && (ops.view_pressed)() && director_override == 0 && gameplay_dominant {
            let offered = u32::from(vs.add(VIEW_COUNT_AT).read());
            let dist = vs.add(DIST_MODE_AT).cast::<u32>().read_unaligned();
            if mode == THIRD_PERSON && offered > 0 && dist + 1 >= offered && !suppressed {
                // Past the farthest: first person, entered below this tick; the title's
                // own step after this hook then finds first person and moves nothing.
                ON.store(true, Ordering::Release);
                APPLIED.store(false, Ordering::Relaxed);
                NATIVE_SYNC.store(SYNC_ON, Ordering::Release);
            } else if mode == FIRST_PERSON {
                // Back to the nearest distance, kept as this context's preference, which
                // the exit applies. The exit waits for the next tick: this tick the
                // title's step would take the same press for one more distance.
                ON.store(false, Ordering::Release);
                APPLIED.store(true, Ordering::Relaxed);
                NATIVE_SYNC.store(SYNC_OFF, Ordering::Release);
                vs.add(PREF_DIST_AT + 4 * context as usize).cast::<u32>().write_unaligned(1);
                return;
            }
        }

        if on() {
            let applied = APPLIED.load(Ordering::Relaxed);
            // Wait until gameplay camera is dominant (skipping boot/AFK cinematics,
            // cutscenes, wardrobe/barber scripted cameras), then enter or restore 1P.
            // The title disables 3P distance cycling (`+0x84 = 0`) while `mode == 2`,
            // so only `NATIVE_FP_PROMPT_HASH` (handled above) exits 1P from in-game.
            if gameplay_dominant && !suppressed && (!applied || mode == THIRD_PERSON) {
                (ops.set_view_mode)(vs, FIRST_PERSON);
                user_toggled_ptr.write(1);
                pref_tp_ptr.write(0);
                (ops.update_presets)(vs);
                APPLIED.store(true, Ordering::Relaxed);
            }
            return;
        }

        if !APPLIED.load(Ordering::Relaxed) {
            return;
        }

        suspended_fp_ptr.write(0);
        if !gameplay_dominant || director_override != 0 {
            return;
        }

        APPLIED.store(false, Ordering::Relaxed);
        (ops.set_view_mode)(vs, THIRD_PERSON);
        if use_pref_dist != 0 {
            let dist = (ops.get_pref_dist)(vs);
            (ops.apply_dist_mode)(vs, if dist == 0 { DEFAULT_TP_DIST } else { dist }, 1);
        }
        user_toggled_ptr.write(1);
        pref_tp_ptr.write(1);
        (ops.update_presets)(vs);
    }
}

unsafe extern "C" fn view_state_pre_toggle_entered(regs: *mut Regs) {
    // SAFETY: `callhook` saved volatile registers; `rcx` is `view_state *this`.
    let regs = unsafe { &mut *regs };
    let Some(rt) = VS_RT.get() else {
        return;
    };
    if !ptr_ok(regs.rcx) {
        return;
    }
    VS_CALLS.with(|c| c.borrow_mut().push((regs.ret, regs.rcx)));
    regs.ret = rt.after_stub as u64;
}

unsafe extern "C" fn view_state_pre_toggle_returned(_rax: u64, slot: *mut u64) {
    let Some((ret, vs)) = VS_CALLS.with(|c| c.borrow_mut().pop()) else {
        std::process::abort();
    };
    // SAFETY: `after_stub` stack return slot.
    unsafe { *slot = ret };
    let Some(rt) = VS_RT.get() else {
        return;
    };
    const OPS: ViewStateOps = ViewStateOps {
        set_view_mode: title_set_view_mode,
        get_pref_dist: title_get_pref_dist,
        apply_dist_mode: title_apply_dist_mode,
        update_presets: title_update_presets,
        is_gameplay_dominant: title_is_gameplay_dominant,
        native_fp_pressed: title_native_fp_pressed,
        view_pressed: title_view_pressed,
        view_context: title_view_context,
    };
    if trace_on() {
        // SAFETY: `vs` is the live view-state object on the update thread.
        unsafe { trace(vs as *const u8, rt) };
    }
    // SAFETY: `vs` is the live view-state object on the update thread.
    unsafe { step_view_state(vs as *mut u8, &rt.layout, &OPS) };
}

/// The prompt registered beside the hooked `RegisterPrompt(mgr, hash, ctx)`
/// call, if any: the native 1P/3P prompt, unless that call registers it already.
///
/// `view_state::Update` registers its two camera-cycle prompts (`0xbd4a4d8d`
/// at `title+0x422425B`, `0xb36375c2` at `title+0x422426F`) with one context
/// every tick and leaves the 1P/3P prompt out. The hook adds it before the
/// second call; the thunk then makes the title's own call with its own id, so
/// a tick registers three ids once each. `RegisterPrompt` (`title+0x417E80`)
/// is find-or-create under the manager's lock: `title+0xD22BB0` ->
/// `title+0x36D11A0` walks the manager's prompts (count `+0xAC`, array
/// `+0xB0`) and returns the one with the same id (`+0x24`) and context, and
/// only a miss makes a new one (`title+0x36D0C40`). A prompt registered every
/// tick is refreshed, never duplicated, as the title's own two are. `rdx` is
/// never overwritten: that would drop `0xb36375c2`, the title's own prompt.
fn extra_registration(hooked_hash: u32) -> Option<u32> {
    (hooked_hash != NATIVE_FP_PROMPT_HASH).then_some(NATIVE_FP_PROMPT_HASH)
}

/// Registers the title's native 1P/3P prompt beside the camera-cycle prompt
/// inside `view_state::Update` ([`extra_registration`]).
unsafe extern "C" fn register_prompt_entered(regs: *mut Regs) {
    let Some(rt) = VS_RT.get() else {
        return;
    };
    // SAFETY: `callhook` saved volatile registers; `rcx` is prompt manager, `rdx` the
    // hooked call's id, `r8` is prompt context. Read only.
    let r = unsafe { &*regs };
    if !ptr_ok(r.rcx) || !ptr_ok(r.r8) {
        return;
    }
    let Some(extra) = extra_registration(r.rdx as u32) else {
        return;
    };
    // SAFETY: same `RegisterPrompt(mgr, hash, ctx)` signature as the hooked call site (`title+0x417E80`).
    unsafe {
        std::mem::transmute::<usize, extern "C" fn(u64, u32, u64) -> u64>(rt.register_prompt)(r.rcx, extra, r.r8);
    }
}

/// The camera-cycle prompts `view_state::Update` registers and checks
/// (`title+0x42242E8`, `title+0x422430B`): either one steps the third-person
/// distance (`title+0x42245C0`) while the view mode is third person.
const CYCLE_PROMPT_A: u32 = 0xBD4A_4D8D;
const CYCLE_PROMPT_B: u32 = 0xB363_75C2;
/// Byte offset of the view-state's current third-person distance mode.
const DIST_MODE_AT: usize = 0xAC;
/// Byte offset of how many third-person distances are on offer (u8: 3, 1 where
/// only one is, 0 in first person; read by the title's cycle).
const VIEW_COUNT_AT: usize = 0x84;
/// Byte offset of the five per-context preferred distances (`GetPreferredDistance`).
const PREF_DIST_AT: usize = 0xBC;

/// `LARP_FP_TRACE=1`: one INFO line per camera event (a prompt fired, the
/// view mode, distance, context or cycling switch changed, a pad button
/// pressed), to map the pad's buttons onto the title's camera prompts. Read
/// once. Temporary: for building the pad cycle into first person.
fn trace_on() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| std::env::var("LARP_FP_TRACE").is_ok_and(|v| v.trim() == "1"))
}

/// The pad's button bits by name (`modules::gameinput` `last_pad_buttons`).
fn button_names(buttons: u32) -> String {
    const NAMES: [&str; 14] =
        ["Menu", "View", "A", "B", "X", "Y", "Up", "Down", "Left", "Right", "LB", "RB", "L3", "R3"];
    let names: Vec<&str> = NAMES.iter().enumerate().filter(|(i, _)| buttons & (1 << i) != 0).map(|(_, n)| *n).collect();
    if names.is_empty() { "-".to_owned() } else { names.join("+") }
}

/// What [`trace`] last logged: mode, distance, context, cycling switch, buttons.
static TRACE_LAST: std::sync::Mutex<(u32, u32, u32, u8, u32)> = std::sync::Mutex::new((u32::MAX, 0, 0, 0, 0));

/// One [`trace_on`] line when anything it watches changed or a camera prompt fired.
///
/// # Safety
/// `vs` is the live view-state object, on the title's update thread.
unsafe fn trace(vs: *const u8, rt: &ViewStateRuntime) {
    let fired_fp = title_prompt_fired(NATIVE_FP_PROMPT_HASH);
    let fired_a = title_prompt_fired(CYCLE_PROMPT_A);
    let fired_b = title_prompt_fired(CYCLE_PROMPT_B);
    // SAFETY: fields of the live view-state (`ViewStateLayout`, build 1.0.2.1);
    // `view_context` takes no arguments and reads the player's ped, on this thread.
    let (mode, dist, cycle_on, prefs, context) = unsafe {
        let u32_at = |at: usize| vs.add(at).cast::<u32>().read_unaligned();
        let prefs: [u32; 5] = std::array::from_fn(|i| u32_at(PREF_DIST_AT + 4 * i));
        let context = std::mem::transmute::<usize, extern "C" fn() -> u32>(rt.view_context)();
        (u32_at(rt.layout.mode_at), u32_at(DIST_MODE_AT), vs.add(VIEW_COUNT_AT).read(), prefs, context)
    };
    let buttons = crate::modules::gameinput::last_pad_buttons();
    let Ok(mut last) = TRACE_LAST.lock() else { return };
    let pressed = buttons & !last.4;
    let now = (mode, dist, context, cycle_on, buttons);
    if !(fired_fp || fired_a || fired_b) && pressed == 0 && (now.0, now.1, now.2, now.3) == (last.0, last.1, last.2, last.3) {
        last.4 = buttons;
        return;
    }
    *last = now;
    drop(last);
    tracing::info!(
        "fp trace: fired [{}{}{}] mode {mode} dist {dist} context {context} offered {cycle_on} \
         prefs {prefs:?} pressed {} held {} option {}",
        if fired_fp { "1P/3P " } else { "" },
        if fired_a { "cycleA " } else { "" },
        if fired_b { "cycleB" } else { "" },
        button_names(pressed),
        button_names(buttons),
        if on() { "on" } else { "off" },
    );
}

/// Installs the native `view_state::Update` hooks, unlocks the title's native 1P/3P
/// prompt, and suppresses redundant 1P transition blinks from camera sub-states.
///
/// # Safety
/// `base` is the mapped title image and no title thread runs yet.
pub unsafe fn install_view_state(base: usize, p: &FirstPersonHooks) {
    let after_stub = match callhook::after_stub(view_state_pre_toggle_returned) {
        Ok(stub) => stub,
        Err(e) => {
            tracing::warn!(
                error = %e,
                "first-person: failed to allocate view_state return stub; the first-person option does nothing"
            );
            return;
        }
    };
    let _ = VS_RT.set(ViewStateRuntime {
        layout: p.view_state_layout,
        after_stub,
        set_view_mode: base + p.set_view_mode,
        get_pref_dist: base + p.get_pref_dist,
        apply_dist_mode: base + p.apply_dist_mode,
        update_presets: base + p.update_presets,
        register_prompt: base + p.register_prompt_target,
        prompt_fired: base + p.prompt_fired,
        prompt_mgr: base + p.prompt_mgr,
        dominant_director: base + p.dominant_director,
        gameplay_director: base + p.gameplay_director,
        view_context: base + p.view_context,
    });

    let site = base + p.view_state_pre_toggle_call;
    let target = base + p.view_state_pre_toggle_target;
    // Install the primary `view_state::Update` hook first; leave the rest untouched if it fails.
    // SAFETY: caller guarantees mapped image before title threads start; `redirect_call` verifies call target.
    match unsafe { callhook::redirect_call(site, target, view_state_pre_toggle_entered) } {
        Ok(()) => tracing::debug!(
            rva = format_args!("{:#x}", p.view_state_pre_toggle_call),
            "hook: first-person view_state pre-toggle installed"
        ),
        Err(e) => {
            tracing::warn!(
                error = %e,
                rva = format_args!("{:#x}", p.view_state_pre_toggle_call),
                "first-person: view_state pre-toggle hook failed; the first-person option does nothing"
            );
            return;
        }
    }

    // Patch `CanActivate()` of the native 1P prompt (`NATIVE_FP_PROMPT_HASH`) from refusal `0x198` to `1`.
    // SAFETY: mapped image before title threads start; `patch_bytes` verifies expected instruction bytes.
    match unsafe {
        callhook::patch_bytes(
            base + p.native_prompt_allow_patch,
            &[0xB8, 0x98, 0x01, 0x00, 0x00],
            &[0xB8, 0x01, 0x00, 0x00, 0x00],
        )
    } {
        Ok(()) => tracing::debug!(
            rva = format_args!("{:#x}", p.native_prompt_allow_patch),
            "hook: native 1P prompt unlocked"
        ),
        Err(e) => tracing::warn!(
            error = %e,
            rva = format_args!("{:#x}", p.native_prompt_allow_patch),
            "first-person: native 1P prompt unlock failed"
        ),
    }

    // SAFETY: mapped image before title threads start; `redirect_call` verifies call target.
    match unsafe {
        callhook::redirect_call(
            base + p.register_prompt_call,
            base + p.register_prompt_target,
            register_prompt_entered,
        )
    } {
        Ok(()) => tracing::debug!(
            rva = format_args!("{:#x}", p.register_prompt_call),
            "hook: native 1P prompt registration installed"
        ),
        Err(e) => tracing::warn!(
            error = %e,
            rva = format_args!("{:#x}", p.register_prompt_call),
            "first-person: native 1P prompt registration hook failed"
        ),
    }

    // SAFETY: mapped image before title threads start; `redirect_call` verifies call target.
    match unsafe {
        callhook::redirect_call(
            base + p.cam_postfx_start_call,
            base + p.cam_postfx_start_target,
            cam_postfx_start_entered,
        )
    } {
        Ok(()) => tracing::debug!(
            rva = format_args!("{:#x}", p.cam_postfx_start_call),
            "hook: first-person camera blink suppression installed"
        ),
        Err(e) => tracing::warn!(
            error = %e,
            rva = format_args!("{:#x}", p.cam_postfx_start_call),
            "first-person: camera blink suppression hook failed"
        ),
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn each_camera_prompt_is_registered_once_per_tick() {
        // The title's two calls (`title+0x422425B`, `title+0x422426F`) and the hook
        // before the second; the thunk makes the hooked call itself.
        let mut ids = vec![super::CYCLE_PROMPT_A];
        ids.extend(super::extra_registration(super::CYCLE_PROMPT_B));
        ids.push(super::CYCLE_PROMPT_B);
        for id in [super::CYCLE_PROMPT_A, super::CYCLE_PROMPT_B, super::NATIVE_FP_PROMPT_HASH] {
            assert_eq!(ids.iter().filter(|&&i| i == id).count(), 1, "{id:#x}");
        }
        assert_eq!(super::extra_registration(super::NATIVE_FP_PROMPT_HASH), None);
    }

    #[test]
    fn names_the_pad_buttons() {
        assert_eq!(super::button_names(0), "-");
        assert_eq!(super::button_names(0x2 | 0x2000), "View+R3");
    }

    use super::*;

    const TEST_LAYOUT: ViewStateLayout = ViewStateLayout {
        suppress_owner_at: 0x30,
        suppress_flag_ptr_at: 0x38,
        mode_at: 0x98,
        override_target_at: 0xA8,
        suppress_frame_at: 0xD3,
        suspended_fp_at: 0xD4,
        override_active_at: 0xD6,
        pref_tp_at: 0xD8,
        ped_forbids_fp_at: 0xDE,
        user_toggled_at: 0xDF,
        use_pref_dist_at: 0xE8,
        director_override_at: 0xE9,
    };

    unsafe fn mock_set_view_mode(vs: *mut u8, mode: u32) {
        // SAFETY: test-owned 0x100-byte buffer.
        unsafe { vs.add(0x98).cast::<u32>().write_unaligned(mode) };
    }

    unsafe fn mock_get_pref_dist(vs: *mut u8) -> u32 {
        // SAFETY: test-owned 0x100-byte buffer; the context's preference, as the title's.
        unsafe { vs.add(0xBC + 4 * MOCK_CONTEXT.load(Ordering::Relaxed) as usize).cast::<u32>().read_unaligned() }
    }

    unsafe fn mock_apply_dist_mode(vs: *mut u8, dist: u32, _fallback: u32) {
        // SAFETY: test-owned 0x100-byte buffer; records applied 3P distance at +0xAC.
        unsafe { vs.add(0xAC).cast::<u32>().write_unaligned(dist) };
    }

    static MOCK_GAMEPLAY_DOM: AtomicBool = AtomicBool::new(true);
    static MOCK_NATIVE_FP_PRESSED: AtomicBool = AtomicBool::new(false);
    static MOCK_VIEW_PRESSED: AtomicBool = AtomicBool::new(false);
    static MOCK_CONTEXT: AtomicU32 = AtomicU32::new(0);
    /// The view-state tests drive the module's statics (`ON`, `APPLIED`, ...): one at a time.
    static TEST_LOCK: std::sync::Mutex<()> = std::sync::Mutex::new(());

    fn mock_view_pressed() -> bool {
        MOCK_VIEW_PRESSED.load(Ordering::Relaxed)
    }

    fn mock_view_context() -> u32 {
        MOCK_CONTEXT.load(Ordering::Relaxed)
    }

    /// One tick, and the press gone (a prompt fires once a press).
    fn tick(vs: &mut [u8]) {
        // SAFETY: test-owned 0x100-byte buffer matching `TEST_LAYOUT`.
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        MOCK_VIEW_PRESSED.store(false, Ordering::Relaxed);
    }

    /// Settled state for a view test: option off, third person at the nearest
    /// distance, three distances offered, both larp-on-arc switches on.
    fn fresh() -> Vec<u8> {
        set(false);
        APPLIED.store(false, Ordering::Relaxed);
        LAST_CONTEXT.store(u32::MAX, Ordering::Relaxed);
        BY_CONTEXT.iter().for_each(|c| c.store(0, Ordering::Relaxed));
        set_view_cycle(true);
        PER_CONTEXT.store(true, Ordering::Relaxed);
        MOCK_NATIVE_FP_PRESSED.store(false, Ordering::Relaxed);
        MOCK_VIEW_PRESSED.store(false, Ordering::Relaxed);
        MOCK_GAMEPLAY_DOM.store(true, Ordering::Relaxed);
        MOCK_CONTEXT.store(0, Ordering::Relaxed);
        let _ = take_native_sync();
        let mut vs = make_vs();
        vs[VIEW_COUNT_AT] = 3;
        vs
    }

    #[test]
    fn view_steps_from_the_farthest_distance_into_first_person_and_back_to_the_nearest() {
        let _one = TEST_LOCK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
        let mut vs = fresh();
        // Not at the farthest: the title's own step, nothing of ours.
        wr32(&mut vs, DIST_MODE_AT, 1);
        MOCK_VIEW_PRESSED.store(true, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        assert!(!on());
        // At the farthest: first person in the same tick (the title's step then finds it).
        wr32(&mut vs, DIST_MODE_AT, 2);
        MOCK_VIEW_PRESSED.store(true, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        assert!(on());
        assert_eq!(take_native_sync(), Some(true));
        // View in first person: nothing this tick, so the title's step cannot take it too...
        vs[VIEW_COUNT_AT] = 0;
        MOCK_VIEW_PRESSED.store(true, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        assert!(!on());
        assert_eq!(take_native_sync(), Some(false));
        assert_eq!(rd32(&vs, PREF_DIST_AT), 1);
        // ...and third person at the nearest distance the next.
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        assert_eq!(rd32(&vs, DIST_MODE_AT), 1);
        // Switched off: View is the title's alone.
        vs[VIEW_COUNT_AT] = 3;
        wr32(&mut vs, DIST_MODE_AT, 2);
        set_view_cycle(false);
        MOCK_VIEW_PRESSED.store(true, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        // Only one distance offered: View goes straight between the two views.
        set_view_cycle(true);
        vs[VIEW_COUNT_AT] = 1;
        wr32(&mut vs, DIST_MODE_AT, 0);
        MOCK_VIEW_PRESSED.store(true, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
    }

    #[test]
    fn each_view_context_keeps_its_own_view() {
        let _one = TEST_LOCK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
        let mut vs = fresh();
        // On foot: third person, seen once.
        tick(&mut vs);
        // Into a car (context 1): first seen, keeps the view it has; first person asked there.
        MOCK_CONTEXT.store(1, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        set(true);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        // Out of the car: on foot's third person comes back.
        MOCK_CONTEXT.store(0, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        assert!(!on());
        assert_eq!(take_native_sync(), Some(false));
        // Back in: first person again.
        MOCK_CONTEXT.store(1, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        assert_eq!(take_native_sync(), Some(true));
        // Switched off: a context change leaves the view as it is.
        set_per_context(false);
        MOCK_CONTEXT.store(0, Ordering::Relaxed);
        tick(&mut vs);
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
    }

    unsafe fn mock_update_presets(_vs: *mut u8) {}

    fn mock_is_gameplay_dominant() -> bool {
        MOCK_GAMEPLAY_DOM.load(Ordering::Relaxed)
    }

    fn mock_native_fp_pressed() -> bool {
        MOCK_NATIVE_FP_PRESSED.load(Ordering::Relaxed)
    }

    const MOCK_OPS: ViewStateOps = ViewStateOps {
        set_view_mode: mock_set_view_mode,
        get_pref_dist: mock_get_pref_dist,
        apply_dist_mode: mock_apply_dist_mode,
        update_presets: mock_update_presets,
        is_gameplay_dominant: mock_is_gameplay_dominant,
        native_fp_pressed: mock_native_fp_pressed,
        view_pressed: mock_view_pressed,
        view_context: mock_view_context,
    };

    fn make_vs() -> Vec<u8> {
        let mut buf = vec![0u8; 0x100];
        buf[0xA8..0xAC].copy_from_slice(&(-1i32).to_le_bytes());
        buf[0xBC..0xC0].copy_from_slice(&DEFAULT_TP_DIST.to_le_bytes());
        buf[0xD8] = 1;
        buf[0xE8] = 1;
        buf
    }

    fn rd32(buf: &[u8], off: usize) -> u32 {
        u32::from_le_bytes(buf[off..off + 4].try_into().unwrap())
    }

    fn wr32(buf: &mut [u8], off: usize, v: u32) {
        buf[off..off + 4].copy_from_slice(&v.to_le_bytes());
    }

    fn wr64(buf: &mut [u8], off: usize, v: u64) {
        buf[off..off + 8].copy_from_slice(&v.to_le_bytes());
    }

    #[test]
    fn native_view_state_toggle_handles_suppressions_prompt_sync_and_exit() {
        let _one = TEST_LOCK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
        MOCK_CONTEXT.store(0, Ordering::Relaxed);
        MOCK_VIEW_PRESSED.store(false, Ordering::Relaxed);
        let mut vs = make_vs();
        let ext_flag = AtomicU8::new(1);
        set(false);
        APPLIED.store(false, Ordering::Relaxed);
        MOCK_NATIVE_FP_PRESSED.store(false, Ordering::Relaxed);
        MOCK_GAMEPLAY_DOM.store(true, Ordering::Relaxed);

        // Off at boot: view_state untouched.
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        assert_eq!(vs[0xD8], 1);
        assert_eq!(take_native_sync(), None);

        // Refused native 1P prompt (ped_forbids_fp, suppress_frame, override_to_3p, director_override)
        // does not flip option state or emit a menu sync.
        MOCK_NATIVE_FP_PRESSED.store(true, Ordering::Relaxed);
        for (off, val) in [(0xDE, 1u8), (0xD3, 1u8), (0xE9, 1u8)] {
            vs[off] = val;
            unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
            assert!(!on());
            assert_eq!(take_native_sync(), None);
            vs[off] = 0;
        }
        vs[0xD6] = 1;
        wr32(&mut vs, 0xA8, THIRD_PERSON);
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert!(!on());
        assert_eq!(take_native_sync(), None);
        vs[0xD6] = 0;
        wr32(&mut vs, 0xA8, (-1i32) as u32);

        // Allowed native 1P prompt syncs ON/APPLIED and queues menu sync for both enter and exit.
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert!(on());
        assert!(APPLIED.load(Ordering::Relaxed));
        assert_eq!(take_native_sync(), Some(true));
        wr32(&mut vs, 0x98, FIRST_PERSON);
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert!(!on());
        assert!(!APPLIED.load(Ordering::Relaxed));
        assert_eq!(take_native_sync(), Some(false));
        wr32(&mut vs, 0x98, THIRD_PERSON);
        MOCK_NATIVE_FP_PRESSED.store(false, Ordering::Relaxed);

        // Boot cinematic (non-gameplay director) and ext_suppress defer 1P entry.
        MOCK_GAMEPLAY_DOM.store(false, Ordering::Relaxed);
        set(true);
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        MOCK_GAMEPLAY_DOM.store(true, Ordering::Relaxed);
        wr64(&mut vs, 0x30, 0x1_0000);
        wr64(&mut vs, 0x38, ext_flag.as_ptr() as u64);
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        ext_flag.store(0, Ordering::Relaxed);

        // Gameplay camera takes over with no suppressions: enters 1P.
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        assert_eq!(vs[0xD8], 0);
        assert_eq!(vs[0xDF], 1);

        // Character swap sets suspended_fp and drops to 3P: we do not fight it.
        vs[0xDF] = 0;
        wr32(&mut vs, 0x98, THIRD_PERSON);
        vs[0xD4] = 1;
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        assert_eq!(vs[0xDF], 0);

        // Wardrobe / save load resets to 3P with suspended_fp cleared: re-enters 1P.
        vs[0xD4] = 0;
        vs[0xD8] = 1;
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        assert_eq!(vs[0xD8], 0);

        // Turning off while non-gameplay director or director_override is active defers exit.
        set(false);
        MOCK_GAMEPLAY_DOM.store(false, Ordering::Relaxed);
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        assert!(APPLIED.load(Ordering::Relaxed));
        MOCK_GAMEPLAY_DOM.store(true, Ordering::Relaxed);
        vs[0xE9] = 1;
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        vs[0xE9] = 0;

        // With `pref_dist == 0`, exiting falls back to `DEFAULT_TP_DIST`.
        wr32(&mut vs, 0xBC, 0);
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        assert_eq!(rd32(&vs, 0xAC), DEFAULT_TP_DIST);
        assert_eq!(vs[0xD8], 1);
        assert!(!APPLIED.load(Ordering::Relaxed));

        // With `use_pref_dist == 0`, exiting skips `apply_dist_mode`.
        set(true);
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), FIRST_PERSON);
        wr32(&mut vs, 0xAC, 99);
        vs[0xE8] = 0;
        set(false);
        unsafe { step_view_state(vs.as_mut_ptr(), &TEST_LAYOUT, &MOCK_OPS) };
        assert_eq!(rd32(&vs, 0x98), THIRD_PERSON);
        assert_eq!(rd32(&vs, 0xAC), 99);
    }

    #[test]
    fn suppresses_1p_camera_blink_only_when_already_in_first_person() {
        const BLINK: u32 = 0xB3BB_5C45;
        // Settled in 1P on gameplay director: redundant phone / handheld transition blink is suppressed.
        assert!(should_suppress_cam_blink(FP_BLINK_LAYER, BLINK, BLINK, true, true, false, false));
        // Third-person phone open/close keeps its blink.
        assert!(!should_suppress_cam_blink(FP_BLINK_LAYER, BLINK, BLINK, true, false, false, false));
        // Active 3P <-> 1P switch frame keeps its blink.
        assert!(!should_suppress_cam_blink(FP_BLINK_LAYER, BLINK, BLINK, true, true, true, false));
        assert!(!should_suppress_cam_blink(FP_BLINK_LAYER, BLINK, BLINK, true, true, false, true));
        // Non-gameplay camera director (cutscene/wardrobe) is left alone.
        assert!(!should_suppress_cam_blink(FP_BLINK_LAYER, BLINK, BLINK, false, true, false, false));
        // Unrelated PostFX hash or layer is left alone.
        assert!(!should_suppress_cam_blink(FP_BLINK_LAYER, 0x1234_5678, BLINK, true, true, false, false));
        assert!(!should_suppress_cam_blink(0x0C, BLINK, BLINK, true, true, false, false));
        assert!(!should_suppress_cam_blink(FP_BLINK_LAYER, 0, 0, true, true, false, false));
    }

    #[test]
    fn resolves_foot_and_vehicle_fov_overrides() {
        assert_eq!(resolve_target_fov(false, Some(100.0), VehicleFov::Follow), Some(100.0));
        assert_eq!(resolve_target_fov(true, Some(100.0), VehicleFov::Follow), Some(100.0));
        assert_eq!(resolve_target_fov(true, None, VehicleFov::Follow), None);
        assert_eq!(resolve_target_fov(true, Some(100.0), VehicleFov::Title), None);
        assert_eq!(resolve_target_fov(true, Some(100.0), VehicleFov::Fixed(115.0)), Some(115.0));
        assert_eq!(resolve_target_fov(true, None, VehicleFov::Fixed(95.0)), Some(95.0));
        assert_eq!(resolve_target_fov(false, None, VehicleFov::Fixed(95.0)), None);
    }

    #[test]
    fn converts_16_9_horizontal_fov_and_preserves_ads_and_sprint_scaling() {
        let v70 = hfov_16_9_to_vfov(70.0);
        assert!((v70 - 42.98).abs() < 0.05);
        let v90 = hfov_16_9_to_vfov(90.0);
        assert!((v90 - 58.7155).abs() < 0.05);
        let v120 = hfov_16_9_to_vfov(120.0);
        assert!((v120 - 88.497).abs() < 0.05);

        assert_eq!(compute_fp_vfov(v70, v70, None), v70);

        // Uninitialized hipfire (0.0) falls back to `orig_vfov` instead of shrinking FOV.
        let uninit = compute_fp_vfov(v70, 0.0, Some(95.0));
        assert!((uninit - hfov_16_9_to_vfov(95.0)).abs() < 0.05);

        // Hipfire at 70 base hFOV maps 1:1 to target hFOV.
        let hip = compute_fp_vfov(v70, v70, Some(110.0));
        assert!((hip - hfov_16_9_to_vfov(110.0)).abs() < 0.05);

        // ADS (title halves tan(vfov/2)) scales target FOV proportionally.
        let ads_orig = scale_vfov(v70, 0.5);
        let ads = compute_fp_vfov(ads_orig, v70, Some(110.0));
        let expected_ads = scale_vfov(hfov_16_9_to_vfov(110.0), 0.5);
        assert!((ads - expected_ads).abs() < 0.1);

        // Sprint FOV kick (+10% tan) widens target FOV proportionally.
        let sprint_orig = scale_vfov(v70, 1.1);
        let sprint = compute_fp_vfov(sprint_orig, v70, Some(100.0));
        let expected_sprint = scale_vfov(hfov_16_9_to_vfov(100.0), 1.1);
        assert!((sprint - expected_sprint).abs() < 0.1);
    }
}
