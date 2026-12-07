//! Offline sharded pipeline prebuild front-end (`larp prebuild`).

use std::collections::HashSet;

use anyhow::Result;
use larp_hle::modules::d3d12x::{self, prebuild};

pub fn run(
    jobs: Option<usize>,
    shard: Option<String>,
    early_only: bool,
    compute_only: bool,
    igc_timeout: Option<u64>,
) -> Result<()> {
    let parsed_shard = match shard.as_deref() {
        Some(spec) => Some(prebuild::parse_shard(spec).map_err(anyhow::Error::msg)?),
        None => None,
    };
    let cfg = larp_core::Config::load()?;
    let shaders_dir = cfg.cache_subdir("shaders")?;
    let pipelines_dir = match larp_core::config::pipelines_override(
        std::env::var_os("LARP_PIPELINE_CACHE_DIR").as_deref(),
        None,
    ) {
        Some((dir, _)) => larp_core::config::cache_dir_at(&dir)?,
        None => cfg.cache_subdir("pipelines")?,
    };
    d3d12x::use_shader_cache(shaders_dir, pipelines_dir.clone());
    d3d12x::shader_replace::open().map_err(anyhow::Error::msg)?;

    let logical = std::thread::available_parallelism().map_or(4, |n| n.get());
    let default_jobs = if parsed_shard.is_some() { 3 } else { (logical / 2).clamp(2, 6) };
    let igc_timeout_s = igc_timeout
        .or_else(|| std::env::var("LARP_PREBUILD_TIMEOUT_S").ok().and_then(|v| v.trim().parse().ok()))
        .unwrap_or(prebuild::DEFAULT_IGC_TIMEOUT_S);
    let early_keys = if early_only {
        larp_game::early_pipeline_keys()
    } else {
        HashSet::new()
    };

    println!("cache        {}", pipelines_dir.display());
    let summary = prebuild::run_prebuild(prebuild::PrebuildOptions {
        jobs: jobs.unwrap_or(default_jobs),
        shard: parsed_shard,
        early_only,
        early_keys,
        compute_only,
        igc_timeout_s,
    })
    .map_err(anyhow::Error::msg)?;

    println!(
        "summary      {}/{} in {:.1}s (compiled={}, cached={}, bad={}, failed={})",
        summary.compiled + summary.skipped_on_disk + summary.failed,
        summary.shard_total,
        summary.elapsed_s,
        summary.compiled,
        summary.skipped_on_disk,
        summary.skipped_bad,
        summary.failed
    );
    Ok(())
}
