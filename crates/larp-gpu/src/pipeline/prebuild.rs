//! Offline sharded pipeline prebuilder (`larp prebuild`).
//!
//! Reads the title pipeline catalog (`created-pipelines.bin` +
//! `created-shaders.bin`) already captured in `<cache>/pipelines`, compiles
//! missing host PSOs directly into `<cache>/pipelines/blobs-windows-v1-...`
//! via `GetCachedBlob()`, and drops each PSO immediately to keep RAM flat.
//!
//! Multi-process sharding (`--shard INDEX/TOTAL`) is lock-free because both
//! `larp-pipeline` shader cache entries and `blobs.rs` PSO entries use
//! PID-scoped atomic temp-and-rename writes. A per-pipeline IGC hang watchdog
//! records hung pipelines to `warm-bad.txt` and exits with code 3 so an outer
//! shard supervisor can restart only the affected shard.

use std::collections::{HashMap, HashSet};
use std::io::Write;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};
use std::sync::{Arc, Mutex, OnceLock};
use std::time::{Duration, Instant};

use super::host::{GraphicsState, HostPipeline};
use super::{Shader, blobs, created, make};

/// Pipelines that hung Intel IGC (`<key> <shaders> <reason>`, one per line).
pub const BAD_FILE: &str = "warm-bad.txt";
/// Pipelines that crashed the host driver when compiled alone (`<key>` per line).
pub const CRASHED_FILE: &str = "prebuild-crashed.txt";
/// Exit code emitted by the IGC hang watchdog so shard supervisors can auto-resume.
pub const WATCHDOG_EXIT_CODE: i32 = 3;
/// Default per-pipeline IGC hang timeout in seconds (0 disables).
pub const DEFAULT_IGC_TIMEOUT_S: u64 = 90;

#[derive(Debug, Clone)]
pub struct PrebuildOptions {
    pub jobs: usize,
    pub shard: Option<(usize, usize)>,
    pub early_only: bool,
    pub early_keys: HashSet<String>,
    pub compute_only: bool,
    pub igc_timeout_s: u64,
}

#[derive(Debug, Default, Clone, Copy)]
pub struct PrebuildSummary {
    pub catalog_total: usize,
    pub filtered_total: usize,
    pub shard_total: usize,
    pub skipped_on_disk: usize,
    pub skipped_bad: usize,
    pub compiled: usize,
    pub failed: usize,
    pub elapsed_s: f64,
}

/// Checks whether a pipeline key is listed in `warm-bad.txt` or
/// `prebuild-crashed.txt` inside the active pipeline cache folder.
/// Set `LARP_IGNORE_WARM_BAD=1` to bypass this skip list.
pub(super) fn bad_key_reason(key: &str) -> Option<&'static str> {
    static SKIP: OnceLock<(HashSet<String>, HashSet<String>)> = OnceLock::new();
    let (bad, crashed) = SKIP.get_or_init(|| {
        if std::env::var("LARP_IGNORE_WARM_BAD")
            .is_ok_and(|v| matches!(v.trim(), "1" | "true" | "on"))
        {
            return (HashSet::new(), HashSet::new());
        }
        let Some(dir) = blobs::dir() else {
            return (HashSet::new(), HashSet::new());
        };
        let bad = read_key_tokens(&dir.join(BAD_FILE));
        let crashed = read_key_tokens(&dir.join(CRASHED_FILE));
        if !bad.is_empty() || !crashed.is_empty() {
            tracing::info!(
                warm_bad = bad.len(),
                crashed = crashed.len(),
                "pipelines: skipping keys recorded in warm-bad.txt / prebuild-crashed.txt (LARP_IGNORE_WARM_BAD=1 to retry)"
            );
        }
        (bad, crashed)
    });
    if bad.contains(key) {
        return Some("listed in warm-bad.txt (IGC hang/timeout)");
    }
    if crashed.contains(key) {
        return Some("listed in prebuild-crashed.txt (driver crash)");
    }
    None
}

struct Job {
    key: String,
    is_compute: bool,
    quad: bool,
    shaders: Vec<Arc<Shader>>,
    graphics: Option<Arc<GraphicsState>>,
}

pub fn parse_shard(spec: &str) -> Result<(usize, usize), String> {
    let Some((idx_s, total_s)) = spec.split_once('/') else {
        return Err(format!("invalid --shard '{spec}': expected INDEX/TOTAL (e.g. 0/4)"));
    };
    let idx: usize = idx_s
        .trim()
        .parse()
        .map_err(|_| format!("invalid --shard index in '{spec}'"))?;
    let total: usize = total_s
        .trim()
        .parse()
        .map_err(|_| format!("invalid --shard total in '{spec}'"))?;
    if total == 0 || idx >= total {
        return Err(format!(
            "invalid --shard '{spec}': require 0 <= INDEX < TOTAL and TOTAL >= 1"
        ));
    }
    Ok((idx, total))
}

pub fn run_prebuild(opts: PrebuildOptions) -> Result<PrebuildSummary, String> {
    let started = Instant::now();
    blobs::set_prebuild_active(true);
    let dir = blobs::dir()
        .cloned()
        .ok_or_else(|| "pipeline cache directory is not configured".to_owned())?;
    let shard_label = opts
        .shard
        .map_or_else(String::new, |(i, n)| format!("[shard {i}/{n}] "));
    let inflight_file = opts.shard.map_or_else(
        || "prebuild-inflight.txt".to_owned(),
        |(i, _)| format!("prebuild-inflight-s{i}.txt"),
    );

    // Initialize host D3D12 device and probe view heap limit identically to `larp run`
    // so shader cache keys, wave width, Intel guards, and blob folder match 1:1.
    crate::host::host().ok_or_else(|| "failed to initialize host D3D12 device".to_owned())?;
    crate::descriptor::host::probe_view_limit();

    let list_bytes = std::fs::read(dir.join("created-pipelines.bin")).unwrap_or_default();
    let container_bytes = std::fs::read(dir.join("created-shaders.bin")).unwrap_or_default();
    let (mut stored, _) = created::ListedShaders::new(&container_bytes);
    let mut states = created::GraphicsStates::default();
    let quad_keys = created::quads();
    let drawn_keys = created::drawn();

    let bad = read_key_tokens(&dir.join(BAD_FILE));
    let mut crashed = read_key_tokens(&dir.join(CRASHED_FILE));
    let suspects: HashSet<String> = read_key_tokens(&dir.join(&inflight_file))
        .into_iter()
        .filter(|k| !bad.contains(k) && !crashed.contains(k))
        .collect();
    if suspects.len() == 1
        && let Some(key) = suspects.iter().next()
        && crashed.insert(key.clone())
    {
        append_line(&dir.join(CRASHED_FILE), key);
    }
    if !bad.is_empty() || !crashed.is_empty() || !suspects.is_empty() {
        eprintln!(
            "{shard_label}crashes      {} warm-bad + {} crashed skipped, {} suspects isolated first",
            bad.len(),
            crashed.len(),
            suspects.len()
        );
    }

    let filter_tokens: Vec<String> = std::env::var("LARP_PREBUILD_FILTER")
        .unwrap_or_default()
        .split(',')
        .map(|s| s.trim().to_ascii_lowercase())
        .filter(|s| !s.is_empty())
        .collect();

    let mut all_jobs: Vec<Job> = Vec::new();
    let mut seen_keys: HashSet<String> = HashSet::new();
    let mut catalog_total = 0usize;
    let mut skipped_bad = 0usize;
    let mut missing_shader = 0usize;

    created::visit_listed(&list_bytes, |item| {
        catalog_total += 1;
        let shaders: Option<Vec<Arc<Shader>>> = item
            .shaders()
            .iter()
            .map(|&(stage, hash)| stored.resolve(stage, hash))
            .collect();
        let Some(shaders) = shaders else {
            missing_shader += 1;
            return;
        };
        if shaders.is_empty()
            || super::skipped_shader(&shaders).is_some()
            || make::left_out(&shaders).is_some()
        {
            return;
        }
        let is_compute = matches!(shaders.as_slice(), [only] if only.stage == "compute");
        if opts.compute_only && !is_compute {
            return;
        }
        let key = item.key_cached(&mut states);
        if !filter_tokens.is_empty()
            && !filter_tokens.iter().any(|tok| {
                key.eq_ignore_ascii_case(tok)
                    || shaders.iter().any(|s| s.hash.eq_ignore_ascii_case(tok) || s.stage.eq_ignore_ascii_case(tok))
            })
        {
            return;
        }
        if !seen_keys.insert(key.clone()) {
            return;
        }
        if bad.contains(&key) || crashed.contains(&key) {
            skipped_bad += 1;
            return;
        }
        let wants_quad = !is_compute && quad_keys.contains(&key);
        if opts.early_only && !opts.early_keys.contains(&key) && !drawn_keys.contains(&key) {
            return;
        }
        let (graphics, _) = item.graphics_cached(&mut states);
        all_jobs.push(Job {
            key: key.clone(),
            is_compute,
            quad: false,
            shaders: shaders.clone(),
            graphics: graphics.clone(),
        });
        if wants_quad {
            let qkey = blake3::hash(format!("{key} quad mask").as_bytes()).to_hex()[..32].to_owned();
            if !bad.contains(&qkey) && !crashed.contains(&qkey) {
                all_jobs.push(Job {
                    key: qkey,
                    is_compute: false,
                    quad: true,
                    shaders,
                    graphics,
                });
            }
        }
    });
    if catalog_total == 0 {
        return Err(format!(
            "no pipelines found in {} (launch the game once to the menu for ~5s so larp records created-pipelines.bin)",
            dir.join("created-pipelines.bin").display()
        ));
    }

    // Deterministic order: compute first, then key. Strided sharding distributes
    // both compute and graphics pipelines evenly across all shards.
    all_jobs.sort_unstable_by(|a, b| (!a.is_compute, &a.key).cmp(&(!b.is_compute, &b.key)));
    let filtered_total = all_jobs.len();

    let mut suspect_jobs = Vec::new();
    let mut shard_jobs = Vec::new();
    for job in all_jobs {
        let in_shard = opts
            .shard
            .is_none_or(|(idx, total)| shard_for_key(&job.key, total) == idx);
        if !in_shard {
            continue;
        }
        if suspects.contains(&job.key) {
            suspect_jobs.push(job);
        } else {
            shard_jobs.push(job);
        }
    }

    let shard_total = suspect_jobs.len() + shard_jobs.len();
    let threads = opts.jobs.max(1);
    eprintln!(
        "{shard_label}pipelines    {} catalog ({} missing shader) -> {} selected, {} in shard on {} threads (igc_timeout={}s)",
        catalog_total,
        missing_shader,
        filtered_total,
        shard_total,
        threads,
        opts.igc_timeout_s
    );

    let inflight: Arc<Mutex<HashMap<String, (Instant, String)>>> = Arc::new(Mutex::new(HashMap::new()));
    let done_flag = Arc::new(AtomicBool::new(false));
    let inflight_path = dir.join(&inflight_file);
    let watchdog_handle = (opts.igc_timeout_s > 0).then(|| {
        spawn_watchdog(
            dir.clone(),
            shard_label.clone(),
            Arc::clone(&inflight),
            Arc::clone(&done_flag),
            Duration::from_secs(opts.igc_timeout_s),
        )
    });

    let compiled = AtomicUsize::new(0);
    let skipped_on_disk = AtomicUsize::new(0);
    let failed = AtomicUsize::new(0);
    let completed = AtomicUsize::new(0);
    let last_report = Mutex::new(Instant::now());

    let execute_job = |job: &Job| {
        while blobs::queued_writes() > 256 {
            std::thread::sleep(Duration::from_millis(10));
        }
        let label = job
            .shaders
            .iter()
            .map(|s| format!("{}:{}", s.stage, s.hash))
            .collect::<Vec<_>>()
            .join("+");
        {
            let mut g = inflight.lock().unwrap_or_else(|e| e.into_inner());
            g.insert(job.key.clone(), (Instant::now(), label));
            write_inflight(&inflight_path, &g);
        }
        let (made, passed) = blobs::unless_on_disk_any(|| {
            HostPipeline::new(&job.shaders, job.graphics.as_deref(), job.quad)
        });
        let ok = made.is_some();
        drop(made);
        {
            let mut g = inflight.lock().unwrap_or_else(|e| e.into_inner());
            g.remove(&job.key);
            write_inflight(&inflight_path, &g);
        }
        if passed {
            skipped_on_disk.fetch_add(1, Ordering::Relaxed);
        } else if ok {
            compiled.fetch_add(1, Ordering::Relaxed);
        } else {
            failed.fetch_add(1, Ordering::Relaxed);
            if let Some(h) = crate::host::host() {
                // SAFETY: read-only device-removed query on a live device.
                let reason = unsafe { h.device.GetDeviceRemovedReason() };
                if let Err(e) = reason {
                    let label = job
                        .shaders
                        .iter()
                        .map(|s| format!("{}:{}", s.stage, s.hash))
                        .collect::<Vec<_>>()
                        .join("+");
                    eprintln!(
                        "{shard_label}DEVICE REMOVED during {} [{}]: {e}",
                        job.key, label
                    );
                    std::process::exit(4);
                }
            }
        }
        let done = completed.fetch_add(1, Ordering::Relaxed) + 1;
        if let Ok(mut last) = last_report.try_lock()
            && (last.elapsed() >= Duration::from_secs(5) || done == shard_total)
        {
            *last = Instant::now();
            let secs = started.elapsed().as_secs_f64().max(0.001);
            let c = compiled.load(Ordering::Relaxed);
            let s = skipped_on_disk.load(Ordering::Relaxed);
            let f = failed.load(Ordering::Relaxed);
            eprintln!(
                "{shard_label}pipelines    {done}/{shard_total} (compiled {c}, cached {s}, failed {f}), {secs:.0} s ({:.1}/s)",
                done as f64 / secs
            );
        }
    };

    // Run crash suspects alone first so any genuine driver crasher is isolated to 1 key.
    for job in &suspect_jobs {
        execute_job(job);
    }

    let next = AtomicUsize::new(0);
    std::thread::scope(|s| {
        for _ in 0..threads.min(shard_jobs.len()) {
            s.spawn(|| {
                while let Some(job) = shard_jobs.get(next.fetch_add(1, Ordering::Relaxed)) {
                    execute_job(job);
                }
            });
        }
    });

    done_flag.store(true, Ordering::Relaxed);
    if let Some(handle) = watchdog_handle {
        let _ = handle.join();
    }
    let remaining_writes = blobs::flush_writes(Duration::from_secs(120));
    let _ = std::fs::remove_file(&inflight_path);

    let elapsed_s = started.elapsed().as_secs_f64();
    let summary = PrebuildSummary {
        catalog_total,
        filtered_total,
        shard_total,
        skipped_on_disk: skipped_on_disk.load(Ordering::Relaxed),
        skipped_bad,
        compiled: compiled.load(Ordering::Relaxed),
        failed: failed.load(Ordering::Relaxed),
        elapsed_s,
    };
    eprintln!(
        "{shard_label}done         {}/{} in {:.1} s (compiled {}, cached {}, bad {}, failed {}, unwritten_blobs {})",
        summary.compiled + summary.skipped_on_disk + summary.failed,
        summary.shard_total,
        summary.elapsed_s,
        summary.compiled,
        summary.skipped_on_disk,
        summary.skipped_bad,
        summary.failed,
        remaining_writes
    );
    Ok(summary)
}

fn spawn_watchdog(
    dir: PathBuf,
    shard_label: String,
    inflight: Arc<Mutex<HashMap<String, (Instant, String)>>>,
    done: Arc<AtomicBool>,
    timeout: Duration,
) -> std::thread::JoinHandle<()> {
    std::thread::Builder::new()
        .name("larp-prebuild-watchdog".into())
        .spawn(move || {
            while !done.load(Ordering::Relaxed) {
                std::thread::sleep(Duration::from_secs(2));
                if done.load(Ordering::Relaxed) {
                    break;
                }
                let hung = {
                    let g = inflight.lock().unwrap_or_else(|e| e.into_inner());
                    g.iter()
                        .find(|(_, (since, _))| since.elapsed() >= timeout)
                        .map(|(k, (since, label))| (k.clone(), since.elapsed().as_secs(), label.clone()))
                };
                if let Some((key, secs, label)) = hung {
                    let line = format!("{key} {label} igc_timeout_{secs}s");
                    append_line(&dir.join(BAD_FILE), &line);
                    let unwritten = blobs::flush_writes(Duration::from_secs(3));
                    eprintln!(
                        "{shard_label}WATCHDOG: pipeline {key} [{label}] hung in host driver / IGC for {secs} s; added to {BAD_FILE} (unwritten_blobs={unwritten}) and exiting (code {WATCHDOG_EXIT_CODE})"
                    );
                    std::process::exit(WATCHDOG_EXIT_CODE);
                }
            }
        })
        .expect("spawn prebuild watchdog thread")
}

fn read_key_tokens(path: &Path) -> HashSet<String> {
    std::fs::read_to_string(path)
        .unwrap_or_default()
        .lines()
        .filter_map(|l| {
            let trimmed = l.trim();
            if trimmed.is_empty() || trimmed.starts_with('#') {
                return None;
            }
            trimmed.split_whitespace().next().map(str::to_owned)
        })
        .collect()
}

fn append_line(path: &Path, line: &str) {
    if let Ok(mut f) = std::fs::OpenOptions::new().create(true).append(true).open(path) {
        let _ = writeln!(f, "{line}");
        let _ = f.flush();
    }
}

fn write_inflight(path: &Path, map: &HashMap<String, (Instant, String)>) {
    let mut buf = String::new();
    for key in map.keys() {
        buf.push_str(key);
        buf.push('\n');
    }
    let _ = std::fs::write(path, buf);
}

fn shard_for_key(key: &str, total: usize) -> usize {
    let total = total.max(1) as u64;
    let hash = key
        .get(..16)
        .and_then(|prefix| u64::from_str_radix(prefix, 16).ok())
        .unwrap_or_else(|| {
            let b = blake3::hash(key.as_bytes());
            u64::from_le_bytes(b.as_bytes()[..8].try_into().unwrap_or_default())
        });
    (hash % total) as usize
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parse_shard_validates_bounds() {
        assert_eq!(parse_shard("0/4").unwrap(), (0, 4));
        assert_eq!(parse_shard("3/4").unwrap(), (3, 4));
        assert_eq!(parse_shard("0/1").unwrap(), (0, 1));
        assert!(parse_shard("4/4").is_err());
        assert!(parse_shard("0/0").is_err());
        assert!(parse_shard("bad").is_err());
    }

    #[test]
    fn shard_for_key_is_stable_across_removals() {
        let keys = [
            "0000000000000000aaaaaaaaaaaaaaaa",
            "0000000000000001bbbbbbbbbbbbbbbb",
            "0000000000000002cccccccccccccccc",
            "0000000000000003dddddddddddddddd",
            "5ca4abc47a760c503137a6437457bbb7",
        ];
        let before: Vec<_> = keys.iter().map(|k| shard_for_key(k, 4)).collect();
        assert_eq!(before[0..4], [0, 1, 2, 3]);
        // Removing any key from the list never changes another key's shard assignment.
        let after: Vec<_> = keys.iter().skip(1).map(|k| shard_for_key(k, 4)).collect();
        assert_eq!(after, before[1..]);
    }
}
