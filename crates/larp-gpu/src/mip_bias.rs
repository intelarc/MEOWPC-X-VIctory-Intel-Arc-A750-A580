//! `LARP_MIP_BIAS`: opt-in texture LOD bias added to title samplers
//! (`CreateSampler` / `CreateSamplerX`), off by default.
//! - `auto`: `log2(render/display) - 1.0` while an upscaler is active
//! - `auto-soft`: `log2(render/display)` (Intel XeSS / AMD FSR formula)
//! - `<float>`: fixed bias offset

use std::sync::atomic::{AtomicBool, AtomicU32, Ordering::Relaxed};
use std::sync::{Mutex, OnceLock};
use std::time::{Duration, Instant};

use windows::Win32::Graphics::Direct3D12::*;

pub(crate) const SWITCH: &str = "LARP_MIP_BIAS";

const SUMMARY_SAMPLERS: u64 = 256;
const SUMMARY_AFTER: Duration = Duration::from_secs(30);
const MAX_OFFSET: f32 = 16.0;

static RENDER_RATIO: AtomicU32 = AtomicU32::new(0);
static SUMMARISED: AtomicBool = AtomicBool::new(false);

#[derive(Debug, Clone, Copy, PartialEq)]
pub(crate) enum Mode {
    Off,
    Auto,
    AutoSoft,
    Offset(f32),
}

pub(crate) fn parse(value: &str) -> Mode {
    let value = value.trim();
    if value.eq_ignore_ascii_case("auto") {
        return Mode::Auto;
    }
    if value.eq_ignore_ascii_case("auto-soft") {
        return Mode::AutoSoft;
    }
    match value.parse::<f32>() {
        Ok(v) if v.is_finite() => Mode::Offset(v.clamp(-MAX_OFFSET, MAX_OFFSET)),
        _ => Mode::Off,
    }
}

fn mode() -> Mode {
    static MODE: OnceLock<Mode> = OnceLock::new();
    *MODE.get_or_init(|| std::env::var(SWITCH).map_or(Mode::Off, |v| parse(&v)))
}

pub(crate) fn set_scale(ratio: Option<f32>) {
    let bits = ratio.filter(|r| r.is_finite() && *r > 0.0).map_or(0, f32::to_bits);
    RENDER_RATIO.store(bits, Relaxed);
}

fn render_ratio() -> Option<f32> {
    let bits = RENDER_RATIO.load(Relaxed);
    (bits != 0).then(|| f32::from_bits(bits))
}

fn describe(mode: Mode) -> String {
    match mode {
        Mode::Off => "off, the title's own bias".into(),
        Mode::Auto => "auto, log2(render/display) - 1 with upscaler on, else 0".into(),
        Mode::AutoSoft => "auto-soft, log2(render/display) with upscaler on, else 0".into(),
        Mode::Offset(v) => format!("offset {v:+.3}"),
    }
}

pub(crate) fn offset(mode: Mode, ratio: Option<f32>) -> f32 {
    let log = |ratio: Option<f32>| ratio.filter(|r| r.is_finite() && *r > 0.0).map(f32::log2);
    let v = match mode {
        Mode::Off => 0.0,
        Mode::Auto => log(ratio).map_or(0.0, |l| l - 1.0),
        Mode::AutoSoft => log(ratio).unwrap_or(0.0),
        Mode::Offset(v) => v,
    };
    if v.is_finite() { v.clamp(-MAX_OFFSET, MAX_OFFSET) } else { 0.0 }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Verdict {
    Changed,
    Same,
    Comparison,
    Reduction,
    FlatLod,
    Point,
}

fn apply(mut desc: D3D12_SAMPLER_DESC, offset: f32) -> (D3D12_SAMPLER_DESC, Verdict) {
    let filter = desc.Filter.0;
    let reduction = (filter >> 7) & 3;
    let verdict = if reduction == 1 || desc.ComparisonFunc != D3D12_COMPARISON_FUNC_NEVER {
        Verdict::Comparison
    } else if reduction != 0 {
        Verdict::Reduction
    } else if desc.MinLOD >= desc.MaxLOD {
        Verdict::FlatLod
    } else if filter & 0x40 == 0 && filter & 0x14 == 0 {
        Verdict::Point
    } else if offset == 0.0 {
        Verdict::Same
    } else {
        let bias = if desc.MipLODBias.is_nan() { 0.0 } else { desc.MipLODBias };
        let new = (bias + offset).clamp(D3D12_MIP_LOD_BIAS_MIN, D3D12_MIP_LOD_BIAS_MAX);
        if new == desc.MipLODBias {
            Verdict::Same
        } else {
            desc.MipLODBias = new;
            Verdict::Changed
        }
    };
    (desc, verdict)
}

const EDGES: [f32; 6] = [-1.0, -0.5, -0.01, 0.01, 0.5, 1.0];
const LABELS: [&str; 7] = ["<-1", "-1..-0.5", "-0.5..0", "0", "0..0.5", "0.5..1", ">1"];

#[derive(Default)]
struct Stats {
    first: Option<Instant>,
    announced: bool,
    summarised: bool,
    total: u64,
    buckets: [u64; 7],
    changed: u64,
    same: u64,
    kept: [u64; 4],
}

impl Stats {
    fn add(&mut self, own: f32, verdict: Verdict) {
        self.total += 1;
        let own = if own.is_nan() { 0.0 } else { own };
        self.buckets[EDGES.iter().position(|&e| own < e).unwrap_or(EDGES.len())] += 1;
        match verdict {
            Verdict::Changed => self.changed += 1,
            Verdict::Same => self.same += 1,
            Verdict::Comparison => self.kept[0] += 1,
            Verdict::Reduction => self.kept[1] += 1,
            Verdict::FlatLod => self.kept[2] += 1,
            Verdict::Point => self.kept[3] += 1,
        }
    }

    fn summary(&self) -> String {
        let hist = LABELS
            .iter()
            .zip(self.buckets)
            .map(|(l, n)| format!("{l}: {n}"))
            .collect::<Vec<_>>()
            .join(", ");
        format!(
            "LARP_MIP_BIAS: {} samplers; the title's own biases {hist}; changed {}, unchanged {}, kept: comparison {}, min/max {}, flat LOD {}, point {}",
            self.total, self.changed, self.same, self.kept[0], self.kept[1], self.kept[2], self.kept[3]
        )
    }
}

fn stats() -> &'static Mutex<Stats> {
    static STATS: OnceLock<Mutex<Stats>> = OnceLock::new();
    STATS.get_or_init(Mutex::default)
}

pub(crate) fn adjust_console(words: &[u32; 27]) -> D3D12_SAMPLER_DESC {
    adjust(crate::sampler::console(words))
}

pub(crate) fn adjust(desc: D3D12_SAMPLER_DESC) -> D3D12_SAMPLER_DESC {
    let mode = mode();
    if mode == Mode::Off {
        return desc;
    }
    let ratio = render_ratio();
    let (out, verdict) = apply(desc, offset(mode, ratio));
    if SUMMARISED.load(Relaxed) {
        return out;
    }
    let mut stats = stats().lock().unwrap_or_else(|e| e.into_inner());
    let first = *stats.first.get_or_insert_with(Instant::now);
    if !stats.announced {
        stats.announced = true;
        tracing::info!(
            "LARP_MIP_BIAS: {}; offset now {:+.3} (render/display {})",
            describe(mode),
            offset(mode, ratio),
            ratio.map_or("n/a, upscaler off".to_string(), |r| format!("{r:.3}"))
        );
    }
    stats.add(desc.MipLODBias, verdict);
    if !stats.summarised && (stats.total >= SUMMARY_SAMPLERS || first.elapsed() >= SUMMARY_AFTER) {
        stats.summarised = true;
        SUMMARISED.store(true, Relaxed);
        tracing::info!("{}", stats.summary());
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn desc(words: impl FnOnce(&mut [u32; 27])) -> D3D12_SAMPLER_DESC {
        let mut w = [0u32; 27];
        w[1] = 1;
        w[2] = 1;
        w[3] = 2;
        w[10] = 1000.0f32.to_bits();
        words(&mut w);
        crate::sampler::console(&w)
    }

    #[test]
    fn parse_and_offsets_and_filters() {
        assert_eq!(parse(""), Mode::Off);
        assert_eq!(parse("auto"), Mode::Auto);
        assert_eq!(parse("AUTO-SOFT"), Mode::AutoSoft);
        assert_eq!(parse("-1.5"), Mode::Offset(-1.5));
        assert!((offset(Mode::AutoSoft, Some(0.5)) - (-1.0)).abs() < 1e-3);
        assert!((offset(Mode::Auto, Some(0.5)) - (-2.0)).abs() < 1e-3);
        assert_eq!(offset(Mode::AutoSoft, None), 0.0);

        let own = desc(|w| w[11] = (-0.5f32).to_bits());
        let (d, v) = apply(own, -1.0);
        assert_eq!((d.MipLODBias, v), (-1.5, Verdict::Changed));

        let bias = 0.25f32.to_bits();
        assert_eq!(apply(desc(|w| (w[11], w[16]) = (bias, 4)), -2.0).1, Verdict::Comparison);
        assert_eq!(apply(desc(|w| (w[11], w[5]) = (bias, 1)), -2.0).1, Verdict::Reduction);
        assert_eq!(apply(desc(|w| (w[11], w[3]) = (bias, 0)), -2.0).1, Verdict::FlatLod);
        assert_eq!(apply(desc(|w| (w[11], w[1], w[2]) = (bias, 0, 0)), -2.0).1, Verdict::Point);
        assert_eq!(apply(desc(|w| (w[11], w[1], w[2], w[13]) = (bias, 3, 3, 8)), -2.0).1, Verdict::Changed);

        set_scale(Some(0.58));
        assert_eq!(render_ratio(), Some(0.58));
        set_scale(None);
        assert_eq!(render_ratio(), None);
    }
}
