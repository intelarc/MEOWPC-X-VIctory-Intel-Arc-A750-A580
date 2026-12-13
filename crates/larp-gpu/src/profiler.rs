//! Lightweight lock-free frame profiler (`LARP_FRAME_PROF`) + sampled/continuous
//! D3D12 GPU timestamp Top-15 tracker (`LARP_GPU_PROF=auto|1|0`), ported from the
//! `victory-gpu` `[60F]` / `[SPIKE]` profiler onto `larp-gpu`'s `submitzones` and
//! `cardzones` instrumentation.
//!
//! - Uses monotonic `AtomicU64` accumulators so it never resets `Meter`'s existing
//!   1-second / 5-second telemetry.
//! - On non-sampled frames (`59/60` under default `LARP_GPU_PROF=auto`), GPU
//!   timestamping is completely bypassed via a single relaxed atomic load (`0%`
//!   overhead). On the penultimate frame of each window (`frame = k * N - 1`),
//!   `cardzones` records full graphics + compute + layer timestamps and between-list
//!   gaps so async late-submitted flights land before the `[60F]` report prints on
//!   frame `k * N`.

use std::collections::HashMap;
use std::fmt::Write;
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};
use std::sync::{Mutex, OnceLock};
use std::time::Instant;

#[repr(usize)]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum Metric {
    // Submission stages from `submitzones::Place` (exclusive per-thread µs).
    SubLockUs = 0,
    SubPlanUs,
    SubBlockedUs,
    SubSweepUs,
    SubBeginUs,
    SubAskOnceUs,
    SubStepsUs,
    SubPreludesUs,
    SubFlushUs,
    SubSnapshotsUs,
    SubUploadsUs,
    SubCardBeforeUs,
    SubExecuteUs,
    SubAfterUs,
    SubSyncUs,
    QueueCallUs,
    JoinUs,
    MostUs,
    LandUs,
    ReleaseUs,
    PresentCallUs,
    SignalCallUs,
    WaitCallUs,
    FrameWaitUs,
    // Orthogonal `submitzones::Kind` waits / host API calls (µs).
    WaitLandingsUs,
    WaitLockUs,
    HostApiUs,
    // Host / draw / copy / card-clock monotonic mirrors.
    PrepUs,
    GpuWaitUs,
    CopyUs,
    CopyBytes,
    CopyBackUs,
    CopyBackBytes,
    CardIdleUs,
    CardBehindUs,
    CardStoodUs,
    CardBothUs,
    CardWaitGfxUs,
    CardWaitComputeUs,
    PresentSwapUs,
    DrawBindUs,
    HeapBufUs,
    DroppedDraws,
    IndirectDropped,
    ListsSentGfx,
    ListsSentCompute,
    ExecCallsGfx,
    ExecCallsCompute,
    AllocUsed,
    AllocLists,
    AllocReset,
    AllocSkipped,
    Count,
}

const N: usize = Metric::Count as usize;
static ACC: [AtomicU64; N] = [const { AtomicU64::new(0) }; N];

#[inline]
pub(crate) fn add(m: Metric, v: u64) {
    if v != 0 && (cfg!(test) || enabled()) {
        ACC[m as usize].fetch_add(v, Relaxed);
    }
}

#[inline]
pub(crate) fn sub(m: Metric, v: u64) {
    if v != 0 && (cfg!(test) || enabled()) {
        ACC[m as usize].fetch_sub(v, Relaxed);
    }
}

#[inline]
#[cfg_attr(not(test), allow(dead_code))]
pub(crate) fn get(m: Metric) -> u64 {
    ACC[m as usize].load(Relaxed)
}

#[inline]
pub(crate) fn enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| std::env::var_os("LARP_FRAME_PROF").is_some_and(|v| !v.is_empty() && v != "0"))
}

fn every_frames() -> u64 {
    static EVERY: OnceLock<u64> = OnceLock::new();
    *EVERY.get_or_init(|| {
        std::env::var("LARP_FRAME_PROF_EVERY")
            .ok()
            .and_then(|v| v.trim().parse::<u64>().ok())
            .filter(|&v| v > 0)
            .unwrap_or(60)
    })
}

fn spike_threshold_ms() -> f64 {
    static SPIKE: OnceLock<f64> = OnceLock::new();
    *SPIKE.get_or_init(|| {
        std::env::var("LARP_FRAME_SPIKE_MS")
            .ok()
            .and_then(|v| v.trim().parse::<u64>().ok())
            .filter(|&v| v > 0)
            .unwrap_or(250) as f64
    })
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum GpuProfMode {
    Off,
    Sample(u64),
    EveryFrame,
}

pub(crate) fn parse_gpu_prof_mode(raw: Option<&str>, every: u64) -> GpuProfMode {
    match raw.map(|s| s.trim().to_ascii_lowercase()).as_deref() {
        Some("0" | "off" | "false") => GpuProfMode::Off,
        Some("1" | "all" | "true") => GpuProfMode::EveryFrame,
        Some("auto") | None => GpuProfMode::Sample(every.max(1)),
        Some(other) => match other.parse::<u64>() {
            Ok(n) if n > 1 => GpuProfMode::Sample(n),
            Ok(1) => GpuProfMode::EveryFrame,
            _ => GpuProfMode::Sample(every.max(1)),
        },
    }
}

pub(crate) fn gpu_prof_mode() -> GpuProfMode {
    static MODE: OnceLock<GpuProfMode> = OnceLock::new();
    *MODE.get_or_init(|| {
        parse_gpu_prof_mode(
            std::env::var("LARP_GPU_PROF").ok().as_deref(),
            every_frames(),
        )
    })
}

#[inline]
pub(crate) fn gpu_prof_enabled() -> bool {
    enabled() && !matches!(gpu_prof_mode(), GpuProfMode::Off)
}

/// Non-zero frame number while GPU timestamp sampling is armed for the frame
/// currently being recorded; `0` on non-sampled frames.
static GPU_SAMPLE_FRAME: AtomicU64 = AtomicU64::new(0);

#[inline(always)]
pub(crate) fn gpu_sample_frame() -> u64 {
    GPU_SAMPLE_FRAME.load(Relaxed)
}

#[inline(always)]
pub(crate) fn gpu_sample_active() -> bool {
    GPU_SAMPLE_FRAME.load(Relaxed) != 0
}

/// Whether recording for the next frame (`next_frame = presented + 1`) should
/// emit per-list GPU timestamps under `mode`. Under `Sample(n)` with `n >= 2`,
/// arms on frame `k * n - 1` so async late-submitted flights land before the
/// periodic report prints on frame `k * n`.
#[inline]
pub(crate) fn should_arm_next_frame(presented: u64, mode: GpuProfMode) -> bool {
    let next_frame = presented.saturating_add(1);
    match mode {
        GpuProfMode::Off => false,
        GpuProfMode::EveryFrame => true,
        GpuProfMode::Sample(n) if n <= 1 => true,
        GpuProfMode::Sample(n) => next_frame.saturating_add(1).is_multiple_of(n),
    }
}

fn update_gpu_sample_arm(presented: u64) {
    let arm = if enabled() && should_arm_next_frame(presented, gpu_prof_mode()) {
        presented.saturating_add(1)
    } else {
        0
    };
    GPU_SAMPLE_FRAME.store(arm, Relaxed);
}

#[derive(Default, Clone, Copy)]
struct GpuSum {
    stretches: u64,
    ticks: u64,
    longest: u64,
}

impl GpuSum {
    fn add(&mut self, ticks: u64) {
        if ticks > 0 {
            self.stretches += 1;
            self.ticks = self.ticks.saturating_add(ticks);
            self.longest = self.longest.max(ticks);
        }
    }
}

#[derive(Clone)]
struct GpuSpan {
    frame: u64,
    start: u64,
    end: u64,
    submission: u64,
    clock: u64,
    behind: u8,
}

#[derive(Default)]
struct GpuFrameSample {
    sums: [HashMap<String, GpuSum>; 2],
    spans: [Vec<GpuSpan>; 2],
    read_backs: [GpuSum; 2],
    full_marks: u64,
}

#[derive(Default)]
struct GpuSampleWindow {
    frames: HashMap<u64, GpuFrameSample>,
}

static GPU_WINDOW: Mutex<Option<GpuSampleWindow>> = Mutex::new(None);

pub(crate) fn note_gpu_full_mark() {
    let frame = gpu_sample_frame();
    if frame == 0 {
        return;
    }
    let mut guard = GPU_WINDOW.lock().unwrap_or_else(|e| e.into_inner());
    let win = guard.get_or_insert_with(GpuSampleWindow::default);
    let entry = win.frames.entry(frame).or_default();
    entry.full_marks = entry.full_marks.saturating_add(1);
}

/// Records one landed timestamped host list (or layer list) from a sampled frame.
pub(crate) fn record_gpu_list<'a>(
    queue: usize,
    sample_frame: u64,
    marks: impl ExactSizeIterator<Item = &'a str>,
    t: &[u64],
    end: u64,
    sent: (u64, u64, u8),
    read_back_ticks: u64,
) {
    if queue >= 2 || sample_frame == 0 || marks.len() == 0 || t.len() < marks.len() + 1 {
        return;
    }
    let mut guard = GPU_WINDOW.lock().unwrap_or_else(|e| e.into_inner());
    let win = guard.get_or_insert_with(GpuSampleWindow::default);
    let f = win.frames.entry(sample_frame).or_default();
    let sums = &mut f.sums[queue];
    for (k, name) in marks.enumerate() {
        let ticks = t[k + 1].saturating_sub(t[k]);
        let s = match sums.get_mut(name) {
            Some(s) => s,
            None => sums.entry(name.to_owned()).or_default(),
        };
        s.stretches += 1;
        s.ticks = s.ticks.saturating_add(ticks);
        s.longest = s.longest.max(ticks);
    }
    if read_back_ticks > 0 {
        f.read_backs[queue].add(read_back_ticks);
    }
    f.spans[queue].push(GpuSpan {
        frame: sample_frame,
        start: t[0],
        end,
        submission: sent.0,
        clock: sent.1,
        behind: sent.2,
    });
}

fn take_gpu_window() -> GpuSampleWindow {
    let mut guard = GPU_WINDOW.lock().unwrap_or_else(|e| e.into_inner());
    guard.take().unwrap_or_default()
}

fn collapse_gpu_window(win: GpuSampleWindow, single_frame: bool) -> Option<(GpuFrameSample, f64, String)> {
    if win.frames.is_empty() {
        return None;
    }
    if single_frame {
        let (frame, sample) = win
            .frames
            .into_iter()
            .max_by_key(|&(f, ref s)| (s.spans[0].len() + s.spans[1].len(), f))?;
        if sample.sums[0].is_empty() && sample.sums[1].is_empty() {
            return None;
        }
        return Some((sample, 1.0, format!("sampled #{frame}")));
    }
    let n_frames = win.frames.len() as f64;
    let tag = if win.frames.len() == 1 {
        let only = *win.frames.keys().next().unwrap();
        format!("sampled #{only}")
    } else {
        format!("avg over {} sampled frames", win.frames.len())
    };
    let mut merged = GpuFrameSample::default();
    for (_, mut f) in win.frames {
        merged.full_marks = merged.full_marks.saturating_add(f.full_marks);
        for q in 0..2 {
            merged.read_backs[q].stretches += f.read_backs[q].stretches;
            merged.read_backs[q].ticks = merged.read_backs[q].ticks.saturating_add(f.read_backs[q].ticks);
            merged.read_backs[q].longest = merged.read_backs[q].longest.max(f.read_backs[q].longest);
            merged.spans[q].extend(std::mem::take(&mut f.spans[q]));
            for (name, s) in std::mem::take(&mut f.sums[q]) {
                let e = merged.sums[q].entry(name).or_default();
                e.stretches += s.stretches;
                e.ticks = e.ticks.saturating_add(s.ticks);
                e.longest = e.longest.max(s.longest);
            }
        }
    }
    if merged.sums[0].is_empty() && merged.sums[1].is_empty() {
        return None;
    }
    Some((merged, n_frames.max(1.0), tag))
}

#[derive(Default)]
struct QueueGaps {
    all: GpuSum,
    inside: GpuSum,
    unsent: GpuSum,
    sent: GpuSum,
    sent_behind: [GpuSum; 8],
    unknown: GpuSum,
}

fn compute_queue_gaps(mut spans: Vec<GpuSpan>) -> QueueGaps {
    spans.sort_unstable_by_key(|s| (s.frame, s.start));
    let mut gaps = QueueGaps::default();
    let mut cur_frame = 0u64;
    let mut reach = 0u64;
    let mut last_sub = 0u64;
    for s in spans {
        if s.frame != cur_frame {
            cur_frame = s.frame;
            reach = s.end;
            last_sub = s.submission;
            continue;
        }
        if reach != 0 && s.start > reach {
            let gap = s.start - reach;
            gaps.all.add(gap);
            if s.submission != 0 && s.submission == last_sub {
                gaps.inside.add(gap);
            } else if s.clock == 0 {
                gaps.unknown.add(gap);
            } else {
                let cut = s.clock.clamp(reach, s.start);
                gaps.unsent.add(cut - reach);
                let sent_gap = s.start - cut;
                gaps.sent.add(sent_gap);
                gaps.sent_behind[usize::from(s.behind & 7)].add(sent_gap);
            }
        }
        if s.end >= reach {
            reach = s.end;
            last_sub = s.submission;
        }
    }
    gaps
}

#[derive(Clone, Copy)]
struct Snapshot {
    acc: [u64; N],
    drawn: u64,
    dispatched: u64,
    submissions: u64,
    pso_made: u64,
    pso_loaded: u64,
}

#[cfg(test)]
impl Default for Snapshot {
    fn default() -> Self {
        Self {
            acc: [0; N],
            drawn: 0,
            dispatched: 0,
            submissions: 0,
            pso_made: 0,
            pso_loaded: 0,
        }
    }
}

impl Snapshot {
    fn take() -> Self {
        let mut acc = [0u64; N];
        for (dst, src) in acc.iter_mut().zip(ACC.iter()) {
            *dst = src.load(Relaxed);
        }
        let [pso_made, pso_loaded, _, _] = crate::pipeline::host_counts();
        Self {
            acc,
            drawn: crate::draw::drawn(),
            dispatched: crate::draw::dispatched(),
            submissions: crate::host::submissions().0,
            pso_made,
            pso_loaded,
        }
    }

    fn delta(self, prev: Self) -> Self {
        let mut acc = [0u64; N];
        for i in 0..N {
            acc[i] = self.acc[i].saturating_sub(prev.acc[i]);
        }
        Self {
            acc,
            drawn: self.drawn.saturating_sub(prev.drawn),
            dispatched: self.dispatched.saturating_sub(prev.dispatched),
            submissions: self.submissions.saturating_sub(prev.submissions),
            pso_made: self.pso_made.saturating_sub(prev.pso_made),
            pso_loaded: self.pso_loaded.saturating_sub(prev.pso_loaded),
        }
    }
}

pub(crate) struct FrameProfiler {
    total_frames: u64,
    last_frame_at: Instant,
    prev_frame: Snapshot,
    window_start: Instant,
    window_frames: u64,
    window_max_ms: f64,
    prev_window: Snapshot,
    last_spike_frame: u64,
    suppressed_spikes: u64,
    spike_gpu_due: u64,
}

impl FrameProfiler {
    pub(crate) fn new() -> Self {
        let now = Instant::now();
        let snap = Snapshot::take();
        update_gpu_sample_arm(0);
        Self {
            total_frames: 0,
            last_frame_at: now,
            prev_frame: snap,
            window_start: now,
            window_frames: 0,
            window_max_ms: 0.0,
            prev_window: snap,
            last_spike_frame: 0,
            suppressed_spikes: 0,
            spike_gpu_due: 0,
        }
    }

    pub(crate) fn on_frame(&mut self) {
        if !enabled() {
            return;
        }
        let now = Instant::now();
        let frame_ms = now.duration_since(self.last_frame_at).as_secs_f64() * 1000.0;
        self.last_frame_at = now;
        self.total_frames += 1;
        self.window_frames += 1;
        if frame_ms > self.window_max_ms {
            self.window_max_ms = frame_ms;
        }

        let snap = Snapshot::take();
        let frame_delta = snap.delta(self.prev_frame);
        self.prev_frame = snap;

        let every = every_frames();
        let spike = self.total_frames > 1 && frame_ms >= spike_threshold_ms();
        let periodic = self.window_frames >= every;
        let spike_gpu_ready = self.spike_gpu_due != 0 && self.total_frames >= self.spike_gpu_due;
        let mut arm_spike_next = false;

        if spike {
            let cooldown_ok = self.last_spike_frame == 0
                || self.total_frames.saturating_sub(self.last_spike_frame) >= 10
                || spike_gpu_ready;
            if cooldown_ok {
                let gpu_win = if !periodic
                    && (matches!(gpu_prof_mode(), GpuProfMode::EveryFrame) || spike_gpu_ready)
                {
                    self.spike_gpu_due = 0;
                    Some(take_gpu_window())
                } else {
                    if !periodic && matches!(gpu_prof_mode(), GpuProfMode::Sample(n) if n > 1) && self.spike_gpu_due == 0 {
                        arm_spike_next = true;
                        self.spike_gpu_due = self.total_frames.saturating_add(2);
                    }
                    None
                };
                let tag = if self.suppressed_spikes > 0 {
                    format!("SPIKE +{}sup", self.suppressed_spikes)
                } else {
                    "SPIKE".to_owned()
                };
                self.suppressed_spikes = 0;
                self.last_spike_frame = self.total_frames;
                emit_report(&tag, self.total_frames, frame_ms, frame_ms, 1.0, &frame_delta, gpu_win);
            } else {
                self.suppressed_spikes += 1;
            }
        } else if spike_gpu_ready && !periodic {
            self.spike_gpu_due = 0;
            let gpu_win = Some(take_gpu_window());
            emit_report("SPIKE-GPU", self.total_frames, frame_ms, frame_ms, 1.0, &frame_delta, gpu_win);
        }
        if periodic {
            let win_ms = now.duration_since(self.window_start).as_secs_f64() * 1000.0;
            let count = self.window_frames as f64;
            let win_delta = snap.delta(self.prev_window);
            let gpu_win = Some(take_gpu_window());
            self.spike_gpu_due = 0;
            let tag = if self.suppressed_spikes > 0 {
                let s = self.suppressed_spikes;
                self.suppressed_spikes = 0;
                format!("{every}F +{s}sp")
            } else {
                format!("{every}F")
            };
            emit_report(&tag, self.total_frames, win_ms / count, self.window_max_ms, count, &win_delta, gpu_win);
            self.prev_window = snap;
            self.window_start = now;
            self.window_frames = 0;
            self.window_max_ms = 0.0;
        }
        if arm_spike_next {
            GPU_SAMPLE_FRAME.store(self.total_frames.saturating_add(1), Relaxed);
        } else {
            update_gpu_sample_arm(self.total_frames);
        }
    }
}

fn emit_report(
    kind: &str,
    frame: u64,
    avg_ms: f64,
    max_ms: f64,
    frames: f64,
    d: &Snapshot,
    gpu_win: Option<GpuSampleWindow>,
) {
    use Metric::*;
    let us_ms = |m: Metric| d.acc[m as usize] as f64 / 1000.0 / frames;
    let mb = |m: Metric| d.acc[m as usize] as f64 / (1024.0 * 1024.0) / frames;
    let cnt = |m: Metric| d.acc[m as usize] as f64 / frames;

    let fps = if avg_ms > 0.0 { 1000.0 / avg_ms } else { 0.0 };
    let draws_avg = d.drawn as f64 / frames;
    let disp_avg = d.dispatched as f64 / frames;
    let subs_avg = d.submissions as f64 / frames;
    let lists_gfx = cnt(ListsSentGfx);
    let lists_cmp = cnt(ListsSentCompute);
    let exec_gfx = cnt(ExecCallsGfx);
    let exec_cmp = cnt(ExecCallsCompute);

    let sub_lock = us_ms(SubLockUs);
    let sub_plan = us_ms(SubPlanUs);
    let sub_blocked = us_ms(SubBlockedUs);
    let sub_sweep = us_ms(SubSweepUs);
    let sub_begin = us_ms(SubBeginUs);
    let sub_ask = us_ms(SubAskOnceUs);
    let sub_steps = us_ms(SubStepsUs);
    let sub_preludes = us_ms(SubPreludesUs);
    let sub_flush = us_ms(SubFlushUs);
    let sub_snap = us_ms(SubSnapshotsUs);
    let sub_uploads = us_ms(SubUploadsUs);
    let sub_card_before = us_ms(SubCardBeforeUs);
    let sub_exec = us_ms(SubExecuteUs);
    let sub_after = us_ms(SubAfterUs);
    let sub_sync = us_ms(SubSyncUs);
    let sub_total = sub_lock + sub_plan + sub_blocked + sub_sweep + sub_begin + sub_ask + sub_steps
        + sub_preludes + sub_flush + sub_snap + sub_uploads + sub_card_before + sub_exec + sub_after + sub_sync;

    let q_call = us_ms(QueueCallUs);
    let join = us_ms(JoinUs);
    let most = us_ms(MostUs);
    let land = us_ms(LandUs);
    let release = us_ms(ReleaseUs);
    let copy_ms = us_ms(CopyUs);
    let copy_mb = mb(CopyBytes);
    let back_ms = us_ms(CopyBackUs);
    let back_mb = mb(CopyBackBytes);
    let heap_buf_ms = us_ms(HeapBufUs);
    let draw_bind_ms = us_ms(DrawBindUs);
    let host_api_ms = us_ms(HostApiUs);
    let frame_wait_ms = us_ms(FrameWaitUs);
    let present_ms = us_ms(PresentCallUs);
    let swap_ms = us_ms(PresentSwapUs);
    let sig_wait_ms = us_ms(SignalCallUs) + us_ms(WaitCallUs);

    let prep_ms = us_ms(PrepUs);
    let gpu_wait_ms = us_ms(GpuWaitUs);
    let wait_landings_ms = us_ms(WaitLandingsUs);
    let wait_lock_ms = us_ms(WaitLockUs);
    let stood_ms = us_ms(CardStoodUs);

    let idle_ms = us_ms(CardIdleUs);
    let behind_us_ms = us_ms(CardBehindUs);
    let title_idle_ms = (idle_ms - behind_us_ms).max(0.0);
    let both_ms = us_ms(CardBothUs);
    let wait_gfx_ms = us_ms(CardWaitGfxUs);
    let wait_cmp_ms = us_ms(CardWaitComputeUs);
    let busy_pct = if avg_ms > 0.0 {
        (100.0 * (1.0 - idle_ms / avg_ms)).clamp(0.0, 100.0)
    } else {
        0.0
    };

    let (alloc_alive, alloc_free) = crate::allocators::stats();
    let alloc_used = cnt(AllocUsed);
    let alloc_lists = cnt(AllocLists);
    let alloc_reset = cnt(AllocReset);
    let alloc_skipped = cnt(AllocSkipped);
    let [pso_made_total, pso_loaded_total, pso_making, pso_waiting] = crate::pipeline::host_counts();

    let mut out = String::with_capacity(3072);
    let _ = writeln!(
        out,
        "=== FRAME PROFILE #{frame} [{kind}] | {avg_ms:.1} ms ({fps:.1} fps, max={max_ms:.1} ms) | draws={draws_avg:.0} disp={disp_avg:.0} subs={subs_avg:.0} lists={:.0} (gfx={lists_gfx:.0}/{exec_gfx:.0} calls, cmp={lists_cmp:.0}/{exec_cmp:.0} calls) | drop={:.0} ind_drop={:.0} ===",
        lists_gfx + lists_cmp,
        cnt(DroppedDraws),
        cnt(IndirectDropped),
    );
    let _ = writeln!(out, "[CPU SUBMIT & ENGINE (ms/frame)]");
    let _ = writeln!(
        out,
        "  submit_stages  {sub_total:5.1} ms  (prep={prep_ms:.1} | lock={sub_lock:.1} plan={sub_plan:.1} blk={sub_blocked:.1} swp={sub_sweep:.1} beg={sub_begin:.1} watch={sub_ask:.1} steps={sub_steps:.1} prel={sub_preludes:.1} flush={sub_flush:.1} snap={sub_snap:.1} up={sub_uploads:.1} cb={sub_card_before:.1} exec={sub_exec:.1} after={sub_after:.1} sync={sub_sync:.1})"
    );
    let _ = writeln!(
        out,
        "  queue_&_land   {:5.1} ms  (queue={q_call:.1} join={join:.1} most={most:.1} land={land:.1} rel={release:.1} sig/wait={sig_wait_ms:.1} | copy={copy_ms:.1} ms/{copy_mb:.1} MB back={back_ms:.1} ms/{back_mb:.1} MB heap_buf={heap_buf_ms:.1} ms)",
        q_call + join + most + land + release + sig_wait_ms,
    );
    let _ = writeln!(
        out,
        "  draw_bind(thr) {draw_bind_ms:5.1} ms  | host_d3d12_api={host_api_ms:.1} ms | present={present_ms:.1} ms (swap={swap_ms:.1} ms) | frame_wait={frame_wait_ms:.1} ms"
    );
    let _ = writeln!(
        out,
        "  gpu_sync_wait  {gpu_wait_ms:5.1} ms  (landings_wait={wait_landings_ms:.1} ms, lock_wait={wait_lock_ms:.1} ms, stood={stood_ms:.1} ms)"
    );
    let _ = writeln!(
        out,
        "  allocators     used={alloc_used:.0} opened={alloc_lists:.0} ({:.1}/alloc) reset={alloc_reset:.0} skipped={alloc_skipped:.0} alive={alloc_alive} ({alloc_free} free) | pipelines={} (making={pso_making} queued={} +{}/+{})",
        alloc_lists / alloc_used.max(1.0),
        pso_made_total + pso_loaded_total,
        pso_waiting.saturating_sub(pso_making),
        d.pso_made,
        d.pso_loaded,
    );

    let _ = writeln!(
        out,
        "[GPU ACTIVE & GAPS | busy={busy_pct:.0}% | idle_gap={idle_ms:.1} ms (behind_us={behind_us_ms:.1} ms, title={title_idle_ms:.1} ms) | both_q={both_ms:.1} ms | wait_other(gfx={wait_gfx_ms:.1} cmp={wait_cmp_ms:.1} ms)]"
    );
    let single_sample = matches!(gpu_prof_mode(), GpuProfMode::Sample(n) if n > 1);
    match gpu_win.and_then(|w| collapse_gpu_window(w, single_sample)) {
        Some((win, sample_div, sample_tag)) => {
            let host = crate::host::host_if_initialized();
            let mut q_ms = [0.0f64; 2];
            let mut q_kinds = [0usize; 2];
            let mut q_gaps_txt = [String::new(), String::new()];
            let mut all_ops: Vec<(f64, f64, f64, String)> = Vec::new();
            let mut last_stage: HashMap<String, f64> = HashMap::new();

            for q in 0..2 {
                let hz = host.and_then(|h| h.queue_clock(q)).map(|(_, hz)| hz).filter(|&hz| hz != 0);
                let Some(hz) = hz else { continue };
                let to_ms = |ticks: u64| ticks as f64 * 1e3 / hz as f64;
                q_kinds[q] = win.sums[q].len();
                let sum_ticks: u64 = win.sums[q].values().map(|s| s.ticks).sum();
                q_ms[q] = to_ms(sum_ticks) / sample_div;
                let tag = ["", " (cmp)"][q];
                for (name, s) in &win.sums[q] {
                    let op_ms = to_ms(s.ticks) / sample_div;
                    if let Some(programs) = name.strip_prefix("draws: ") {
                        let last = programs.rsplit(" + ").next().unwrap_or(programs);
                        *last_stage.entry(last.to_owned()).or_default() += op_ms;
                    }
                    all_ops.push((op_ms, s.stretches as f64 / sample_div, to_ms(s.longest), format!("{name}{tag}")));
                }
                let gaps = compute_queue_gaps(win.spans[q].clone());
                let rb_ms = to_ms(win.read_backs[q].ticks * crate::cardzones::PROBE_EVERY) / sample_div;
                let g_all = to_ms(gaps.all.ticks) / sample_div;
                let g_in = to_ms(gaps.inside.ticks) / sample_div;
                let g_un = to_ms(gaps.unsent.ticks) / sample_div;
                let g_sent = to_ms(gaps.sent.ticks) / sample_div;
                let g_copy = to_ms(gaps.sent_behind[usize::from(crate::cardzones::WAIT_COPY)].ticks) / sample_div;
                let g_other = to_ms(gaps.sent_behind[usize::from(crate::cardzones::WAIT_OTHER)].ticks) / sample_div;
                let g_fetch = to_ms(gaps.sent_behind[usize::from(crate::cardzones::WAIT_FETCH)].ticks) / sample_div;
                let g_none = to_ms(gaps.sent_behind[0].ticks) / sample_div;
                let g_unk = to_ms(gaps.unknown.ticks) / sample_div;
                q_gaps_txt[q] = format!(
                    "{g_all:.1} ms (in={g_in:.1} unsent={g_un:.1} sent={g_sent:.1} [copy={g_copy:.1} other={g_other:.1} fetch={g_fetch:.1} none={g_none:.1}] unk={g_unk:.1} rb={rb_ms:.1})"
                );
            }

            let total_ops_ms = q_ms[0] + q_ms[1];
            let _ = writeln!(
                out,
                "  {sample_tag}: gfx_q={:.1} ms ({} kinds) | cmp_q={:.1} ms ({} kinds) | full_marks={:.1}",
                q_ms[0],
                q_kinds[0],
                q_ms[1],
                q_kinds[1],
                win.full_marks as f64 / sample_div,
            );
            let _ = writeln!(out, "  between_lists: gfx={} | cmp={}", q_gaps_txt[0], q_gaps_txt[1]);

            all_ops.sort_by(|a, b| b.0.total_cmp(&a.0));
            let top_n = all_ops.len().min(15);
            let mut top_ms = 0.0f64;
            for (rank, (op_ms, stretches, longest, name)) in all_ops[..top_n].iter().enumerate() {
                top_ms += *op_ms;
                let pct = if total_ops_ms > 0.0 { *op_ms * 100.0 / total_ops_ms } else { 0.0 };
                let mark = if rank == 0 && pct >= 15.0 { "  <-- BOTTLENECK" } else { "" };
                let label: String = if name.len() > 54 {
                    format!("{}...", &name[..51])
                } else {
                    name.clone()
                };
                let _ = writeln!(
                    out,
                    "  {:2}. {:<54} {:5.2} ms ({:4.1}%) | n={:5.1} | max={:5.2} ms{mark}",
                    rank + 1,
                    label,
                    op_ms,
                    pct,
                    stretches,
                    longest,
                );
            }
            if all_ops.len() > top_n {
                let rest_cnt = all_ops.len() - top_n;
                let rest_ms = (total_ops_ms - top_ms).max(0.0);
                let _ = writeln!(out, "  ... (other {rest_cnt} ops: {rest_ms:.2} ms)");
            }
            if !last_stage.is_empty() {
                let mut stages: Vec<(String, f64)> = last_stage.into_iter().collect();
                stages.sort_by(|a, b| b.1.total_cmp(&a.1));
                let summary: Vec<String> = stages
                    .iter()
                    .take(8)
                    .map(|(n, ms)| format!("{n} {ms:.2} ms"))
                    .collect();
                let _ = writeln!(out, "  top_draw_stages (of {}): {}", stages.len(), summary.join(" | "));
            }
        }
        _ => {
            let note = match gpu_prof_mode() {
                GpuProfMode::Off => "disabled via LARP_GPU_PROF=0",
                GpuProfMode::Sample(_) => "per-shader Top-15 sampled on periodic boundaries",
                GpuProfMode::EveryFrame => "no GPU timestamps landed in this window",
            };
            let _ = writeln!(out, "  ({note})");
        }
    }

    let groups = crate::host::host_if_initialized().and_then(|h| h.video_memory_groups());
    let acct = crate::hostmem::now();
    let kept_mb = crate::mips::kept_bytes() >> 20;
    let card_mb = acct.total(crate::hostmem::Place::Card) >> 20;
    let ram_gb = crate::host::private_resident() as f64 / (1024.0 * 1024.0 * 1024.0);

    let _ = writeln!(out, "[VRAM & RAM (DXGI + Engine Pools)]");
    if let Some([own, shared]) = groups {
        let local_u = own[1] >> 20;
        let local_b = own[0] >> 20;
        let local_pct = if own[0] > 0 { own[1] as f64 * 100.0 / own[0] as f64 } else { 0.0 };
        let shared_u = shared[1] >> 20;
        let shared_b = shared[0] >> 20;
        let no_pool = (own[1] as i64 - acct.total(crate::hostmem::Place::Card) as i64) / (1 << 20);
        let target = crate::cardmem::figures().map_or(local_b, |f| f.target() >> 20);
        let _ = writeln!(
            out,
            "  DXGI Dedicated: {local_u} / {local_b} MiB ({local_pct:.1}%, target={target} MiB) | Shared: {shared_u} / {shared_b} MiB | no_pool={no_pool} MiB | RAM={ram_gb:.2} GiB"
        );
    } else {
        let _ = writeln!(out, "  DXGI unavailable | card_pools={card_mb} MiB | RAM={ram_gb:.2} GiB");
    }
    let pools_card: Vec<String> = acct
        .largest(crate::hostmem::Place::Card)
        .iter()
        .map(|&(p, b)| {
            if p == crate::hostmem::Pool::Streamed {
                format!("{}={} (kept={kept_mb})", p.name(), b >> 20)
            } else {
                format!("{}={}", p.name(), b >> 20)
            }
        })
        .collect();
    let _ = write!(
        out,
        "  Card pools ({card_mb} MiB, free={} [streamed_free={}]): {}",
        acct.free[0] >> 20,
        acct.streamed_free >> 20,
        pools_card.join(", "),
    );

    tracing::info!(target: "larp_gpu::profiler", "\n{out}");
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn monotonic_snapshot_deltas_never_underflow() {
        let before = get(Metric::CopyUs);
        add(Metric::CopyUs, 1500);
        add(Metric::CopyUs, 500);
        assert!(get(Metric::CopyUs).saturating_sub(before) >= 2000);
        let s1 = Snapshot { acc: [100; N], drawn: 50, dispatched: 10, submissions: 5, ..Default::default() };
        let s2 = Snapshot { acc: [160; N], drawn: 90, dispatched: 25, submissions: 12, ..Default::default() };
        let d = s2.delta(s1);
        assert_eq!(d.acc[0], 60);
        assert_eq!(d.drawn, 40);
        assert_eq!(d.dispatched, 15);
        assert_eq!(d.submissions, 7);
        let back = s1.delta(s2);
        assert_eq!(back.acc[0], 0);
        assert_eq!(back.drawn, 0);
    }

    #[test]
    fn gpu_prof_mode_parses_and_arms_penultimate_frame() {
        assert_eq!(parse_gpu_prof_mode(Some("0"), 60), GpuProfMode::Off);
        assert_eq!(parse_gpu_prof_mode(Some("1"), 60), GpuProfMode::EveryFrame);
        assert_eq!(parse_gpu_prof_mode(Some("auto"), 60), GpuProfMode::Sample(60));
        assert_eq!(parse_gpu_prof_mode(None, 60), GpuProfMode::Sample(60));
        assert_eq!(parse_gpu_prof_mode(Some("30"), 60), GpuProfMode::Sample(30));

        assert!(!should_arm_next_frame(57, GpuProfMode::Sample(60)));
        assert!(should_arm_next_frame(58, GpuProfMode::Sample(60)));
        assert!(!should_arm_next_frame(59, GpuProfMode::Sample(60)));
        assert!(should_arm_next_frame(118, GpuProfMode::Sample(60)));
        assert!(should_arm_next_frame(0, GpuProfMode::EveryFrame));
        assert!(!should_arm_next_frame(58, GpuProfMode::Off));
    }

    #[test]
    fn gpu_between_lists_gap_attribution_isolates_frames() {
        let gaps = compute_queue_gaps(vec![
            GpuSpan { frame: 59, start: 100, end: 200, submission: 1, clock: 90, behind: 0 },
            GpuSpan { frame: 59, start: 230, end: 300, submission: 1, clock: 90, behind: 0 },
            GpuSpan { frame: 59, start: 400, end: 500, submission: 2, clock: 340, behind: crate::cardzones::WAIT_OTHER },
            // Different frame must not produce a giant inter-frame gap.
            GpuSpan { frame: 119, start: 10_000, end: 10_100, submission: 90, clock: 9_990, behind: 0 },
        ]);
        assert_eq!(gaps.all.ticks, 130);
        assert_eq!(gaps.inside.ticks, 30);
        assert_eq!(gaps.unsent.ticks, 40);
        assert_eq!(gaps.sent.ticks, 60);
        assert_eq!(gaps.sent_behind[usize::from(crate::cardzones::WAIT_OTHER)].ticks, 60);
    }

    #[test]
    fn sample_collapse_discards_straggler_frame() {
        let mut win = GpuSampleWindow::default();
        let mut straggler = GpuFrameSample::default();
        straggler.sums[0].insert("compute old".into(), GpuSum { stretches: 1, ticks: 100, longest: 100 });
        straggler.spans[0].push(GpuSpan { frame: 59, start: 1, end: 2, submission: 1, clock: 1, behind: 0 });
        win.frames.insert(59, straggler);

        let mut current = GpuFrameSample::default();
        current.sums[0].insert("compute main".into(), GpuSum { stretches: 3, ticks: 900, longest: 400 });
        current.spans[0].push(GpuSpan { frame: 119, start: 10, end: 20, submission: 2, clock: 9, behind: 0 });
        current.spans[0].push(GpuSpan { frame: 119, start: 25, end: 35, submission: 2, clock: 9, behind: 0 });
        win.frames.insert(119, current);

        let (picked, div, tag) = collapse_gpu_window(win, true).unwrap();
        assert_eq!(div, 1.0);
        assert_eq!(tag, "sampled #119");
        assert_eq!(picked.sums[0]["compute main"].ticks, 900);
        assert!(!picked.sums[0].contains_key("compute old"));
    }
}
