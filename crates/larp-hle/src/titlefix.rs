//! larp-on-arc's title fixes chosen in the menu (`weather`, `no_aim_vignette`
//! in `settings.ini`, or `LARP_WEATHER` / `LARP_NO_AIM_VIGNETTE`), and what
//! this run made of them.
//!
//! Both are rewrites of the title's code put in once, while it loads
//! (`apps/larp` `hooks.rs` `weather` and `aim_vignette`), after the settings
//! file is read (`settings::load`). A change in the menu is saved and applies
//! at the next start; [`status`] says which of the two the running title has.

use std::sync::atomic::{AtomicBool, AtomicU8, Ordering};

static WEATHER_WANTED: AtomicBool = AtomicBool::new(false);
static VIGNETTE_WANTED: AtomicBool = AtomicBool::new(false);

/// What this run's load did with a fix: not asked, put in, or asked but not
/// put in (another build of the title, or a write that failed).
const NOT_ASKED: u8 = 0;
const APPLIED: u8 = 1;
const FAILED: u8 = 2;
static WEATHER_RUN: AtomicU8 = AtomicU8::new(NOT_ASKED);
static VIGNETTE_RUN: AtomicU8 = AtomicU8::new(NOT_ASKED);

/// The weather fix "Classic" asked for (menu or `LARP_WEATHER=classic`).
pub fn set_weather(classic: bool) {
    WEATHER_WANTED.store(classic, Ordering::Relaxed);
}

pub fn weather_classic() -> bool {
    WEATHER_WANTED.load(Ordering::Relaxed)
}

/// The aim vignette removal asked for (menu or `LARP_NO_AIM_VIGNETTE=1`).
pub fn set_no_aim_vignette(on: bool) {
    VIGNETTE_WANTED.store(on, Ordering::Relaxed);
}

pub fn no_aim_vignette() -> bool {
    VIGNETTE_WANTED.load(Ordering::Relaxed)
}

/// What the load put in: `Some(true)` applied, `Some(false)` asked but not
/// applied. Called once by the patch code.
pub fn record_weather(applied: bool) {
    WEATHER_RUN.store(if applied { APPLIED } else { FAILED }, Ordering::Relaxed);
}

pub fn record_vignette(applied: bool) {
    VIGNETTE_RUN.store(if applied { APPLIED } else { FAILED }, Ordering::Relaxed);
}

/// The menu's status line for one fix: whether the running title has it,
/// and whether the saved choice differs (it applies at the next start).
fn status_of(run: u8, wanted: bool) -> String {
    let now = match run {
        APPLIED => "on in this run",
        FAILED => "asked for but not applied (see the log: another game build?)",
        _ => "off in this run",
    };
    let differs = match run {
        APPLIED => !wanted,
        _ => wanted,
    };
    if differs && run != FAILED {
        format!("{now}; the saved choice applies at the next start")
    } else {
        now.to_owned()
    }
}

pub fn weather_status() -> String {
    status_of(WEATHER_RUN.load(Ordering::Relaxed), weather_classic())
}

pub fn vignette_status() -> String {
    status_of(VIGNETTE_RUN.load(Ordering::Relaxed), no_aim_vignette())
}

#[cfg(test)]
mod tests {
    use super::{APPLIED, FAILED, NOT_ASKED, status_of};

    #[test]
    fn the_status_says_what_runs_and_what_waits_for_a_restart() {
        assert_eq!(status_of(NOT_ASKED, false), "off in this run");
        assert_eq!(status_of(APPLIED, true), "on in this run");
        assert!(status_of(NOT_ASKED, true).ends_with("applies at the next start"));
        assert!(status_of(APPLIED, false).ends_with("applies at the next start"));
        assert!(status_of(FAILED, true).starts_with("asked for but not applied"));
    }
}
