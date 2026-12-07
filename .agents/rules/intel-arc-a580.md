---
trigger: always_on
description: Target platform invariants and verification rules for porting larp (GTA VI Xbox Series S D3D12.X) to Intel Arc A580 8GB on Windows 10 + Agility SDK 1.620 + DXC 1.9.
---

# Target Platform Contract: Intel Arc A580 8GB (`larp`, Win10 + Agility SDK 1.620)

You are porting `larp` (`crates/larp-shader`, `crates/larp-gpu`, `crates/larp-hle`, `apps/larp`, branch `intel-arc`) running GTA VI (`C:\RDPUserFiles\MysteryGame\game_scarlett_master.exe`, `--console series-s`, 720p + XeSS + RT ON) to **Intel Arc A580 8 GB (Xe-HPG / ACM-G10, Device ID `0x56A2`, ReBAR ON)** on **Windows 10 x64**.

## 1. Hardware & OS Ground Truth
- **Windows 10 + Agility SDK 1.620 + DXC 1.9:** Use bundled `D3D12\D3D12Core.dll` and Windows SDK DXC 1.9 (`10.0.26100.0\x64\dxc.exe` + `dxil.dll`). Native `D3D12_HEAP_TYPE_GPU_UPLOAD` is unsupported on Win10 WDDM; use Intel `igdext64.dll` CPU Visible VRAM (`INTC_D3D12_HEAP_FLAG_CPU_VISIBLE_VRAM`) with `UPLOAD`/`DEFAULT` fallback.
- **Arc A580 (Xe-HPG) Limits:** 24 Xe-cores, **8 GB GDDR6**, **8 MB L2 cache** (half of A770), 192 KB unified L1/SLM per Xe-core, **1,000,000 CBV/SRV/UAV descriptor heap cap**.
- **GRF Spilling Cliff:** At `SIMD32`, only ~32 scalar 32-bit regs/lane fit before spilling into 8 MB L2 (`SIMD16` = 64, `SIMD8` = 128). Avoid `[WaveSize(32)]` wherever wave-size independence is legal.
- **Hard Exclusions:** No FP64, no Work Graphs (SM 6.8), no DXR 1.2 SER/OMM, no `atomic_typed64` on 64-bit typed UAVs.

## 2. Mandatory Arc A580 Stability & Correctness Invariants
1. **Zero-Invalidation Blob Cache Discipline (~81k warmed PSOs = 60 min full prebuild):**
   - Never modify shared `crates/larp-shader` graphics/mesh emit paths or `Lower::new` when tuning compute shaders. Any uniformity/lowering analysis for unpinning must run lazily **only** for shaders that actually unpin to `Wave=NONE`, leaving pinned Wave32 shaders bit-identical.
   - Prefer hand-written compute replacements under `shaders/replace/<16hex>.compute.hlsl` (invalidates 0 graphics blobs and only the replaced compute blobs; warms in ~11 s via `--prebuild-compute`).
2. **Intel Arc Visual & Compiler Guardrails:**
   - Keep `alias_share = 0` on Intel Arc (placed-resource aliasing corrupts XeSS/color buffers until mode toggle).
   - Under `local_var_wave` (`Wave=NONE`), always mask `v_readlane_b32` lane index by `waveGetLaneCount() - 1` (never hardcoded `31`) to prevent SIMD8/16 out-of-bounds shadow artifacts.
   - Do not strip early-outs (`without_skips(true)`) on heavy compute shaders (`dxil.len() > 135_000 || ir::left(p).len() >= 100`).
   - Keep `LARP_D3D12_BACKGROUND=0` and `IgcGate` concurrency `2` at runtime; use `LARP_INTEL_BLOB_STAGE2=stage1` during offline prebuilds.
3. **8 GB VRAM Discipline (No Quality Degradation):**
   - Keep `LARP_KEPT_MIPS_MB=64`, read-only CVV mapped window cap `192 MiB`, and drop old XeSS generation (`inner.generation = None`) before allocating a new one on quality switches.
   - Target `<6.4 GiB` resident VRAM without downgrading port graphics settings.

## 3. Verification & Documentation Workflow
- **Unit tests & build:**
  - `cargo test --locked -p larp-shader --lib -- --skip emit::buffer_tests::gpu`
  - `cargo test --locked -p larp-gpu --lib -- --test-threads=1`
  - `cargo build --release --locked -p larp`
- **Offline DXC 1.9 + Live Arc A580 Pipeline Check:**
  - Run `larp.exe translate <dir> --validate --pipelines --list` with `LARP_HOST_MAX_WAVE=32`, `LARP_HOST_MIN_WAVE=8`, `LARP_HOST_INTEL=1`, `LARP_SHADER_REPLACE=<root>\target\shader-replace`, `LARP_DXIL=C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\dxil.dll`. Verify `refused=0` and `100%` pipelines created.
- **Pre-warm compute blobs:** `cmd /c launch_larp_arc_a580.cmd --prebuild-compute` (`unwritten_blobs=0`, `exit=0`).
- **Docs & Language:** Document completed milestones in English in `docs_intel/ARC_A580_PORT_LOG.md`; communicate with the user in Russian.
