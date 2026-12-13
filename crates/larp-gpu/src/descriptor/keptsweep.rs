//! `LARP_KEPT_SWEEP=1` (off by default): stale buffer slots let go of what
//! they pin, so the card takes the memory of released buffers back.
//!
//! A title slot keeps the host resource its view shows (`HostHeap::kept`)
//! until the title writes the slot again: shaders index heaps directly, so
//! a slot not rewritten since its resource was released may still be read.
//! A slot the title never writes again pins its resource for the run. Once
//! a second this sweep finds the slots made from a table entry released
//! since (`super::forget` moved its generation on), and, once every list
//! live when it looked has ended, makes each a null of its view's kind and
//! lets go of the resource (`HostHeap::sweep_stale_kept`; constant and
//! buffer views only).

use std::sync::Mutex;
use std::sync::OnceLock;
use std::sync::atomic::{AtomicU64, Ordering};

/// Whether `LARP_KEPT_SWEEP` is on (read once).
pub(crate) fn on() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = std::env::var("LARP_KEPT_SWEEP").is_ok_and(|v| matches!(v.trim(), "1" | "on" | "true"));
        if on {
            tracing::info!(
                "LARP_KEPT_SWEEP=1: slots of released buffers let go of them (larpcity/larp #905)"
            );
        }
        on
    })
}

/// Whether a slot made from the record key `made` (`HostHeap::make_from`:
/// generation above, entry below) names a table entry whose generation in
/// `generations` moved on since.
pub(super) fn stale(made: u64, generations: &[u32]) -> bool {
    if made == 0 || made == u64::from(u32::MAX) {
        return false;
    }
    let (i, generation) = (made as u32, (made >> 32) as u32);
    generation >> super::KIND_SHIFT == 0
        && generations
            .get(i as usize)
            .is_some_and(|&now| now != generation)
}

/// Once a second, before a submission starts (`crate::host`'s sweep).
pub(crate) fn sweep() {
    if !on() {
        return;
    }
    static LAST_ENDED: AtomicU64 = AtomicU64::new(0);
    static PENDING: Mutex<Option<(u64, Vec<u32>)>> = Mutex::new(None);
    static SWEPT: AtomicU64 = AtomicU64::new(0);
    static TOLD: AtomicU64 = AtomicU64::new(0);
    let mut pending = PENDING.lock().unwrap_or_else(|e| e.into_inner());
    if pending.is_none() {
        let ended = super::ended_count();
        if ended == LAST_ENDED.swap(ended, Ordering::Relaxed) {
            return;
        }
        let generations: Vec<u32> = super::VIEWS
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .list
            .iter()
            .map(|&(_, g)| g)
            .collect();
        *pending = Some((super::stage::order_serial(), generations));
    }
    if !pending
        .as_ref()
        .is_some_and(|&(stamp, _)| super::stage::order_passed(stamp))
    {
        return;
    }
    let Some((_, generations)) = pending.take() else {
        return;
    };
    drop(pending);
    let heaps = super::SHADER_HEAPS
        .read()
        .unwrap_or_else(|e| e.into_inner());
    let mut swept = 0;
    for &(start, _, at) in heaps.iter() {
        // SAFETY: a heap listed is alive while the list's lock is held.
        let heap = unsafe { &*(at as *const super::Heap) };
        if let (false, Some(Some(host)), Some(step)) = (
            heap.samplers(),
            heap.host.get(),
            super::increment(heap.desc.kind),
        ) {
            swept += host.sweep_stale_kept(start, u64::from(step), &generations);
        }
    }
    drop(heaps);
    let total = SWEPT.fetch_add(swept as u64, Ordering::Relaxed) + swept as u64;
    let now = crate::host::now_ms();
    if total > 0 && now >= TOLD.load(Ordering::Relaxed) + 60_000 {
        TOLD.store(now, Ordering::Relaxed);
        tracing::info!(
            total,
            "LARP_KEPT_SWEEP: slots of released buffers let go of them so far"
        );
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn key(i: u32, generation: u32) -> u64 {
        u64::from(generation) << 32 | u64::from(i)
    }

    #[test]
    fn only_entries_released_since_are_stale() {
        let generations = [1, 3, 5];
        assert!(!stale(0, &generations));
        assert!(!stale(u64::from(u32::MAX), &generations));
        assert!(!stale(key(0, 1), &generations));
        assert!(!stale(key(1, 3), &generations));
        assert!(stale(key(1, 2), &generations));
        assert!(stale(key(2, 4), &generations));
        assert!(!stale(key(3, 1), &generations));
        for kind in 1..4 {
            assert!(!stale(
                key(1, kind << super::super::KIND_SHIFT | 2),
                &generations
            ));
        }
    }
}
