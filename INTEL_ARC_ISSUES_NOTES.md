# Intel Arc Community Findings & Backlog (Larp On Arc)

Consolidated hardware/driver findings distilled from:
- **`MRSEEO/VIctory-Intel-Arc`** (open/closed Issues & PRs #1–#25 across Arc A580, A750, A770, B570, B580, Pro B60, Meteor Lake iGPU, Lunar Lake 140V)
- **`gamingwithhomie/larp`** (Intel Arc Issues #158, #651, #735, #881, #1237 and Wave32/barrier perf PRs #771, #772, #773, #779)

> Only findings still relevant to `larp` (`v1.1.11+`, Enhanced Barriers, `poolheap`, D3D12MA, DXR 1.1) are listed here. Legacy `VIctory`-only issues (old barriers, `host-copy` page faults, `poolheap` water noise, old DirectStorage retry bugs, title watchdog crashes already covered by `LARP_TITLE_WATCHDOG=0`) are omitted.


> **Where this stands (8 Dec 2026):** the A580 port (`larp-intel-arc`) is merged into GitGud's `larp-on-arc` as **Larp On Arc**. Items below marked as done in the port are in this build. `larp-intel-arc` below means that port; its history is in [`docs_intel/ARC_A580_PORT_LOG.md`](docs_intel/ARC_A580_PORT_LOG.md). Barycentrics on the A-series now use `LARP_BARY_FALLBACK` (`approx` by default, `exact` computed).

---

## 1. P0 Stability — Driver & Hardware Workarounds to Verify / Port

### 1.1 Unbind Mesh Pipelines Before Non-Mesh Work (`mesh_rest`)
- **Sources:** `VIctory-Intel-Arc` **PR #25** (`intelarc`, Arc A750 8 GB, driver `32.0.101.9175`) and **Issue #1** (`dengarIicdk/victory-arc-b580`, Arc B580 12 GB, driver `32.0.101.9175`, ported from `VIctory-NVIDIA` PR #546).
- **Symptom:** `DXGI_ERROR_DEVICE_HUNG` (`0x887A0006`) or `DXGI_ERROR_DEVICE_REMOVED` (`0x887A0005` / `-2005270523`) 1–2 minutes into 3D gameplay (also matches `larp` **#1237** on A750 and the post-menu queue-submission removal in `larp` **#735** on B580).
- **Root Cause:** Intel's Windows D3D12 driver hangs when a mesh shader PSO remains bound on a command list while subsequent copies, clears, compute dispatches, barriers, or `Close()` are recorded.
- **Proven Fix:** Track `mesh_bound` per `HostList`; before non-mesh work and before `Close()`, bind a trivial vertex "rest" PSO (mode `off | bind | draw`, default `bind` or `draw` on `VendorId == 0x8086`), keeping a single bind across consecutive `DispatchMesh` calls.
- **Status in `larp-intel-arc`:** **NOT present in upstream `larp` yet.** High-priority port if live Arc testing hits `0x887A0005`/`0x887A0006`.
- **Test results reported:**
  - Arc A750 8 GB: hang at ~2 min -> 15+ min clean (`mode=draw`).
  - Arc B580 12 GB (`dengarIicdk`): 33–34 min runs across prologue + Chapter 1 with 0 device removals (`8–15 FPS`).

### 1.2 Concurrent `igc64.dll` DXIL Compiler Abort (`LARP_PRELOAD_THREADS`)
- **Source:** `gamingwithhomie/larp` **Issue #735** (Win10 + Win11, Arc B580 12 GB, driver `32.0.101.9175`, `larp v1.1.6`).
- **Symptom:** `igc64.dll` aborts with `internal compiler error, abnormal program termination` right after entering the 3D scene while compiling replacement pixel shaders (`c3f65a5eb6b8cbb3.pixel.dxil`, `7c649c422f6208e4.pixel.dxil`) concurrently with pipeline preload workers.
- **Proven Workaround:** Setting `LARP_PRELOAD_THREADS=1` completely eliminates the concurrent IGC abort (leaving only the separate queue-submission device removal to isolate via DRED/GBV + `mesh_rest`).
- **Action for `larp-intel-arc`:** Test default preload thread count on A580; if IGC ICE appears during warmup/scene entry, cap default compiler concurrency on Intel (or serialize replacement-shader PSO creation / default `LARP_PRELOAD_THREADS=1` or low).

### 1.3 Intel Driver Background Work & IGC Hangs (Already Applied in Phase 1)
- Disable D3D12 background shader recompilation on Intel (`SetBackgroundProcessingMode(DISABLE_BACKGROUND_WORK)`) unless `LARP_D3D12_BACKGROUND=1`.
- Skip `Rule::LanePairs` on Intel unless `LARP_LANE_PAIRS=1` (avoids >50 s IGC hangs on `CS_ShadowRenderTiled*` e.g. `be6ce5d849d51127`).
- Keep `intra_wave_lds` TGSM barriers (`dx.op.barrier(80, 8)`) on Intel (fixes `5cf00dc39042edaf` 8x8 shadow cubes).
- Keep bit-level integer `select` before `as_float` in `med3()` so IGC cannot fold into NaN-unsafe `FMNMX`.
- **Fail-closed split-wave meeting barriers (`VIctory-Intel-Arc` PR #6, `pepefroge`, Arc Pro B60):** Whenever console `wave64` is split across two `wave32` host waves (`exchange_halves` / `split_lds`), meeting barriers MUST retain both group execution wait and TGSM fence (`1 | 8`). Do not relax this if porting barrier optimizers.

### 1.4 Intel Breadcrumbs Crash on Battlemage (Xe2)
- **Source:** `VIctory-Intel-Arc` **Issue #13** (`Serezha2704`, Arc B580).
- **Symptom:** `VICTORY_INTEL_BREADCRUMBS=verbose` crashes the Intel driver at initialization on Xe2/Battlemage.
- **Action for `larp-intel-arc`:** If porting `igdext64.dll` breadcrumbs, keep them strictly opt-in (`off` by default) and avoid verbose mode on Xe2.

### 1.5 `ExecuteIndirect` Compaction Caution on Win11 Arc A750
- **Source:** `VIctory-Intel-Arc` **Issue #17** (`blacksoulx96`, Arc A750 8 GB, Win11, driver `32.0.101.9175`).
- **Finding:** Enabling aggressive indirect compaction (`VICTORY_INDIRECT_COMPACT=1`, `VICTORY_INDIRECT_BATCH=2`, `VICTORY_GROUP_SYNC=2`) triggered deterministic `0x887A0006` TDRs at world/cutscene entry on A750 Win11; disabling them gave `exit code 0`.
- **Action for `larp-intel-arc`:** `larp` already has safe GPU-side clamping in `crates/larp-gpu/src/indirect.rs`. Only add empty-draw compaction if DG2 queue stalls are measured live, and gate it behind an opt-in flag tested on both Win10 A580 and Win11 A750/B580.

---

## 2. Phase 2 — Upscaling (Intel XeSS-SR / XeLL / FG) Lessons

Collected from `VIctory-Intel-Arc` **Issues #1, #13, #17** (`RenAyamia`, `Serezha2704`, `pepefroge`, `blacksoulx96`):

1. **Fail-safe DLL presence check:** Never intercept or patch the title's FidelityFX scale/hooks unless `libxess.dll` successfully loads and creates a context. Missing DLLs with XeSS enabled caused divide-by-zero (`0xc0000094`) or infinite Prestream stalls.
2. **XeSS SDK 3.0.2 vs 2.1.1 compatibility:**
   - `libxess.dll` v3.0.2 works for **XeSS-SR** on Arc A750/A580 when `XeLL=0` and `XeSS-FG=0`.
   - Enabling `XeLL=1` or `XeSS-FG=1` with XeSS SDK 3.0.2 DLLs crashes immediately (`0x80000003` / `0xc0000005` in `libxess_fg.dll`). Gate XeLL/XeSS-FG cleanly and verify DLL versions / ABI!
3. **XeSS-FG struct ABI pitfall:** On Battlemage (`pepefroge` / `Serezha2704`, Issue #13), an uninitialized `pNext` tail in XeSS-FG caused coin-flip crashes vs working sessions. Always zero-initialize all FFI structs (`std::mem::zeroed()` + explicit `pNext = null`).
4. **iGPU (`xmx_enabled=false`, e.g. Meteor Lake):** Do not assume XMX availability solely from `VendorId == 0x8086`; fall back cleanly to DP4a XeSS or built-in/FSR upscaler when XMX is unavailable.

---

## 3. Hardware Matrix & VRAM / Capability Notes

| Intel GPU Family | Example Models | VRAM | Wave Sizes | Notes from Community Reports |
|---|---|---|---|---|
| **Alchemist (Xe-HPG)** | A580, A750 (8 GB), A770 (16 GB) | 8–16 GB | Min 8 / Max 32 | 1M descriptor heap cap; A580/A750 need bounded mip cache (`LARP_KEPT_MIPS_MB=512`), A770 16 GB should NOT get aggressive 8 GB mip caps; A750 needs `mesh_rest` against `0x887A0006`. |
| **Battlemage (Xe2)** | B570 (10 GB), B580 (12 GB), Pro B60 (24 GB) | 10–24 GB | Min 16 / Max 32 | Rejects `WaveSize(64)` (`E_INVALIDARG`). Aggressive 8 GB mip-dropping starves B580 (`#1`, `dengarIicdk`) — scale `LARP_KEPT_MIPS_MB` by adapter VRAM. Watch for black interiors / blown-out sun (`#24`, `larp #158`) and `mesh_rest` (`#1`, `#19`). |
| **Meteor Lake / Lunar Lake iGPU** | Core Ultra 155H (Xe-LPG), Arc 140V (Xe2) | Shared (16 GB) | 16..32 (140V) | No ReBAR, no XMX on Meteor Lake (`#12`). Needs low-overhead memory path and optional non-XMX upscaler. |

- **ReBAR detection note (`#1`, `RenAyamia`):** On some B580 setups (e.g. Acer cards / driver `32.0.101.8826`), GPU-Z reports ReBAR enabled while D3D12/igdext telemetry reported `rebar_ready=false`. Probe Intel `igdext64.dll` CPU-Visible VRAM defensively before enabling `Kind::IntelCvv` in `host.rs::card_mapped_buffer_as`.
- **Win10 Agility SDK + CVV:** `larp`'s `host.rs::card_mapped_buffer_as` already separates `Kind::GpuUpload` vs `Kind::Cvv` (NVAPI). Adding `Kind::IntelCvv` (`INTC_D3D12_HEAP_FLAG_CPU_VISIBLE_VRAM`) plugs directly into that abstraction for Windows 10 ReBAR systems.

---

## 4. Upstream `gamingwithhomie/larp` Open Perf PRs to Track for Intel Arc

These open PRs on `gamingwithhomie/larp` directly target Wave32 hosts and GPU/CPU bottlenecks relevant to Arc A580 (32-lane SIMD32 GRF cliff + 8 MB L2):

1. **`larp` PR #773 (`LARP_MESH_LS32`)** — Folds compact `[128,1,1]` mesh shaders (`<= 8 KiB` output, no LDS/barriers/UAV) into single-wave `[32,1,1]` loops + folds `v_mbcnt(-1)`. Reduces workgroup/register overhead on 32-lane GPUs.
2. **`larp` PR #772 (`LARP_W32_BARRIER_OPT`)** — Eliminates redundant Wave32 barriers and merges paired `exchange_halves` from 4 barriers to 2. *Test carefully on Intel Arc so it never weakens `intra_wave_lds` or `meeting_mode` (`1 | 8`).*
3. **`larp` PR #771 (`LARP_SCOPED_COPY_BARRIER`)** — Splits buffer-only copy barriers from `SYNC_ALL` texture copy waits (with RTAS sync preserved when RT is active).
4. **`larp` PR #779** — Cache-aware unique shader pre-translation + in-memory on-disk blob index (`known_on_disk`) to cut startup warmup time.

---

## 5. Recommended Priority Order on `larp-intel-arc`

1. **First live boot on Arc A580 (Win10):** Verify Agility SDK 1.620, 1M view heap, `shader-replace`, DXR 1.1 RT (`LARP_RT=1` vs `0`), FPS, and check whether `igc64.dll` ICE (`#735`) or mesh-pipeline hang (`#25` / `#1237`) reproduces.
2. **Port `mesh_rest` (from `VIctory-Intel-Arc` PR #25)** if any `0x887A0005` / `0x887A0006` hang occurs on A580/A750/B580.
3. **Add `Kind::IntelCvv` (`igdext64.dll`)** into `host.rs::card_mapped_buffer_as` for Windows 10 ReBAR zero-copy card memory.
4. **Port Intel XeSS-SR (XMX) + XeLL** into `larp-gpu`'s upscaler stack (`dlss.rs` / `fsr.rs` pattern), keeping strict DLL-load guards and zero-initialized FFI structs.
5. **Evaluate upstream perf PRs (#773, #771, #772, #779)** and add VRAM-aware launcher presets (8 GB A580/A750 vs 12–16 GB B580/A770).
