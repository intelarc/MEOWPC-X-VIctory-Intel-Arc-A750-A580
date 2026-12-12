//! Barriers of the layer's own between the title's compute dispatches, only where one dispatch
//! can see what another did (`LARP_UAV_SYNC`).
//!
//! The title records no barrier between dispatches that write a buffer and dispatches that read
//! it back; the console needs none, an Intel card does (the exposure's histogram: cleared,
//! counted and read by three dispatches in a row, the reader saw the cleared buffer and the
//! frame went white). A barrier ahead of every dispatch ([`Mode::Every`], the first fix) costs
//! about 10 to 20 ms a frame on an Arc B580: 2,679 dispatches a frame, most of them chained.
//!
//! [`Mode::Narrow`] keeps, per host list, what the title's dispatches and draws did since the
//! last barrier that orders them (the title's, a wait of the layer's, or one of these), by the
//! memory each view names ([`Key`]) and what the program does through it
//! (`crate::uavaccess`, from the console code). Ahead of a dispatch it records a barrier
//! when the dispatch:
//!
//! - reads, or changes with atomics, memory a store wrote since (read after write; atomics
//!   after stores: the histogram's clear, then its count);
//! - stores to memory read since (write after read), or to memory another program stored to
//!   or changed with atomics since (write after write; a program writing its own view again,
//!   the billboards' 396 dispatches into one buffer, writes its own slices);
//! - writes anything after a draw (what draws read is not kept);
//! - can see or write memory none of this names (a program not known yet, a replacement
//!   shader, a view picked by an index the code computes, an address the code computes),
//!   with anything pending that it could meet.
//!
//! Atomics after atomics on the same memory are left unordered (they commute, and run at the
//! card's last-level cache); `LARP_UAV_SYNC_ATOMICS=1` orders them too.
//!
//! The barrier waits for compute work alone (draws as well when a draw wrote since) and makes
//! unordered access and shader reads see it: `COMPUTE_SHADING > COMPUTE_SHADING`, `UNORDERED_ACCESS
//! > UNORDERED_ACCESS | SHADER_RESOURCE` (`crate::barriers::between_dispatches`).
//!
//! Switches:
//! - `LARP_UAV_SYNC`: unset, off under Windows and `Narrow` on an Intel adapter under Wine;
//!   `0` / `off`: off; `all` / `every`: a barrier ahead of every dispatch, as before; anything
//!   else (`narrow`): `Narrow` on any card.
//!
//! Off by default under Windows since 12 December 2026: the barriers kept most of the card idle
//! (A750, Series S, ray tracing on: 12.7 to 24.8 fps outdoors, 11.3-11.9 to 19.3-20.3 in a
//! house), and the exposure's histogram, what they were made for, has waits of its own on Intel
//! (`crate::barriers::exposure_wait`). Not measured on a B580 or under Wine.
//! - `LARP_UAV_SYNC_ATOMICS=1`: order atomics after atomics.
//! - `LARP_UAV_SYNC_SAME=1`: order a program's stores after its own (the billboards).
//! - `LARP_UAV_SYNC_WIDE=1`: the barrier over all shading on both sides (the first fix's
//!   stages), for an A/B of the narrower stages.

use std::collections::{HashMap, HashSet};
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};
use std::sync::{Arc, Mutex, OnceLock, RwLock, mpsc};

use crate::uavaccess::{Access, Use};

use crate::host::HostList;
use crate::pipeline::Shader;

/// What the layer does between the title's dispatches.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum Mode {
    Off,
    /// A barrier ahead of every compute dispatch (`crate::barriers::before_dispatch`).
    Every,
    /// A barrier where the module notes say.
    Narrow,
}

struct Knobs {
    mode: Mode,
    atomics: bool,
    same: bool,
    wide: bool,
}

/// The mode with `LARP_UAV_SYNC` unset.
fn unset(intel: bool, wine: bool) -> Mode {
    if intel && wine { Mode::Narrow } else { Mode::Off }
}

fn knobs() -> &'static Knobs {
    static KNOBS: OnceLock<Knobs> = OnceLock::new();
    KNOBS.get_or_init(|| {
        let flag = |name: &str| std::env::var(name).is_ok_and(|v| !matches!(v.trim(), "" | "0" | "off"));
        let mode = match std::env::var("LARP_UAV_SYNC").ok().as_deref().map(str::trim) {
            Some("0" | "off") => Mode::Off,
            Some("all" | "every") => Mode::Every,
            Some(_) => Mode::Narrow,
            None => unset(crate::host::host().is_some_and(|h| h.is_intel()), crate::host::on_wine()),
        };
        let k = Knobs { mode, atomics: flag("LARP_UAV_SYNC_ATOMICS"), same: flag("LARP_UAV_SYNC_SAME"), wide: flag("LARP_UAV_SYNC_WIDE") };
        tracing::info!(
            mode = ?k.mode,
            atomics = k.atomics,
            same = k.same,
            wide = k.wide,
            "unordered access between dispatches: barriers of ours (LARP_UAV_SYNC, LARP_UAV_SYNC_ATOMICS, \
             LARP_UAV_SYNC_SAME, LARP_UAV_SYNC_WIDE)"
        );
        k
    })
}

pub(crate) fn mode() -> Mode {
    knobs().mode
}

/// Memory a view names: title memory `[start, end)`, or a texture by its resource (a placed
/// one by its memory's address).
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum Key {
    Range(u64, u64),
    Texture(usize),
}

impl Key {
    fn meets(&self, other: &Key) -> bool {
        match (self, other) {
            (Key::Range(a, b), Key::Range(c, d)) => a < d && c < b,
            (Key::Texture(a), Key::Texture(b)) => a == b,
            _ => false,
        }
    }
}

/// What a dispatch or draw does, as `crate::draw` resolves it against the roots it binds.
#[derive(Default)]
pub(crate) struct Uses {
    pub(crate) keys: Vec<(Key, Use)>,
    /// It reads, or writes, memory none of `keys` names.
    pub(crate) unknown_reads: bool,
    pub(crate) unknown_writes: bool,
}

impl Uses {
    /// What the instruction does through memory none of the keys names.
    pub(crate) fn unknown(&mut self, u: Use) {
        self.unknown_reads |= u.sees();
        self.unknown_writes |= u.writes();
    }
}

/// The most entries a list keeps before it orders them all (a long chain of unordered work).
const MOST: usize = 512;

/// What a host list's title dispatches and draws did since the last barrier that orders them
/// ([`HostList::uav_tracker`]), for the list numbered `id`.
#[derive(Default)]
pub(crate) struct Tracker {
    id: u64,
    /// Memory written: the key, whether by atomics alone, and the program.
    written: Vec<(Key, bool, usize)>,
    /// Memory read plainly, and the program.
    read: Vec<(Key, usize)>,
    unknown_written: bool,
    unknown_read: bool,
    /// A draw wrote some of it.
    graphics: bool,
    /// A draw was recorded (it may still be reading what a dispatch after it writes).
    drew: bool,
}

impl Tracker {
    fn clear(&mut self) {
        self.written.clear();
        self.read.clear();
        self.unknown_written = false;
        self.unknown_read = false;
        self.graphics = false;
        self.drew = false;
    }

    fn pending(&self) -> bool {
        self.unknown_written || self.unknown_read || self.drew || !self.written.is_empty() || !self.read.is_empty()
    }

    fn note(&mut self, program: usize, uses: &Uses, reads: bool) {
        for (k, u) in &uses.keys {
            // (The same memory by the same program is kept once: chains of one program stay
            // short to compare.)
            if u.writes() {
                let entry = (*k, !u.stores, program);
                if !self.written.contains(&entry) {
                    self.written.push(entry);
                }
            }
            // (Atomics are kept as writes alone: atomics after them are left alone.)
            if reads && u.reads && !self.read.contains(&(*k, program)) {
                self.read.push((*k, program));
            }
        }
        self.unknown_written |= uses.unknown_writes;
        if reads {
            self.unknown_read |= uses.unknown_reads;
        }
    }

    /// Why a dispatch of `program` with `uses` needs a barrier ahead of it, if it does.
    fn why(&self, program: usize, uses: &Uses, k: &Knobs) -> Option<Why> {
        if !self.pending() {
            return None;
        }
        if self.written.len() + self.read.len() > MOST {
            return Some(Why::Full);
        }
        let sees = uses.unknown_reads || uses.keys.iter().any(|(_, u)| u.sees());
        let writes = uses.unknown_writes || uses.keys.iter().any(|(_, u)| u.writes());
        if self.unknown_written && sees {
            return Some(Why::PendingUnknownWrite);
        }
        if self.unknown_read && writes {
            return Some(Why::PendingUnknownRead);
        }
        if uses.unknown_reads && !self.written.is_empty() {
            return Some(Why::UnknownRead);
        }
        if uses.unknown_writes && (!self.written.is_empty() || !self.read.is_empty()) {
            return Some(Why::UnknownWrite);
        }
        if self.drew && writes {
            return Some(Why::WriteAfterDraw);
        }
        for (key, u) in &uses.keys {
            for &(w, atomic, by) in &self.written {
                if !key.meets(&w) {
                    continue;
                }
                if u.reads {
                    return Some(Why::ReadAfterWrite);
                }
                if u.atomics && (!atomic || k.atomics) {
                    return Some(Why::AtomicAfterWrite);
                }
                if u.stores && (by != program || k.same) {
                    return Some(Why::WriteAfterWrite);
                }
            }
            if u.writes() && self.read.iter().any(|&(r, _)| key.meets(&r)) {
                return Some(Why::WriteAfterRead);
            }
        }
        None
    }
}

#[derive(Clone, Copy)]
enum Why {
    PendingUnknownWrite,
    PendingUnknownRead,
    UnknownRead,
    UnknownWrite,
    ReadAfterWrite,
    AtomicAfterWrite,
    WriteAfterWrite,
    WriteAfterRead,
    WriteAfterDraw,
    Full,
}

const WHYS: usize = 10;
const WHY_NAMES: [&str; WHYS] = [
    "something unknown written before",
    "something unknown read before (it writes)",
    "it reads something unknown",
    "it writes something unknown",
    "read after write",
    "atomics after a store",
    "write after another program's write",
    "write after read",
    "write after a draw (its reads are not kept)",
    "too much pending",
];

/// Dispatches seen, barriers placed by why, dispatches with nothing pending, draws that wrote.
static DISPATCHES: AtomicU64 = AtomicU64::new(0);
static PLACED: [AtomicU64; WHYS] = [const { AtomicU64::new(0) }; WHYS];
static IDLE: AtomicU64 = AtomicU64::new(0);
static DRAWS: AtomicU64 = AtomicU64::new(0);
static CLEARED: AtomicU64 = AtomicU64::new(0);

/// Logged every this many dispatches (a few seconds of play).
const REPORT_EVERY: u64 = 100_000;

fn report(seen: u64) {
    let placed: Vec<u64> = PLACED.iter().map(|c| c.swap(0, Relaxed)).collect();
    let total: u64 = placed.iter().sum();
    let idle = IDLE.swap(0, Relaxed);
    let draws = DRAWS.swap(0, Relaxed);
    let cleared = CLEARED.swap(0, Relaxed);
    let why: Vec<String> =
        WHY_NAMES.iter().zip(&placed).filter(|(_, n)| **n > 0).map(|(name, n)| format!("{name} {n}")).collect();
    let (known, pending) = {
        let cache = CACHE.read().unwrap_or_else(|e| e.into_inner());
        let known = cache.as_ref().map_or(0, HashMap::len);
        (known, QUEUED.lock().unwrap_or_else(|e| e.into_inner()).as_ref().map_or(0, HashSet::len).saturating_sub(known))
    };
    tracing::info!(
        "unordered access between dispatches (LARP_UAV_SYNC narrow): {total} barriers of ours for the last \
         {REPORT_EVERY} dispatches ({:.1}%), {idle} with nothing pending, {cleared} times ordered by a barrier of \
         the title's or a wait of ours, {draws} draws that wrote; by why: {}; programs known {known}, still being \
         read {pending}; {seen} dispatches so far",
        100.0 * total as f64 / REPORT_EVERY as f64,
        why.join(", "),
    );
}

/// Ahead of a title dispatch of `program` (any number that tells programs apart) in `list`,
/// with `uses`: a barrier if one is needed ([`Tracker::why`]), then what it does is kept.
pub(crate) fn dispatch(list: &HostList, program: usize, uses: &Uses) {
    let k = knobs();
    let mut t = list.uav_tracker();
    let why = t.why(program, uses, k);
    match why {
        Some(why) => {
            crate::barriers::between_dispatches(list, t.graphics || t.drew, k.wide);
            PLACED[why as usize].fetch_add(1, Relaxed);
            t.clear();
        }
        None if !t.pending() => {
            IDLE.fetch_add(1, Relaxed);
        }
        None => {}
    }
    t.note(program, uses, true);
    drop(t);
    let seen = DISPATCHES.fetch_add(1, Relaxed) + 1;
    if seen.is_multiple_of(REPORT_EVERY) {
        report(seen);
    }
}

/// A title draw was recorded into `list`: a dispatch after it that writes waits for it (what
/// a draw reads is not kept; the barrier ahead of every dispatch waited for draws too).
pub(crate) fn drew(list: &HostList) {
    list.uav_tracker().drew = true;
}

/// After a title draw of `program` in `list` that may write, with `uses`: what it wrote is kept
/// (no barrier goes ahead of draws).
pub(crate) fn drawn(list: &HostList, program: usize, uses: &Uses) {
    if !uses.unknown_writes && !uses.keys.iter().any(|(_, u)| u.writes()) {
        return;
    }
    DRAWS.fetch_add(1, Relaxed);
    let mut t = list.uav_tracker();
    t.note(program, uses, false);
    t.graphics = true;
}

/// A barrier was recorded into `list` that orders everything pending before the dispatches
/// after it (`crate::barriers::Global::orders_unordered`).
pub(crate) fn ordered(list: &HostList) {
    if mode() != Mode::Narrow {
        return;
    }
    let mut t = list.uav_tracker();
    if t.pending() {
        CLEARED.fetch_add(1, Relaxed);
        t.clear();
    }
}

/// The tracker of `list`, taken anew when the list's number is not its own (`HostList::id`).
pub(crate) fn tracker<'a>(slot: &'a Mutex<Tracker>, id: u64) -> std::sync::MutexGuard<'a, Tracker> {
    let mut t = slot.lock().unwrap_or_else(|e| e.into_inner());
    if t.id != id {
        t.clear();
        t.id = id;
    }
    t
}

/// Whether a draw by a list with a graphics write pending must be ordered too (for
/// `crate::barriers::Global::orders_unordered`).
pub(crate) fn graphics_pending(list: &HostList) -> bool {
    mode() == Mode::Narrow && {
        let t = list.uav_tracker();
        t.graphics || t.drew
    }
}

/// What each console program does to its views (`crate::uavaccess`), by its shader
/// container: known (`None`: could not be read, taken as anything), or not yet (being read on
/// the worker; until then the program is taken as anything).
type Cache = HashMap<usize, Option<Arc<Access>>>;
static CACHE: RwLock<Option<Cache>> = RwLock::new(None);
static QUEUED: Mutex<Option<HashSet<usize>>> = Mutex::new(None);

/// What `shader`'s console program does to its views, if read yet; queued for the worker
/// otherwise. (Reading one takes tens of milliseconds: not on a list's thread.)
pub(crate) fn access(shader: &Arc<Shader>) -> Option<Arc<Access>> {
    let key = Arc::as_ptr(shader) as usize;
    if let Some(known) = CACHE.read().unwrap_or_else(|e| e.into_inner()).as_ref().and_then(|c| c.get(&key)) {
        return known.clone();
    }
    let fresh = QUEUED.lock().unwrap_or_else(|e| e.into_inner()).get_or_insert_with(HashSet::new).insert(key);
    if fresh {
        let _ = worker().send(shader.clone());
    }
    None
}

fn worker() -> &'static Mutex<mpsc::Sender<Arc<Shader>>> {
    static SENDER: OnceLock<Mutex<mpsc::Sender<Arc<Shader>>>> = OnceLock::new();
    SENDER.get_or_init(|| {
        let (send, receive) = mpsc::channel::<Arc<Shader>>();
        let spawned = std::thread::Builder::new().name("larp uav access".to_owned()).spawn(move || {
            while let Ok(shader) = receive.recv() {
                let read = read_access(&shader);
                if read.is_none() {
                    tracing::debug!(shader = ?shader, "unordered access between dispatches: the program's views do not trace, taken as anything");
                }
                CACHE
                    .write()
                    .unwrap_or_else(|e| e.into_inner())
                    .get_or_insert_with(HashMap::new)
                    .insert(Arc::as_ptr(&shader) as usize, read.map(Arc::new));
            }
        });
        if let Err(e) = spawned {
            tracing::warn!(error = %e, "unordered access between dispatches: no worker thread, every program taken as anything");
        }
        Mutex::new(send)
    })
}

fn read_access(shader: &Shader) -> Option<Access> {
    use larp_shader::{Container, FourCC};
    let c = Container::parse(shader.container()).ok()?;
    let programs = larp_shader::native_programs(c.part(FourCC::DXIL)?.data).ok()?;
    crate::uavaccess::of_programs(&programs).ok()
}

trait SendExt {
    fn send(&self, shader: Arc<Shader>) -> Result<(), ()>;
}

impl SendExt for Mutex<mpsc::Sender<Arc<Shader>>> {
    fn send(&self, shader: Arc<Shader>) -> Result<(), ()> {
        self.lock().unwrap_or_else(|e| e.into_inner()).send(shader).map_err(|_| ())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const R: Use = Use { reads: true, stores: false, atomics: false };
    const S: Use = Use { reads: false, stores: true, atomics: false };
    const A: Use = Use { reads: false, stores: false, atomics: true };
    const K: Knobs = Knobs { mode: Mode::Narrow, atomics: false, same: false, wide: false };

    fn uses(keys: &[(Key, Use)]) -> Uses {
        Uses { keys: keys.to_vec(), ..Uses::default() }
    }

    #[test]
    fn off_unless_intel_under_wine() {
        assert_eq!(unset(true, false), Mode::Off);
        assert_eq!(unset(false, false), Mode::Off);
        assert_eq!(unset(false, true), Mode::Off);
        assert_eq!(unset(true, true), Mode::Narrow);
    }

    #[test]
    fn exposure_chain() {
        // Cleared (stores), counted (atomics), read: a barrier ahead of the count and the read.
        let (h0, h1) = (Key::Range(0x1000, 0x1400), Key::Range(0x2000, 0x2400));
        let mut t = Tracker::default();
        let clear = uses(&[(h0, S), (h1, S)]);
        assert!(t.why(1, &clear, &K).is_none());
        t.note(1, &clear, true);
        let count = uses(&[(Key::Texture(9), R), (h0, A), (h1, A)]);
        assert!(matches!(t.why(2, &count, &K), Some(Why::AtomicAfterWrite)));
        t.clear();
        t.note(2, &count, true);
        let read = uses(&[(h0, R), (h1, R), (Key::Range(0x3000, 0x3010), S)]);
        assert!(matches!(t.why(3, &read, &K), Some(Why::ReadAfterWrite)));
    }

    #[test]
    fn chains_left_alone() {
        let out = Key::Range(0x10_0000, 0x20_0000);
        let mut t = Tracker::default();
        // One program writing its own output again: no barrier (LARP_UAV_SYNC_SAME orders it).
        let b = uses(&[(Key::Range(0, 0x100), R), (out, S)]);
        t.note(7, &b, true);
        assert!(t.why(7, &b, &K).is_none());
        assert!(t.why(7, &b, &Knobs { same: true, ..K }).is_some());
        // Another program writing it: ordered.
        assert!(matches!(t.why(8, &b, &K), Some(Why::WriteAfterWrite)));
        // Atomics after atomics: left alone unless asked.
        let mut t = Tracker::default();
        let c = uses(&[(out, A)]);
        t.note(1, &c, true);
        assert!(t.why(2, &c, &K).is_none());
        assert!(t.why(2, &c, &Knobs { atomics: true, ..K }).is_some());
        // Something unknown read before, then a writer: ordered.
        let mut t = Tracker::default();
        t.note(1, &Uses { unknown_reads: true, ..Uses::default() }, true);
        assert!(matches!(t.why(2, &uses(&[(out, S)]), &K), Some(Why::PendingUnknownRead)));
        // A writer after a draw: ordered; a reader: not.
        let mut t = Tracker::default();
        t.drew = true;
        assert!(matches!(t.why(2, &uses(&[(out, S)]), &K), Some(Why::WriteAfterDraw)));
        assert!(t.why(2, &uses(&[(out, R)]), &K).is_none());
        // Disjoint memory: nothing.
        let mut t = Tracker::default();
        t.note(1, &uses(&[(Key::Range(0, 0x100), S)]), true);
        assert!(t.why(2, &uses(&[(Key::Range(0x100, 0x200), R)]), &K).is_none());
    }
}
