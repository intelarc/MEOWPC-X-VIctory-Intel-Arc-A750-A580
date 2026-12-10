//! Exports the two data symbols the D3D12 loader reads to pick the Agility
//! SDK's runtime (`src/agility.rs`), and compiles the replacement shaders.
//!
//! The replacement shaders (`shaders/replace/`, its `README.md`) are loaded
//! by the layer from `target/shader-replace/`, compiled. They are compiled
//! here so that no build of the program leaves them out or behind their
//! sources: each `<16 hex>.<stage>.hlsl` into `<16 hex>.<stage>.dxil` when
//! that is missing or older than the source, any include (`*.hlsli`, `*.h`
//! under `shaders/`), or the compiler; and a `.views` or `.interface` file
//! beside a source of the same name is copied beside the output. A file that fails,
//! is misnamed, or names no source, and a subdirectory under
//! `shaders/replace`, fails the build.
//!
//! The compiler is dxc: the one `DXC` names, else on a Windows host the
//! newest of the Windows Kits, else `dxc` on the path: the file `PATH` (with
//! `PATHEXT` on Windows) gives for it, as for a bare name in `DXC`
//! (`build_support/dxc_path.rs`). Flags: `-O3` (dxc's
//! default, stated); validation on, which also writes the container's hash
//! (native D3D12 refuses a container without one outside developer mode);
//! `-Qstrip_reflect` drops the reflection part, which no runtime reads;
//! `-Qstrip_debug` defensively ensures no debug container section is emitted
//! (without `-Zi`/`-Zs`, current SDK 10.0.26100 emits none, keeping `.dxil`
//! outputs byte-for-byte identical).
//!
//! The script runs again when anything under `shaders/` changes, when the
//! resolved dxc.exe does (with `DXC`, and `PATH` and `PATHEXT` when the
//! compiler is found by them; one that is no file cannot be watched, and the
//! build warns), and when the output folder does: a compiled file
//! taken out of it (to see a fault go with a replacement) is put back by the
//! next build. A build that wrote into that folder is therefore followed by
//! one more run of the script, which writes nothing.

use std::collections::HashSet;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::time::SystemTime;

/// The commit the program is built from, for the first line of its log
/// (`src/header.rs`): `LARP_COMMIT` where the build sets it (a source
/// archive has no repository), else what git says of the checkout, with
/// `-dirty` when tracked files differ from it. "unknown" without either.
fn source_commit() {
    println!("cargo:rerun-if-env-changed=LARP_COMMIT");
    println!("cargo:rerun-if-env-changed=LARP_BUILD");
    let git = |args: &[&str]| -> Option<String> {
        let out = Command::new("git").args(args).output().ok()?;
        let text = String::from_utf8(out.stdout).ok()?;
        (out.status.success() && !text.trim().is_empty()).then(|| text.trim().to_owned())
    };
    // A commit or a checkout moves HEAD's log (a linked worktree has its own).
    for file in ["HEAD", "logs/HEAD"] {
        if let Some(path) = git(&["rev-parse", "--git-path", file]) {
            println!("cargo:rerun-if-changed={path}");
        }
    }
    let commit = std::env::var("LARP_COMMIT").ok().filter(|c| !c.trim().is_empty()).or_else(|| {
        let commit = git(&["rev-parse", "--short=12", "HEAD"])?;
        let dirty = Command::new("git").args(["diff", "--quiet", "HEAD"]).status().is_ok_and(|s| !s.success());
        Some(if dirty { format!("{commit}-dirty") } else { commit })
    });
    let commit = commit.unwrap_or_else(|| "unknown".to_owned());
    let commit: String = commit.trim().chars().filter(|c| c.is_ascii_alphanumeric() || matches!(c, '-' | '.' | '_')).collect();
    println!("cargo:rustc-env=LARP_COMMIT_BUILT={commit}");
}

#[path = "build_support/shader_sources.rs"]
mod shader_sources;
#[path = "build_support/dxc_path.rs"]
mod dxc_path;
use shader_sources::source_files;

fn main() {
    println!("cargo:rerun-if-changed=build.rs");
    source_commit();
    if std::env::var("CARGO_CFG_TARGET_ENV").as_deref() == Ok("msvc") {
        println!("cargo:rustc-link-arg-bins=/EXPORT:D3D12SDKVersion,DATA");
        println!("cargo:rustc-link-arg-bins=/EXPORT:D3D12SDKPath,DATA");
        // A `winmm.dll` proxy beside the program is loaded by `mods::load_all`,
        // not while Windows starts the process: mods that read the host's
        // name then see `LARP_HOST_NAME` (`src/host_name.rs`).
        println!("cargo:rustc-link-arg-bins=/DELAYLOAD:winmm.dll");
        // Windows reads `D3D12SDKVersion` when `d3d12.dll` is loaded: on
        // its first use, after `agility::choose` set it in `main`.
        println!("cargo:rustc-link-arg-bins=/DELAYLOAD:d3d12.dll");
        println!("cargo:rustc-link-arg-bins=delayimp.lib");
    }
    replacements();
}

/// A replacement's stage names and dxc's target profiles.
const STAGES: [(&str, &str); 4] = [("compute", "cs_6_6"), ("pixel", "ps_6_6"), ("vertex", "vs_6_6"), ("mesh", "ms_6_6")];

/// The target profile of a file named `<16 hex>.<stage>` (without its
/// extension); `None` for any other name.
fn profile(name: &str) -> Option<&'static str> {
    let (hash, stage) = name.split_once('.')?;
    if hash.len() != 16 || !hash.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b)) {
        return None;
    }
    STAGES.iter().find(|(s, _)| *s == stage).map(|(_, p)| *p)
}

fn modified(path: &Path) -> Option<SystemTime> {
    std::fs::metadata(path).and_then(|m| m.modified()).ok()
}

/// Walks `dir` for the shaders' inputs: a rerun line for every file the
/// compile reads (sources, includes, and the `.views`/`.interface` copies),
/// and the newest include's modification time, since every `.hlsl` output
/// depends on any include.
fn shader_inputs(dir: &Path, newest: &mut Option<SystemTime>) {
    for entry in std::fs::read_dir(dir).into_iter().flatten().flatten() {
        let path = entry.path();
        if path.is_dir() {
            shader_inputs(&path, newest);
            continue;
        }
        let Some(kind) = path.extension().and_then(|e| e.to_str()) else {
            continue;
        };
        if !matches!(kind, "hlsl" | "hlsli" | "h" | "views" | "interface") {
            continue;
        }
        println!("cargo:rerun-if-changed={}", path.display());
        if matches!(kind, "hlsli" | "h") {
            *newest = (*newest).max(modified(&path));
        }
    }
}

/// The compiler: a file's path wherever one can be told, so that it is
/// watched (`replacements`) and the file watched is the file run.
fn dxc() -> PathBuf {
    let named = std::env::var_os("DXC").filter(|d| !d.is_empty());
    if let Some(named) = &named
        && !dxc_path::is_bare(named)
    {
        return named.into();
    }
    if cfg!(windows) && named.is_none() {
        let kits = Path::new(r"C:\Program Files (x86)\Windows Kits\10\bin");
        let mut found: Vec<PathBuf> = std::fs::read_dir(kits)
            .into_iter()
            .flatten()
            .flatten()
            .map(|version| version.path().join("x64").join("dxc.exe"))
            .filter(|exe| exe.is_file())
            .collect();
        found.sort();
        if let Some(newest) = found.pop() {
            return newest;
        }
    }
    // A bare name (`DXC=dxc`, or no `DXC` and no Windows Kits) is looked for
    // on the path here, not left to the system when dxc is started: cargo
    // watches files, so only a file found now can be watched, and a path
    // that changes gives another one.
    println!("cargo:rerun-if-env-changed=PATH");
    println!("cargo:rerun-if-env-changed=PATHEXT");
    let name = named.unwrap_or_else(|| "dxc".into());
    let path = std::env::var_os("PATH").unwrap_or_default();
    let pathext = cfg!(windows).then(|| std::env::var("PATHEXT").unwrap_or_default());
    dxc_path::on_path(&name, &path, pathext.as_deref(), Path::is_file).unwrap_or_else(|| name.into())
}

/// One file compiled; written beside the output and renamed, so a reader
/// never sees half a file, and on failure the old output stays.
fn compile(
    dxc: &Path,
    from: &Path,
    to: &Path,
    profile: &str,
    heap_size: Option<u32>,
    opt_flag: &str,
    defines: &[&str],
) -> Result<(), String> {
    let part = to.with_extension("dxil.part");
    let mut command = Command::new(dxc);
    command.args(["-nologo", "-T", profile, "-E", "main", "-HV", "2021", opt_flag, "-Qstrip_reflect", "-Qstrip_debug"]);
    for define in defines {
        command.arg(format!("-D{define}"));
    }
    if let Some(size) = heap_size {
        // No -validator-version pin: dxc 1.8 (the current Windows SDK) rejects
        // 1.9, and the DXIL it emits is what every existing replacement uses.
        command.arg(format!("-DLARP_VIEW_HEAP_SIZE={size}u"));
    }
    let run = command
        .arg(from)
        .arg("-Fo")
        .arg(&part)
        .output()
        .map_err(|e| format!("dxc ({}) did not start: {e}; name the compiler in DXC", dxc.display()))?;
    if !run.status.success() {
        return Err(format!("{}:\n{}", from.display(), String::from_utf8_lossy(&run.stderr)));
    }
    std::fs::rename(&part, to).map_err(|e| format!("{}: {e}", to.display()))
}

/// How many dxc runs go at once. Large sources need no serial pass: dxc peaks
/// near 260 MB on the largest (3 MiB) source and near 110 MB on
/// `191ecaed66eea3b1`, so the default four workers stay near 1 GB. (#249 is the
/// driver's compiler at runtime, not dxc.)
fn parallel_jobs() -> usize {
    if let Ok(val) = std::env::var("LARP_DXC_JOBS")
        && let Ok(n) = val.trim().parse::<usize>()
    {
        return n.clamp(1, 16);
    }
    std::thread::available_parallelism().map_or(2, |n| n.get().min(4))
}

/// The define of a replacement's build for an Intel card under Windows (`intel/`).
const INTEL_DEFINE: &str = "LARP_COMMITTED_GUARD";
const INTEL_DEFINES: &[&str] = &[INTEL_DEFINE];

fn replacements() {
    let repo = Path::new(env!("CARGO_MANIFEST_DIR")).join("..").join("..");
    let shaders = repo.join("shaders");
    let sources = shaders.join("replace");
    let out = repo.join("target").join("shader-replace");
    println!("cargo:rerun-if-changed={}", shaders.display());
    println!("cargo:rerun-if-changed={}", out.display());
    println!("cargo:rerun-if-env-changed=DXC");
    println!("cargo:rerun-if-env-changed=LARP_DXC_JOBS");
    // The compiler is an input too: a newer dxc can emit different DXIL, and
    // an output kept from the old one would never be rebuilt. The compiler's
    // file is watched (`dxc` finds the one a bare name has on the path, and
    // watches `PATH` then); `DXC` itself is watched above. One that is no
    // file cannot be watched: say so, since its outputs are not rebuilt when
    // it is replaced.
    let compiler = dxc();
    if compiler.is_file() {
        println!("cargo:rerun-if-changed={}", compiler.display());
    } else {
        println!(
            "cargo:warning=dxc ({}) is not a file found by DXC, the Windows Kits or PATH: the compiler is not \
             cache-tracked, so replacing it does not rebuild target/shader-replace; name its file in DXC",
            compiler.display()
        );
    }
    let mut files = source_files(&sources).unwrap_or_else(|e| {
        panic!(
            "{e}; include `shaders/replace` (also in sparse checkouts); refusing incomplete build"
        )
    });
    // `source_files` lists one directory: a subdirectory under it would be
    // skipped without a word, so refuse it instead of building a smaller set.
    for path in &files {
        if path.is_dir() {
            panic!(
                "{}: subdirectories under shaders/replace are not compiled; move its files up",
                path.display()
            );
        }
    }
    files.sort();
    std::fs::create_dir_all(&out).unwrap_or_else(|e| panic!("{}: {e}", out.display()));
    let mut include = None;
    shader_inputs(&shaders, &mut include);
    // The compiler is an input like an include: an output older than the
    // compiler is rebuilt, so a dxc update does not keep stale DXIL.
    if compiler.is_file() {
        include = include.max(modified(&compiler));
    }
    let mut failed: Vec<String> = Vec::new();
    // (larp-on-arc) Upstream's Arc-line sources (`release/arc-v1.3.1`) of the replacements whose
    // committed-hit reads it guards: the B-series copies of those are built from them.
    let arc_sources = shaders.join("replace-arc");
    let mut jobs: Vec<(PathBuf, PathBuf, &'static str, Option<u32>, &'static str, &'static [&'static str])> =
        Vec::new();
    // Every output the current sources make, built now or kept: what is left
    // under `out` besides these is swept after the compile.
    let mut expected: HashSet<PathBuf> = HashSet::new();
    for path in &files {
        let (Some(name), Some(kind)) =
            (path.file_stem().and_then(|s| s.to_str()), path.extension().and_then(|e| e.to_str()))
        else {
            continue;
        };
        if !matches!(kind, "hlsl" | "views" | "interface") {
            continue;
        }
        let Some(profile) = profile(name) else {
            failed.push(format!("{}: not named <16 hex digits>.<compute|pixel|vertex|mesh>.{kind}", path.display()));
            continue;
        };
        let from = modified(path);
        if kind != "hlsl" {
            // A `.views`/`.interface` is data for the `.hlsl` of the same
            // name (the stem): one without it would be copied for nothing.
            let source = sources.join(format!("{name}.hlsl"));
            if !source.is_file() {
                failed.push(format!(
                    "{}: no source named {}",
                    path.display(),
                    source.display()
                ));
                continue;
            }
            let to = out.join(format!("{name}.{kind}"));
            expected.insert(to.clone());
            if modified(&to) < from
                && let Err(e) = std::fs::copy(path, &to)
            {
                failed.push(format!("{}: {e}", to.display()));
            }
            continue;
        }
        let source = std::fs::read_to_string(path).unwrap_or_else(|e| panic!("{}: {e}", path.display()));
        if let Some(why) = ray_query_wave(&source) {
            failed.push(format!("{}: {why}", path.display()));
            continue;
        }
        let uses_layout = source.lines().any(|line| {
            line.trim_start().starts_with("#include") && line.contains("view_heap_layout.hlsli")
        });
        let needs_nvidia_od = name == "191ecaed66eea3b1.compute";
        // (larp-on-arc) A program that traces gets a battlemage/ copy built as upstream's Arc line
        // builds it for the B580: 32-lane waves and its committed-hit reads behind a branch
        // (LARP_COMMITTED_GUARD), from upstream's source where it has one (`replace-arc`).
        let bmg = traces(&source);
        let arc_source = arc_sources.join(format!("{name}.hlsl"));
        let (bmg_from, bmg_defines): (PathBuf, &'static [&'static str]) = if arc_source.is_file() {
            (arc_source, BMG_ARC_DEFINES)
        } else {
            (path.clone(), BMG_DEFINES)
        };
        let no_defines: &'static [&'static str] = &[];
        // The intel/ copy (the Intel A-series form): committed-hit reads behind a branch, in
        // this branch's 16-lane host waves, for a program that names the guard or traces shadows.
        let needs_intel = source.contains(INTEL_DEFINE)
            || source.lines().any(|line| {
                line.trim_start().starts_with("#include") && line.contains("trace_shadow_rays.hlsli")
            });
        let variants: Vec<(PathBuf, PathBuf, Option<u32>, &str, &'static [&'static str])> = [
            (path.clone(), out.clone(), uses_layout.then_some(1_000_000), "-O3", no_defines),
        ]
        .into_iter()
        .chain(uses_layout.then(|| (path.clone(), out.join("heap-2097152"), Some(2_097_152), "-O3", no_defines)))
        .chain(needs_nvidia_od.then(|| {
            (path.clone(), out.join("nvidia-od"), uses_layout.then_some(1_000_000), "-Od", no_defines)
        }))
        .chain((needs_nvidia_od && uses_layout).then(|| {
            (path.clone(), out.join("nvidia-od").join("heap-2097152"), Some(2_097_152), "-Od", no_defines)
        }))
        .chain(bmg.then(|| {
            (bmg_from.clone(), out.join("battlemage"), uses_layout.then_some(1_000_000), "-O3", bmg_defines)
        }))
        .chain((bmg && uses_layout).then(|| {
            (bmg_from.clone(), out.join("battlemage").join("heap-2097152"), Some(2_097_152), "-O3", bmg_defines)
        }))
        .chain(needs_intel.then(|| {
            (path.clone(), out.join("intel"), uses_layout.then_some(1_000_000), "-O3", INTEL_DEFINES)
        }))
        .chain((needs_intel && uses_layout).then(|| {
            (path.clone(), out.join("intel").join("heap-2097152"), Some(2_097_152), "-O3", INTEL_DEFINES)
        }))
        .collect();
        for (src, dir, heap_size, opt_flag, defines) in variants {
            std::fs::create_dir_all(&dir).unwrap_or_else(|e| panic!("{}: {e}", dir.display()));
            let to = dir.join(format!("{name}.dxil"));
            expected.insert(to.clone());
            let src_made = modified(&src);
            if modified(&to).is_some_and(|made| Some(made) >= src_made && Some(made) >= from && Some(made) >= include)
            {
                continue;
            }
            jobs.push((src, to, profile, heap_size, opt_flag, defines));
        }
    }
    if !jobs.is_empty() {
        // Every job runs in the pool (see `parallel_jobs`), largest first, so
        // the longest compiles never start last and run alone.
        jobs.sort_by_cached_key(|(from, ..)| std::cmp::Reverse(std::fs::metadata(from).map_or(0, |m| m.len())));
        let workers = parallel_jobs().min(jobs.len());
        let next = AtomicUsize::new(0);
        let compile_failed = Mutex::new(Vec::new());
        std::thread::scope(|scope| {
            for _ in 0..workers {
                scope.spawn(|| {
                    loop {
                        let index = next.fetch_add(1, Ordering::Relaxed);
                        let Some(&(ref from, ref to, profile, heap_size, opt_flag, defines)) = jobs.get(index)
                        else {
                            break;
                        };
                        if let Err(e) = compile(&compiler, from, to, profile, heap_size, opt_flag, defines) {
                            compile_failed.lock().unwrap().push((index, e));
                        }
                    }
                });
            }
        });
        let mut compile_failed = compile_failed.into_inner().unwrap();
        compile_failed.sort_by_key(|(index, _)| *index);
        failed.extend(compile_failed.into_iter().map(|(_, e)| e));
    }
    // Outputs of sources that are gone (deleted, renamed, or no longer needing a
    // variant): the layer loads every file in these folders, and a release copies
    // them, so a replacement removed from `shaders/replace` would still run.
    if failed.is_empty() {
        for stale in stale_outputs(&out, &expected) {
            if let Err(e) = std::fs::remove_file(&stale) {
                failed.push(format!("{}: left from a source that is gone, not removed: {e}", stale.display()));
            } else {
                println!("cargo:warning=removed {} (its source is gone)", stale.display());
            }
        }
    }
    // (larp-on-arc) What the replacements that trace were compiled to: host waves of 16 lanes,
    // in every variant folder.
    if failed.is_empty() {
        failed.extend(compiled_ray_query_waves(&files, &out));
    }
    assert!(failed.is_empty(), "replacement shaders:\n{}", failed.join("\n"));
}

/// Files under `out` (every folder below it) named as a replacement's output,
/// `<16 hex>.<compute|pixel|vertex|mesh>.<dxil|views|interface>`, that are not
/// in `expected`. Anything else there is left alone.
fn stale_outputs(out: &Path, expected: &HashSet<PathBuf>) -> Vec<PathBuf> {
    let mut stale = Vec::new();
    let mut dirs = vec![out.to_path_buf()];
    while let Some(dir) = dirs.pop() {
        for entry in std::fs::read_dir(&dir).into_iter().flatten().flatten() {
            let path = entry.path();
            if path.is_dir() {
                dirs.push(path);
            } else if path.file_name().and_then(|n| n.to_str()).is_some_and(is_replacement_output)
                && !expected.contains(&path)
            {
                stale.push(path);
            }
        }
    }
    stale.sort();
    stale
}

/// Whether `name` is a replacement's output file name.
fn is_replacement_output(name: &str) -> bool {
    let mut parts = name.split('.');
    let (Some(hash), Some(stage), Some(ext), None) = (parts.next(), parts.next(), parts.next(), parts.next()) else {
        return false;
    };
    hash.len() == 16
        && hash.bytes().all(|b| b.is_ascii_hexdigit())
        && matches!(stage, "compute" | "pixel" | "vertex" | "mesh")
        && matches!(ext, "dxil" | "views" | "interface")
}

/// The host wave the replacements that trace declare on this branch: Intel's ray-tracing units
/// take SIMD8 and SIMD16, and a program with ray queries compiled 32 wide removes the device at
/// its first query (Arc B580, A750). `host_wave.hlsli`'s `LARP_HOST_WAVE`.
const RAY_QUERY_LANES: u32 = 16;

/// (larp-on-arc) The B-series copies (battlemage/): what upstream's Arc line runs on a B580 under
/// Windows. Its committed-hit reads behind a branch (where the other form hung the device, upstream
/// #2246), in 32-lane waves: the 16-lane form of `host_wave.hlsli` hung the B580 too (ver6, ver7).
const BMG_DEFINES: &[&str] = &["LARP_HOST_WAVE=32", "LARP_COMMITTED_GUARD"];
/// The same for a source of upstream's (`replace-arc`), which declares 32 lanes itself.
const BMG_ARC_DEFINES: &[&str] = &["LARP_COMMITTED_GUARD"];
/// The lanes the battlemage/ copies are compiled to.
const BMG_LANES: u32 = 32;

/// Whether `source` (a replacement) traces: a ray query of its own, or the shared trace.
fn traces(source: &str) -> bool {
    source.contains("RayQuery<") || source.contains("TraceRayInline") || source.contains("trace_shadow_rays.hlsli")
}

/// Why a replacement that traces would not run in host waves of [`RAY_QUERY_LANES`]: it does not
/// include `host_wave.hlsli`, or a `[WaveSize]` of its code names a width of its own.
fn ray_query_wave(source: &str) -> Option<String> {
    if !traces(source) {
        return None;
    }
    let code = || source.lines().map(str::trim_start).filter(|l| !l.starts_with("//"));
    if !code().any(|l| l.starts_with("#include") && l.contains("\"host_wave.hlsli\"")) {
        return Some("it traces, and does not include host_wave.hlsli (tools/intel/wave16.py converts it)".into());
    }
    let mut sized = false;
    for l in code() {
        if let Some(at) = l.find("[WaveSize(") {
            let arg = l[at + 10..].split(')').next().unwrap_or("").trim();
            if arg != "LARP_HOST_WAVE" {
                return Some(format!("it traces, and declares [WaveSize({arg})]: it must be [WaveSize(LARP_HOST_WAVE)]"));
            }
            sized = true;
        }
    }
    (!sized).then(|| "it traces, and declares no [WaveSize(LARP_HOST_WAVE)]".into())
}

/// The lanes a DXIL container's `PSV0` declares (maximum expected wave lane count).
fn psv_max_lanes(dxil: &[u8]) -> Option<u32> {
    let word = |b: &[u8], at: usize| b.get(at..at + 4).map(|w| u32::from_le_bytes(w.try_into().unwrap()));
    let parts = word(dxil, 28)? as usize;
    (0..parts).find_map(|i| {
        let off = word(dxil, 32 + 4 * i)? as usize;
        (dxil.get(off..off + 4)? == b"PSV0").then_some(())?;
        let psv = dxil.get(off + 8..)?;
        (word(psv, 0)? >= 24).then_some(())?;
        word(psv, 4 + 20)
    })
}

/// The compiled replacements that trace whose `PSV0` does not declare [`RAY_QUERY_LANES`], in
/// `out` and each variant folder under it; and `host_wave.hlsli` not defaulting to it.
fn compiled_ray_query_waves(files: &[PathBuf], out: &Path) -> Vec<String> {
    let mut failed = Vec::new();
    let mut dirs = vec![out.to_path_buf()];
    let mut i = 0;
    while i < dirs.len() {
        if let Ok(entries) = std::fs::read_dir(&dirs[i]) {
            dirs.extend(entries.flatten().map(|e| e.path()).filter(|p| p.is_dir()));
        }
        i += 1;
    }
    for path in files {
        if path.file_name().and_then(|n| n.to_str()) == Some("host_wave.hlsli") {
            let text = std::fs::read_to_string(path).unwrap_or_default();
            // By line, so a Windows checkout's CRLF endings read the same.
            let want = format!("#define LARP_HOST_WAVE {RAY_QUERY_LANES}");
            if !text.lines().any(|l| l.trim() == want) {
                failed.push(format!("{}: LARP_HOST_WAVE must default to {RAY_QUERY_LANES}", path.display()));
            }
            continue;
        }
        if path.extension().and_then(|e| e.to_str()) != Some("hlsl")
            || !std::fs::read_to_string(path).is_ok_and(|s| traces(&s))
        {
            continue;
        }
        let Some(name) = path.file_stem().and_then(|s| s.to_str()) else { continue };
        for dir in &dirs {
            let dxil = dir.join(format!("{name}.dxil"));
            let Ok(bytes) = std::fs::read(&dxil) else { continue };
            // The B-series copies run 32 wide (`BMG_DEFINES`); every other folder 16.
            let want = if dir.starts_with(out.join("battlemage")) { BMG_LANES } else { RAY_QUERY_LANES };
            let lanes = psv_max_lanes(&bytes);
            if lanes != Some(want) {
                failed.push(format!("{}: it traces, and its host wave is {lanes:?} lanes, not {want}", dxil.display()));
            }
        }
    }
    failed
}
