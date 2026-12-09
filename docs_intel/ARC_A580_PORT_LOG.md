# Intel Arc A580 Port Log (`larp-intel-arc`)

> This is the log of the A580 port as it was made. Since 8 Dec 2026 the port is part of **Larp On Arc** (the `larp-on-arc` branch on GitGud); see the README for the current state.

- **Target Hardware:** Intel Arc A580 8 GB (Xe-HPG / ACM-G10, PCI ID `0x8086:0x56A2`, 8 MB L2, 1M shader-visible view heap cap, ReBAR ON)
- **Target OS & SDK:** Windows 10 x64 (19045) + DirectX 12 Agility SDK 1.620 (`D3D12\D3D12Core.dll`) + DXC 1.9 (`dxcompiler.dll` / `dxil.dll`)
- **Upstream Base:** `gamingwithhomie/larp` v1.1.11 (`intel-arc` branch)
- **Title Profile:** GTA VI (`game_scarlett_master.exe`, `--console series-s`, VRAM target <= 7.2 GB resident, `LARP_KEPT_MIPS_MB=512`)

---

## 2026-12-06 — Phase 1 Bring-Up (`78483f9`)

- `crates/larp-shader/src/emit/lower.rs`: added `host_is_intel` guard; preserved `intra_wave_lds` TGSM barrier for 8x8 shadow cube shader `5cf00dc39042edaf`; kept bit-level `med3` NaN checks to prevent IGC `FMNMX` folding.
- `crates/larp-shader/src/emit/mod.rs`: skipped `Rule::LanePairs` on Intel by default (`LARP_LANE_PAIRS=1` to override) to prevent >50 s IGC compile hangs.
- `crates/larp-gpu/src/shader_cache.rs`: included `host_is_intel` in the shader translation cache key.
- `crates/larp-gpu/src/host.rs`: auto-detected Intel (`0x8086`) and disabled D3D12 background shader recompilation (`LARP_D3D12_BACKGROUND=1` to re-enable).
- `crates/larp-gpu/src/rt.rs`: added `LARP_RT=0` A/B toggle (DXR 1.1 RT enabled by default).
- Compiled 85/85 replacement shaders (`target\shader-replace`) for the 1M view heap.

---

## 2026-12-07 — First Live Boot & Sharded Offline Prebuilder

### First Live Boot Verification (`logs/larp_arc_a580_20261207_001429.log`)
- **Launcher fixes (`launch_larp_arc_a580.cmd`):**
  - Set default `LARP_GAME_DIR=C:\RDPUserFiles\MysteryGame` and `LARP_GAME_EXE=%LARP_GAME_DIR%\game_scarlett_master.exe`, converted line endings to CRLF, and cleaned PowerShell `Tee-Object` stderr handling.
  - Moved `LARP_CACHE_DIR` / `LARP_DATA_DIR` out of the git repository to `%LOCALAPPDATA%\larp\cache` and `%LOCALAPPDATA%\larp\data` (required by `larp-core::ensure_outside_repo`).
- **Verified working on Win10 + Arc A580:**
  - **Agility SDK 1.620** loaded cleanly via `larp.exe` PE exports (`ID3D12Device15=true`, `relaxed_format_casting=true`, `device10=true`) — `CreateDeviceFactory` port not required.
  - **1M View Heap:** `1,000,000` views, `missing_wide_variants=0`, `85/85` replacement shaders usable (`0` refused).
  - **Wave & Hardware Capabilities:** `wave lanes min=8 max=32`, DXR tier `1.1`, Tiled Resources tier `3`, Depth Bounds Test `supported=true`.
  - **Menu Boot:** Stable `30.0 FPS` (`0.1–0.2 ms` CPU prepare), `0` D3D12 errors/crashes.
- **Findings requiring follow-up:**
  - `card memory the CPU maps supported=false`: confirms Win10 lacks native `D3D12_HEAP_TYPE_GPU_UPLOAD` -> Phase 2 `Kind::IntelCvv` (`igdext64.dll`) needed for ReBAR zero-copy.
  - **Menu pipeline hold stall:** Title queued `57,285` pipelines (`54,008` VS+PS, `2,682` CS, `592` MS+PS, `3` VS; `4,593` unique shaders). With 12 workers in one process on `compute_queued`, throughput stalled to ~0.2 PSO/s and process RAM grew from `2.47 GB` to `6.25 GB` in ~60 s. `GetCachedBlob()` worked natively (`523` atomic blob files written to `blobs-windows-v1-...`).

### Sharded Offline Prebuilder (`larp prebuild`) & Menu-Hold Bypass
- `crates/larp-pipeline/src/cache.rs`: handled Windows concurrent `std::fs::rename` race when multiple shard processes publish the same translated shader simultaneously.
- `crates/larp-game/src/lib.rs`: exposed `early_pipeline_keys()` from embedded `early_pipelines/b99f876b74d4a77f.txt` (1,970 keys).
- `crates/larp-gpu/src/pipeline/blobs.rs`: added `unless_on_disk_any` (skips compute + graphics + mesh PSOs already cached on disk) and `flush_writes`.
- `crates/larp-gpu/src/pipeline/prebuild.rs`: added offline sharded prebuilder reading `created-pipelines.bin` + `created-shaders.bin`, writing directly into `blobs-windows-v1-...` with bounded writer backpressure (`<= 256` queued), per-pipeline IGC hang watchdog (`warm-bad.txt`, exit code `3`, default `90s`), and crash suspect isolation (`prebuild-inflight-s{i}.txt` -> `prebuild-crashed.txt`).
- `crates/larp-gpu/src/pipeline/make.rs`: integrated `warm-bad.txt` / `prebuild-crashed.txt` skip list into runtime `Pending::make` (`LARP_IGNORE_WARM_BAD=1` to retry) and added opt-in `LARP_SKIP_MENU_HOLD=1` (bypasses menu hold and `wait_until_all_made`).
- `apps/larp/src/prebuild.rs`, `apps/larp/src/main.rs`, `crates/larp-hle/src/modules/d3d12x.rs`: wired `larp prebuild [--shard i/N] [--jobs M] [--early-only] [--compute-only] [--igc-timeout S]`.
- `scripts/prebuild_shards.ps1` & `launch_larp_arc_a580.cmd`: added 4×3 multi-process shard supervisor with automatic watchdog/crash restart and launcher flags (`--prebuild-fast`, `--prebuild`, `--prebuild-compute`, `--no-hold`).
- **Verification:** `larp-pipeline` + `larp-game` + `larp-gpu` tests `184/184` passed; `target\release\larp.exe` built cleanly; previous 523 partial blobs purged while preserving `created-pipelines.bin` / `created-shaders.bin`.

### Phase 2A — `wave_unpin` (SIMD16/8 Unlocking) & Intel `igdext64.dll` (CVV + Stage-1 Blobs)
- **Diagnostic from initial `--prebuild-fast` run (`logs/larp_arc_a580_prebuild_20261207_002823_*`):**
  - Compute phase averaged ~0.2–0.3 PSO/s per shard with 3 IGC 90 s timeouts cleanly quarantined by watchdog (`b7953a05b189dfc1`, `d2c52fcd936985b4`, `2e28ea6fb9dad3c2`) and 3.6–5.1 GB total RAM across 4 shards.
  - Identified root causes vs `klbf-lab-main`: missing `[WaveSize(32)]` unpinning (`wave_unpin`), standard synchronous D3D12 `GetCachedBlob()` instead of Intel Stage-1, and active DXR/RayQuery compute shaders.
- **`crates/larp-shader/src/emit/{lower.rs,mod.rs}`, `crates/larp-shader/src/lib.rs`, `crates/larp-gpu/src/shader_cache.rs`:**
  - Probed and stored `WaveLaneCountMin` (`set_host_min_wave(8)` on A580) alongside `WaveLaneCountMax`.
  - Ported `wave_unpin_on()` (`LARP_WAVE_UNPIN`, default ON on Intel GPUs with `8 <= min_wave < 32`) into shader cache keys and `SWITCHES` (also added `LARP_LANE_PAIRS` to `SWITCHES`).
  - Unlocked SIMD16/SIMD8 compilation via 3 safe paths: `split_lds` explicit-barrier compute shaders (`needs_fixed_wave`), wave-size-agnostic native Wave32 compute (`is_wave_size_agnostic_w32`), and `local=true` variable-wave Wave64 compute (`can_use_local_variable_wave` using `waveGetLaneCount()`).
- **`crates/larp-gpu/src/igdext.rs`, `host.rs`, `lib.rs`, `pipeline/blobs.rs`:**
  - Ported dynamic `igdext64.dll` loader (`IntelExtContext`) with ABI layout assertions, `XMXEnabled` probe, CPU-Visible VRAM (`_INTC_D3D12_QueryCpuVisibleVidmem` + `_INTC_D3D12_CreateCommittedResource1`), and `_INTC_D3D12_GetCachedBlob`.
  - Wired `Kind::IntelCvv` into `host.rs::card_mapped_buffer_as` (prefers `CUSTOM` WC L0/L1 in `COMMON` state with fallback to `UPLOAD` for non-UAV streams; confirms ReBAR >= 1 GiB + 256 MiB free headroom).
  - Wired Intel `_INTC_D3D12_GetCachedBlob` into `pipeline/blobs.rs::cached_blob` (`LARP_INTEL_BLOB_STAGE2=stage1|async|wait|d3d12`; launcher sets `stage1` for `--prebuild*`).
- **Prebuilder polish:** suppressed false `WARN 0x80004004` on skipped cached compute shaders (`pipeline/host.rs`) and touched `$proc.Handle` in `scripts/prebuild_shards.ps1` so PowerShell 5.1 always populates `.ExitCode`.

### First 3D World Entry & P0 Stability Fixes (`logs/larp_arc_a580_20261207_012639.log`)
- **Verified working:**
  - `--prebuild-fast` completed all 4 shards (`1,252/1,252` early PSOs; `8` IGC 90 s timeouts quarantined in `warm-bad.txt`, `5` failed).
  - `igdext64.dll` loaded cleanly and activated **Intel CPU-Visible VRAM (ReBAR, `8098 MiB`, `mode=2` `CUSTOM_L0_WC`)** on Windows 10.
  - Title entered 3D world loading (`Frame 2879`, `fbk_stry000_INTRO`, `8425 buildings`, `244 vehicles`, `81 peds`).
- **Root causes caught & fixed:**
  1. **`0xc0000005` at `igdext64.dll+0x1a1e3` (`rax=0x887a0005`)** inside `IntelExtContext::query_cpu_visible_vidmem_locked`: `igdext64.dll` dereferences a null pointer if queried after `DXGI_ERROR_DEVICE_REMOVED`. Fixed in `crates/larp-gpu/src/igdext.rs` by checking `device.GetDeviceRemovedReason().is_err()` before all `igdext64.dll` FFI calls.
  2. **Mesh-shader `0x887A0005` Device Removed 13 s into 3D mesh draws** (`VIctory-Intel-Arc` PR #25 / `larp` #1237): ported **`mesh_rest`** (`LARP_MESH_REST=bind|draw|off`, default `bind` on Intel `0x8086`) into `HostList` (`host.rs`, `draw.rs`, `list.rs`, `barriers.rs`) to unbind active mesh PSOs via a trivial vertex-only PSO before compute dispatches, copies, clears, barriers, and `Close()`.
  3. **First-chance `0xc0000005` in `igc-default64.dll+0x79341f`** (`larp` #735) when 9 background workers + 8 title threads compiled mesh/graphics PSOs simultaneously: added runtime `IgcGate` semaphore in `pipeline/blobs.rs` (`LARP_IGC_CONCURRENCY`, default `2` on Intel during runtime; bypassed during isolated offline prebuild shards) and defaulted `LARP_PRELOAD_THREADS=2` for `--no-hold` in `launch_larp_arc_a580.cmd`.
  4. Noted ~30 expected `0x80070057` (`E_INVALIDARG`) mesh+pixel refusals on Xe-HPG (`AtomicInt64OnTypedResourceSupported == FALSE`, same Group 2 list as `klbf-lab-main`).

### Second 3D Test (`logs/larp_arc_a580_20261207_014448.log`) — Zero Crashes, Fixed Foreground IGC Gate Starvation
- **Verified working:** zero `0x887A0005` DeviceRemoved, zero `igdext64.dll` crashes, zero `igc-default64.dll` crashes; `mesh_rest` (`mode="bind"`) and `Intel igdext CVV` active.
- **Root cause of 60 s freeze at Frame 430 (symbolized via `llvm-symbolizer`):** all 8 foreground render threads blocked in `blobs::acquire_igc_gate()` because both `IgcGate(2)` slots were occupied for 55–60+ s by `larp-pipelines-0`/`1` compiling unasked background compute shaders from the 86,884 queued pipelines (queued even under `--no-hold`).
- **Fixes:**
  - `crates/larp-gpu/src/pipeline/make.rs`: added `on_demand_pipelines()` (`LARP_ON_DEMAND_PIPELINES`, default ON when `LARP_SKIP_MENU_HOLD=1`) so `--no-hold` skips queuing unasked `listed()` / `created()` pipelines into background workers and only builds pipelines actually requested by draws/dispatches (still using disk blobs and `warm-bad.txt`).
  - `crates/larp-gpu/src/pipeline/blobs.rs` & `make.rs`: made `IgcGate` priority-aware (`limit=3`, `bg_limit=1` on Intel; `with_foreground(true)` on `make_here` and requested worker items) so background compiles yield to foreground waits and always reserve 2 IGC slots for live frames.

### Third 3D Test (`logs/larp_arc_a580_20261207_015539.log`) — Root-Caused & Fixed `0x887A0020` Intel IGC Pixel-Shader Crash
- **Root cause:** `larp`'s `live_quads` lowering (`isHelperLane` + 4× `quadReadLaneAt` + split `discard` blocks in pixel shaders) triggered a 100% deterministic null-`llvm::Type*` dereference (`0xc0000005` read `0x8`) inside Intel IGC `pixel_phase` (`igc-default64.dll+0x79341f`) during `CreatePipelineState`, causing `D3D12Core.dll` to remove the device with `DXGI_ERROR_DRIVER_INTERNAL_ERROR` (`0x887A0020`) while the GPU queue was idle (`0` submissions in flight). It also caused spurious `0x80070057` mesh+pixel refusals.
- **Offline verification (`larp prebuild --jobs 1` on Arc A580):**
  - `MS_VS_CascadeShadows_drawTexture` (`0f50af1be3633c5d`) + `PS_CascadeShadows_texture` (`c0167939dc389778`) crashed with `0x887A0020` in 1.7 s (even with `LARP_SHADER_OPT=0` and `LARP_WAVE_UNPIN=0`), and a 2% mesh sample (`--shard 0/50`) crashed in 7 s on `mesh:8621b60b1c6388d8 + pixel:f64a58acf5ac4112`.
  - With `LARP_LIVE_QUADS=0`, all `24/24` `0f50af1be3633c5d` pipelines compiled cleanly in 4.2 s (`0` errors), `--shard 0/50` ran 60 s straight with `0` device removals, and `0x80070057` refusals dropped by ~50% (`fafa643ea1aff6a5`, `17dd7e242a793a6e` now accepted).
- **Fixes:**
  - `crates/larp-shader/src/emit/mod.rs` & `lib.rs`: added `live_quads_on()` (`LARP_LIVE_QUADS=1|0` in `SWITCHES`), defaulting to **OFF on Intel GPUs** (`!host_is_intel()`) while keeping upstream behavior on NVIDIA/AMD.
  - `crates/larp-gpu/src/pipeline/prebuild.rs`: added `LARP_PREBUILD_FILTER` and immediate `GetDeviceRemovedReason()` detection (exit code `4`) during offline prebuilds.

### First Live 3D Gameplay Frames & Bloom Blob Fix (`logs/larp_arc_a580_20261207_032144.log`)
- **Milestone:** First live 3D frames rendered on Arc A580 with **zero crashes / zero `0x887A0020` / zero `0x887A0005`**, ~4.3–5.8 fps steady (`118–146 ms` GPU with DXR 1.1 RT enabled, `3,100–4,200 draws/frame`, `6.67–8.3 GB` RAM), and only 20 refused pipelines (down from 96).
- **Root cause of giant pink/white bloom blobs:** D3D12 Debug Layer on refused pipeline `[vertex 2fa687db9a9f04fd, pixel 98bd9f9ae5f9c7e3]` (`PS_DownSampleBloomFilterKaris`) reported `CreatePixelShader: Shader uses Barycentrics, but the device does not support this` (`D3D12_OPTIONS3.BarycentricsSupported == FALSE` on Xe-HPG), dropping the bloom Karis downsample pass (and `PS_HairStrandVBuffer` `2d0cace65bc05bb2`).
- **Fixes (preserve 100% of existing prebuilt compute blobs):**
  - `crates/larp-gpu/src/host.rs`: probe `D3D12_OPTIONS3.BarycentricsSupported` and call `larp_shader::emit::set_host_barycentrics(bary)`.
  - `crates/larp-shader/src/emit/{lower.rs,mod.rs}` & `shader_cache.rs`: ported `host_barycentrics() == false` fallback (strip `SV_Barycentrics` inputs, fall back to linear `Eval::Mode(2)` / `1/3` weights) and Intel-default pixel-only `nan_guard` (`LARP_NAN_GUARD=0|1`, scrubs NaN → `0.0` and ±Inf → `±65504.0` on float RT color exports without altering any compute DXIL).
  - **Offline GPU verification (`larp prebuild --jobs 1` + `LARP_D3D12_DEBUG=1`):** confirmed `barycentrics=false`; all `3/3` `PS_DownSampleBloomFilterKaris` (`98bd9f9ae5f9c7e3`) & `PS_HairStrandVBuffer` (`2d0cace65bc05bb2`) pipelines now compile cleanly (`bad=0`, zero debug errors). Remaining refused pipelines (`b6df66af105d8b2d`, `8ba01719b71d1d35`) require hardware `AtomicInt64OnTypedResource` (`id=622`, unsupported on Xe-HPG).

### Live 3D Profiling (`040046.log`, `041018.log`) & Unpinned Intra-Wave LDS Cube-Lighting Fix
- **Clean 3D entry & RT verification:** After `--prebuild-fast` (`2,289` early + all `1,084` drawn pipelines in `153.9 s`, `exit=0`), bloom blobs were eliminated cleanly. `--no-rt` (`040046.log`) confirmed `6.4–6.8 fps` (`126–131 ms` GPU, `~7.0 GB` RAM) with dark interiors (no RTGI). Re-enabling DXR 1.1 RT (`041018.log`, `LARP_CARD_TIMES=1`) restored lighting (`layer: ray-tracing structure builds` only `0.93 ms`!) and pinpointed the top 6 GPU compute hotspots (`73.3 ms` of `142 ms` total): `d3e5b737ea7cc150` (`CS_ClusterLightsWorldSpace`, `23.0 ms`), `f0c91b4d2578f5bf` (`CS_GenerateMaterialMasks`, `16.3 ms`), `2f03a2df10503cef` (`CS_DepthProcessingHBO`, `12.2 ms`), `2cc4c197ee29e291` (`CS_Tiling_Generate_Opaque`, `8.7 ms`), `22f4971293b8fdcc` (`CS_TAA2_Resolve`, `7.7 ms`), `b22a16a178976e1b` (`CS_TransposeVecMatMulAligned`, `5.5 ms`). Also unblocked cached `CS_RaytracingResolve` (`a0ce4bef0ae97c3f` / `9a7fe9e40c8de8a46c511ebe0f9740d7`) from `warm-bad.txt`.
- **Root cause of lighting cubes (`041018.log`):** Disassembling cached DXIL caught **12 live compute shaders** (incl. `[8,8,1]` and `[16,16,1]` groups) emitting `5–52` memory-only `dx.op.barrier(80, 8)` intra-wave TGSM fences **without `[WaveSize(32)]`**. In `crates/larp-shader/src/emit/lower.rs`, `needs_fixed_wave` only checked `one_wave` (`group <= 32`), leaving `group > 32` Wave32 shaders unpinned (IGC compiled them at SIMD16/8, splitting each 32-lane wave with no `GroupSync`), `wave == 64` line 2630 only split `one_wave` LDS shaders (skipping `group > 64` unbarriered Wave64 LDS shaders), and `lds_meet.is_some()` shaders were also unpinned.
- **Fix (`crates/larp-shader/src/emit/lower.rs`):** Included `unbarriered_lds_raw` in the Wave64->Wave32 `split_lds` trigger, pinned `needs_fixed_wave` / `fixed_wave_lds` for `(wave == 32 && !split_lds && unbarriered_lds_raw)` and `lds_meet.is_some()`, and guarded `is_wave_size_agnostic_w32` / `can_use_local_variable_wave` with `|| self.intra_wave_lds`.

### RT Shadow Replacement Shader Intra-Wave LDS Cube Fix (`065741.log` / `070044.log`)
- **Root cause of remaining 8×8/16×16 face/arm shadow blocks:** Auditing all 85 precompiled replacement DXILs in `shaders/replace/` (`target/shader-replace/*.dxil`, which bypass `larp-shader`'s `tgsm_fence()` pass) uncovered **6 `[WaveSize(32)] [numthreads(32, 1, 1)]` RT shadow compute shaders** doing intra-wave `groupshared uint _NN[640]` broadcasts (`256 + tile_idx` header written by lane 0, checkerboard neighbor depths, min/max/sum atomics) with **0 `GroupMemoryBarrier()` calls** — the exact same Intel IGC LoadPRE / async Xe-HPG SLM hazard originally fixed on `5cf00dc39042edaf`:
  - `shaders/replace/559d9f0184e15fe3.compute.hlsl` (`CS_TraceShadowRays_Checkerboard`, 4 barriers added), `002e93a6cc2aa355.compute.hlsl` (`CS_TraceShadowRays_Half`, 1 barrier), `0e64f14fae060d04.compute.hlsl` (`CS_TraceShadowRays_Quarter`, 6 barriers), `96ccb14ef981fd85.compute.hlsl` (`CS_TraceShadowRays_Eighth`, 6 barriers), `dbdbf36298727135.compute.hlsl` (`TraceShadowRays_FullAdaptive`, 1 barrier), `b0f711280e298008.compute.hlsl` (`RTDistantLODLightShadow`, 1 barrier).
- **Verification:** Rebuilt via `cargo build --release --locked -p larp` (0% Rust/shader cache invalidation), verified via DXC 1.9 disassembly that all 6 `.dxil` files emit `dx.op.barrier(i32 80, i32 8)` (`b8 = 4, 1, 6, 6, 1, 1`) and `0` barrier-free LDS read+write replacement DXILs remain, and prebuilt all `6/6` on Arc A580 in `18.7 s` (`compiled=6, cached=0, bad=0, failed=0`).

### Unblocking the 8 Dropped `CS_ShadowRenderTiled*` / Shadow-Lighting Shaders (`071433.log`)
- **Root cause of remaining 16×16 black shadow tiles on faces/arms/road:** `071433.log` showed all 8 active `warm-bad.txt` compute pipelines were still dropped every frame — specifically all 5 local/cascade tiled shadow shaders (`466ec41d3f9d24c0` `CS_ShadowRenderTiledMiscPPPC`, `56f3bf2d9388e5a7` `CS_ShadowRenderTiledMiscCBPPPC`, `31d703207b51549a` `CS_ShadowRenderTiledMiscAlpha`, `1d44a723bdebbf27` `CS_ShadowRenderTiledMiscHairAlpha`, `ab5455fc6abb804f` `CS_ShadowRenderTiledCascadesAlpha`, which `without_skips(p, true)` flattened into `146–189 KB` DXILs with 155–280 stripped branches) plus 3 `Rule::WaveWide` / `Rule::WaveWideMade` shaders (`0a5ecfee6b79e13b` `CS_GenerateShadowMasks_HairOnly`, `b7953a05b189dfc1` `CS_DeferredFallbacksAlpha_SkyProbe`, `be14e72d86362031` `CS_IrradianceCache_ShadeSecondary`). Dropping `CS_ShadowRenderTiledMiscPPPC/CBPPPC/Alpha` left every penumbra/edge 16×16 screen-space tile at shadow `0.0` (solid black square blocks).
- **Fixes (`crates/larp-shader/src/emit/{mod.rs,lower.rs}`):**
  - Ported `klbf-lab-main`'s `deep_heavy` Intel guard (`host_is_intel() && !exact_only && shader.dxil.len() > 135_000`) in `emit/mod.rs` so oversized `without_skips(p, true)` DXILs fall through to barrier-free `with_local_waves` / `with_local_waves_any` (shrinking DXIL 30–33%: `189 KB -> 131 KB`, `174 KB -> 117 KB`, `162 KB -> 109 KB`, `146 KB -> 100 KB`).
  - Deferred `Rule::WaveWide` / `Rule::WaveWideMade` on Intel for the 3 IGC-hanging hashes (`0a5ecfee6b79e13b`, `b7953a05b189dfc1`, `be14e72d86362031`) to barrier-free local waves (keeping exact `WaveWideMade` / `WaveWide` for `CS_ClusterLightsWorldSpace` `d3e5b737ea7cc150` and `CS_IrradianceCache_Shade` `a53a7977fe762268`).
  - Pinned `needs_fixed_wave` when `lds_meet.is_some()` and allowed `scc_some` / `wave_wide` under `self.local && self.local_any` in `emit/lower.rs`.
  - Defaulted `LARP_DISPLAY_MODE=windowed` in `launch_larp_arc_a580.cmd`.
- **Verification:** All **8/8** previously-hanging shadow/lighting shaders compiled cleanly on live Arc A580 in **`38.8 s`** (`compiled=8, bad=0, failed=0, unwritten_blobs=0`), reducing `warm-bad.txt` from `21` to `13` (0 dropped `warm-bad.txt` pipelines in 3D).

### Software FP64 Wave Sum, Wave E Compute Opts & Intel XeSS-SR (XMX) + XeLL (`073437.log`)
- **Live open-world verification (`073437.log`):** 100% of 16×16 black shadow cubes eliminated (`left out (0)` across 7-min beach/open-world session), instant texture/object streaming (`RAM 9.3–10.2 GB`). Remaining issues diagnosed:
  1. **Beach/waterline bright 8×8 band & sparkles (`00:38:04`):** `LARP_D3D12_DEBUG=1` caught `0x80070057` (`id=337: Shader uses double precision float ops`) refusals on `5dc3b25986622949` (`CS_TV_Tiled`) and `6f225b641c5b0708` (`TV_Tiled_LocalLights`), leaving volumetric/water transmission buffers unwritten.
  2. **Open-world GPU bottleneck (`3.6–4.9 fps`, `148–250 ms` GPU, only `3–13 ms` CPU):** top compute passes (`CS_IrradianceCache_IntegrateIrradianceSH`, `CS_GenerateMaterialMasks`, `CS_ClusterLightsWorldSpace`, `CS_TransposeVecMatMulAligned`, `CS_DepthProcessingHBO`, `CS_Tiling_Generate_Opaque`, `CS_TAA2_Resolve`) consumed ~82% of GPU time.
- **Software FP64 fallback & water writer patches (`crates/larp-shader/src/emit/{bitcode.rs,lower.rs,mod.rs,by_hash/code.rs}`, `crates/larp-gpu/src/{host.rs,shader_cache.rs}`):**
  - Probed `D3D12_FEATURE_D3D12_OPTIONS.DoublePrecisionFloatShaderOps` (`doubles=false` on Arc A580) in `host.rs`, wired `set_host_doubles()`/`host_doubles()` into `larp-shader` and `shader_cache.rs`.
  - Ported `eval_u32` / `known_i32` / `known_i32_when`, `1.0_f64` count fast path (`f64_exact_f32`), and pure-`i32` IEEE-754 binary64 wave sum (`soft_active_f64_sum`, `soft_f64_add`, `soft_f64_decompose`, `soft_f64_shift_57`, `soft_f64_pack`) emitting zero `flags::DOUBLES`/`INT64`.
  - Ported the 6 `water_light_writers` all-lane froxel patches into `by_hash/code.rs` (`5dc3b25986622949`, `6f225b641c5b0708`) and bypassed `Rule::WaveWide` (121 group barriers -> IGC timeout) for `6f225b641c5b0708` on Intel so it takes exact `without_skips(true)`.
- **Wave E compute shader passes (`crates/larp-shader/src/emit/{bitcode/opt.rs,shader.rs}`):**
  - Ported `waveGetLaneIndex` as `Effect::Pure`, `bounded()` / `non_neg_bounded()` / `pos_normal_lower_bound()` / `finite_normal_nonzero()` + post-lowering `legacy_mul` zero-check fold + pure bitwise/DXIL identities in `simplify()`, linear-time reverse-dataflow `simplify_guarded_selects()` + `merge_fallthrough_blocks()`, and compute-only (`is_compute`) `hoist_cs_loop_invariants()` + aligned uniform SRV `coalesce_raw_loads_x4()`.
- **Intel XeSS-SR (XMX) + XeLL (`crates/larp-gpu/src/xess/{mod,abi,sanitize,sr,xell}.rs`, `dlss.rs`, `sharpen.rs`, `reflex.rs`, `larp-hle`, `larp-game`, `apps/larp`, `launch_larp_arc_a580.cmd`):**
  - Added dynamic `libxess.dll` / `libxell.dll` loader (`LARP_XESS_PATH` / `xess\` beside `larp.exe`, gitignored), pre-XeSS HDR FP16 NaN/Inf sanitizer (`LARP_XESS_SANITIZE`, default ON), first-class `dlss::XESS` upscaler (auto-selected on Intel Arc, automatically bypassing `CS_TAA2_Resolve`, selectable live via F10 `upscaler = xess`), and XeLL low-latency sleep/markers as automatic fallback in `reflex.rs`.
- **Verification:**
  - `larp-shader --lib` (`2 passed; 0 failed`) & `larp-gpu --lib` (`125 passed; 0 failed`), `cargo build --release --locked -p larp` clean.
  - `LARP_D3D12_DEBUG=1` verified `doubles=false` and **`2/2` compiled in `7.7 s`** (`bad=0, failed=0`, zero debug errors) for `5dc3b25986622949` (`CS_TV_Tiled`) and `6f225b641c5b0708` (`TV_Tiled_LocalLights`).
  - Live run (`logs/larp_arc_a580_20261207_090128.log`) confirmed **Intel XeSS-SR 2.0.2 (XMX)** + **XeLL 1.3.2** active on first try (`960×544 → 1920×1080`, `Performance`, `result=0`, `sanitized_color=true`, `CS_TAA2_Resolve` bypassed).
  - **Prebuilder shard-shift bug fixed (`crates/larp-gpu/src/pipeline/prebuild.rs`):** During `081805`, when Shard 3 hit the 90 s watchdog and appended 1 entry to `warm-bad.txt`, `s3_a2` filtered `bad` before `i % total == idx` sharding (`2714 -> 2713`), shifting indices by `-1` and leaving ~450 of Shard 3's `--early-only` PSOs uncompiled (causing `177` runtime compiles in `090128.log`). Switched sharding to key-based `shard_for_key(&job.key, total)` (`126` unit tests passing) and re-ran `--prebuild-fast` (`291` remaining orphaned PSOs compiled cleanly in `178.5 s`, `exit=0`, `attempts=1`, `unwritten_blobs=0`, `0` shader/blob cache invalidation).

### Split-LDS Barrier Minimization, Wave Unpinning, `f133e35efed2a48a` Cascade Shadow Fix & VRAM Telemetry (`092315.log`)
- **Live `--no-hold --profile` baseline (`logs/larp_arc_a580_20261207_092315.log`, 8 min):** Steady 3D ran `4.7–4.8 fps` (`210 ms/frame`, `CPU prepare = 2.9–4.7 ms`, `GPU = 182–216 ms`, `XeSS-SR (XMX) = 0.910 ms`, `RT BVH = 1.23–1.65 ms`, `RAM = 9.75 GB`, `0` compile waits after `02:27`). Auditing the top 12 compute hotspots via DXC 1.9 (`dxc -dumpbin`) pinpointed excessive split-LDS barriers (`eae3498e6553afa8` had **`422` `barrier(9)`**, `2cc4c197ee29e291` had `58`, `2561af9577c47289` had `43`, `d3e5b737ea7cc150` had `37`, `2f03a2df10503cef` had `23`) and pinned `[WaveSize(32)]` on large register-spilling compute kernels (`f0c91b4d2578f5bf`, `0a5ecfee6b79e13b`). Also identified the sole remaining untranslated shader (`f133e35efed2a48a` `CS_ShadowRenderTiledCascadesAlphaCBPPPC`), causing a 16×16 staircase shadow edge on sunlit characters.
- **Shader translator optimizations (`crates/larp-shader/src/emit/{bitcode.rs,bitcode/opt.rs,lower.rs}`):**
  - Ported `SplitLdsPlan` (`compute_split_lds_plan`, `lds_access_mask`, `lds_conflicts`, `lds_regions_valid` with `&once` / `own_loop_tests` safety for `CS_SortRayTiles`), `fuse_exchanges` + `optimize_exchanges` (multi-bank ping-pong LDS exchange slots), and `prune_redundant_split_lds_barriers` (tracking `non_program_lds` & `split_lds_barriers`).
  - Ported `multi_wave_exchange` (`multi_waves`, `wave_info`, `multi_wave_lane_off`, `exchange_any`, `exchange_multi_reduce`, `exchange_first_lanes`, `exchange_halves_multi`, `try_enable_multi_wave_exchange`), `can_use_w32_wave_local` (`w32_var_wave`), read-only `WaveActiveBitOr` bit-loop unpinning in `is_wave_size_agnostic_w32`, and fixed `can_use_local_variable_wave` & `needs_fixed_wave` (`program_lds_dwords > 0` instead of post-exchange `s.lds_dwords > 0`).
  - Fixed `f133e35efed2a48a` (`CS_ShadowRenderTiledCascadesAlphaCBPPPC`) translation without `Rule::LanePairs` (which hangs Intel IGC >30 s) by allowing `self.local && self.local_any` in `mask_dword` (`MASK_ELSEWHERE`) and constant lane masks when `self.exchange.is_some()` (preserving `console_lane()` `0..63` bit selection in `lane_bit`).
- **Telemetry & launcher (`crates/larp-gpu/src/shadow.rs`, `launch_larp_arc_a580.cmd`):**
  - Added live DXGI dedicated + shared VRAM usage/budget (`VRAM used/budget MB (shared used/budget MB)`) to the periodic `INFO` `memory:` log line via `Host::video_memory()`.
  - Made `--no-hold` (`LARP_SKIP_MENU_HOLD=1`, `LARP_PRELOAD_THREADS=2`) the default in `launch_larp_arc_a580.cmd` (opt-out via `--hold`).
- **Verification:**
  - Unit tests: `larp-shader --lib` (`2 passed; 0 failed`), `larp-gpu --lib --test-threads=1` (`126 passed; 0 failed; 9 ignored`).
  - Live Arc A580 compile (`LARP_D3D12_DEBUG=1`) & DXC 1.9 disassembly on all 16 target shaders (`compiled=16/16` total across tests, `bad=0`, `failed=0`, `0` D3D12 debug errors):
    - `eae3498e6553afa8` (`20.4 ms`): `B9: 422 -> 13` (32× fewer barriers)
    - `d3e5b737ea7cc150` (`18.5 ms`): `B9: 37 -> 10`
    - `f0c91b4d2578f5bf` (`13.1 ms`): `Wave: 32 -> None`, `B9: 5 -> 3`
    - `b22a16a178976e1b` (`12.9 ms`): `B9: 19 -> 15`
    - `0a5ecfee6b79e13b` (`12.4 ms`): `Wave: 32 -> None`
    - `2cc4c197ee29e291` (`7.6 ms`): `B9: 58 -> 16`
    - `2f03a2df10503cef` (`6.1 ms`): `B9: 23 -> 11`
    - `2561af9577c47289` (`5.8 ms`): `B9: 43 -> 15` (replaced at runtime by `shader-replace` with `B9=7`)
    - `f133e35efed2a48a` (`CS_ShadowRenderTiledCascadesAlphaCBPPPC`): untranslated -> **compiled cleanly** (`Wave=32`, `B9=1`, `LDS=4`, `58,914` DXIL lines, `0` debug errors)
    - Regression guards intact: `5cf00dc39042edaf` (`Wave=32`, `B8=3`), `5dc3b25986622949` & `6f225b641c5b0708` (`Wave=None`, `0` debug errors).
  - Offline `--prebuild-fast` (`2,856` early+drawn PSOs across 4 shards): finished in `181.4 s` (`exit=0`; unchanged PSOs hit disk cache, `~117` changed compute shaders recompiled), followed by 1-thread solo compile of 2 heavy shaders (`31d703207b51549a` `CS_ShadowRenderTiledMiscAlpha`, `a53a7977fe762268` `CS_IrradianceCache_Shade`, `2/2` in `181.9 s`, `warm-bad.txt` clean at `13` entries).

### Live Bar Scene Verification (`102334.log`) — 2–2.5× FPS Jump & Fixing Exchange Bank Race / `local_any` Shadow Artifacts
- **Performance & VRAM (`logs/larp_arc_a580_20261207_102334.log`):** Steady 3D jumped from **`4.7 fps` (`210 ms` GPU) → `8.7–12.0 fps` (`46.7–79.6 ms` GPU)**: `eae3498e6553afa8` `20.4 → 1.98 ms` (`10.3×`), `d3e5b737ea7cc150` `18.5 → 4.62 ms` (`4.0×`), `f0c91b4d2578f5bf` `13.1 → <0.6 ms` (`>20×`), `2cc4c197ee29e291` `7.6 → 2.01 ms` (`3.8×`), `2f03a2df10503cef` `6.1 → 3.50 ms` (`1.7×`). New DXGI VRAM telemetry revealed **`VRAM 9268/7220 MB (shared 792/15541 MB)`** (+2.0 GB over 8 GB budget — primary remaining cause of stutter spikes).
- **Root causes of visual regressions in `102334.log` (glowing magenta/cyan reflection garbage & blotchy face/skin shadows):**
  1. **Pass-ordering bank race (`optimize_exchanges` → `prune_redundant_split_lds_barriers`)**: Disassembling `2cc4c197ee29e291` (`CS_Tiling_Gen_Opaque`) L1194→L1219 caught two consecutive exchanges assigned the **exact same LDS bank (`%388`) with zero barrier in between** — `optimize_exchanges` saw a transient `split_lds` barrier between them, gave both Bank 1 and deleted Site A's `release_barrier`, and then `prune_redundant_split_lds_barriers` deleted that `split_lds` barrier immediately afterward. Fixed by passing `split_lds_barriers` as `transient_barriers` to `optimize_exchanges` (`crates/larp-shader/src/emit/bitcode/opt.rs`, `lower.rs`) so `optimize_exchanges` only trusts permanent barriers.
  2. **`compute_split_lds_plan` `continue;` bug & `all_dxil` divergence (`crates/larp-shader/src/emit/lower.rs`)**: `plan.before_inst.contains(&(b, i))` executed `s = 0; continue;` without recording `lds_access_mask(inst)`, dropping real follow-up barriers (e.g. `eae3498e6553afa8` `B9: 13 -> 14`, `2f03a2df10503cef`). Also stored `SplitLdsPlan.all` so `all_dxil` no longer treats divergent blocks as all-lanes when `exchange.is_none()`.
  3. **`can_use_local_variable_wave` & `gone_slot` guards (`crates/larp-shader/src/emit/lower.rs`)**: Rejected `self.local_any`, dynamic `v_readlane_b32`, non-1D quad swizzles/DPP, and `self.gone_slot.is_some()` in variable-wave paths — restoring `0a5ecfee6b79e13b` (`CS_GenerateShadowMasks_HairOnly`, which ran 14× dynamic `v_readlane_b32(lane & 31)` out-of-bounds on SIMD8/16) back to `WaveSize(32)`.
- **Verification:** `larp-shader` tests (`2/2`), DXIL safety audit across all 69 active shaders confirmed `2cc4c197ee29e291` `BANK_RACES: 1 -> 0` (`B9: 16 -> 17`), `eae3498e6553afa8` `B9: 13 -> 14`, `0a5ecfee6b79e13b` `Wave=32`, `2f03a2df10503cef` fixed; `--prebuild-fast` re-warmed only the 8 newly-changed early PSOs in **`58.8 s`** (`attempts=1`, `exit=0`, `warm-bad.txt` clean at `13`).
- **Full catalog prebuild (`--prebuild`, 4 shards × 3 threads, `EarlyOnly=0`):** Completed all **`88,653`** catalog pipelines in **`60.1 min`** (`3,603.8 s`, `exit=0`, `unwritten_blobs=0`) → **`81,466` cached PSO blobs (`4.44 GB`)**, `0` new crashes (`prebuild-crashed.txt` = 1), `0` new compute watchdogs (only 3 rare `mesh+pixel` PSOs added to `warm-bad.txt`: `13 → 16`).

### Compute UAV `nan_guard` Fix for Glowing Reflection/GI Artifacts (`125654.log`)
- **Root cause:** After the bank-race & `local_any` fixes cleared shadow blotches, live bar-scene testing (`logs/larp_arc_a580_20261207_125654.log`) still showed glowing neon magenta/purple/cyan blooms on specular/reflective surfaces (ceiling fan blades, bar counter, glossy floor). Auditing all 69 active bar-scene compute DXILs confirmed `0` exchange bank races, `0` `dot4AddPacked` emissions, and `0` `coalesce_raw_loads_x4` hits — while `crates/larp-shader/src/emit/lower.rs` applied `nan_guard` **only** to pixel render-target exports (`L16251`), leaving all 48 UAV-writing compute shaders (`textureStore.f32` / `bufferStore.f32`) completely unguarded so RT reflection / irradiance / specular GI NaN & ±Inf values spread through spatial/temporal denoisers before `xess/sanitize.rs` ever ran.
- **Fix (`crates/larp-shader/src/emit/lower.rs`):**
  - Extended `nan_guard(&mut self, f: V, strict: bool, max_finite: f32)` to `image_store` (`textureStore.f32`) and typed `buffer_store` (`bufferStore.f32`), matching `klbf-lab-main`:
    - `d16` float stores (`legacyF16ToF32`): `strict = true` (`abs > 0x7F80_0000` -> `0.0`), applied before `integer_view` selection on typed `buffer_store` so negative `SINT` bit patterns (`-1 = 0xFFFF_FFFF`) are untouched.
    - Non-`d16` typed UAV float stores: `strict = false` (canonical GPU quiet NaN `abs == 0x7FC0_0000` -> `0.0`, `±Inf` -> `±64512.0`, preserving integer views and staying strictly finite in both `DXGI_FORMAT_R11G11B10_FLOAT` — max finite `64512.0` on blue — and `R16G16B16A16_FLOAT`).
    - Pixel RT color target exports kept identical (`strict = true`, `65504.0`) so all ~78,000+ warmed graphics PSO blobs stay 100% cached on disk.
- **Verification:** `larp-shader --lib` (`2/2` CPU tests passed), `larp-gpu --lib --test-threads=1` (`126/126` passed), `cargo build --release --locked -p larp` clean, `LARP_D3D12_DEBUG=1` on 5 updated compute shaders + `PS_DownSampleBloomFilterKaris` (`98bd9f9ae5f9c7e3`): `6/6` (`compiled=5, cached=1, bad=0, failed=0`, `0` D3D12 debug errors — confirming 100% graphics blob cache preservation).

### XeSS-SR 2.0.2 Quality Table, Resource Barriers & Sanitizer Fixes (`134214.log`)
- **Live observation (`logs/larp_arc_a580_20261207_134214.log`):** Compute UAV `nan_guard` alone did not clear smooth rainbow/purple oil-slick clouds strictly on glossy/reflective surfaces (bar floor, tabletops, framed picture glass, prison floor & metal toilet partition) at `Upscaler mode = default (performance)` (`960×544`). Switching F10 `Upscaler mode -> native` (`1920×1072`) eliminated them completely **even though XeSS 2.0.2 stayed active** (`L1337–1338`: `quality=Aa`, `result=0`) — simultaneously changing both the XeSS quality preset and triggering a full title frame reset (re-packing `poolheap`, which auto-enables on 8 GB cards via `cardmem::share_pool()` since `7.2 GB < 10 GB`).
- **Fixes (`crates/larp-gpu/src/xess/{sr.rs,sanitize.rs,mod.rs}` — GPU-only, 0 PSO cache invalidations):**
  - Probed `libxess.dll` 2.0.2 `xessGetOptimalInputResolution` on Arc A580 (`Aa=1.0`, `UQP=1.3×`, `UQ=1.5×`, `Quality=1.7×`, `Balanced=2.0×`, `Performance=2.3×`, `UP=3.0×`) and updated `pick_quality` cutoffs so `960×544` selects `Balanced` (was `Performance`) and `1280×720` selects `UltraQuality` (was `Quality`).
  - Transitioned all 6 XeSS resources (`color`, `depth`, `vectors`, `exposure`, `reactive`, `out`) via `barriers::title_transition` whenever stated FFX states lack `COMPUTE_READ` / `UNORDERED_ACCESS` (matching `fsr.rs`).
  - Expanded `xess/sanitize.rs` dispatch to full `(tex_w, tex_h)` and zeroed pixels outside `(dispatch_w, dispatch_h)` so uninitialized padding cannot bleed into XeSS spatial filters.
  - Logged exact texture `(w, h, fmt)`, FFX states, non-zero `jitter`, `pre_exposure`, and `alias_share` on dispatches 1–2 of every XeSS generation.
- **Verification:** `larp-gpu --lib --test-threads=1` (`126 passed; 0 failed; 9 ignored`), `0` clippy warnings in `xess`, `cargo build --release --locked -p larp` clean.

### 8 GB VRAM Trimming (`144043.log` — Eliminating 400–780 ms PCIe Paging Cliff)
- **Live diagnosis (`logs/larp_arc_a580_20261207_144043.log` + F9 overlay):**
  - Confirmed XeSS 2.0.2 fix eliminated glossy-surface rainbow corruption across all presets (`Aa`, `UltraQualityPlus`, `UltraQuality`, `Balanced` at `960×544`, `UltraPerformance`).
  - With `stream_budget=2000`, `card_budget=6144`, `texture_detail=2 levels down`, and `LARP_KEPT_MIPS_MB=64`, VRAM dropped from `9.4–11.5 GB` down to **`7,459 / 7,190 MB`** (`+269 MB` over DXGI budget): frames ran **`12.8–12.9 fps` (`39 ms` GPU)** whenever resident, then fell off a cliff into **`1.3–2.5 fps` (`368–788 ms` GPU)** whenever crossing `7.19 GB`.
  - Enabled `INFO` `hostmem::line` reporting (`crates/larp-gpu/src/hostmem.rs`) and identified **`~850–1,000 MB` of avoidable VRAM waste** inside `larp-gpu`: `heaps' free space = 726 MB` (`395 MB` stranded inside `23 × 64 MB` `texheap` D3D12MA blocks + `331 MB` inside `128 MB` `heaps.rs` buffer heaps + a permanently pinned empty `128 MB` spare) and `title memory copies = 661 MB` (`Pool::Copies` eagerly placed in VRAM up to 80% budget before textures/RT/XeSS/pipelines loaded).
- **Fixes (GPU-only, 0 PSO cache invalidations):**
  - `crates/larp-gpu/src/cardmem.rs`: added `small_card()` (`budget < 10 GB`) and `over_target()`; tightened `may_place` cap from `80% → 55%` on `<10 GB` cards.
  - `crates/larp-gpu/src/heaps.rs`: reduced `Kind::Card` heap granularity `128 → 32 MiB` on `<10 GB` cards (tracking per-heap `size`) and released empty `Kind::Card` heaps immediately when `over_target()` instead of keeping an empty spare.
  - `crates/larp-gpu/src/texheap.rs`: reduced D3D12MA pool block size `64 → 16 MiB` on `<10 GB` cards (`block_bytes()`) to slash stranded `streamed_free` holes and reclaim emptied blocks faster.
  - `crates/larp-gpu/src/shadow.rs`: added `LARP_CARD_COPIES_MB` override and capped `<10 GB` default `card_for` to `>= 8 MiB` buffers up to `256 MiB` total (down from `>= 1 MiB` / `1024 MiB`), keeping hot skinning buffers on-card while freeing `~400–450 MB` of cold copies to PC RAM.
  - `crates/larp-gpu/src/xess/sr.rs`: logged exact `dxgi_delta_mib` of `xessD3D12Init` at `INFO`.
- **Verification:** `larp-gpu --lib --test-threads=1` (`126 passed; 0 failed; 9 ignored`), `0` clippy warnings on modified files, `cargo build --release --locked -p larp` clean.

### ULC `FLAG_DISCARD` Fix, Shadow Revert & 16 MiB Buffer Heaps (`145210.log`)
- **Live results (`logs/larp_arc_a580_20261207_145210.log`):**
  - `16 MiB` `texheap` blocks + `32 MiB` `heaps.rs` cut `heaps' free space` from **`726 → 284–412 MB`** (`−315 MB` real VRAM saved; `texheap` returned `15 × 16 = 240 MB` blocks back to Windows!). DXGI VRAM dropped to **`7,202–7,267 / 7,166–7,216 MB`** (just `+50–100 MB` over budget).
  - Measured `xess-sr: context initialized dxgi_delta_mib=87` (XeSS is only `87 MB` — NOT the `2.08 GB` `no_pool`, which spiked `+1.55 GB` during Frame 1 submission `L136→L164`).
  - Raising `shadow.rs:CARD_LEAST` (`1 → 8 MiB`) saved `0 MB` (`title memory copies` stayed `660 MB`, all `owned_copy()` GPU-only buffers) and regressed 1–8 MiB GPU-written particle buffers (giant flickering orange diamond dust sprites).
  - Glossy-surface purple/cyan rainbow reappeared on the metal toilet partition on fresh boot with `alias_share=true`, confirming stale Intel Arc ULC/CCS metadata on `poolheap` aliased textures when `barriers.rs` forwards `LAYOUT_UNDEFINED` transitions with `r.flags == 0`.
- **Fixes (GPU-only, 0 PSO cache invalidations):**
  - `crates/larp-gpu/src/barriers.rs`: OR'd `D3D12_TEXTURE_BARRIER_FLAG_DISCARD (1)` whenever `before.0 == LAYOUT_UNDEFINED && after.0 != LAYOUT_UNDEFINED && before.1 == ACCESS_NO_ACCESS` to initialize/reset Intel Arc ULC/CCS compression metadata on aliased `poolheap` textures.
  - `crates/larp-gpu/src/shadow.rs`, `cardmem.rs`: reverted `card_copies_limit` (`1 MiB / 1024 MiB`) and `may_place` (`80%`) to fix the flickering dust billboard regression.
  - `crates/larp-gpu/src/heaps.rs`: lowered `HEAP_SMALL_CARD` from `32 → 16 MiB` to reclaim the remaining `~150 MB` of `heaps.rs` free-space fragmentation left when RT frees 64 KiB tiles.
  - `crates/larp-gpu/src/allocators.rs`: promoted `allocators::log` to `INFO` to inspect live `ID3D12CommandAllocator` count against the `2.08 GB` `no_pool` footprint.
- **Verification:** `larp-gpu --lib --test-threads=1` (`126 passed; 0 failed; 9 ignored`), `cargo build --release --locked -p larp` clean.

### Per-Millisecond `[60F]` / `[SPIKE]` Profiler Port & `--no-rt` vs RT Analysis (`150447.log` / `150834.log`)
- **Live results (`logs/larp_arc_a580_20261207_150447.log` `--no-rt` & `150834.log` RT):**
  - `--no-rt` (`LARP_RT=0`) dropped `no_pool` by `~400 MB` (`2,082 → 1,657 MB`) and kept DXGI VRAM at `6,044–6,055 / 7,162 MB` (1.1 GB under budget), yet GPU frame time still exploded to **`478–712 ms` (`1.3–1.9 fps`)** with broken black lighting once gameplay began (`L258–L336`), confirming the slowdown in `--no-rt` is NOT VRAM spillover and that `LARP_RT=0` is unusable on `larp` (unlike `klbf-lab-main`).
  - With RT (`150834.log`), fresh-boot frames ran `11.1–15.1 fps` (`23.7–63.3 ms` GPU) before stabilizing at `7.3–9.4 fps` (`75.5–109.2 ms` GPU) after in-session `upscaler_mode` switches.
  - Found a **`+510 MB` `alias pool, shared` leak on frame reset**: `757 MB` on fresh boot doubled to `1,487–1,688 MB` and never dropped below `1,267 MB` after switching `upscaler_mode` in F10 (temporarily spiking DXGI to `9,816 MB`).
- **Profiler Port (GPU-only, 0 PSO cache invalidations):**
  - Added [`crates/larp-gpu/src/profiler.rs`](../crates/larp-gpu/src/profiler.rs) ported from `klbf-lab-main`'s `[FRAME PROFILE 60F]` / `[SPIKE]` lock-free profiler (`LARP_FRAME_PROF=1`, `LARP_FRAME_PROF_EVERY=60`, `LARP_FRAME_SPIKE_MS=250`, `LARP_GPU_PROF=auto|1|0`).
  - Wired exclusive per-stage CPU timing into [`crates/larp-gpu/src/submitzones.rs`](../crates/larp-gpu/src/submitzones.rs) (all 15 `Host::submit` stages + `queue`/`join`/`most`/`land`/`release`/`present`/`frame_wait` + `landings`/`lock`/`host_d3d12_api` waits), monotonic counters in `host.rs`/`draw.rs`/`list.rs`/`allocators.rs`, and `layer: xess sanitize` zone in `xess/sanitize.rs`.
  - Added zero-overhead sampled GPU timestamping (`59/60` frames bypassed via a single relaxed atomic load; penultimate frame `k*N - 1` records full graphics + compute + layer timestamps and `between_lists` gap decomposition) in [`crates/larp-gpu/src/cardzones.rs`](../crates/larp-gpu/src/cardzones.rs), reporting **Top-15 GPU ops** + **Top-8 pixel/last-stage draws** + DXGI/pool VRAM & RAM in each `[FRAME PROFILE]` block. Demoted redundant 5s `allocators::log` back to `DEBUG`.
- **Verification:** `cargo test -p larp-gpu --lib -- --test-threads=1 -q` (`129 passed; 0 failed; 9 ignored`, including 3 new `profiler` tests), `0` new clippy warnings, `cargo build --release --locked -p larp` clean.

### `2561af9577c47289` (`443.79 ms`) Cliff Fix, Alias Pool Sync/Leak Fix, XeSS Startup Reset & Profiler Fix (`152646.log`)
- **Live `[60F]` diagnosis (`logs/larp_arc_a580_20261207_152646.log`):**
  - Baseline 3D ran `10.0–12.1 fps` (`82.6–100.2 ms/f`, CPU `submit_stages=5.1–12.3 ms`, `between_lists=0.8–1.2 ms` across `9–10` `ExecuteCommandLists`/f), then ramped `+28 ms/f` (`253 → 775 ms`, `1.3–2.0 fps`) at `#1130–#1200` while DXGI VRAM was still `96.7%` (`6,970 / 7,211 MiB`, `241 MiB` under budget).
  - `[60F]` `#1140` pinpointed the exact cliff: **`compute 2561af9577c47289` (`ptfx_CS_lightAtlas_Sprite`, `shaders/replace/2561af9577c47289.compute.hlsl`) spiked 344× (`1.29 → 443.79 ms` in a single dispatch, `78.9%` of GPU)** — a `10,038`-line / `135 KB` DXIL shader pinned to `[WaveSize(32)]` (causing severe Arc A580 GRF spilling into 8 MB L2) with an unclamped cluster light-mask word loop (`_10871 >> 5u`, even though each cluster record is hard-coded to `13` dwords = `1` coarse mask + `12` words / `384` lights).
  - Glossy-surface rainbow on fresh boot persisted after `FLAG_DISCARD` alone and vanished immediately on any F10 `upscaler_mode` switch (which triggers RAGE's frame reset and recreates both the alias pool and XeSS context), while frame resets also leaked `+510 MB` of `alias pool, shared` (`746 → 1,267–1,688 MB`) because old `shadow.rs` placed buffers pinned the single Tier-2 alias pool heap.
- **Fixes (GPU-only + 1 single replacement shader — 0 other PSO cache invalidations):**
  - [`shaders/replace/2561af9577c47289.compute.hlsl`](../shaders/replace/2561af9577c47289.compute.hlsl): removed `[WaveSize(32)]`, converted all 7 `meet[]` cross-wave reductions to wave-size-agnostic `nw = 64u / WaveGetLaneCount()` (`meet[104]`) and replaced `L4302–4333` `WaveReadLaneAt` with `QuadReadLaneAt(..., 0/1/2)` so Intel IGC compiles at SIMD16/SIMD8 without GRF spilling; clamped `_10871 = min(_10871, 383u)` to the 12-word cluster record bound. Added high-water dispatch `(x, y, z)` logging in [`crates/larp-gpu/src/draw.rs`](../crates/larp-gpu/src/draw.rs).
  - [`crates/larp-gpu/src/barriers.rs`](../crates/larp-gpu/src/barriers.rs): upgraded `LAYOUT_UNDEFINED -> LayoutAfter` (`ACCESS_NO_ACCESS`) barriers under `share_pool()` from `SyncBefore = SYNC_NONE` to `SYNC_ALL` alongside `FLAG_DISCARD` for valid D3D12 Enhanced Barriers aliasing-acquire synchronization.
  - [`crates/larp-gpu/src/poolheap.rs`](../crates/larp-gpu/src/poolheap.rs), [`regions.rs`](../crates/larp-gpu/src/regions.rs), [`shadow.rs`](../crates/larp-gpu/src/shadow.rs): separated alias-pool buffers into their own `D3D12_HEAP_FLAG_ALLOW_ONLY_BUFFERS` heap (eliminating buffer-vs-texture ULC/CCS aliasing and preventing lingering buffers from pinning the texture heap), added `shadow::pool_released()` invoked outside `OWNED` lock when an old `Owner::Pool` reservation is retired on frame reset, and promoted `poolheap::lay_out` diagnostics to `INFO`.
  - [`crates/larp-gpu/src/xess/sr.rs`](../crates/larp-gpu/src/xess/sr.rs): kept `reset_history=1` across initial zero-jitter black/loading frames and on the first non-zero jitter 3D frame so XeSS auto-exposure and temporal buffers never calibrate on pitch-black startup frames; added `LARP_XESS_AUTOEXPOSURE` override.
  - [`crates/larp-gpu/src/profiler.rs`](../crates/larp-gpu/src/profiler.rs): stored GPU timestamp samples per frame (`HashMap<u64, GpuFrameSample>`) and selected only the most-populated single frame in `Sample(n)` mode (eliminating the straggler 2-frame halving bug), added 10-frame `[SPIKE]` rate-limiting with suppressed-count reporting, and armed next-frame GPU Top-15 capture during spikes.
- **Verification:** `cargo test -p larp-gpu --lib -- --test-threads=1 -q` (`130 passed; 0 failed; 9 ignored`), `0` new clippy warnings, `cargo build --release --locked -p larp` clean, `dxc -dumpbin` verified `WaveSize` removed (`barrier(9)=7`, `waveGetLaneCount=2`, `quadReadLaneAt=58`), live Arc A580 `LARP_D3D12_DEBUG=1` prebuild verified for `2561af9577c47289`.

### Root-Cause Fix for Giant Dust Clouds, Neon Orbs & `2561af9577c47289` `190,080`-Group (`502 ms` / `2 fps`) Cliff (`165312.log`)
- **Live GPU Indirect Readback (`logs/larp_arc_a580_20261207_165312.log`):**
  - Defaulting `cardmem::share_pool()` (`LARP_ALIAS_SHARE=0`) to `false` on Intel Arc completely eliminated fresh-boot glossy-surface rainbow without requiring an F10 XeSS toggle.
  - Added GPU readback of `2561af9577c47289`'s 12-byte indirect dispatch args (`(x, y, z)`) in `cardzones.rs` / `draw.rs`. Readback proved `2561af9577c47289` itself was healthy (`1.8–2.4 µs/group`), but emitter `@0x9800f3260` exploded from `~740` sprites at `tile_log2=2` (`185` groups, `0.35 ms`) on frames `822–1019` to `735–2,970` sprites at `tile_log2=6` (`47,040 -> 190,080` groups, `84–502 ms`, `1.8 fps`), accompanied by giant flickering orange/red smoke quads and neon green/magenta orbs.
- **Root Cause (Upstream Wave32 Assumption in `stripped_gone` / `gone_slot`):**
  - In [`crates/larp-shader/src/emit/lower.rs`](../crates/larp-shader/src/emit/lower.rs), `gone_slot` allocated `group.div_ceil(32)` LDS dwords and `gone()` indexed them via `console_thread() >> 5` (hardcoded `and %first, -32` / 32-lane waves), **without setting `s.wave_size = Some(32)`** when `!console_lanes && !needs_fixed_wave`.
  - On NVIDIA (fixed Warp32), `wave_size = None` still ran at 32 lanes. On Intel Arc A580 (SIMD8/16/32), IGC compiled **9 `stripped_gone.rs` compute shaders** at SIMD16/SIMD8 (`CS_Emit_Static_Cylinder` `df3cf10a274e26ca`, `CS_DrawBatch` `f8f50ab85e7b10bb`, `CS_GeneratePowerOfTwoMips` `647443e8b7b68415`, `CS_GenerateNonPowerOfTwoAlongYMips` `7c4002c5baa28f33`, `CS_LightMapPropagate` `e798cc38df9dabc0`, `CS_AmbientMapSkyClassified16/32` `e24dff38`/`78c04f8d`, `CS_GenerateRayBins` `dd411d22d78b3625`, `CS_RayBudgeting_Cull_RayBinning` `03e3e26783a5799b`).
  - In `CS_Emit_Static_Cylinder` (`NumThreads=(64,1,1)`), Wave 0 (`tid 0..15`, active when `1 <= emit_count <= 15`) wrote `1` to `@lds[128]`, while Wave 1 (`tid 16..31`, inactive) also computed `(16 & -32) >> 5 == 0` and **overwrote `@lds[128]` with `0`**, causing the workgroup to early-exit *after* `AtomicAdd` already allocated the 96-byte particle buffer slots — leaving uninitialized/stale garbage size, color, and lifetime in `@0x9800f3260` (triggering `AtomicUMax(tile_log2) = 6` across all sprites in `ptfx_CS_PreRenderSprite` -> `190,080` groups / `502 ms`). The same SIMD16 `@lds` race hit mip generation (`CS_Generate*Mips`, neon orbs), `CS_DrawBatch`, GI lightmap propagation, and RT ray binning.
- **Fix:**
  - [`crates/larp-shader/src/emit/lower.rs`](../crates/larp-shader/src/emit/lower.rs): pin `s.wave_size = Some(32)` whenever `gone_slot.is_some()` (which also enables `Shader::flat_group()` linear flattening for `(8,8,1)` and `(16,4,1)` groups) and added `debug_assert!(self.s.wave_size.is_some())` inside `console_thread()` when `wave_base()` is `None`. Because pipeline blobs in `blobs-windows-v1-...` are keyed by translated DXIL bytes, all ~81k untouched graphics PSO blobs remain valid on disk.
- **Verification:**
  - `cargo test -p larp-shader -q -- --skip emit::buffer_tests::gpu` (`2/2` pass), `cargo test -p larp-gpu --lib -q -- --test-threads=1` (`130 passed; 0 failed; 9 ignored`), `cargo build --release --locked -p larp` clean.
  - Disassembled all 51 `stripped_gone.rs` DXILs with `dxc -dumpbin`: all 9 previously unpinned shaders now emit `WaveSize=32` (and `[8,8,1]`/`[16,4,1]` flattened to `[64,1,1]`), reducing `ws=NONE + -32/flattenedTid` bugs from `9 -> 0`.

### Phase 2B Sprint 1 — Top GPU Compute Optimization, `b22a16a1` Replacement & 8 GB Housekeeping (`223203.log`)
- **Live post-`gone_slot` baseline (`logs/larp_arc_a580_20261207_223203.log`, 31 3D `[60F]` blocks `#840..#2220`):**
  - Verified `gone_slot` fix completely eliminated giant dust clouds, neon orbs, and `2 fps` cliffs (`2561af9577c47289` dropped `502.65 ms` / `190,080` groups → `0.66 ms` avg / `1.07 ms` steady / `185–187` groups, **760× faster**). Cutscene ran `11.7–14.3 fps` (`70–85 ms`), open world `9.2–10.1 fps` (`99–109 ms`), 100% GPU-bound (`between_lists = 1.2–2.2 ms`).
  - Live Arc A580 DXIL audit (`host_min_wave=8`, `host_max_wave=32`, `host_is_intel=true`) revealed all **11/11** top non-MatMul GPU compute shaders were still pinned to `[WaveSize(32)]` (causing heavy SIMD32 GRF spilling into the 8 MB L2 cache): `#1 0a5ecfee6b79e13b` (`CS_GenerateShadowMasks_HairOnly`, `7.87 / 14.78 ms` vs `0.40 ms` in `klbf-lab-main`), `#2 b22a16a178976e1b` (`CS_TransposeVecMatMulAligned`, `7.81 / 17.97 ms` in open world, 16 barriers + 28× software FP16 rounding), `#3 804b342cb4b9d1e9` (`CS_ShadowRenderTiledMiscCB`, `5.00 / 56.98 ms`, hijacked by `without_skips(true)` under the 135 KB cap with 145 stripped early-outs + 33 barriers), and `#6 a53a7977fe762268` (`CS_IrradianceCache_Shade`, 307 KB / `3.16 / 19.87 ms`).
- **Fixes (Compute-only shader edits + 1 replacement shader + GPU housekeeping — 0 of ~81k warmed graphics PSO blobs invalidated):**
  - [`crates/larp-shader/src/emit/lower.rs`](../crates/larp-shader/src/emit/lower.rs):
    - Fixed `can_use_local_variable_wave` to unlock `self.local_any`, `implicit_derivatives` (`quad_lanes` is strictly `(waveGetLaneIndex() & -4) | {0,1,2}`), dynamic `v_readlane_b32`, and 2D-group quad swizzles/DPP (since `local_var_wave` preserves linear `wave_base() + lane` 1D quad layout).
    - Masked `v_readlane_b32` under `self.local && self.local_any && self.local_var_wave` by `waveGetLaneCount() - 1` instead of hardcoded `31` so SIMD8/16 waves never read out-of-bounds lanes (preventing the earlier `0a5ecfee6b79e13b` shadow blotches).
    - Moved native Wave32 uniformity analysis (`own_bits`/`uniform`/`alike`) out of `Lower::new` into `try_unpin_w32_agnostic` (evaluated lazily only after cheap instruction/loop guards pass, and installed onto `self` only when a shader actually unpins to `Wave=NONE`). This fixes a world-entry stall observed in `logs/larp_arc_a580_20261207_232843.log` (frame #839), where unconditional `own_bits`/`uniform` population in `Lower::new` altered `v_readfirstlane_b32` lowering on ~65 massive `300–456 KB` `NumThreads=(32,1,1)` `WaveSize=32` compute shaders (e.g. `27ce027e7188bed3`, `39.2 s` in IGC) that stayed pinned, invalidating their cached blobs and triggering 20–40 s cold IGC recompiles.
  - [`crates/larp-gpu/src/pipeline/blobs.rs`](../crates/larp-gpu/src/pipeline/blobs.rs), [`crates/larp-gpu/src/pipeline.rs`](../crates/larp-gpu/src/pipeline.rs), [`crates/larp-gpu/src/stall.rs`](../crates/larp-gpu/src/stall.rs): added non-blocking `blobs::active_note()` (`CALLS.try_lock()`) to `stall::say()` so future stalls immediately report the exact shader hash(es) compiling inside `igc-default64.dll`.
  - [`crates/larp-shader/src/emit/mod.rs`](../crates/larp-shader/src/emit/mod.rs): extended the Intel `deep_heavy` guard (`without_skips(p, true)`) from `dxil.len() > 135_000` to `dxil.len() > 135_000 || ir::left(p).len() >= 100`, stopping `804b342cb4b9d1e9` (`CS_ShadowRenderTiledMiscCB`, 81 KB, 145 stripped skips) and `65de113e23fa4fdd` (`CS_ShadowRenderTiledMisc`) from stripping 145 early-outs and adding 33 barriers (`804b342c`: `81 KB / Wave32 / 33 barr → 61.8 KB / Wave=NONE / 1 barr`).
  - [`shaders/replace/b22a16a178976e1b.compute.hlsl`](../shaders/replace/b22a16a178976e1b.compute.hlsl): hand-written wave-size-agnostic 1-barrier HLSL replacement for `CS_TransposeVecMatMulAligned` (`21.5 KB / Wave32 / 16 barr → 4.19 KB / Wave=NONE / 1 barr`, hardware `f16tof32`/`f32tof16` + `WaveActiveSum` + `s_partial[64]` stride-16 LDS reduction).
  - [`apps/larp/src/translate.rs`](../apps/larp/src/translate.rs): added `LARP_HOST_MIN_WAVE` and `LARP_HOST_INTEL` env flags so offline `larp translate` reproduces exact Arc A580 output.
  - [`crates/larp-gpu/src/shadow.rs`](../crates/larp-gpu/src/shadow.rs): capped read-only CVV mapped windows (`WINDOW_MAPPED_MOST_SMALL_CARD = 192 MiB`) on `<10 GB` cards while preserving `CARD_MOST = 1024 MiB` for GPU-written buffers.
  - [`crates/larp-gpu/src/xess/sr.rs`](../crates/larp-gpu/src/xess/sr.rs): drop old `inner.generation = None` before calling `new_generation(...)` so quality switches never transiently double XeSS VRAM.
  - [`crates/larp-gpu/src/cardzones.rs`](../crates/larp-gpu/src/cardzones.rs): gated temporary `2561af9577c47289` indirect readback probe behind `LARP_PROBE_INDIRECT=1`.
- **Verification:**
  - `larp translate --validate --pipelines` on all Top-14 compute shaders with `LARP_HOST_MAX_WAVE=32`, `LARP_HOST_MIN_WAVE=8`, `LARP_HOST_INTEL=1`: **`14/14` validated with DXC 1.9 `dxil.dll` and `14/14` compiled cleanly into live Intel Arc A580 pipelines** (`b22a16a1` accepted as replacement, `0` refused; `0a5ecfee` `ws=NONE` with 6× `waveGetLaneCount() - 1` masks verified safe; `a53a7977` 307 KB `ws=NONE`; `804b342c` `ws=NONE` / 1 barrier; all 10 non-target Top-14 shaders bit-identical to pre-Sprint-1).
  - Full 4-shard offline compute prebuild (`--compute-only`, 4×3 jobs): **`2,668/2,668` passed on attempt #1 (`2,210 cached`, `456 compiled` newly unpinned/improved compute PSOs, `2` pre-existing `atomic_typed64` exclusions, `0` new `warm-bad.txt` hangs, `0` unwritten blobs)**; `--early-only` prebuild: **`3,081/3,081` in `20.4 s` (`compiled=0`, `cached=3,056`)** — proving zero graphics/mesh blob invalidations and pre-warming CPU `cache/shaders/`.
  - All `51/51` `stripped_gone.rs` compute shaders validated (`0` `gone_slot` SIMD16 bugs).
  - `cargo test --locked -p larp-shader --lib -- --skip emit::buffer_tests::gpu`: `2 passed; 0 failed`; `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: `130 passed; 0 failed; 9 ignored`; `cargo build --release --locked -p larp`: clean.

---

### Phase 2B Sprint 2 — Hand-Written Clean HLSL Compute Replacements (Top-7 Tier-1 Bottlenecks = `25.67 ms/frame`, `Wave=NONE`, 0 Blobs Invalidated)
- **Live Sprint 1 Benchmark (`logs/larp_arc_a580_20261208_001806.log`, Series S 720p + XeSS + RT ON, open world):**
  - All 4 Sprint 1 targets (`0a5ecfee`, `b22a16a1`, `804b342c`, `a53a7977`) vanished from Top 40 (~25–30 ms/frame saved); world entry became instant (`0` stalls).
  - Remaining Top-7 Tier-1 compute passes accounted for **`25.67 ms/frame`** (~25% of frame time), dominated by Wave32 register spills, 11–18 translated barriers, software FP16 math, and duplicated control flow.
- **Hand-Written Wave-Agnostic (`Wave=NONE`) HLSL Replacements (strictly under `shaders/replace/`, 0 Rust compiler changes, 0 of ~81k graphics / 2,659 other compute blobs invalidated):**
  - [`shaders/replace/eae3498e6553afa8.compute.hlsl`](../shaders/replace/eae3498e6553afa8.compute.hlsl) (`CS_CalcRasterClassificationListCounts`, **`6.84 ms`**): `[numthreads(1024,1,1)]`, `3,804 B` DXIL (`Wave=NONE`, `2` barriers vs `14`), `WaveActiveBitOr` sparse class mask + 25-dword LDS + parallel 25-thread store gated by `live0`.
  - [`shaders/replace/d3e5b737ea7cc150.compute.hlsl`](../shaders/replace/d3e5b737ea7cc150.compute.hlsl) (`CS_ClusterLightsWorldSpace`, **`6.45 ms`**): `[numthreads(4,4,4)]`, `13,476 B` DXIL vs ~266 KB (`Wave=NONE`, `2` barriers for cascade 0 / `4` for cascade > 0 vs `11`), unified cascade path, exact `first_tid` block center without `WaveReadLaneFirst`, exact 8-corner probe-volume + frustum + capsule + 3-point IES spotlight + clip-plane culling.
  - [`shaders/replace/f8425d3c03df62a0.compute.hlsl`](../shaders/replace/f8425d3c03df62a0.compute.hlsl) (`CS_MatMulAligned`, **`3.65 ms`**): `[numthreads(16,16,1)]`, `7,036 B` DXIL (`Wave=NONE`, `2` barriers/K-tile), 64×64 tiled GEMM with packed `uint2 sA[64][17]`/`sB[64][17]` (17.4 KB SLM, bank-conflict-free) and hardware `f16tof32`/`f32tof16` on native `R16G16B16A16_UINT` buffers.
  - [`shaders/replace/2f03a2df10503cef.compute.hlsl`](../shaders/replace/2f03a2df10503cef.compute.hlsl) (`CS_DepthProcessingHBO`, **`3.32 ms`**): `[numthreads(8,8,1)]`, `13,816 B` DXIL vs ~158 KB (`Wave=NONE`, **`2` barriers vs `12`**), replaces all `ds_swizzle`/`dpp8`/`permlanex16` wave trees with order-preserving `f2u`/`u2f` + `WaveActive*` + single-lane `Interlocked*` into 25 dwords of SLM, exact displacement depth, occupancy marking, FP16 min/max key packing, and 6-bit tile flag OR.
  - [`shaders/replace/2cc4c197ee29e291.compute.hlsl`](../shaders/replace/2cc4c197ee29e291.compute.hlsl) (`CS_Tiling_Generate_Opaque`, **`2.12 ms`**): `[numthreads(8,8,1)]`, `6,176 B` DXIL (`Wave=NONE`, **`2` barriers vs `18`**), collapses 125-instruction material switch to `id == 2u || id == 13u` with 2-dword SLM + single-thread append atomics.
  - [`shaders/replace/0709e8356abd9082.compute.hlsl`](../shaders/replace/0709e8356abd9082.compute.hlsl) (`CS_SmallMatMulAligned`, **`1.71 ms`**): `[numthreads(8,8,1)]`, `7,028 B` DXIL (`Wave=NONE`, `2` barriers/K-tile), 32×32 tiled GEMM with `uint2 sA[32][9]`/`sB[32][9]` (4.6 KB SLM).
  - [`shaders/replace/e4576c6eca0f8ce3.compute.hlsl`](../shaders/replace/e4576c6eca0f8ce3.compute.hlsl) (`CS_SmallMatMul`, **`1.58 ms`**): `[numthreads(8,8,1)]`, `9,344 B` DXIL (`Wave=NONE`, `2` barriers/K-tile), 32×32 unaligned GEMM with scalar `R16_UINT` bounds handling and swapped `+0=A / +32=B / +64=C` slots.
- **Verification:**
  - `cargo build --release --locked -p larp`: clean (DXC 1.9 compiled all 7 replacements for both `1,000,000` and `2,097,152` descriptor heaps with 0 errors/warnings).
  - `larp translate s2_audit --validate --pipelines --list` (`LARP_HOST_MAX_WAVE=32`, `LARP_HOST_MIN_WAVE=8`, `LARP_HOST_INTEL=1`, DXC 1.9 `dxil.dll`): **`7/7` replaced (`0` refused), `11/11` validated, `11/11` live Arc A580 pipelines created**; `dxc -dumpbin` confirmed `Wave=NONE` on all 7.
  - `launch_larp_arc_a580.cmd --prebuild-compute`: **`2,668/2,668` in `11.3 s` (`exit=0`, `compiled=7` exact Sprint 2 targets, `cached=2,659`, `unwritten_blobs=0`, `0` new `warm-bad.txt`)**.
- **Live Arc A580 Verification (`logs/larp_arc_a580_20261208_005847.log`, Series S 720p + XeSS + RT ON, open world):**
  - **7/7 Sprint 2 shaders vanished completely from Top 25**, zero visual artifacts, zero stalls.
  - GPU queue time (`cardzones`): `116.98 ms` → **`95.07 ms`** (**−21.91 ms/frame**, −18.7%); open-world FPS (5,200–5,955 draws/frame): `8.3–9.7 fps` → **`10.1–11.4 fps`** (`gpu_sync_wait` `85.3 → 62.6 ms`, peak window `12.1 fps`).

---

### Phase 2C — Lossless 8 GB VRAM Reduction (Zero Graphics Quality Loss, Zero Blob Invalidations)
- **Baseline (`logs/larp_arc_a580_20261208_005847.log`):**
  - `DXGI Dedicated: 7,021–7,047 / 6,956–7,031 MiB` (`100–101%`, pinned against OS budget) + `Shared: 997 MiB` (`937 MiB` `Place::Pc` heaps, of which `540 MiB` was idle free slabs!).
  - Inside Dedicated VRAM: `free = 595 MiB` (`321 MiB` D3D12MA streamed fragmentation + `274 MiB` `heaps.rs` Swiss-cheese fragmentation), `title memory copies = 996 MiB` (`+386 MiB` vs `alias_share=1` because alias-pool buffers were unshared), `texture objects = 1,571 MiB`.
- **Changes (strictly in `crates/larp-gpu`, 0 shader/PSO blob invalidations, 0 RT/DS texture aliasing):**
  - [`crates/larp-gpu/src/cardmem.rs`](../crates/larp-gpu/src/cardmem.rs) & [`crates/larp-gpu/src/poolheap.rs`](../crates/larp-gpu/src/poolheap.rs): introduced `AliasShare::{None, BuffersOnly, All}` (`LARP_ALIAS_SHARE=0|buffers|1`). Defaults to **`BuffersOnly`** on Intel Arc `<10 GB` — keeps texture aliasing OFF (0% ULC/CCS rainbow or XeSS corruption risk) while packing alias-pool `D3D12_RESOURCE_DIMENSION_BUFFER` resources into a single `D3D12_HEAP_FLAG_ALLOW_ONLY_BUFFERS` heap (`~260–300 MiB` saved).
  - [`crates/larp-gpu/src/heaps.rs`](../crates/larp-gpu/src/heaps.rs) & [`crates/larp-gpu/src/rt.rs`](../crates/larp-gpu/src/rt.rs): split `Kind::Card` into `Kind::Card` (persistent/sparse) and `Kind::CardTransient` (ephemeral per-frame RT scratch, decoded inputs, instance arrays) so persistent 64 KB pieces never pin transient heaps; shrunk small-card heap blocks (`16 → 8 MiB` on card, `128 → 16 MiB` on PC `Upload`/`ReadBack`/`Shared`); drop spare empty heaps when `over_target()` or transient on small cards.
  - [`crates/larp-gpu/src/texheap.rs`](../crates/larp-gpu/src/texheap.rs) & [`crates/larp-gpu/d3d12ma/shim.cpp`](../crates/larp-gpu/d3d12ma/shim.cpp): shrunk `BLOCK_SMALL_CARD` (`16 → 8 MiB`) and enabled `D3D12MA::ALLOCATION_FLAG_STRATEGY_MIN_MEMORY` (best-fit packing) to drain sparse blocks and cut `321 MiB` streamed-texture fragmentation.
  - [`crates/larp-gpu/src/sparse.rs`](../crates/larp-gpu/src/sparse.rs): reduced idle chunk unmap delay from `2.0 s` to `0.5 s` while `cardmem::over_target()`.
  - [`crates/larp-gpu/src/shadow.rs`](../crates/larp-gpu/src/shadow.rs): capped `CARD_MOST_SMALL_CARD = 512 MiB` (overridable via `LARP_CARD_COPIES_MB`) while keeping `CARD_LEAST = 1 MiB`; added `card_copies` / `GPU-owned` / `uploaded` MB breakdown to `shadow::memory` log line.
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`130 passed; 0 failed`** (`0` warnings in `larp-gpu` / `d3d12ma`).
  - `cargo build --release --locked -p larp`: clean (`exit=0`, `0` PSO blobs invalidated).

---

### Upstream Sync — Merged `larpcity/larp` `main` (`ab2b8f9..7c24b49`, 280 commits, `v1.1.11` → `v1.2.4+`)
- **Backup:** Pre-sync Intel Arc snapshot committed as `09be426` and tagged on branch `backup/intel-arc-pre-upstream-sync`.
- **Key Upstream Fixes Pulled In:**
  - **Shader & RT accuracy/speed:** `RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES` (`7e0a7f0`), UINT tile/cascade views (`eae4837`, `b7a19c6`, `1903165`, `11db1ac`, `4e4e005`), wave-wide descriptor joins (`0d2f75b`, `214411c`, `8f45a5c`), wave32 reflection/probe/shadow/volumetric fixes (`3782be1`), 27% faster wave32 translation (`dc8fb7b`, `2d63cd7`), and 3 new replacement shaders (`07c93bfb77fecebb`, `191ecaed66eea3b1`, `1aa247ed3653b616`).
  - **GPU / VRAM / Pipeline perf:** Tiered WDDM residency priorities (`6308c71`, extended to `Kind::CardTransient` = `Priority::Elevated`), zero-copy catalog + warm manifest + cached root signatures + worker priority boosting (`111bb0d`, `ecbd66e`), faster mip/upload return (`e159429`), 64 MiB shadow snapshot pool cap (`ed3d31d`), small GPU-owned host copies in shared heaps (`45ea36c`), auto `<10 GiB` stream budget (`a086408`), lock-free `regions`/`bufobj`/`heapfeed` fast paths (`9a11900`, `e81f3a0`, `73c684b`), and macro-tile detile/tile (`bc0ba8d`).
- **Intel Arc A580 Integration & Regression Fixes:**
  - Resolved all 12 merge conflicts (`heaps.rs`, `host.rs`, `pipeline.rs`, `pipeline/blobs.rs`, `pipeline/make.rs`, `regions.rs`, `shader_replace.rs`, `d3d12x.rs`, `bitcode.rs`, `bitcode/opt.rs`, `lower.rs`, `emit/mod.rs`) while preserving every Arc A580 invariant (Agility SDK 1.620, `igdext64.dll` CVV + stage1 blobs, XeSS-SR XMX, 1M view heap, sharded prebuilder, `IgcGate`, Sprint 1–2 HLSL replacements, Phase 2C VRAM).
  - Updated [`crates/larp-gpu/src/pipeline/prebuild.rs`](../crates/larp-gpu/src/pipeline/prebuild.rs) to upstream's zero-copy `created::visit_listed` + `GraphicsStates` deduplication API, and fixed `larp-pipeline/src/cache.rs` borrow with upstream's `Flight` coalescer.
  - Fixed [`crates/larp-gpu/src/host.rs`](../crates/larp-gpu/src/host.rs) (`require_shader_caps` from upstream `de9b7f4`): exempted Intel Arc (`is_intel()`) from `exit(78)` on `BarycentricsSupported == false` since `larp-shader` already provides the standard attribute interpolation fallback, while keeping the SM 6.6 mesh-shader gate intact.
  - Switched telemetry reads in `shadow::memory_line`, `profiler.rs`, and `cardzones.rs` to `host_if_initialized()` so debug telemetry never creates a D3D12 device (`a_debug_second_leaves_the_host_uncreated`).
  - Live-profiled all 9 newly added `3782be1` `WaveWide` compute shaders on Arc A580: `40bc5fd0` (`CS_DeferredFallback_Fallback`) and `55d2bce9` (`CS_ClusterLightsWorldSpaceIntensityBased`) compile cleanly in `7.5 s`, while 7 (`bc76c37f`, `12b0005a`, `f8f71293`, `294e7cdd`, `b2711644`, `09038027`, `a893b565`) hang IGC >25 s and were added to `skip_intel_wide` in [`crates/larp-shader/src/emit/mod.rs`](../crates/larp-shader/src/emit/mod.rs).
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`394 passed; 0 failed`**.
  - `cargo test --locked -p larp-shader --lib -- --skip ::gpu::` + `--test sources`: **`33 + 1 passed; 0 failed`**.
  - `cargo test --locked -p larp-pipeline`: passed.
  - `cargo build --release --locked -p larp`: clean (`usable=94`, `refused=0`, `missing_wide_variants=0`).
  - Live Arc A580 `larp prebuild --compute-only` on all 16 targeted shaders (7 Sprint 2 + 9 `3782be1`): **`16/16 in 25.4 s` (`compiled=7`, `cached=9`, `bad=0`, `failed=0`, `unwritten_blobs=0`)**.

---

### Phase 2D — Intel IGC Compiler Optimizations, Wave64→Wave32 Folding & Intel XeSS 3 Frame Generation
Ported 4 Intel Arc features from `Darner-XeSS-B580-rel14b-src` onto our synced `v1.2.4+` `intel-arc` branch:
1. **Intel IGC Shader Optimizations & Surgical LDS Fence Control (`crates/larp-shader/src/emit/{lower.rs,mod.rs}`, `lib.rs`, `crates/larp-gpu/src/shader_cache.rs`):**
   - `LARP_INTEL_SIZE_UNIFORM` (default ON on Intel): bypasses the AMD `amdxc64` non-uniform `GetDimensions` handle workaround in `size_view_handle`, keeping uniform descriptor handles directly on Intel IGC.
   - `LARP_INTEL_BARRIER_GROUP` (default ON on Intel): downgrades `s_barrier` UAV fence from global (`2`, `UAVFenceGlobal`) to thread-group (`4`, `UAVFenceThreadGroup`) when `!between_groups && !uav_written_before(p, b, i)`, avoiding unnecessary Xe-core L1 cache flushes.
   - `LARP_INTEL_WAVE16` (opt-in: `all|1|<hash/name list>`, default OFF): emits `[WaveSize(16)]` on unpinned wave-agnostic compute shaders in `Lower::finish`.
   - `LARP_INTEL_LDS_FENCE` (`auto|shadow|0`, default `auto`): `auto` preserves our exact `has_unbarriered_lds_rw` detector, `shadow` restricts intra-wave LDS fences to the 17 shadow-mask hashes, and `0` disables them for A/B testing.
   - All 5 new switches registered in `larp_shader::SWITCHES` and hashed in `shader_cache.rs`.
2. **Wave64 → Wave32 Folding (`crates/larp-shader/src/fold.rs`, `gfx10/{mod.rs,fields.rs}`, `ir.rs`, `emit/{mod.rs,lower.rs,by_hash.rs,intersect.rs,rayquery.rs,sites.rs}`):**
   - Ported barrier-free Wave64→Wave32 2-lane-per-thread folding (`fold.rs`, registered in `larp_shader::sources()`), widened `Reg::V(u16)` / `MAX_VGPRS = 512` / `Operand::Vector { reg: u16, dwords: u8 }`, added `vgpr_base: (u16, u16)` and `every_lane` masking (`with_folded`).
   - Kept opt-in (`LARP_WAVE_FOLDED=1`) plus automatic `last_resort()` fallback (live Arc A580 testing caught that forcing folding ahead of local waves on giant RT shaders like `12b0005a30bc18a9` hangs IGC >25 s).
3. **Intel XeSS 3 Frame Generation (`libxess_fg.dll` ≥ 1.3 + `libxell.dll` ≥ 1.3, 2x/3x/4x):**
   - Added [`crates/larp-gpu/src/xess/fg_abi.rs`](../crates/larp-gpu/src/xess/fg_abi.rs) (exact XeSS SDK 3.0.2 `#[repr(C)]` ABI + compile-time size/offset assertions) and [`crates/larp-gpu/src/xess/fg.rs`](../crates/larp-gpu/src/xess/fg.rs).
   - Wired proxy swapchain creation (`host.rs::presenter`), pre-close `RV_ONLY_NOW` depth+MV tagging + left-handed camera matrices + XeLL markers (`host.rs` before `copy.close()` & after `Present`), resize/window-destroy hooks, `dlssfg::dispatched` / `ForStreamline` / `status()`, F9 HUD (`overlay/perf.rs`), `copystat.rs`, and `frame_generator = xess` (`5`) in `larp-game` & `larp-hle` settings (`LARP_XESS_FG`, `LARP_XELL_SLEEP`, `LARP_XESS_FG_FLAGS`).
   - Standalone `xess::xell` automatically yields (`will_own_xell()`) when XeSS-FG owns the XeLL context; auto-activates proxy swapchain in passthrough mode on Intel Arc when `libxess_fg.dll` (≥ 1.3) + `libxell.dll` (≥ 1.3) are present so 2x/3x/4x can be toggled live in F10 without restarting.
   - Staged `libxess_fg.dll` `1.3.1` alongside `libxess.dll` `2.0.2` and `libxell.dll` `1.3.2` in gitignored local `xess/`.
- **Verification:**
  - `cargo test --locked -p larp-shader --lib -- --skip ::gpu::` (`33 passed`) + `--test sources` (`1 passed`), `larp-gpu` (`398 passed`, 0 warnings), `larp-hle`, `larp-game` (`63 passed`), `larp-pipeline` (`3 passed`).
  - `cargo build --release --locked -p larp`: clean (`0` `larp-gpu` / `larp-shader` warnings).
  - Live Arc A580 `larp prebuild --compute-only --jobs 1 --igc-timeout 25` on all 17 key compute shaders (7 Sprint 2 + 10 `skip_intel_wide` / `3782be1`): `16/16` (`21.4 s`) + `12b0005a30bc18a9` (`7.5 s`), `failed=0`, `unwritten_blobs=0`; unaffected shaders retained cached PSO blobs via identical DXIL hashes.

---

## Phase 2E — Exact Folded/Paired GI & Shadow Lowering, `raw_tables` `twin_cache`, & 8 GB VRAM Tuning

- **Problem:** Even after `wide_typed_views`, `raw_tables`, and unblocking `CS_IrradianceCache_Shade` (`a53a7977fe762268`), world-space dark cloudy blotches remained stuck on the prison floor, lower walls, and skin. Root cause: `skip_intel_wide` forced `a53a7977fe762268` (`CS_IrradianceCache_Shade`), `be14e72d86362031` (`CS_IrradianceCache_ShadeSecondary`), `0a5ecfee6b79e13b` (`CS_GenerateShadowMasks_HairOnly`), and `bc76c37f9fa3672b` (`CS_GenerateShadowMasks`) onto approximate `LOCAL_WAVES`, splitting each 64-lane 8×8 probe/tile wave into two uncoordinated 32-lane halves (upper half reading garbage lane 43 instead of lane 11 `v113` and missing cross-half volume ORs). Additionally, `804b342cb4b9d1e9` (`CS_ShadowRenderTiledMiscCB`) fell back from `Rule::LanePairs`, causing 16×16 local-light shadow blocks.
- **Changes (`crates/larp-shader/src/emit/mod.rs`):**
  - Enabled exact barrier-free Wave64→Wave32 folding (`crate::fold`) on Intel (opt-out via `LARP_WAVE_FOLDED=0`) for 8 verified GI/shadow compute shaders (`a53a7977fe762268`, `be14e72d86362031`, `0a5ecfee6b79e13b`, `bc76c37f9fa3672b`, `b7953a05b189dfc1`, `f8f712930c606707`, `294e7cdd91ebd1f1`, `a893b565f10994b2`), keeping `12b0005a30bc18a9` excluded (IGC hang) and leaving all graphics/mesh and other compute DXIL bit-identical.
  - Enabled `Rule::LanePairs` on Intel for `804b342cb4b9d1e9` (`CS_ShadowRenderTiledMiscCB`, compiles in 2.7 s on Arc A580).
  - Relinked `target/release/larp.exe` with `c13c822` (`twin_cache` per command list + zero-clone `raw_twins`) and verified `b6df66af105d8b2d` (`CS_VisHair`) refusal is hardware-unsupported `atomic_typed64` on Arc A580 (`CreateComputeShader` debug layer).
  - Tuned local `menu_style.ini` `stream_budget = 2400` (down from `3000`) to bring resident VRAM below the `7296 MiB` WDDM budget with headroom for XeSS-FG `2x`.
- **Verification:**
  - `cargo test --locked -p larp-shader --lib -- --skip ::gpu::`: `34 passed; 0 failed`.
  - `cargo build --release --locked -p larp`: clean.
  - Live Arc A580 compute prebuild (`2682/2682`, single-threaded pass for `a53a7977`/`be14e72d` after 4-shard pass): `compiled=9` exact compute PSOs total, `cached=2678` (0 graphics blobs invalidated), `bad=0`, `unwritten_blobs=0`, `warm-bad.txt` empty.

---

## Phase 2F — Scoped Buffer Copy Barriers (PR #771), `known_on_disk` Blob Index (PR #779), & Streaming Thrash Fix

- **Root cause of 2.5–3.5 s open-world stalls in `080333.log`:** `stream_budget = 2400` starved the title's virtual streaming pool (`g_mem_stream_starved`), peaking at `190.7M refusals/min` (~3.1M/s) and freezing the title main thread (`idle_gap=3375.8 ms`, `title=3374.4 ms`, GPU 95% idle) as the game continuously evicted and reloaded objects/textures. Meanwhile `settings.ini` still had `bvh_quality = medium` (above Series S `low`).
- **Changes (`Cache: NONE`, 0 PSO blob invalidations):**
  - `crates/larp-gpu/src/barriers.rs`, `crates/larp-gpu/src/list.rs`: added `Wait::BufferCopyBefore` / `Wait::BufferCopyAfter` gated by `LARP_SCOPED_COPY_BARRIER` (default ON, `=0` reverts to `SYNC_ALL`). Buffer-only `copy_owned` copies now sync `INDEX_INPUT | ALL_SHADING | COPY | EXECUTE_INDIRECT | CLEAR_UAV` (+ RTAS build/copy/postbuild bits when `crate::rt::pool().is_some()`), avoiding `RENDER_TARGET`/`DEPTH_STENCIL`/`RESOLVE` pipeline stalls.
  - `crates/larp-gpu/src/pipeline/blobs.rs`: added lazy `known_on_disk` in-memory index (`OnceLock<RwLock<HashSet<String>>>`) populated once from the scoped 2-hex-char bucket tree (`scan_known_on_disk`), updated by the writer thread before clearing `pending` and evicted on missing/damaged reads. Eliminates per-pipeline `fs::metadata` / `NotFound` syscalls while preserving PR #376 scoping.
  - Local config: restored `stream_budget = 3400` in `menu_style.ini` (with `texture_detail = 2 levels down` still capping texture VRAM) and reverted `bvh_quality = default` (Series S `low`) in `settings.ini`.
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: `401 passed; 0 failed` (including `legacy_windows_blobs_are_ignored_and_incomplete_identity_reuses_only_memory` and `barriers::scoped_copy_barrier_tests`).
  - `cargo build --release --locked -p larp`: clean, 0 `larp-gpu` warnings.

---

## Phase 2G — Compute `±Inf -> 0` Scrubbing (RGB Window Flare Fix) & Heavy Settings Tuning

- **Problem:** Mission 1 playthrough (`090443.log`, ~38 min, 0 crashes, 0 streamer refusals, `14.0 fps` median at `720p` + XeSS `Quality` + RT ON) revealed (a) intense pure-red/green/blue bloom/GI halos around bright sunlit windows/cracks caused by `nan_guard` clamping `±Inf -> ±64512.0` instead of `0.0`, and (b) 76 non-compile spikes (`961–5149 ms`) when VRAM overflowed to `8.9–9.3 / 7.25 GiB (123–127%)`.
- **Changes:**
  - `crates/larp-shader/src/emit/lower.rs` (`Lower::nan_guard`): on compute shaders (`self.s.threads.is_some() && self.s.mesh.is_none()`), scrub both `NaN` and `±Inf` to `0.0` (matching Darner's `scrub_nan` and saving 2 DXIL ops/channel) while keeping vertex/pixel/mesh exports bit-identical so 0 warmed graphics PSO blobs are invalidated.
  - `launch_larp_arc_a580.cmd`: defaulted `LARP_KEEP_DRAWN_PIPELINES=0` to avoid preloading unused graphics PSOs from prior sessions on 8 GB VRAM.
  - Local `settings.ini` / `menu_style.ini`: lowered heavy secondary VRAM/GPU settings (`volumetrics_quality`, `volumetrics_lighting_quality`, `reflection_quality`, `local_shadow_quality`, `shadow_soft_shadows`, `water_quality`, `water_lighting_quality`, `mirror_quality`, `particle_quality`, `decal_quality`, `subsurface_scatter_quality` → `low`; `water_reflection_res_x/y = 256/128`) while keeping `1280x720 + XeSS Quality + RTGI`; tuned `stream_budget = 3000`.
- **Verification:** `cargo test --locked -p larp-shader --lib -- --skip ::gpu::` (`34 passed; 0 failed`), `cargo build --release --locked -p larp` clean.

---

## Phase 2H (2026-12-08/09) — Update-Thread XeLL, CCS-Safe `poolheap` Barriers, Acid-Green Firefly Fix & Shadow Artifact Resolution

- **Resolved visual bugs (all live-verified gone on Arc A580):**
  1. **Acid-green / magenta starburst glow on glossy & glass surfaces** (`crates/larp-gpu/src/xess/sanitize.rs`, `Cache: NONE`, 0 PSO invalidations): Frame-by-frame video audit (`2026-12-08 21-40-52.mp4`) proved the flares came from pixel-shader `nan_guard` clamping `+Inf -> 65504.0` passing through `xess/sanitize.rs` (`65000.0` cap) into XeSS and bloom. Replaced non-finite, `>1024.0`, and extreme chroma-skewed spikes (`mx > cap && mx > mn * 8.0 + 16.0`) with the valid 4-cardinal neighbor average and hue-preservingly clamped remaining HDR to `hdr_cap = 64.0` (`LARP_XESS_HDR_MAX` root constant). Added `sanitize_hlsl_compiles` unit test (`larp-gpu`: `403 passed; 0 failed`). Live-verified: green starburst completely gone.
  2. **Dancing black shadow blobs ("бегающие блобики" on curtain/doorframe/eaves) & curved blocky kitchen-floor shadow arc (`5cf00dc39042edaf`):** A/B bisection (`LARP_SKIP_PIPELINES` + `LARP_ALIAS_SHARE` + `DepthBias` + `RT TMin`) isolated the floor arc to `5cf00dc39042edaf` (`CS_GenerateShadowMasks_Checkerboard_NoHair`) and ruled out `poolheap`, DSV remapping, and `slotfree`. Root cause was Phase 2G's local `settings.ini` downgrades (`directional_shadow_quality`, `global_illumination_quality`, `lighting_quality`, `local_shadow_quality`, `shadow_soft_shadows = low`), which cut RTGI/shadow denoising and checkerboard local-shadow precision. Reverting all 5 settings to `default` eliminated both the dancing blobs and the blocky floor shadow arc completely.
- **Stability & latency fixes (uncommitted on `intel-arc`):**
  - `crates/larp-shader/src/emit/mod.rs`: excluded `a53a7977fe762268` and `be14e72d86362031` from `intel_exact_fold` (avoids 115–2,306 ms Arc A580 L2 GRF spills).
  - `crates/larp-gpu/src/{reflex.rs,host.rs,xess/fg.rs,xess/fg_abi.rs}`: wired update-thread Intel XeLL (`Backend::Xell`) with XeSS-FG frame-ID sync.
  - `crates/larp-gpu/src/{poolheap.rs,resource.rs,barriers.rs,cardmem.rs}`: fixed `0x80070057` (`E_INVALIDARG`) `Close()` failure on `ALLOW_SIMULTANEOUS_ACCESS` placed textures (`CreatePlacedResource2` in `D3D12_BARRIER_LAYOUT_COMMON`, fixed `LAYOUT_COMMON`, `flags=0`, valid `SYNC_NONE`/`ACCESS_NO_ACCESS` pairing; unit test `simultaneous_texture_barrier_keeps_common_rules_valid`, 0 `Close()` errors across live runs).
  - `launch_larp_arc_a580.cmd`: set `LARP_CARD_COPIES_MB=0`.
- **`poolheap` performance & VRAM audit (`002225` vs `002410` vs `002657` / `013305`):**
  - At matched `848×480` indoor scene (`~2,600 draws`): `LARP_ALIAS_SHARE=buffers` ran **`23.7–24.5 fps` (`gfx_q = 50.0 ms`, `pools = 2,149 MiB`, `DXGI = 7,279–7,300 MiB`)** vs `all` (`ALLOW_SIMULTANEOUS_ACCESS` / `LAYOUT_COMMON`) at `23.7–24.2 fps` (`gfx_q = 52.0–54.5 ms`, `+2.0–4.5 ms` GPU from disabling hardware CCS compression on ~350 textures; only `~33 MiB` net VRAM saved on fresh boot because unshared textures are created lazily while Tier-1 heaps allocate eagerly).
  - After frame resets (`002657` `#4860`, `013305` `#6060`), `all` leaked **`+436 MiB`** (`alias pool 639 -> 1,075 MiB`, pushing `DXGI Dedicated` to `8,424–8,508 MiB`, `118–120%` of budget).

---

## Phase 2I (2026-12-09) — `2561af9577c47289` 2.7× Optimization, Global Barrier Dedup, 8 GB VRAM Trims & Intel `buffers` Default

- **Compute hotspot optimization (`shaders/replace/2561af9577c47289.compute.hlsl` — `ptfx_CS_lightAtlas_Sprite`, 0 graphics PSO invalidations):**
  - Stripped `1,710` redundant decompiler `precise` qualifiers (preserving the 11 bit-trick / `R9G9B9E5` mantissa-bias vars), eliminated `845` proven `v_mul_legacy_f32` zero-check ternaries, vectorized `33` scalar `Load<uint>` calls in the inner per-light & clip-plane loops into `7× Load4 + 1× Load3 + 1× Load2`, and added `select(isfinite(...))` UAV output scrubbing.
  - DXIL shrunk **`135,480 → 115,124 B`** (`19,822 → 15,660` lines, `fcmp 1,182 → 113`, `select 1,561 → 667`, `br 729 → 547`). Rebuilt cleanly via `--prebuild-compute` (`compiled 1, cached 2678, unwritten_blobs 0`, 0 graphics blobs invalidated).
  - Live Arc A580 result (`033540.log` vs `024328.log`): **`2561af9577c47289` median dropped `7.23 → 2.72 ms` (2.66× faster, avg `5.01 → 2.88 ms`)**; switching to `1664×936` (`960×544` XeSS XMX Quality) raised median FPS **`11.30 → 13.00 fps`**.
- **Intel `buffers`-only alias default, global barrier dedup & 8 GB VRAM trims (`Cache: NONE`, 0 PSO invalidations):**
  - `crates/larp-gpu/src/cardmem.rs`: trimmed `LARP_ALIAS_SHARE` env whitespace and defaulted Intel Arc (`<10 GiB`) to `AliasShare::BuffersOnly` (restores hardware CCS compression on ~350 RTs/UAVs and eliminates the `+436 MiB` frame-reset texture-heap leak; override via `LARP_ALIAS_SHARE=all|buffers|0`).
  - `crates/larp-gpu/src/barriers.rs`: deduplicated exact duplicate `D3D12_GLOBAL_BARRIER` entries in `Read::keep` / `Read::dedup_globals` (+ unit test `dedup_globals_removes_exact_duplicates_preserving_order`).
  - `crates/larp-gpu/src/{host.rs,shadow.rs,allocators.rs}`: on `<10 GiB` cards, capped card-mapped `Pool::Bind` scratch to `64 MiB` (`SPARE_MOST` `128 → 32 MiB`, overflowing cleanly to `UPLOAD`), capped `WINDOW_MAPPED_MOST_SMALL_CARD` `192 → 64 MiB`, and capped idle `FREE` command allocators to `12` when over VRAM target.
- **Verification (`035416.log` vs `033540.log`, `1664×936`, `larp-gpu`: `404 passed; 0 failed`):**
  - `min FPS` jumped **`2.90 → 7.30 fps` (+2.5×)**, `max FPS` **`17.80 → 22.30 fps` (+25%)**, `gfx_q` `106.3 → 104.3 ms` (indoor `15.9` vs `13.5 fps`, `−5.3 ms`), `Card pools` `5,637 → 5,394 MiB` (`−243 MiB`), `allocators alive` `39 (20 free) → 31 (9 free)`. Note: testing `stream_budget = 2800` triggered `9.2M` streamer refusals/min; reverted to `3000` (0 refusals).

---

## Phase 2J (2026-12-09) — Merge-Safe Intel CPU `clzero`/`monitorx`/`mwaitx` Patching (`dsvk/bandaid` Cherry-Pick)

- **Audit of `dsvk/bandaid` (`a0dd1ec`) against `larp-intel-arc` (upstream `7c24b49`):**
  - Confirmed upstream `larp` already carries `copy_runs_core` (`LARP_COPY_FAST`), `placed_desc_key` + `ownerless_cap` (`LARP_VIEW_LEAKS`), and `BudgetedWait` (`LARP_PIPELINE_WAIT_MS` + `SkipQuadVariant`), while skipping invasive hub rewrites (`DEFER`/`HEAPAHEAD`/`INPLACE`/`COPYSLAB`) keeps future upstream merges clean on GPU-bound Arc A580.
- **Changes (`Cache: NONE`, 0 PSO invalidations):**
  - Added isolated [`crates/larp-loader/src/clzero_patch.rs`](../crates/larp-loader/src/clzero_patch.rs) + minimal hooks in [`crates/larp-loader/src/console_insn.rs`](../crates/larp-loader/src/console_insn.rs) and [`crates/larp-loader/src/lib.rs`](../crates/larp-loader/src/lib.rs): atomically patches Zen 2 12-byte `clzero` zeroing loops to plain-store stubs (`LARP_PATCH_CLZERO=1`, 8B/16B `cmpxchg16b`) and `monitorx`/`mwaitx` to `nop`/`pause` (`LARP_PATCH_WAITS=1`) at first fault, eliminating repeated VEH traps on Intel CPUs.
  - Enabled `LARP_PATCH_CLZERO=1`, `LARP_PATCH_WAITS=1`, and upstream `LARP_PIPELINE_WAIT_MS=16` in [`launch_larp_arc_a580.cmd`](../launch_larp_arc_a580.cmd).
- **Verification:** `cargo test --locked -p larp-loader --lib` (`17 passed; 0 failed`, including live RWX stub execution test `clzero_patch::tests::replaced_loop_runs_and_zeroes_lines`), `cargo build --release --locked -p larp` clean.

---

## Phase 2K (2026-12-09) — Stage 1 Independent-Audit Fixes (`rest_mesh` `pipeline_dirty`, Profiler Hitch Fix & Small-Card Residency Unpin)

- **Root causes caught by independent second-opinion audit (`041716.log`):**
  1. `LARP_GPU_PROF=auto` armed `cardzones::draws_by_pipeline()` every 60th frame, emitting ~2,000+ `EndQuery(TIMESTAMP)` `PIPE_CONTROL` drains on Xe-HPG (`+23–55 ms` hitch every ~4.5 s and falsely inflating `gfx_q` from `~68–74 ms` to `107.7 ms`).
  2. `HostList::rest_mesh()` under default `MeshRestMode::Bind` only called `SetPipelineState(pso)` yet unconditionally set `pass_state = true`, forcing redundant `SetDescriptorHeaps` (`STATE_BASE_ADDRESS` flush) + `OMSetRenderTargets` (render-pass/HiZ flush) on every barrier and `mesh -> compute` transition.
  3. `heaps::Kind::Card` (`Pool::Geometry`, `632–812 MiB`) pinned cold geometry at `Priority::Critical` and `host.rs` pinned `Pool::Copies` (`~650 MiB`) at `Priority::Elevated`, hard-pinning `~6.2 GiB` out of `7.1 GiB` Dedicated VRAM while `15.5 GiB` Shared RAM sat empty.
  4. `settings.ini` had `frame_generation = 3x` saved from an earlier toggle.
- **Changes (`Cache: NONE`, 0 PSO invalidations):**
  - `crates/larp-gpu/src/cardzones.rs`, `launch_larp_arc_a580.cmd`: restricted `draws_by_pipeline()` to explicit `LARP_CARD_TIMES=1` (`--profile`) and defaulted `LARP_GPU_PROF=0` for normal play (`--profile` sets `LARP_GPU_PROF=auto`).
  - `crates/larp-gpu/src/{host.rs,draw.rs}`: added `HostList::pipeline_dirty` for `MeshRestMode::Bind` so `rest_mesh()` only clears `self.host_pipeline` (keeping `pass_state` strictly for `MeshRestMode::Draw` / `twin_out`) and consumes `pipeline_dirty_left()` before immediate compute `SetPipelineState`.
  - `crates/larp-gpu/src/{heaps.rs,sparse.rs,host.rs}`: added `heaps::Kind::CardStreamed` for `Pool::Geometry` (WDDM `NORMAL` residency priority + immediate empty-heap release on `<10 GiB` cards) and left `Pool::Copies` (`uav_buffer` / `owned_title_buffer`) at WDDM `NORMAL` on `<10 GiB` cards.
  - Local `settings.ini`: reverted `frame_generation = 2x` and tuned safe secondary knobs (`rt_lod_light_shadows = off`, `rt_dynamic_shadows = off`, `shadow_grass_shadows = low`, `shadow_long_shadows = off`, `shadow_particle_shadows = off`, `ssro_sample_count = 1`, `tree_tessellation_enabled = off`, `pom_quality = low`, `hair_gpu_memory_budget = low`, `small_cull_threshold = 1`) while keeping RTGI and primary/local shadow qualities at `default`.

---

## Phase 2L (2026-12-09) — Stage 2 Compute Shader Replacements & Per-Hash `Wave=NONE` Unpinning (`CS_GenerateRayBinOffsets` + `CS_Gather_Classified`)

- **Goal (`Cache: PARTIAL`, per-hash only — 0 graphics PSO invalidations):** Eliminate the top remaining wave32-pinned / barrier-heavy compute passes on Arc A580 (`~12.7 ms/frame` combined in `041716.log`) without touching `larp_shader::sources()` or invalidating any of the ~81k cached graphics blobs.
- **Changes:**
  1. **`shaders/replace/2809db6c31de483d.compute.hlsl` & `9d1d228b02e56a96.compute.hlsl` (`CS_GenerateRayBinOffsets`, `1.21 + 1.34 = 2.55 ms/frame`):**
     - Replaced translated `WaveSize=32` / 20-barrier / 27-dword-TGSM two-half-wave shaders with clean wave-size-agnostic (`Wave=NONE`) HLSL using native `WaveActiveSum` / `WaveIsFirstLane` `InterlockedAdd` / `WaveReadLaneFirst` / `WavePrefixSum` (`0` barriers, `0` TGSM, DXIL `9,408 -> 3,328 B` and `9,452 -> 3,348 B`, `-65%`).
  2. **`crates/larp-shader/src/emit/by_hash/code.rs` (`CS_Gather_Classified` ×8 variants, incl. `87df99711607dd60` `5.66 ms` + `915ed81ea580a276` `4.49 ms` = `10.15 ms/frame`):**
     - All 8 `WaveSize=32`-pinned `CS_Gather_Classified` variants (`87df99711607dd60`, `915ed81ea580a276`, `5d31643ffcd84085`, `919bafe017d59512`, `90f66a7ce8cd6085`, `a76402b7158613cf`, `037ba4fa5aecbf89`, `0a4eca09cad151c0`) round-tripped uniform scalar fog-volume loop state through `v100` (`v_mov_b32 v100, s2` -> `v_readfirstlane_b32 s2, v100`; `v_mov_b32 v100, s6|s20` -> `v_readfirstlane_b32 s3, v100`) inside a per-lane branch, blocking `try_unpin_w32_agnostic`.
     - Added per-FNV-1a `by_hash::CODE` entries (hashed per-program via `rules_for`, outside `larp_shader::sources()`) to keep `s2`/`s3` directly in SGPRs. All 8 variants now automatically unpin to `Wave=NONE` (`0` barriers, `waveActiveBit` only), matching their fast `Wave=NONE` siblings (`776d835d`, `8bbcbda6`).
- **Verification:**
  - `cargo build --release --locked -p larp` clean (96 usable replacements, `refused=0`).
  - Offline DXIL 1.9 + live Arc A580 pipeline validation on all 12 `CS_GenerateRayBinOffsets` + `CS_Gather_Classified` containers: `12 emitted, 12 validated, 12 pipelines`, `refused=0`, all 12 verified `WaveSize=NONE` and `0` barriers via `dxc -dumpbin`.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **exact `10` compute pipelines compiled (`3+5+0+2`), `2,669` compute cached, `0` graphics blobs invalidated**, `unwritten_blobs=0`, `13.8 s`, `exit=0`.
  - Unit tests: `larp-shader` `34 passed; 0 failed` (`--skip ::gpu::`), `larp-gpu` `404 passed; 0 failed` (`--test-threads=1`).

---

## Phase 2M (2026-12-09) — Stage 2B Per-Hash `Wave=NONE` Unpinning (8× Secondary `CS_Gather_Classified` + `34fb51b8a0312e82`) & Live A/B Verification

- **Live A/B results from Stage 1 (`d6a7b0d`) + Stage 2 (`9b45a64`):**
  - `070215.log` (Stage 1, normal play without `--profile`): median gameplay frame time **`75.9 -> 65.2 ms` (`13.2 -> 15.3 FPS`, `-10.7 ms` / `+16%`, ~`30.6 FPS` with XeSS-FG 2x)**.
  - `073000.log` (Stage 1 + Stage 2, `--profile`): `sampled gfx_q` median **`107.7 -> 98.8 ms`**, max **`185.2 -> 115.4 ms` (`-70 ms`)**; `CS_GenerateRayBinOffsets` (`2809db6c` + `9d1d228b`, was `2.50 ms`) dropped out of top-40 (`<0.55 ms`); `CS_Gather_Classified_3` (`915ed81e`) dropped **`4.44 -> 2.03 ms`** (**>2× faster**); DXGI Dedicated VRAM dropped **`7,875 -> 7,673 MiB`**.
- **Top-18 remaining `WaveSize=32` compute audit (`073000.log`, `12.6 ms/frame`):**
  - **Unpinned via per-FNV-1a `crates/larp-shader/src/emit/by_hash/code.rs` (`Cache: PARTIAL`, 0 graphics PSO invalidations):**
    1. **8× secondary 14 KB `CS_Gather_Classified` family** (`8a7b68076089f7a8` `0.69–2.30 ms/frame`, peak `4.74 ms` in `041716.log`, plus siblings `bc6ca78d5425c179`, `26cf79a814c4a7c8`, `bba90b2f0ff2eada`, `2862e80ae0bfbd1f`, `db18772fff8e2c62`, `756fa3f4e4b4e935`, `9c6637ef8c1f1d96`): eliminated `s2/s3 <-> v90` round-trips and redirected the two uniform `buffer_load_format_xyz` volume colors (`v[94:99]`) to unused `v[128:133]` (`max_v=127`), removing all 6 `v_readfirstlane_b32 s41..s46` transfers and multiplying directly from `v[128:133]` -> all 8 unpin to `WaveSize=NONE`, `0` barriers.
    2. **`34fb51b8a0312e82`** (`0.58 ms/frame`, native `Wave32`, `numthreads(8,4,1)`): replaced `0x1050..0x1074` (`v_readfirstlane_b32 s3, v26` infinity-sign normalization) with equivalent vector ops using unused `v64` (`max_v=62`), sank the single joined `image_store` (`s[8:15]`, overwritten at `0x12e8`) into both arms of the uniform `s51 == 0` branch (`0x1204` / `0x1294..0x12cc`) to eliminate the sole descriptor phi forcing `split_join` widening of `0x007c`/`0x01ac`/`0x0244` into `st.wide`, and folded constant `R9G9B9E5(0,0,0)` at `0x1780..0x17e0` to `s_mov_b32 s0, 0` -> unpins to `WaveSize=NONE`, `0` barriers, `0` wave ops (DXIL `32,352 -> 30,756 B`).
  - **Not safely unpinnable via `code.rs` (kept pinned):** 8× `336–372 KB` RT/lighting giants (`a5dcdb5a`, `46539424`, `2fe07814`, `3b9d6c2d`, `8c9910d1`, `9d4962b0`, `0926a680`, `ebd66fe3` — `image_sample` implicit 2×2 quad derivatives + dynamic `v_readlane_b32` + 7–10 `s_or_saveexec` sections), 3× `89 KB` trio (`8b566eec`, `d3a9cedc`, `0b07d50b` — genuine per-lane `buffer_load_dword` -> `v_readfirstlane_b32` + wave-wide skips), `cabb87599722e59a` (`ds_swizzle` + `image_sample`), and `a3d1a26ad0c8c2cd` (`WaveActiveMin`/`Max` + LDS).
- **Verification:**
  - `cargo build --release --locked -p larp` clean; `larp-shader` `34 passed; 0 failed` (`--skip ::gpu::`); `larp-gpu` `404 passed; 0 failed` (`--test-threads=1`).
  - Offline DXIL 1.9 + live Arc A580 pipeline validation on all 9 containers: `9 emitted, 9 validated, 9 pipelines`, `refused=0`, all 9 verified `WaveSize=NONE` and `0` barriers via `dxc -dumpbin`.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **exact `9` compute pipelines compiled (`5+2+2+0`), `2,670` compute cached, `0` graphics blobs invalidated**, `unwritten_blobs=0`, `11.7 s`, `exit=0`.

---

## Phase 2N (2026-12-09) — Screen-Space Ambient Lighting Stand-In (`ambient.rs`) for `--no-rt` (`Cache: NONE`)

- **Motivation (`080126.log` + `073000.log`):**
  - Live non-`--profile` run `080126.log` (after Phases 2L+2M) reached **`16.0 FPS`** (~32 FPS with XeSS-FG 2x) in the first third of gameplay, but over a 12-minute session `DXGI Dedicated` grew to **`7,985 -> 8,971 / 7,308 MiB` (`122.8%`)** (`no_pool` `2.23 -> 3.53 GiB` + `336–443 MiB` RT pool + `512 MiB` positions pool), dragging FPS down `16.0 -> 13.8 -> 12.8` with `600 ms` WDDM eviction spikes.
  - Meanwhile, RT passes in `073000.log` cost `1.2–1.9 ms` for BVH builds + `3–5 ms` across `RayQuery` tracers + `7.6–13.6 ms` in top-32 RT shading/resolve passes alone (`10× CS_RaytracingResolve_*` 350 KB `WaveSize=32` shaders + `CS_Primary_Shade` + `CS_IrradianceCache_IntegrateIrradianceSH` + `CS_ScreenProbes_TemporalResolve`), ~`12–20 ms/frame` total plus `~1.2–2.0 GiB` VRAM.
- **Changes (`Cache: NONE`, 0 PSO invalidations, merge-safe):**
  - Added isolated [`crates/larp-gpu/src/ambient.rs`](../crates/larp-gpu/src/ambient.rs) ported from `Darner`'s screen-space indirect-light stand-in and adapted to `larp-gpu`'s D3D12 Enhanced Barriers (`ID3D12GraphicsCommandList7::Barrier` global UAV sync) and `Pool::Bind` UAV buffers:
    - Samples `CS_CacheScreenSpaceRadiance` into `64×36` cells, gathers directional 1st-order SH at `160×90` points, and upsamples with depth-bilateral filtering + SSAO crease shading into `CS_ScreenProbes_TemporalResolve` (`LARP_AMBIENT=0.8`, `LARP_AMBIENT_HOLD=0.35`, `LARP_AMBIENT_ONCE=1`, `LARP_AMBIENT_CHROMA_SCRUB=1`).
    - Caps volumetric haze in `CS_AccumulateLocalLightInscatteringVolume` (`LARP_AMBIENT_AIR=1.5`, `LARP_AMBIENT_AIR_ROOM=1`) and transparent volume in `CS_SpatialFilterAlpha` (`LARP_AMBIENT_ALPHA=1`).
    - Replaces missed sky-cube reflections after `CS_RayMiss_*` (`LARP_AMBIENT_SPECULAR=0.8,0.15`, `LARP_AMBIENT_SPECULAR_FILL=1`) while preserving SSR hits and skipping opaque `CS_RayMiss` when specular stand-in is off (`LARP_RAYMISS_KEEP`).
  - Added minimal hooks in [`crates/larp-gpu/src/lib.rs`](../crates/larp-gpu/src/lib.rs), [`crates/larp-gpu/src/rt.rs`](../crates/larp-gpu/src/rt.rs) (`rt::active()`), [`crates/larp-gpu/src/pipeline.rs`](../crates/larp-gpu/src/pipeline.rs) (`Shader::ambient`), [`crates/larp-gpu/src/pipeline/make.rs`](../crates/larp-gpu/src/pipeline/make.rs), and [`crates/larp-gpu/src/draw.rs`](../crates/larp-gpu/src/draw.rs) (resolving descriptors directly from `larp-gpu`'s `Built` table lists with dynamic-slot fallback and `barriers::bracket` for fallback table-0 depth).
  - Updated `--no-rt` in [`launch_larp_arc_a580.cmd`](../launch_larp_arc_a580.cmd) to enable the full `LARP_AMBIENT*` preset alongside `LARP_RT=0` (normal RT ON launch remains completely unchanged).
  - Fixed daytime black-cloud / sun-glint cutout bug in [`crates/larp-gpu/src/xess/sanitize.rs`](../crates/larp-gpu/src/xess/sanitize.rs) (introduced in `72d2402`): previously, any contiguous multi-pixel finite HDR region exceeding `1024.0` (or warm sunlight hitting `mx > cap && mx > mn * 8 + 16`) saw `cnt == 0` non-bad neighbors and fell back to `0.0` (solid black cutout over daytime sunlit clouds and water sun reflections). Separated `is_nonfinite_rgb` from `is_firefly_rgb`, restricting neighbor replacement to isolated fireflies (`cnt >= 3`) while hue-preservingly clamping contiguous finite HDR regions to `hdr_cap`.
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`408 passed; 0 failed`** (including 4 new `ambient::tests` compiling all 9 HLSL compute passes via FXC `cs_5_1`).
  - `cargo build --release --locked -p larp`: clean, 0 warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `0` graphics blobs invalidated**, `unwritten_blobs=0`, `8.6 s`, `exit=0`.

---

## Phase 2O (2026-12-09) — Night Ambient Floor, 8 GB Streaming/Visual Fixes (`#2411`, `#764`, `#2259`), Zero-Copy HDR AMD RCAS/CAS & XeSS Auto MIP Bias (`#2018`) (`Cache: NONE`)

- **Motivation:** First live `--no-rt` gameplay run delivered a huge FPS uplift and exited WDDM VRAM spill completely, but nighttime scenes were nearly pitch-black under `LARP_AMBIENT=0.8` because screen-space `found` had no dark-scene baseline. Meanwhile, our audit of `skuza-oss/vodka` (`v0.4.5`, `81effbd`) identified high-value 8 GB streaming, visual, and upscaling fixes that touch zero shader blobs (`Cache: NONE`).
- **Changes (`25989b0`, `Cache: NONE`, 0 PSO invalidations):**
  - **Night ambient floor (`LARP_AMBIENT_FLOOR`):** Added `floor_level` (`WORDS = 15`) to [`crates/larp-gpu/src/ambient.rs`](../crates/larp-gpu/src/ambient.rs), applying a subtle SSAO-modulated moonlit baseline `float3(0.76, 0.86, 1.0) * (floor_level * open)` via `max` in `raise()` and `max(cap, air * floor_level)` in `clear_air()`. Bright daytime scenes are 100% untouched while night retains grounded contact shadows and readable geometry. Enabled `LARP_AMBIENT_FLOOR=0.045` under `--no-rt` in [`launch_larp_arc_a580.cmd`](../launch_larp_arc_a580.cmd).
  - **8 GB streaming pool starvation fix (`#2411`):** Updated [`crates/larp-gpu/src/pager.rs`](../crates/larp-gpu/src/pager.rs) (`auto_category_target`, `lower_categories`, `scale_categories`, `alloc_map_locked`) so 8 GB cards keep the title's native total pool (`3977 MiB`) for required phone/map/UI loads while scaling category budgets proportionally and reserving only block chunks up front so small chunks reuse existing small pages.
  - **Black close-up terrain & streamed mip clamping (`#764` + MiniXS `#469/#471`):** Ported `LARP_FILLED_LEVELS` (default on) into [`crates/larp-gpu/src/texevents.rs`](../crates/larp-gpu/src/texevents.rs), [`crates/larp-gpu/src/texlevels.rs`](../crates/larp-gpu/src/texlevels.rs), [`crates/larp-gpu/src/texture.rs`](../crates/larp-gpu/src/texture.rs), [`crates/larp-gpu/src/host.rs`](../crates/larp-gpu/src/host.rs), and `with_host_or_pending` in [`crates/larp-gpu/src/descriptor.rs`](../crates/larp-gpu/src/descriptor.rs) so placed textures with unloaded fine mips clamp to the first filled mip and re-read/remake views automatically once finer pages commit.
  - **Title-managed readback Enhanced Barrier bracketing (`#2259`):** Added `HostTexture::layout_of`, `HostList::layout_of_now`, `barriers::subresource_in_range`/`resolve_subresource_layout`, and `COPY_SOURCE` layout bracketing in [`crates/larp-gpu/src/list.rs`](../crates/larp-gpu/src/list.rs) (`copy_into_block`) to prevent stale/black CCS readbacks (e.g., phone photos).
  - **Zero-copy HDR-safe AMD RCAS/CAS + XeSS/DLSS Auto MIP Bias (`#2018`):** Replaced NIS + full-frame copy in [`crates/larp-gpu/src/sharpen.rs`](../crates/larp-gpu/src/sharpen.rs) with zero-copy perceptual-Reinhard HDR AMD RCAS (default, `0.2`) / CAS (`LARP_SHARPENER=cas`) wired directly into both [`crates/larp-gpu/src/xess/sr.rs`](../crates/larp-gpu/src/xess/sr.rs) (before `restore_moved`) and [`crates/larp-gpu/src/dlss.rs`](../crates/larp-gpu/src/dlss.rs). Added [`crates/larp-gpu/src/mip_bias.rs`](../crates/larp-gpu/src/mip_bias.rs) (`LARP_MIP_BIAS=auto-soft` in `launch_larp_arc_a580.cmd` = Intel XeSS `log2(render/display)` formula) wired into `descriptor/host.rs` and `dlss.rs`.
- **Verification:** `larp-gpu` `414 passed; 0 failed` (`--test-threads=1`); release build clean (`0` warnings).

---

## Phase 2P (2026-12-09) — `--no-rt` CPU Hot-Path, Streaming, Audio Crackling Cure & Pacing (`Cache: NONE`)

- **Motivation:** With `--no-rt` lifting the GPU bottleneck on Arc A580 8 GB, CPU frame preparation, open-world texture decompression/detiling, XMA/Opus audio scheduling, and `LARP_PIPELINE_WAIT_MS=16` culling-chain flicker become the primary frame-time and smoothness limiters.
- **Changes (`Cache: NONE`, 0 PSO invalidations):**
  - **AVX2 BCPack texture decompression:** Ported runtime-dispatched AVX2 BCPack decoder + unit tests into [`crates/larp-formats/src/bcpack.rs`](../crates/larp-formats/src/bcpack.rs) and [`crates/larp-formats/src/bcpack/tests.rs`](../crates/larp-formats/src/bcpack/tests.rs).
  - **Audio crackling cure + 2-worker XMA + MXCSR FTZ/DAZ:** Ported `THREAD_PRIORITY_TIME_CRITICAL` + MMCSS `"Pro Audio"`, 2 partitioned XMA workers (`#2458`), 60 ms decode-ahead (`LARP_AUDIO_BUFFER_MS`) with non-blocking `try_lock` ring refill on `advance_read` (without premature EOF flush while buffered PCM remains), Opus decoder reuse pool in [`crates/larp-hle/src/modules/apu.rs`](../crates/larp-hle/src/modules/apu.rs), and MXCSR FTZ+DAZ (`0x8040`) on title and XMA threads in [`crates/larp-hle/src/modules/placement.rs`](../crates/larp-hle/src/modules/placement.rs) and [`crates/larp-hle/src/modules/audio.rs`](../crates/larp-hle/src/modules/audio.rs).
  - **Deferred loaded-texture detile worker:** Offloaded loaded texture detiling in [`crates/larp-gpu/src/mips.rs`](../crates/larp-gpu/src/mips.rs) onto a dedicated `larp-detile` worker thread with RAM-bounded snapshots (`min(avail_ram / 8, 256 MiB)`) and `Landing` condvar synchronization for `level_image()`.
  - **GPU wait watchdog (`cardwait.rs`) & culling-chain sync (`cullfirst.rs`):** Added [`crates/larp-gpu/src/host/cardwait.rs`](../crates/larp-gpu/src/host/cardwait.rs) (1 s slice `GetDeviceRemovedReason()` polling + 30 s bound) in [`crates/larp-gpu/src/host.rs`](../crates/larp-gpu/src/host.rs) and [`crates/larp-gpu/src/cullfirst.rs`](../crates/larp-gpu/src/cullfirst.rs) wired into `pipeline.rs` / `pipeline/make.rs` so depth-pyramid/HiZ/`BatchCull`/`CS_Visibility`/`CullMaskPass` pipelines always compile synchronously (preventing object/tree flicker under `LARP_PIPELINE_WAIT_MS=16`). Preserved our newer upstream non-blocking `retire_release` + `larp-reaper` and `queue::RECHECK`.
  - **Lock-free recording & sharded hot maps:** Ported 64-way sharded `TRACK`/`SHADOW_VIEWS` + TLS direct-mapped caches in [`apps/larp/src/subrender.rs`](../apps/larp/src/subrender.rs), replaced per-draw `QueryInterface` (`list.cast::<ID3D12GraphicsCommandList6>()`) with cached `list.list7.DispatchMesh` and TLS-gated `NAMED` in [`crates/larp-gpu/src/draw.rs`](../crates/larp-gpu/src/draw.rs), and TLS-gated `SEEN` in [`crates/larp-gpu/src/list.rs`](../crates/larp-gpu/src/list.rs).
  - **Alt-Tab EcoQoS power-throttling opt-out:** Added `PROCESS_POWER_THROTTLING_EXECUTION_SPEED` opt-out in [`crates/larp-hle/src/runtime.rs`](../crates/larp-hle/src/runtime.rs) (separate call for Win10 compatibility) and `disable_worker_power_throttling()` on pipeline worker threads in [`crates/larp-gpu/src/pipeline/make.rs`](../crates/larp-gpu/src/pipeline/make.rs).
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`415 passed; 0 failed`**
  - `cargo test --locked -p larp-formats --lib`: **`53 passed; 0 failed`**
  - `cargo test --locked -p larp-hle --lib`: **`261 passed; 0 failed`**
  - `cargo test --locked -p larp --bin larp`: **`60 passed; 0 failed`**
  - `cargo build --release --locked -p larp`: clean, 0 warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `0` graphics blobs invalidated**, `unwritten_blobs=0`, `exit=0`.

---

## Phase 2Q (2026-12-09) — Selective Empty-TLAS for `--no-rt` Car Headlights & 3D Hemisphere Night Shading (`Cache: NONE`)

- **Motivation:** Live `--no-rt` testing (`larp_arc_a580_20261209_091613.log`) confirmed `21.2–24.4 FPS` (`FG 42–49`, `3.4–6.9 ms` CPU, `7.15–7.21 / 7.30 GiB` VRAM, zero spill), but revealed two night-time visual regressions:
  1. **Missing car headlights / RT-shadowed local lights:** Because `LARP_RT=0` dropped all RT dispatches including `CS_TraceShadowRays_*`, the local-light shadow visibility atlas remained cleared (`0` = fully shadowed).
  2. **Flat night lighting & flat reflections:** Isotropic `LARP_AMBIENT_FLOOR=0.045` washed out shadows under night auto-exposure (+5 EV), `clear_air` clamped night volumetric headlight cones to `air * floor_level`, and `LARP_AMBIENT_SPECULAR_FILL=1` bypassed depth lookup so directional `reflect_light` ran `0` times.
- **Changes (`Cache: NONE`, 0 PSO invalidations):**
  - **Selective empty-TLAS local-light shadow mode ([`crates/larp-gpu/src/rt.rs`](../crates/larp-gpu/src/rt.rs)):** Upgraded `LARP_RT=0`/`off`/`false` to `Mode::EmptyShadows` (keeping `LARP_RT=drop` for full drop): builds only a single 256-byte `make_empty()` TLAS on DXR Tier 1.1+ (0 BVH builds, 0 positions pool, `rt::active() == false`, `rt::pool() == None`) and lets only the 9 local-light shadow shaders (`CS_TraceShadowRays_{Full,Half,Quarter,Eighth,FullAdaptive,Checkerboard,Fullres}`, `RTDistantLODLightShadow`, `LaserLightShadowRaytracing`) trace against it so shadow rays miss (`1.0` = lit, restoring car headlights & local lights) while heavy GI/reflection/sun RT shaders stay dropped. Added `empty_shadow_mode_parsing_and_shader_allowlist` unit test.
  - **Hemisphere moonlit night floor + night volumetric cones ([`crates/larp-gpu/src/ambient.rs`](../crates/larp-gpu/src/ambient.rs)):** Replaced the flat isotropic night floor in `raise()` with a smoothstepped view-space normal hemisphere gradient (`lerp(float3(0.14, 0.14, 0.16), float3(0.74, 0.84, 1.0), ...)`) modulated by squared SSAO (`open * open`) for 3D surface shading and deep under-vehicle contact shadows; raised the night `clear_air()` cap floor (`air * max(floor_level * 8.0, 0.25)`) so headlight and streetlamp volumetric beams remain visible at night.
  - **Directional specular reflections & calibrated night floor ([`launch_larp_arc_a580.cmd`](../launch_larp_arc_a580.cmd)):** Updated `--no-rt` defaults to `LARP_AMBIENT_FLOOR=0.016`, replaced `LARP_AMBIENT_SPECULAR_FILL=1` with `LARP_AMBIENT_SPECULAR_BOUND=1` + `LARP_RAYMISS_ESTIMATED=1` so normal-based directional `reflect_light` runs whenever scene depth is present.
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`416 passed; 0 failed`** (all 9 `ambient.rs` HLSL passes + `empty_shadow_mode_parsing_and_shader_allowlist`).
  - `cargo build --release --locked -p larp`: clean, 0 warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `0` graphics blobs invalidated**, `unwritten_blobs=0`, `8.7 s`, `exit=0`.

---

## Phase 2R (2026-12-09) — `--no-rt` Daytime Car & Water Reflection Fixes + Trimmed Hardware `--lite-rt` (`LARP_RT=gi`) (`Cache: NONE`)

- **Motivation:** Live testing of Phase 2Q (`larp_arc_a580_20261209_093823.log`, `18–23.8 FPS`, rock-solid `0.9 ms` frame-to-frame delta, `0 MiB` RT VRAM) confirmed restored car headlights and directional specular reflections (`389` directional/10s), but surfaced two daytime visual artifacts plus interest in a trimmed hardware RT mode:
  1. **Dark backlit cars in daytime:** `LARP_AMBIENT_ONCE=1` multiplied shadow-region radiance samples by `was / now = 0` under `LARP_RT=0` (starving indirect light compared to `klbf-lab-main`), and aggressive negative-dot clamps (`0.2×` in `raise`, `0.1×` in `reflect_light`) crushed backlit car paint toward black.
  2. **Frozen/stuck reflection on water:** `draw.rs` skipped `Role::Miss` on water (`116 water/alpha` skipped in 10 s), leaving the dropped `RaytraceVBuffer` water reflection buffer stuck on a stale frame.
- **Changes (`Cache: NONE`, 0 PSO invalidations):**
  - **Trimmed Hardware RT `Mode::LiteGi` (`LARP_RT=gi` / `--lite-rt`) + `PREFER_FAST_TRACE` ([`crates/larp-gpu/src/rt.rs`](../crates/larp-gpu/src/rt.rs)):**
    - Runs real hardware BVH tracing for **GI** (`ScreenProbes_TraceRays_*`, `IrradianceCache_*`, `GatherVBuffer*`, `DeferredGather_*`) and **local-light shadows** (`CS_TraceShadowRays_*`, `RTDistantLODLightShadow`, `LaserLightShadowRaytracing`), while dropping the 7 heavy RT reflection shaders (`RaytraceVBuffer_*`, `PPR_Raytrace`) and 20 directional sun/distant RT shadow shaders (`RTShadowTrace32*`, `CS_RTDistantShadowTrace*`, `CS_RaytraceShadows_*`, keeping raster CSM sun shadows).
    - Skips all BLAS triangle-position copy allocations and `TRIANGLES` compute dispatches in `Mode::LiteGi` and shrinks the sparse positions pool default from `512 MiB` to `16 MiB` (TLAS instance arrays only, `~1 MiB` mapped), eliminating ~250–512 MiB of RT VRAM.
    - Ported `fast_trace_flags()` (`PREFER_FAST_TRACE` on static BLAS + TLAS, `LARP_RT_FAST_TRACE=0` disables) for faster Intel Xe-HPG ray traversal.
    - Added `rt::reflections_active()` so `ambient::Role::Miss` + `Role::Radiance` still provide live car/water reflections under `Mode::LiteGi` while real RT GI runs untouched.
  - **Daytime car shading & live water reflections ([`crates/larp-gpu/src/ambient.rs`](../crates/larp-gpu/src/ambient.rs), [`crates/larp-gpu/src/draw.rs`](../crates/larp-gpu/src/draw.rs)):**
    - Raised backlit lower clamps (`0.2→0.45` + sky-hemisphere diffuse fill in `raise`; `0.1→0.35` + sky-dome reflection fill for `ray.y > 0` in `reflect_light`) while keeping night unwashed.
    - Enabled `Role::Miss` on the water layer (`layer >= 2`, supporting `R11G11B10_FLOAT` and `R16G16B16A16_FLOAT`) with `Views::overwrite = true` (`sky = 0.0`) so stale water reflection textures are 100% overwritten with live dynamic sky/horizon reflections every frame.
  - **Launcher presets ([`launch_larp_arc_a580.cmd`](../launch_larp_arc_a580.cmd), [`launch_larp_arc_a580_lite_rt.cmd`](../launch_larp_arc_a580_lite_rt.cmd)):** Removed `LARP_AMBIENT_ONCE=1` from `--no-rt` (matching `klbf-lab-main` daytime brightness), added `--lite-rt` (`LARP_RT=gi`, `LARP_RT_FAST_TRACE=1`, live specular/water reflections), and created `launch_larp_arc_a580_lite_rt.cmd`.
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`416 passed; 0 failed`** (all 9 `ambient.rs` HLSL passes + `LiteGi` allowlist & `runs_with_refl` tests).
  - `cargo build --release --locked -p larp`: clean, 0 warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `0` graphics blobs invalidated**, `unwritten_blobs=0`, `exit=0`.

---

## Phase 2S (2026-12-09) — LiteGi 8 GB BVH VRAM Reserve (`pager.rs`) & 7 `Wave=NONE` Non-RT Compute Shader Replacements (`Cache: PARTIAL`)

- **Motivation:** Live A/B log comparison between `--lite-rt` (`100553.log`, `16.0 FPS` med, `5.8–30.0 FPS`, `max_ms 100.9 ms`, `7546/7939 MiB` DXGI Dedicated vs `7292 MiB` budget, `RT pool 121–309 MiB`) and `--no-rt` (`101136.log`, `20.6 FPS` med, `12.0–27.0 FPS`, `max_ms 64.2 ms`, `6871/7090 MiB` under budget, `RT pool 0 MiB`) showed that `--lite-rt` matches full-RT visual fidelity (real GI + local shadows + live directional water/car reflections `535/10s`, `0 skipped`) while its only pacing dips came from ~300 MiB of BVH memory pushing DXGI slightly over 7.3 GiB when `--stream-budget` was set to `3000 MB`.
- **Changes (`Cache: PARTIAL` — 7 compute blobs only, `0` graphics PSOs invalidated):**
  - **LiteGi 8 GB BVH VRAM reserve ([`crates/larp-gpu/src/rt.rs`](../crates/larp-gpu/src/rt.rs), [`crates/larp-gpu/src/pager.rs`](../crates/larp-gpu/src/pager.rs)):** Added `rt::is_lite_gi()` and `pager::auto_category_target_for_mode()` subtracting `512 MiB` (`LITE_GI_SMALL_CARD_RESERVE`, floored at `1800 MiB`, `<10 GiB` adapters only) from the streamed category target under `LARP_RT=gi` (e.g., `3000 -> 2488 MB`) while keeping the native `3977 MB` total pool intact for phone/map/UI. Leaves `--no-rt`, full RT, and `>=10 GiB` GPUs unchanged. Added unit tests covering `<10 GiB` reserve, floor clamping, and `>=10 GiB` passthrough.
  - **7 `Wave=NONE` non-RT compute replacements ported from `skuza-oss/vodka` and adapted for Intel Arc A580 ([`shaders/replace/`](../shaders/replace/)):** Adapted all 6 NVIDIA `[WaveSize(32)]` shaders to wave-size-agnostic `Wave=NONE` (preventing SIMD32 GRF spill into 8 MB L2) and `#include "view_heap_layout.hlsli"` (1M + 2M descriptor heap compatibility), plus `b1317a69b11072be` (already `Wave=NONE`):
    - `f0c91b4d2578f5bf.compute.hlsl` (`CS_GenerateMaterialMasks`, `24,304 B` DXIL, 4-lane quad `WaveReadLaneAt(v, lane ^ 1/2)` valid across SIMD8/16/32)
    - `940c2635dc1312f4.compute.hlsl` (Screen-Space Radiance Probe GI — SSS/translucent, `20,724 B` DXIL)
    - `2dc364df5d3278b8.compute.hlsl` (Screen-Space Radiance Probe GI sampling, `18,324 B` DXIL)
    - `34fb51b8a0312e82.compute.hlsl` (Temporal GI reprojection & accumulation, `15,244 B` DXIL)
    - `0908c3a85098c08c.compute.hlsl` (`CS_CloudDensityField`, `5,776 B` DXIL, 4–6× fewer cloud texture samples)
    - `b1317a69b11072be.compute.hlsl` (256-bucket 8-bit MSB radix histogram + prefix sum + scatter, `3,500 B` DXIL, 4 TGSM barriers)
    - `a25ed0e3d4d521ba.compute.hlsl` (`CS_ProjectionIteration` 3D Poisson Jacobi, `3,400 B` DXIL, 1 TGSM barrier + native `isnan`)
- **Verification:**
  - `dxc.exe -dumpbin` on all 7 `target/shader-replace/*.compute.dxil`: confirmed **`Wave=NONE`** on all 7.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`usable=103`, `refused=0`**, **`compiled 7, cached 2,672, unwritten_blobs 0` (`8.7 s`, `exit=0`)** — all 7 replaced and compiled into live Arc A580 IGC pipeline blobs with `0` graphics PSOs invalidated.
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`416 passed; 0 failed`**.
  - `cargo build --release --locked -p larp`: clean, 0 warnings.
  - **Live Phase 2S telemetry (`larp_arc_a580_20261209_103414.log`, `--lite-rt`):** Confirmed zero WDDM Shared VRAM spill (`468–522 MiB`), `0` warnings/errors, `+30%` FPS on light scenes (`17.6 -> 22.9 FPS`, min `5.8 -> 14.3`), `+20%` on medium scenes (`15.6 -> 18.7 FPS`, min `9.5 -> 16.2`), and p99 `-25 ms` (`97.7 -> 72.7 ms`).

---

## Phase 2T (2026-12-09) — Upstream `release/arc-v1.3.1` (`b9256fb`) `Cache: NONE` Stability, I/O, Audio & Intel Arc Parity Pack

- **Motivation:** Selective audit of upstream `larpcity/larp@release/arc-v1.3.1` (`b9256fb`) identified 28 high-value `Cache: NONE` fixes and optimizations across Intel Arc Windows stability, NVMe DirectStorage throughput, descriptor/barrier/pipeline validation, and audio while intentionally excluding Battlemage-only `LARP_COMMAND_MEMORY=keep` (unbounded RAM leak), `df50774` (Wave32 re-pinning), and Arc A-series startup refusal (`4d82d91`).
- **Changes (`Cache: NONE`, `0` shader or PSO cache invalidations):**
  - **Intel Arc Windows stability & diagnostics (`crates/larp-gpu/`):**
    - `host.rs`: Added `host::is_intel()` (native Windows `0x8086`) and `host::is_intel_vendor()` (any `0x8086`), plus Windows UMD driver package version logging (`driver_version_text`, `1eb440c`).
    - `pipeline/host.rs` (`accb28b`): Neutralize no-op color blend on masked non-integer RTs on Intel Windows to prevent IGC blend-state miscompilation.
    - `barriers.rs` + `draw.rs` (`cbbd4f1`, `8c87086`, `365b248`): Added `LARP_EXPOSURE_WAIT` (`EXPOSURE_FLUSH` + `EXPOSURE_WAIT` before auto-exposure histogram/metering dispatches `214cae4f6e1ef745` & `e622b718b6d9b057`) preventing white-screen exposure runaway on Intel Arc, plus enhanced barrier `SYNC_NONE`/`SYNC_ALL` scope normalization (`#2389`).
    - `rt.rs` + `descriptor.rs` (`f9bbabc`): Made `make_empty()` TLAS + scratch committed with UAV barrier + `list.keep(&structure)` + `settle_for_fence()` on Intel Windows, and deferred `HostHeap` drop via `host::retire()` on Intel Windows.
    - `mesh_rest.rs` + `host.rs` + `draw.rs` + `list.rs` (`f94dd2f`): Upgraded local `rest_mesh` to upstream `crate::mesh_rest` (resets `host_roots[0]`, tracks per-list `mesh_rests` + per-frame telemetry line, and covers all barriers, copies, clears, resolves, heap switches, `bound_split`, `twin_out`, and `with_recording`).
    - `pipeline/make.rs` (`0429605` retire-only hunk, `659555b`, `2a5bc74`): Retire unused pipelines via `host::retire()` on Intel Windows (without leaking command memory), deduplicate concurrent shader compiles across pipeline workers (`Queue::pop_graphics`, `#4434`), and add SEH `AddVectoredExceptionHandler` compiler crash guard + `warm-bad.txt` quarantine (`#208`) while preserving `disable_worker_power_throttling` and worker priority boosting.
  - **GPU correctness, memory & performance (`crates/larp-gpu/`, `crates/larp-pipeline/`):**
    - `descriptor/stage.rs` + `host.rs` (`e33e369`, `#3986`): Incremental descriptor-stage sweep outside submit lock.
    - `fence.rs` + `host.rs` + `queue.rs` (`6e1c82a`, `#3033`): Retain COM `FenceRef` across waits.
    - `descriptor/host.rs` (`c5afd02`, `4c16968`, `83e3cf9`): Null stale sampler records (`#3196`), quiet zero-element buffer views (`#2493`), and cached `CheckFeatureSupport` typed buffer SRV/UAV format validation (`#4179`).
    - `resource.rs` (`d165fd6`, `#1825`): 64-byte `ResourceDesc1` ABI, `allocation_info2` stride, and `SAMPLERS_UNBOUNDED` clamp.
    - `bvh.rs` (`e94d3ce`, `#2282`): Scan all packed index block records.
    - `copyback/readbacks.rs` (`590f3e7`, `#1774`): Fix seqlock ordering & stale-hash race.
    - `draw.rs` (`f243a15`, `cc28bd6`, `68017d4`, `bcbba29`): Guard `State::rectangles` scratch overflow & u64 `vertices_fit` wrap, and validate `State::stand` `names_the_same` + `sized_for` bounds (`#3844`).
    - `copyheaps.rs` + `cardmem.rs` + `ownedslab.rs` + `regions.rs` + `shadow.rs` (`ea37180`, `c4efb70`, `824bef8`): 256 KiB small-copy heap packing (`LARP_PACK_COPIES=0|1`, overflow-safe `Cutter`) and `LARP_OWNED_SLAB=0` A/B valve.
    - `crates/larp-pipeline/src/cache.rs` (`29ca96b`, `1cfbb4d`): Retry stale `.tmp` (`#2161`) and regression test for concurrent publisher rename hits (`#2219`).
  - **Storage & Audio (`crates/larp-hle/`, `crates/larp-formats/`, `crates/larp-game/`, `apps/larp/`):**
    - `dstorage.rs` (`447b9cb`, `f9ca48b`, `#3951`): 4× faster NVMe DirectStorage via per-worker `ReOpenFile` handles + retain pending command capacity.
    - `xma.rs` (`4869b47`, `#2428`), `dsp.rs` (`355755b`, `#2023`), `spatial_fallback.rs` (`fd0e1aa`, `#3179`): Stop XMA `next_frame` scan on `0x7fff`, add `LARP_DSP_REVERB` bypass, and add COM spatial audio fallback.
    - `shader_replace.rs` (`072fb47`, `#3238`): Avoid initializing D3D12 device during shader replace lookup.
- **Verification:**
  - `cargo test --locked -p larp-pipeline -p larp-formats -p larp-hle --lib -q`: **`333 passed; 0 failed`** (`54 + 274 + 5`).
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1 -q`: **`462 passed; 0 failed`** (up from 416; all new barrier, draw, host, copyheaps, descriptor, pipeline, readbacks tests green).
  - `cargo build --release --locked -p larp`: clean, `0` warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `unwritten_blobs 0`, `8.8 s`, `exit=0`** (100% `Cache: NONE` verified on live Arc A580).

---

## Phase 2U (2026-12-09) — 14 `Wave=NONE` VODKA Graphics Shaders & `b69ac24` Intel `LARP_COMMITTED_GUARD` RT Branch Guards (`Cache: PARTIAL`)

- **Motivation:** Phase 2S live telemetry (`103414.log`, `15.7–22.9 FPS`) showed heavy scenes (`6.5k+ draws/frame`) were raster/mesh-bound, while upstream `release/arc-v1.3.1` (`b69ac24`) proved Intel Windows D3D12 drivers require `[branch] if (hit)` around inline ray-query `Committed*()` getters to avoid `0x887A0006` device hangs in RT dispatches.
- **Changes (`Cache: PARTIAL` — `0` changes to `crates/larp-shader/`, `0` full-cache invalidations):**
  - **14 standalone `Wave=NONE` graphics shader replacements ported from `skuza-oss/vodka` ([`shaders/replace/`](../shaders/replace/)):** Adapted all 14 shaders + 3 shared headers (`foliage_mesh_common.hlsli`, `ped_mesh_common.hlsli`, `prop_foliage_gbuffer.hlsli`) to `#include "view_heap_layout.hlsli"` (`TITLE_LIMIT`, `HEAP_VIEW_SLOT`, `NULL_SLOT`) for both 1M and 2M descriptor heaps with zero `[WaveSize(32)]` pinning:
    - World PBR pair: `b7a81f5b96f4ca93.mesh.hlsl` (`9,412 B`), `43e24028d4a1faef.pixel.hlsl` (`13,144 B`)
    - Terrain: `43fc2af1f70920f1.pixel.hlsl` (`7,856 B`)
    - Foliage & ground cover: `a6a6702e5c2a8ba9.mesh.hlsl` (`24,500 B`), `adc5c689b0552cc2.mesh.hlsl` (`32,732 B`), `89a622617919c92a.mesh.hlsl` (`37,456 B`), `64ea0f3428db6a24.pixel.hlsl` (`11,980 B`), `6539386abadf88c7.pixel.hlsl` (`11,984 B`)
    - Peds & hair: `5bd95fdec765c0d6.mesh.hlsl` (`17,216 B`), `f841ad74ec6e7367.mesh.hlsl` (`16,952 B`), `2d0cace65bc05bb2.pixel.hlsl` (`3,576 B`, **Intel Arc A580 fix:** stripped unused `SV_Barycentrics` input semantic from `PSIn`, eliminating `0x80070057` `CreatePipelineState` refusals on Xe-HPG without hardware barycentrics)
    - Post-process & DoF: `7c649c422f6208e4.pixel.hlsl` (`16,944 B`, replaces legacy 67 KB file), `456f02b52910aabc.pixel.hlsl` (`6,804 B`), `e732a8b4bea4c0dd.vertex.hlsl` (`3,068 B`)
  - **Intel `LARP_COMMITTED_GUARD` RT compute branch guards ([`apps/larp/build.rs`](../apps/larp/build.rs), [`crates/larp-gpu/src/shader_replace.rs`](../crates/larp-gpu/src/shader_replace.rs), [`shaders/replace/`](../shaders/replace/)):**
    - Ported `b69ac24` `#ifdef LARP_COMMITTED_GUARD` `[branch] if (hit)` guards into all 17 RT `.compute.hlsl` replacements + `trace_shadow_rays.hlsli` (22 total guarded compute shaders), preserving our local `GroupMemoryBarrier()` guards in `559d9f0184e15fe3.compute.hlsl`.
    - Updated `apps/larp/build.rs` to compile the 22 guarded shaders into `target/shader-replace/intel/` and `intel/heap-2097152/` with `-DLARP_COMMITTED_GUARD` (keeping non-Intel base builds byte-identical) and updated `shader_replace.rs` (`File::intel`, `folder_identity`, `committed_guard()` defaulting to `host::is_intel()` / `LARP_HOST_INTEL=1`, overridable via `LARP_COMMITTED_GUARD=0|1`) with unit test `committed_guard_defaults_to_intel_and_honors_override`.
- **Verification:**
  - `dxc.exe -dumpbin` across all 14 VODKA graphics `.dxil` (1M + 2M): confirmed **`Wave=NONE`** on 14/14; verified all **22/22** `intel/` + `intel/heap-2097152/` `.dxil` builds differ from base.
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1 -q`: **`463 passed; 0 failed`**.
  - `cargo build --release --locked -p larp`: clean, `0` warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`usable=116, refused=0`**, **`compiled 22, cached 2,657, unwritten_blobs 0` (`23 s`, `exit=0`)** — exact 22 `intel/` guarded RT compute blobs warmed with zero unrelated cache invalidation.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-fast`: all **14/14** VODKA graphics shaders live-replaced and compiled on Arc A580 (`driver=32.0.101.9175`, `compiled 33`, `0` refusals on any replaced shader, `unwritten_blobs=0`, `exit=0`).

---

## Phase 2V (2026-12-09) — Xe-HPG Gating of Arc B580 Workarounds (`host_blend`, `mesh_rest` `Bind`, `EXPOSURE_FLUSH`) (`Cache: NONE`)

- **Root causes diagnosed in live run `223815.log` vs baseline `103414.log`:**
  1. **37 multi-second title hitches (`300–2,956 ms`, `154.4 s` total blocked, `created_in_play_compiled=97`, `35/37` spikes matched 1:1 with `+compiled > 0`):** `accb28b` (`host_blend_for`) rewrote `RenderTargetWriteMask == 0` on non-integer RTs into `BlendEnable=TRUE, 0*src+1*dst, WriteMask=ALL` inside `Create*PipelineState` without changing `GraphicsState::describe()` (`blobs::name()`). Incremental `--prebuild` skipped ~90.5k pre-2T blobs as `cached`, and Intel D3D12 rejected those cached blobs in play due to `BlendState` mismatch, triggering cold synchronous IGC compiles on title threads. The same no-op blend also forced full ROP read-modify-write traffic on masked MRTs across Arc A580's 8 MB L2 cache, contributing to clean-frame GPU slowdown (`17.5 -> 24.1 ms` at `4k–6k` draws; `23.2 -> 33.3 ms` at `6k–7.5k` draws).
  2. **`mesh_rest::record` (`f94dd2f`):** Called `SetGraphicsRootSignature(&rest.root)` + cleared `host_roots[0] = 0` `35–58×/frame` even in `Mode::Bind` (where no draw runs), inflating `draw_bind(thr)` (`59.0 -> 79.9 ms` med) vs Phase 2S `SetPipelineState`-only `Bind`.
  3. **`EXPOSURE_FLUSH` (`8c87086`):** Inserted two global `SYNC_ALL -> SYNC_COMPUTE_SHADING` pipeline drains per frame (Arc B580 workaround unused on A580).
- **Changes (`Cache: NONE`, preserves all Arc B580 / Xe2 `0xE2xx` workarounds):**
  - `crates/larp-gpu/src/host.rs`: added `is_intel_xe_hpg()` (`VendorId == 0x8086 && (DeviceId & 0xff00) == 0x5600`), logged `device=` and `xe_hpg=` at startup, and added unit test coverage (`0x56a2` vs `0xe20b`).
  - `crates/larp-gpu/src/pipeline/host.rs`: gated `host_blend_for` masked-RT rewrite behind `is_intel() && !is_intel_xe_hpg()`.
  - `crates/larp-gpu/src/{mesh_rest.rs,draw.rs}`: restricted `SetGraphicsRootSignature(&rest.root)` and `self.host_roots[0] = 0` to `Mode::Draw`, restoring lightweight `SetPipelineState`-only `Mode::Bind`.
  - `crates/larp-gpu/src/barriers.rs`: gated `EXPOSURE_FLUSH` (`SYNC_ALL`) default behind `is_intel() && !is_intel_xe_hpg()` (retaining compute-only `EXPOSURE_WAIT` and `LARP_EXPOSURE_WAIT=0|1` override).
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`463 passed; 0 failed`**.
  - `cargo build --release --locked -p larp`: clean, `0` warnings.
  - Purged the `2,422` post-2T blobs written under B580 `host_blend` (`333` from `223815` + `2,089` from `223647`/2U prebuilds) and ran `cmd /c launch_larp_arc_a580.cmd --prebuild`: confirmed `device=0x56a2 xe_hpg=true`, **`compiled 3,182, cached 90,136, bad 1, unwritten_blobs 0` in `66.8 s` (`exit=0`, `attempts=1`)**.

---

## Phase 2W (2026-12-09) — Delusion Cherry-Pick Pack (`LARP_KEPT_SWEEP`, D3D12 `list` Guards, `LARP_RT_SANITIZE`, `LARP_TEX_BLOCK_MB`, `LARP_TINT_FIX`, `WM_CLOSE`, `LARP_WEATHER_FIX`) (`Cache: NONE`)

- **Source:** Targeted `Cache: NONE` cherry-picks from `DelusionalWizard/Delusion@main` (`larp-src/`), strictly excluding `LARP_MEM_WATCH`, `LARP_RESIDENCY_ALIAS_POOL`, NVIDIA/AMD-only paths, and all `crates/larp-shader/` edits.
- **Changes (`Cache: NONE`, `0` shader/blob key changes):**
  1. **`7a6a4b4` — `LARP_KEPT_SWEEP=1` (opt-in, off by default):** Added [`crates/larp-gpu/src/descriptor/keptsweep.rs`](../crates/larp-gpu/src/descriptor/keptsweep.rs) and wired `sweep_kind` / `HostHeap::sweep_stale_kept` in `descriptor.rs`, `descriptor/host.rs` (adapted to local striped `made_locks` and `NULL_KIND_*` constants, strictly excluding `NULL_KIND_DEFAULT_SRV`), `descriptor/stage.rs` (`order_serial`, `order_passed`), and `host.rs` (`sweep()`). Replaces stale constant/buffer slots whose table entries were released with exact-type null descriptors once all live lists finish so GPU VRAM can be reclaimed.
  2. **`1dfce89` — D3D12 spec guards in [`crates/larp-gpu/src/list.rs`](../crates/larp-gpu/src/list.rs):** Skips illegal `CopyResource` / `CopyTextureRegion` self-copies (`to.as_raw() == from.as_raw()` / same subresource), skips empty `ClearDepthStencilView` (`flags & 3 == 0`), and uses checked arithmetic (`resolve_range_fits`) in `ResolveQueryData`.
  3. **`eca7e04` — `LARP_RT_SANITIZE` in [`crates/larp-gpu/src/rt.rs`](../crates/larp-gpu/src/rt.rs):** Added bounds checks on meshlet block/vertex indices in `DECODE` and quiet-NaN (`0x7FC00000`) sanitization for `NaN`/`Inf`/`|x| > 1e10` vertices in `POSITIONS` before BLAS builds. **Defaulted ON for native Windows Intel (`host::is_intel()`, overridable via `LARP_RT_SANITIZE=0|1`)** to protect `--lite-rt` & full RT BLAS builds during high-speed streaming at negligible (~2 integer ops per streamed BLAS vertex/tri) cost.
  4. **`65c7a8a` (`LARP_TEX_BLOCK_MB` only) in [`crates/larp-gpu/src/texheap.rs`](../crates/larp-gpu/src/texheap.rs):** Added `LARP_TEX_BLOCK_MB` (`8..=256`, `auto` → `32 MiB` on `<= 8 GiB` budget) on top of existing `BLOCK_SMALL_CARD` (`4 MiB` default on `<10 GiB` cards); skipped `LARP_ALIAS_RESIDENCY` / `LARP_STREAM_AUTO`.
  5. **`e4a2aef` — `LARP_TINT_FIX` (`apps/larp/src/tintfix.rs`, `main.rs`, `run.rs`):** Opt-in (`LARP_TINT_FIX=1`) `vpabsb` empty-slot (`0x80`) termination patch for the retail `title+0x50EB750` instance-map lookup infinite-loop freeze (#553).
  6. **`3cd77ee` & `8b3bd68` — Clean window close & rumble stop (`crates/larp-hle/src/modules/lifecycle.rs`):** Handled top-level `WM_CLOSE` via `end_title` (`close_request`) so external close requests suspend/exit cleanly instead of destroying the window under a running title. Verified `8b3bd68` rumble stop is already superseded by our existing `gameinput::shutdown()` in `lifecycle::end()` (stops XInput motors, DualSense HID rumble/triggers with 250 ms `Condvar` completion wait, and USB PadHaptics).
  7. **`b7932ac` — `LARP_WEATHER_FIX` (`apps/larp/src/weather.rs`, `crates/larp-game/src/hooks.rs`, `main.rs`, `run.rs`):** Ported sov87's native Rust dynamic weather & seasonal schedule fixes (enabled by default on retail build, disable via `LARP_WEATHER_FIX=0`).
  8. Documented all new switches in [`docs/environment-variables.md`](../docs/environment-variables.md).
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`468 passed; 0 failed`** (+5 new tests: `keptsweep`, `descriptor::host`, `list::spec_guard_tests`, `rt::decode_and_positions_guard_and_compile`, `texheap::block_tests`).
  - `cargo test --locked -p larp-game -p larp-hle --lib`: **`65 + 275 passed; 0 failed`** (including `weather_hook_table_is_consistent` and `close_request_handles_sc_close_and_top_level_wm_close_only`).
  - `cargo test --locked -p larp --bin larp tintfix`: **`3 passed; 0 failed`**.
  - `cargo build --release --locked -p larp`: clean, `0` warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `unwritten_blobs 0`, `8.8 s`, `exit=0`** (`Cache: NONE` verified on live Arc A580).

---

## Phase 2X (2026-12-09) — Cold Graphics PSO LRU Eviction (`no_pool` VRAM Reclaim) & `LARP_KEPT_SWEEP=1` Default (`Cache: NONE`)

- **Root cause diagnosed in live runs `230416.log` (720p) & `232235.log` (`1664×936`):**
  - At `1664×936`, `DXGI Dedicated` reached `7,794–7,870 / 7,140 MiB` (`109–111%` budget), causing `15×` ~600 ms WDDM paging spikes (`busy=100%`, `0` pipeline compiles).
  - Timeline correlation showed `no_pool` (unpooled Dedicated VRAM outside `larp-gpu` pools) grew linearly with live `ID3D12PipelineState` count (`pipes=`): `696 MiB` at `19` pipes → `1,777 MiB` at `1,542` pipes (`+0.71 MiB/PSO` on world load) → `2,689–2,696 MiB` at `2,608–3,154` pipes (`+0.85 MiB/PSO` while driving). Intel `igd12umd64.dll` holds `~0.70–0.80 MiB` of Dedicated VRAM per resident graphics PSO.
- **Changes (`Cache: NONE`, zero new env vars, zero shader/blob key changes):**
  1. **Cold graphics PSO LRU eviction ([`crates/larp-gpu/src/pipeline/make.rs`](../crates/larp-gpu/src/pipeline/make.rs), [`pipeline.rs`](../crates/larp-gpu/src/pipeline.rs), [`draw.rs`](../crates/larp-gpu/src/draw.rs), [`host.rs`](../crates/larp-gpu/src/host.rs)):**
     - Replaced `Pending::made: OnceLock<Option<HostPipeline>>` with `RwLock<Made>` (`Pending | Ready(Arc<HostPipeline>) | Failed`) and tracked `last_used` frame, confirmed `blob_name`, and deduplicated `RESIDENT_GRAPHICS` map (`HashMap<usize, Weak<Pending>>`) registered both on `Pending::make()` (covering world-load / pre-warmed PSOs) and `ready()`.
     - Wired `pipeline::sweep_cold_graphics()` into the 1-second `host::sweep()` loop, enabled automatically when `host::is_intel() && cardmem::small_card() && !keep_graphics_pipelines()`.
     - Evicts at most `64` cold non-compute, non-lasting, non-cull graphics PSOs/sec above target cap (`900` live PSOs; idle window `600` frames normal, `240` frames when `live >= 1350` or `cardmem` is over target), strictly requiring `blobs::on_disk(name)` (guaranteeing ~0.3 ms cached blob reload, never IGC recompile) and `Arc::strong_count == 1`, deferring D3D12 release via `host::retire()`.
  2. **Enabled `LARP_KEPT_SWEEP=1` by default in [`launch_larp_arc_a580.cmd`](../launch_larp_arc_a580.cmd)** so stale view-heap slots holding freed buffers are reclaimed alongside cold graphics PSOs.
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1 -q`: **`469 passed; 0 failed`** (+1 new unit test: `eviction_idle_frames_scales_with_pressure_and_respects_cap`).
  - `cargo check --locked -p larp-gpu --features diagnostics`: clean, `0` warnings.
  - `cargo build --release --locked -p larp`: clean, `0` warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `unwritten_blobs 0`, `8.8 s`, `exit=0`** (`Cache: NONE` verified on live Arc A580).

---

## Phase 2Y (2026-12-10) — Revert Cold PSO Eviction, Fix `LiteGi` Unwritten Shadow UAVs & Tighten 8 GB `LiteGi` Stream Reserve (`Cache: NONE`)

- **Findings from live run `234519.log` (`1664×936`, `--lite-rt`) vs `232235.log`:**
  1. **Intel `igd12umd64.dll` does not return `no_pool` VRAM on `ID3D12PipelineState` drop:** Evicting `800` graphics PSOs (cutting `live_graphics` from `2,608` down to `1,278`) left `no_pool` unchanged (`2,716 MiB` vs `2,689 MiB`), while reloading `428` evicted PSOs (`53.5%` thrash rate) introduced `draw_bind(thr) = 597 ms` spikes and bumped dropped draws/frame (`107 -> 139`). `LARP_KEPT_SWEEP=1` worked cleanly (`62` stale buffer slots swept, `0` errors) and is kept.
  2. **Stale/corrupted dark horizontal sawtooth shadows on `--lite-rt`:** `Mode::LiteGi` previously returned `None` (dropping the dispatch completely) for all 25 directional/sun/distant RT shadow shaders (`RTShadowTrace32TemporalHQ_*`, `CS_RTDistantShadowTrace*`, `RaytraceShadows_Shared`, `CS_RaytraceShadows_Mixed`), leaving their shadow visibility, tile-classification flag, and penumbra radius UAVs unwritten/stale.
  3. **`1664×936` + `LiteGi` WDDM paging cliff (`17×` ~600 ms spikes):** With `no_pool ≈ 2,690 MiB` and fixed pools (`~2,839 MiB`), the previous `512 MiB` reserve left `category target = 2,488 MiB` (`Streamed + Geometry = 2,219 MiB`), pushing `DXGI Dedicated` to `7,870–8,066 / 7,140 MiB` (`110–113%`).
- **Changes (`Cache: NONE`, zero shader/blob key changes):**
  1. **Reverted cold graphics PSO eviction (`crates/larp-gpu/src/{pipeline/make.rs,pipeline.rs,draw.rs,host.rs}`):** Restored the zero-lock `OnceLock<Option<HostPipeline>>` residency path while retaining `LARP_KEPT_SWEEP=1` in `launch_larp_arc_a580.cmd`.
  2. **Empty-TLAS sun/distant shadows in `Mode::LiteGi` ([`crates/larp-gpu/src/rt.rs`](../crates/larp-gpu/src/rt.rs)):** Split `is_dropped_in_lite_gi` into `is_lite_gi_dropped_reflection` (7 `RaytraceVBuffer_*` + `PPR_Raytrace` tracers stay dropped; `ambient::Role::Miss` supplies specular reflections) and `is_lite_gi_empty_shadow` (25 sun/distant/GI shadow tracers bind `ready.empty_gpu` instead of dropping, writing clean `1.0` unshadowed + `fully lit` tile flag `32` + `0.0` filter radius in `<0.05 ms` so downstream shadow denoisers fast-path skip).
  3. **Tightened `<10 GiB` `LiteGi` streaming reserve ([`crates/larp-gpu/src/pager.rs`](../crates/larp-gpu/src/pager.rs)):** Raised `LITE_GI_SMALL_CARD_RESERVE` from `512 MiB` to `1,280 MiB` (`LITE_GI_MIN_CATEGORY_TARGET` `1,800 -> 1,536 MiB`), lowering `3,000 MiB` `settings.ini` target from `2,488 -> 1,720 MiB` to keep `1664×936` + `LiteGi` under the `7,140 MiB` DXGI budget.
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1 -q`: **`468 passed; 0 failed`** (updated `empty_shadow_mode_parsing_and_shader_allowlist` and `auto_category_target_only_lowers_small_cards_without_an_asked_budget`).
  - `cargo build --release --locked -p larp`: clean, `0` warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `unwritten_blobs 0`, `8.8 s`, `exit=0`** (`Cache: NONE` verified on live Arc A580).

---

## Phase 2Z (2026-12-10) — Empirical `no_pool` Breakdown & D3D12MA 4 MiB MSAA Heap-Alignment Fix (`Cache: NONE`)

- **Empirical Intel Arc A580 (`0x56A2`, `32.0.101.9175`) VRAM Root-Cause Audit:**
  - Direct live `IDXGIAdapter3::QueryVideoMemoryInfo` probes and a full scan of all `110,726` cached Intel `IPLB` PSO blobs (`2,680 / 2,682` active compute pipelines mapped to exact 16-hex hashes and `CS_*` names, plus all `99,685` graphics/mesh blobs) identified every major component of `no_pool ≈ 2,380–2,610 MiB`:
    1. **Fixable D3D12MA 4 MiB MSAA heap-alignment waste (~350–450 MiB phantom `no_pool`):** `d3d12ma/shim.cpp` omitted `D3D12MA_RECOMMENDED_ALLOCATOR_FLAGS` / `D3D12MA_RECOMMENDED_POOL_FLAGS` (`*_MSAA_TEXTURES_ALWAYS_COMMITTED`), causing D3D12MA (`D3D12MemAlloc.cpp:588-610`, `7856`) to request `D3D12_DEFAULT_MSAA_RESOURCE_PLACEMENT_ALIGNMENT` (`4 MiB`) on all non-RT/DS texture heaps and oversized committed heaps. On Intel Arc A580, every `2 MiB` 4K small-texture block (`pools[2]`) secretly allocated `4 MiB` in hardware (`+100%` wasted, hidden in `no_pool`), and every `> 4 MiB` streamed texture (e.g. `6 MiB` `2048² BC7`) via `AllocateMemory(ALLOCATION_FLAG_COMMITTED)` rounded up to `8 MiB` (`+2 MiB` wasted/texture). Controlled probe (`1,130` textures): `388 MiB` reported by D3D12MA → `456 MiB` actual DXGI (`+68.00 MiB` uncounted).
    2. **Permanent Intel `igd12umd64.dll` GRF scratch ladder (~500–530 MiB):** Driver allocates one permanent device-lifetime buffer of `per_thread_scratch_bytes × 3,072 HW threads` per distinct `(QueueEngineType, PowerOf2_ScratchBucket)` (shared across same-size PSOs and both `DIRECT` queues, cumulative across buckets even in descending order). Across all `2,680` active GTA VI compute shaders, **only 10** spill into the top `64 KiB` (`192 MiB`) bucket (`c1eee35dbc50a9ef`, `bc76c37f9fa3672b`, `0a5ecfee6b79e13b`, `888af37a584acf98`, `2889c21328c69e58`, `a893b565f10994b2`, `294e7cdd91ebd1f1`, `f8f712930c606707`, `ae0deeafe219c15c`, `55d2bce91ec9abcc`), `684` in `96 MiB` (`607` are `CS_RaytracingResolve`), and max graphics/mesh scratch across all `99,685` blobs is `16 KiB` (`48 MiB`).
    3. **Permanent Intel PSO ISA heap (~550–700 MiB):** Live 400-PSO test proved `CreateComputePipelineState` permanently retains `1.03× blob_bytes` (`47.7 MiB` blobs → `+49.25 MiB` DXGI, `+49.25 MiB` residual after drop), explaining why Phase 2X PSO eviction freed `0 MiB`.
    4. **Remaining live unpooled runtime memory:** XeSS-SR/FG + SwapChain + 1M DescriptorHeap (`61 MiB`) + CommandAllocators (`~75 MiB`) ≈ `450 MiB`, plus Intel DXR/BVH driver overhead (`+473 MiB` in `--lite-rt` vs `--no-rt`).
- **Changes (`Cache: NONE`, zero shader/blob key changes, vendored `D3D12MemAlloc.*` untouched):**
  1. [`crates/larp-gpu/d3d12ma/shim.cpp`](../crates/larp-gpu/d3d12ma/shim.cpp): passed `D3D12MA_RECOMMENDED_ALLOCATOR_FLAGS` (`ALLOCATOR_FLAG_DEFAULT_POOLS_NOT_ZEROED | ALLOCATOR_FLAG_MSAA_TEXTURES_ALWAYS_COMMITTED`) and `D3D12MA_RECOMMENDED_POOL_FLAGS` (`POOL_FLAG_MSAA_TEXTURES_ALWAYS_COMMITTED`) so custom pools use `64 KiB` alignment instead of `4 MiB` MSAA alignment; routed oversized (`> block`) and MSAA (`SampleDesc.Count > 1`) streamed textures directly through `ID3D12Device::CreateCommittedResource` (avoiding D3D12MA's `4 MiB`-aligned `CreateHeap` and any `Allocation <-> Resource` COM reference cycle).
  2. [`crates/larp-gpu/src/hostmem.rs`](../crates/larp-gpu/src/hostmem.rs) & [`crates/larp-gpu/src/texheap.rs`](../crates/larp-gpu/src/texheap.rs): added `hostmem::committed_sized` / `hostmem::pool_bytes` to account direct committed streamed textures (`how & 3 == 2`) in `Pool::Streamed` and keep `texheap::blocks()` reporting exact; added hardware regression test `d3d12ma_pools_avoid_4mb_msaa_heap_rounding_on_non_msaa_textures`.
  3. Local [`settings.ini`](C:/Users/admin/AppData/Local/larp/data/7952987A/settings.ini): restored the 6 shadow/GI/BVH keys (`directional_shadow_quality`, `local_shadow_quality`, `shadow_soft_shadows`, `global_illumination_quality`, `lighting_quality`, `bvh_quality`) to `default` (eliminating returning dancing shadow blobs) while keeping `1280x720` and texture/LOD VRAM trims.
- **Verification:**
  - Live Arc A580 hardware test `texheap::block_tests::d3d12ma_pools_avoid_4mb_msaa_heap_rounding_on_non_msaa_textures`: **PASS** — `1,130` textures dropped from `UNCOUNTED=+68.00 MiB` (`456` vs `388 MiB`) to **`UNCOUNTED=+0.00 MiB`** (`388.00` vs `388.00 MiB`), and post-drop spare `2 MiB + 4 MiB` blocks dropped from `8.00 MiB` to **`6.00 MiB` (`+0.00 MiB` extra)**.
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`468 passed; 0 failed`**.
  - `cargo build --release --locked -p larp`: clean, `0` warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `unwritten_blobs 0`, `8.8 s`, `exit=0`** (`Cache: NONE` verified on live Arc A580).

---

## Phase 2AA (2026-12-10) — Driving `no_pool` Root-Cause Probes, `XeSS-FG` 4-Buffer Queueing & Telemetry, and `heaps.rs` Spare Retention (`Cache: NONE`)

- **Empirical Over-Budget & Subsystem Probes (`D3D12Core.dll` Agility 1.620 + `libxess_fg.dll` 1.3.1 on Arc A580):**
  - Ruled out D3D12 heap/resource leaks at ~106–111% over-budget (`CreateHeap` buffers/textures, `D3D12MA`, `CreateCommittedResource3`, descriptor heaps, `Sparse CreateReservedResource` one-time `+4.25 MiB` at 200x, `DXR 250 BLAS + COMPACT + 50 TLAS rebuilds` `~0.8 MiB`).
  - Confirmed empirically why driving in `--lite-rt` jumps `no_pool` by `+680..+970 MiB` (`1,632 -> 2,602 MiB` vs `--no-rt` `2,141 MiB`) and why XeSS-FG feels unresponsive:
    1. First `Dispatch` of `20` spilling `cs_6_5` shaders permanently pins `+96.12 MiB` (`32 KiB/lane × 3,072` HW threads) in `no_pool` with `0.00 MiB` released on `Drop`; first `RayQuery` dispatch adds a one-time `+16.12 MiB` driver RT stack (`rq_batch_B_16_new` added `+0.00 MiB`).
    2. Live `libxess_fg.dll` probe (`1280×720`) confirmed `shown=2`, `fg_res=0` across `bufs=2/4`, VSync/tearing, and 16/45 FPS, consuming `+124.5 MiB` (`pres=+121..+153 MiB` in gameplay logs). However, `host::buffers()` only enlarged the swapchain for Streamline (`slfg`), leaving `XeSS-FG` on `BufferCount=2` (0 flip-queue slack at 99–100% GPU busy and 12.6–18.0 FPS base), and `copystat::log` was `#[cfg(feature = "diagnostics")]`-gated so release runs had no `xess::fg::line()` output.
    3. `heaps::put_back` set `drop_spare = true` whenever `over_target()` (true on 100% of frames after loading on 8 GB cards), destroying even the last single empty `4 MiB` spare heap `1,444` times (`hdp=+5,775 MiB` in `020604.log`) and contributing to `gpu_sync_wait = 23–33 ms` stalls.
- **Changes (`Cache: NONE`, zero new `LARP_*` env vars):**
  1. [`crates/larp-gpu/src/host.rs`](../crates/larp-gpu/src/host.rs) & [`crates/larp-gpu/src/xess/fg.rs`](../crates/larp-gpu/src/xess/fg.rs) & [`crates/larp-gpu/src/copystat.rs`](../crates/larp-gpu/src/copystat.rs): added `xess::fg::buffers()` (`4`), wired `crate::xess::fg::live() || crate::xess::fg::wanted_for_swapchain()` into `host::buffers()`, moved `xess::fg::line(line_frames)` out of `#[cfg(feature = "diagnostics")]` to `INFO` (`bufs`, `on`, `off`, `shown/frame`, `sdk_disabled`, `failed`, `last_err`), and logged `buffers = desc.BufferCount` on proxy swapchain init.
  2. [`crates/larp-gpu/src/heaps.rs`](../crates/larp-gpu/src/heaps.rs): gated `drop_spare` with `!crate::cardmem::small_card()` so `8 GB` cards retain up to **1** spare empty `4 MiB` heap per pool via `other_empty()` (`<= 12 MiB` card / `<= 48 MiB` PC shared) instead of recreating heaps every frame under `over_target()`.
- **Verification:**
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`468 passed; 0 failed`** (`33 ignored`).
  - `cargo build --release --locked -p larp`: clean, `0` warnings.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 0`, `cached 2,679`, `unwritten_blobs 0`, `8.8 s`, `exit=0`**.

---

### 2026-12-10 — Step 2 (`Cache: PARTIAL`): Eliminate All 10 Active 64 KiB (`192 MiB/q`) Compute Scratch Shaders (`shaders/replace/`)

- **Root cause:** 10 active GTA VI compute shaders (`55d2bce91ec9abcc`, `ae0deeafe219c15c`, `294e7cdd91ebd1f1`, `f8f712930c606707`, `a893b565f10994b2`, `2889c21328c69e58`, `888af37a584acf98`, `bc76c37f9fa3672b`, `0a5ecfee6b79e13b`, `c1eee35dbc50a9ef`) compiled from folded Wave32/64 DXIL spilled into Intel Arc A580's top `65,536 B` (`64 KiB/lane`) GRF scratch bucket (`192.0 MiB` permanently pinned per command queue in `igd12umd64.dll` `no_pool`, plus heavy L2 spill latency — `0a5ecfee6b79e13b` `CS_GenerateShadowMasks_HairOnly` alone was #1 GPU hotspot at `14.8 ms/frame`).
- **Changes (`Cache: PARTIAL`, zero shared `larp-shader` edits, 0 graphics PSOs invalidated):**
  1. [`shaders/replace/55d2bce91ec9abcc.compute.hlsl`](../shaders/replace/55d2bce91ec9abcc.compute.hlsl) + [`shaders/replace/cluster_lights_world_space.hlsli`](../shaders/replace/cluster_lights_world_space.hlsli): wired `55d2bce91ec9abcc` to the shared wave-size-agnostic light-clustering helper (`65,536 B -> 512 B`, 128× reduction).
  2. [`shaders/replace/group_wave64.hlsli`](../shaders/replace/group_wave64.hlsli): added minimal workgroup-uniform 64-thread reduction helpers (`GroupAll64`, `GroupAny64`, `GroupAny64Slot`, `GroupMinMax3Any_64`, and 2-barrier fused `GroupTileTail_64`) for `[numthreads(64,1,1)]` `Wave=NONE` shaders across `SIMD8/16/32`.
  3. Replaced the remaining 9 active 64 KiB compute shaders (`294e7cdd91ebd1f1`, `f8f712930c606707`, `a893b565f10994b2`, `ae0deeafe219c15c`, `c1eee35dbc50a9ef`, `bc76c37f9fa3672b`, `0a5ecfee6b79e13b`, `2889c21328c69e58`, `888af37a584acf98`) as `Wave=NONE` (`cs_6_6`, `-HV 2021`, `-O3`) HLSL under `shaders/replace/<16hex>.compute.hlsl` with:
     - Structured `while`/`if`/`if-else` CFG + loop-local variable scoping (eliminates artificial loop-carried PHIs across enclosing loops) and `HEAP_VIEW_SLOT` (`view_heap_layout.hlsli`) clamping for both `1M` and `2M` view heaps.
     - Entry `(WaveReadLaneFirst(g_tid) & -64) + WaveGetLaneIndex()` rewritten to `g_tid` (`SV_GroupIndex`), preserving `WaveGetLaneIndex()` for quad shuffles and intra-wave ballots.
     - Multi-wave deadlock prevention: stripped 25 auto-synthesized divergent barriers in `ae0deeafe219c15c` (keeping only the 4 uniform phase barriers at blocks `289`, `722`, `3196`, `3333`); promoted `c1eee35dbc50a9ef` `blk 26` early-out to `GroupAll64` and stripped its divergent `blk 41848` barrier; converted Family D (`bc76`, `0a5e`, `2889`, `888a`) tile AABB/culling/variance/append reductions to workgroup-wide `GroupMinMax3Any_64` / `GroupAny64Slot` / `GroupTileTail_64`, stripped the 2 divergent barriers inside `if (g_tid == 0)`, converted `2889`/`888a` OOB per-pixel returns to `GroupAll64` + `g_active` store guards, and merged tail-duplicated inner-loop exits in `2889`/`888a` (`10665->10692`, `10702->10729`) to prevent an Intel IGC `0x887A0005` compiler crash.
- **Measured Live Intel Arc A580 IGC Scratch & Blob Results (10/10 PASS, 0 remaining in `65,536 B`):**
  | Shader | Before | After | Reduction | DXIL (`1M`) | Arc Blob | IGC Time |
  | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
  | `55d2bce91ec9abcc` | `65,536 B` (`192 MiB/q`) | `512 B` (`1.5 MiB/q`) | `128×` | `13,476 B` | `48,617 B` | `0.18 s` |
  | `ae0deeafe219c15c` | `65,536 B` (`192 MiB/q`) | `512 B` (`1.5 MiB/q`) | `128×` | `70,944 B` | `140,330 B` | `0.61 s` |
  | `294e7cdd91ebd1f1` | `65,536 B` (`192 MiB/q`) | `4,096 B` (`12.0 MiB/q`) | `16×` | `77,488 B` | `135,477 B` | `0.59 s` |
  | `f8f712930c606707` | `65,536 B` (`192 MiB/q`) | `4,096 B` (`12.0 MiB/q`) | `16×` | `77,124 B` | `135,477 B` | `0.57 s` |
  | `a893b565f10994b2` | `65,536 B` (`192 MiB/q`) | `4,096 B` (`12.0 MiB/q`) | `16×` | `86,408 B` | `161,525 B` | `0.69 s` |
  | `2889c21328c69e58` | `65,536 B` (`192 MiB/q`) | `16,384 B` (`48.0 MiB/q`) | `4×` | `79,772 B` | `342,069 B` | `1.35 s` |
  | `888af37a584acf98` | `65,536 B` (`192 MiB/q`) | `16,384 B` (`48.0 MiB/q`) | `4×` | `79,912 B` | `340,789 B` | `1.34 s` |
  | `bc76c37f9fa3672b` | `65,536 B` (`192 MiB/q`) | `32,768 B` (`96.0 MiB/q`) | `2×` | `92,440 B` | `605,045 B` | `2.55 s` |
  | `0a5ecfee6b79e13b` | `65,536 B` (`192 MiB/q`) | `32,768 B` (`96.0 MiB/q`) | `2×` | `92,480 B` | `630,901 B` | `2.56 s` |
  | `c1eee35dbc50a9ef` | `65,536 B` (`192 MiB/q`) | `32,768 B` (`96.0 MiB/q`) | `2×` | `291,372 B` | `709,086 B` | `3.94 s` |
- **Verification:**
  - `cargo build --release --locked -p larp`: clean, compiled all replacement shaders for both `1,000,000` and `2,097,152` view heaps into `target/shader-replace/`.
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`: **`468 passed; 0 failed`** (`33 ignored`).
  - `larp.exe translate <step2_64k> --validate --pipelines --list` (`LARP_HOST_MAX_WAVE=32`, `LARP_HOST_MIN_WAVE=8`, `LARP_HOST_INTEL=1`, DXC 1.9 `dxil.dll`): **`usable=126`, `refused=0`, `10/10 replaced`, `10/10 validated`, `10/10 pipelines created`**.
  - `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`: **`compiled 9`** (only the 9 new replacements; `55d2bce91ec9abcc` already cached), **`cached 2,670`, `unwritten_blobs 0`, `50.9 s`, `exit=0`**.

---

### 2026-12-10 — Reference Test Rig, Recommended Settings & Opt-In Profilers (`Cache: NONE`)

- **Validated Reference Test Bench:**
  - **CPU:** 12th Gen Intel Core i5-12400F
  - **RAM:** 32 GB DDR4 (`34,203,234,304 B`)
  - **GPU:** Intel Arc A580 8 GB (`ACM-G10`, Device ID `0x56A2`, Resizable BAR ON)
  - **GPU Driver:** `32.0.101.9175`
  - **OS / Runtime:** Windows 10 x64 (`Build 19045`), D3D12 Agility SDK `1.620`, Windows SDK DXC `1.9` (`10.0.26100.0`), Intel XeSS 3 (`libxess.dll` + `libxess_fg.dll`)
  - **Launch Profile:** `launch_larp_arc_a580_lite_rt.cmd` (`--console series-s`, `--lite-rt` = `LARP_RT=gi`, `LARP_RT_FAST_TRACE=1`, `LARP_KEPT_MIPS_MB=64`, `LARP_KEPT_SWEEP=1`, `LARP_D3D12_BACKGROUND=0`)
- **Live Gameplay Telemetry (post Step 1 + Step 2, `1280×720`, `--lite-rt`):**
  - `no_pool` dropped from `~2.5–2.6 GiB` to **`1,963–1,990 MiB`** (`-550..600 MiB`); DXGI Dedicated held at `6,979 / 6,981 MiB` with `Shared: 536 MiB` (zero RAM spill).
  - `XeSS-FG (bufs=4, max 2x)` ran cleanly at `1.00 on, 0.00 off, 2.00 shown/frame, 0.00 sdk_disabled` (`23 (47) fps` at `3,835 draws/frame`, `14 (29)+ fps` in heavy `9,599 draws/frame` city vista prior to `balanced` XeSS + LOD tuning).
- **Recommended `settings.ini` (`%LOCALAPPDATA%\larp\data\7952987A\settings.ini`, non-default overrides):**
  - **`[picture]`:** `resolution = 1280x720`, `frame_rate = 60`, `upscaler = xess`, `upscaler_mode = balanced`, `upscaler_sharpening = 0.4`, `frame_generation = 2x`, `frame_generator = xess`, `reflex = off`, `texture_detail = 2 levels down`, `taa = 0`.
  - **`[untested]` (quality/LOD balance without close-range building/vehicle pop-in or shadow blobbing):** `desired_fps = 60`, `object_detail_distance = 0.75`, `small_cull_threshold = 1`, `grass_lod = 0.5`, `texture_distance_all = 0.5`, `decoration_texture_shift = 2`, `texture_streaming_quality = low`, `bvh_quality = low`, `tessellation = low`, `alpha_transmission = low`, `tree_quality = low`, `tree_tessellation_enabled = off`, `imposter_quality = low`, `mirror_quality = low`, `particle_quality = low`, `reflection_quality = low`, `subsurface_scatter_quality = low`, `volumetrics_quality = low`, `volumetrics_lighting_quality = low`, `water_quality = low`, `water_lighting_quality = low`, `water_reflection_res_x = 256`, `water_reflection_res_y = 128`, `water_surface_wave_sim_quality = low`, `water_tessellation_quality = low`, `decal_quality = low`, `deepsurface_quality = low`, `fur_display_quality = low`, `hair_gpu_memory_budget = low`, `hair_simulation_quality = low`, `pom_quality = low`, `people_texture_limit = low`, `people_props_texture_limit = low`, `vehicle_texture_limit = low`, `weapon_texture_limit = low`, `shadow_grass_shadows = low`, `shadow_particle_shadows = off`, `shadow_long_shadows = on`, `rt_lod_light_shadows = on`, `rt_dynamic_shadows = on`, `ssro_sample_count = 1`, `vrs_enabled = on` (keep `directional_shadow_quality`, `local_shadow_quality`, `shadow_soft_shadows`, `vehicle_lod_bias`, `vehicle_hd_count` at `default`).
- **Release Profiler Cleanup (`Cache: NONE`):**
  - [`crates/larp-gpu/src/profiler.rs`](../crates/larp-gpu/src/profiler.rs): switched `LARP_FRAME_PROF` from default-on to opt-in (`LARP_FRAME_PROF=1`) and bypassed `add`/`sub` atomic updates in non-test builds when disabled, eliminating per-draw `Instant::now()` (`draw.rs`), per-stage `submitzones` timing, and periodic `[60F]` / `[VRAM & RAM]` DXGI/Win32 polling on normal gameplay runs.
  - [`launch_larp_arc_a580.cmd`](../launch_larp_arc_a580.cmd): sets `LARP_FRAME_PROF=0` and `LARP_GPU_PROF=0` by default (`--profile` enables `LARP_FRAME_PROF=1`, `LARP_GPU_PROF=auto`, `LARP_CARD_TIMES=1`); removed standalone `launch_larp_arc_a580_profile.cmd` and purged stale logs from `logs/`.

---

## Upcoming Backlog

1. Clean up `XeLL: Sleep() called for frame X expected Y` loading/transition log noise in `reflex.rs` / `xess/fg.rs`.
