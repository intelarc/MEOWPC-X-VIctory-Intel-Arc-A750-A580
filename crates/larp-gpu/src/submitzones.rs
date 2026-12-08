//! The submit path's zones in the profiler (builds that are its client,
//! `larp_tracy::ON`; nothing otherwise): the title's queue calls and
//! present, the frame event wait, the layer's places around a submission
//! ([`enter`]), the stages of a submission one after another inside it
//! ([`submission`], [`to`]), and the waits and host calls inside those
//! ([`within`], [`host`]).
//!
//! A place entered is a zone until its guard goes; a stage is a zone from
//! its [`to`] until the next one or the end of the place it is in. A place
//! entered inside a stage is a zone inside the stage's, its own stages end
//! with it, and the stage goes on after it: zones end in the order they
//! began.
//! A reader of the trace finds the frames by "the title's present".

use std::cell::{Cell, RefCell};
use std::time::Instant;
use larp_tracy::Zone;

/// A place or stage that has a zone.
#[derive(Clone, Copy)]
pub(crate) enum Place {
    // `Host::submit`, stage by stage.
    /// Waiting for the submission lock.
    Lock,
    /// `plan_card_order`.
    Plan,
    /// `late_blocked` and the settle or wait it asks for.
    Blocked,
    /// The sweep, with the settle made for it.
    Sweep,
    /// `make_waiting`, `shadow::preparing`.
    Begin,
    /// The one write-watch asking, its rechecks and the settles they ask for.
    AskOnce,
    /// `run_deferred` of each list (with its planned fills' wait).
    Steps,
    /// `prelude` of each list.
    Preludes,
    /// `Batch::flush`.
    Flush,
    /// `ask_once_end`, `take_snapshots`, the settle for card results.
    Snapshots,
    PiecesSend,
    TextureSend,
    SmallSend,
    CardBefore,
    /// The host's `ExecuteCommandLists` of the lists, its `Signal`, the
    /// card clock's signal.
    Execute,
    /// After the send: the ranges the flight declares, until the return.
    After,
    /// A submission that is waited for: from its execute to the return.
    Sync,
    // Outside `Host::submit`.
    /// The title's `ExecuteCommandLists`, outside what is below.
    Queue,
    /// `execute_late` around its submission: joining the line of flights.
    Join,
    /// `execute_late` after the join: the settle or wait it asks for
    /// (fewer than 256 lists in the air; bottom-of-pipe writes).
    Most,
    /// `land`: landed flights' lists reset and kept.
    Land,
    /// `queue::release_held`, outside the submissions it makes.
    Release,
    /// The title's present, outside the above.
    Present,
    /// The title's queue `Signal`.
    Signal,
    /// The title's queue `Wait`.
    Wait,
    /// The frame event wait (`frame::wait`, sleeping to the tick).
    FrameWait,
}

/// A wait or host call inside a place ([`within`]).
#[derive(Clone, Copy)]
pub(crate) enum Kind {
    /// Waiting for flights to land, or for the card.
    Landings,
    /// Waiting for the submission lock outside a submission.
    Lock,
    /// A host call of the layer's own: list resets and closes,
    /// `ExecuteCommandLists`, `UpdateTileMappings`, signals.
    Host,
}

impl Place {
    fn metric(self) -> crate::profiler::Metric {
        use crate::profiler::Metric;
        match self {
            Place::Lock => Metric::SubLockUs,
            Place::Plan => Metric::SubPlanUs,
            Place::Blocked => Metric::SubBlockedUs,
            Place::Sweep => Metric::SubSweepUs,
            Place::Begin => Metric::SubBeginUs,
            Place::AskOnce => Metric::SubAskOnceUs,
            Place::Steps => Metric::SubStepsUs,
            Place::Preludes => Metric::SubPreludesUs,
            Place::Flush => Metric::SubFlushUs,
            Place::Snapshots => Metric::SubSnapshotsUs,
            Place::PiecesSend | Place::TextureSend | Place::SmallSend => Metric::SubUploadsUs,
            Place::CardBefore => Metric::SubCardBeforeUs,
            Place::Execute => Metric::SubExecuteUs,
            Place::After => Metric::SubAfterUs,
            Place::Sync => Metric::SubSyncUs,
            Place::Queue => Metric::QueueCallUs,
            Place::Join => Metric::JoinUs,
            Place::Most => Metric::MostUs,
            Place::Land => Metric::LandUs,
            Place::Release => Metric::ReleaseUs,
            Place::Present => Metric::PresentCallUs,
            Place::Signal => Metric::SignalCallUs,
            Place::Wait => Metric::WaitCallUs,
            Place::FrameWait => Metric::FrameWaitUs,
        }
    }
}

thread_local! {
    /// The zone of the stage this thread is in.
    static STAGE: RefCell<Option<Zone>> = const { RefCell::new(None) };
    /// Exclusive CPU stage timer for `crate::profiler`.
    static STAGE_TIME: Cell<Option<(Place, Instant)>> = const { Cell::new(None) };
}

fn flush_stage_time() -> Option<Place> {
    let (place, started) = STAGE_TIME.take()?;
    crate::profiler::add(place.metric(), started.elapsed().as_micros() as u64);
    Some(place)
}

fn of(place: Place) -> Zone {
    use larp_tracy::location as at;
    if !larp_tracy::connected() {
        return Zone::off();
    }
    Zone::at(match place {
        Place::Lock => at!("submit: the submission lock"),
        Place::Plan => at!("submit: plan_card_order"),
        Place::Blocked => at!("submit: late_blocked"),
        Place::Sweep => at!("submit: sweep"),
        Place::Begin => at!("submit: make_waiting"),
        Place::AskOnce => at!("submit: the write-watch asking"),
        Place::Steps => at!("submit: steps (copies, refreshes, fills)"),
        Place::Preludes => at!("submit: preludes"),
        Place::Flush => at!("submit: flushes"),
        Place::Snapshots => at!("submit: snapshots"),
        Place::PiecesSend => at!("submit: pieces_send"),
        Place::TextureSend => at!("submit: texture_send"),
        Place::SmallSend => at!("submit: small_send"),
        Place::CardBefore => at!("submit: card_before"),
        Place::Execute => at!("submit: execute and signal"),
        Place::After => at!("submit: after the send"),
        Place::Sync => at!("submit: waited-for submission"),
        Place::Queue => at!("the title's ExecuteCommandLists"),
        Place::Join => at!("execute_late: join the line"),
        Place::Most => at!("execute_late: the wait under 256 lists"),
        Place::Land => at!("land: lists reset"),
        Place::Release => at!("release_held"),
        Place::Present => at!("the title's present"),
        Place::Signal => at!("the title's queue Signal"),
        Place::Wait => at!("the title's queue Wait"),
        Place::FrameWait => at!("frame event wait"),
    })
}

/// A place's zone and the stage it interrupts, until the guard goes.
#[must_use]
pub(crate) struct Opened {
    zone: Option<Zone>,
    outer: Option<Zone>,
    outer_place: Option<Place>,
    timed: bool,
}

/// In `place` until the guard goes.
pub(crate) fn enter(place: Place) -> Opened {
    let timed = crate::profiler::enabled();
    let outer_place = if timed {
        let outer = flush_stage_time();
        STAGE_TIME.set(Some((place, Instant::now())));
        outer
    } else {
        None
    };
    if !larp_tracy::ON {
        return Opened { zone: None, outer: None, outer_place, timed };
    }
    let zone = of(place);
    let outer = STAGE.with(|s| s.take());
    Opened { zone: Some(zone), outer, outer_place, timed }
}

/// `Host::submit` until the guard goes: its first stage is the lock.
pub(crate) fn submission() -> Opened {
    let timed = crate::profiler::enabled();
    let outer_place = if timed {
        let outer = flush_stage_time();
        STAGE_TIME.set(Some((Place::Lock, Instant::now())));
        outer
    } else {
        None
    };
    if !larp_tracy::ON {
        return Opened { zone: None, outer: None, outer_place, timed };
    }
    let zone = larp_tracy::zone!("submission");
    let outer = STAGE.with(|s| s.replace(Some(of(Place::Lock))));
    Opened { zone: Some(zone), outer, outer_place, timed }
}

impl Drop for Opened {
    fn drop(&mut self) {
        if self.timed {
            let _ = flush_stage_time();
            if let Some(outer) = self.outer_place.take() {
                STAGE_TIME.set(Some((outer, Instant::now())));
            }
        }
        if !larp_tracy::ON {
            return;
        }
        // Its last stage, then itself, then the stage it interrupted
        // goes on: zones end in the order they began.
        drop(STAGE.with(|s| s.take()));
        drop(self.zone.take());
        let outer = self.outer.take();
        STAGE.with(|s| *s.borrow_mut() = outer);
    }
}

/// The next stage of a submission (or the next part of a place).
pub(crate) fn to(place: Place) {
    if crate::profiler::enabled() {
        let _ = flush_stage_time();
        STAGE_TIME.set(Some((place, Instant::now())));
    }
    if !larp_tracy::ON {
        return;
    }
    drop(STAGE.with(|s| s.take()));
    let next = of(place);
    STAGE.with(|s| *s.borrow_mut() = Some(next));
}

#[must_use]
pub(crate) struct Within {
    _zone: Zone,
    timed: Option<(Kind, Instant)>,
}

impl Drop for Within {
    fn drop(&mut self) {
        let Some((kind, started)) = self.timed.take() else { return };
        let metric = match kind {
            Kind::Landings => crate::profiler::Metric::WaitLandingsUs,
            Kind::Lock => crate::profiler::Metric::WaitLockUs,
            Kind::Host => crate::profiler::Metric::HostApiUs,
        };
        crate::profiler::add(metric, started.elapsed().as_micros() as u64);
    }
}

/// A wait or host call, a zone until it goes.
pub(crate) fn within(kind: Kind) -> Within {
    use larp_tracy::location as at;
    let timed = crate::profiler::enabled().then(|| (kind, Instant::now()));
    let _zone = if larp_tracy::connected() {
        Zone::at(match kind {
            Kind::Landings => at!("wait: landings or the card"),
            Kind::Lock => at!("wait: the submission lock"),
            Kind::Host => at!("host call"),
        })
    } else {
        Zone::off()
    };
    Within { _zone, timed }
}

/// `f`, a host call of the layer's own ([`Kind::Host`]).
pub(crate) fn host<R>(f: impl FnOnce() -> R) -> R {
    let _host = within(Kind::Host);
    f()
}
