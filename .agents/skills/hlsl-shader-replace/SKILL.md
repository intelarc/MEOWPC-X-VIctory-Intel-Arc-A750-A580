---
name: hlsl-shader-replace
description: >-
  Workflow for profiling heavy Xbox RDNA2 compute shaders in larp, decoding their
  ISA/DXIL bindings, writing wave-size-agnostic (Wave=NONE) HLSL replacements under
  shaders/replace/, and validating them with DXC 1.9 and live Intel Arc A580 pipelines.
  Use when replacing or optimizing GPU compute bottlenecks in larp without invalidating
  cached graphics PSO blobs.
---

# HLSL Compute Shader Replacement Runbook (`larp` / Intel Arc A580)

## 1. Profile & Extract Targets
1. Parse the latest `--profile` (`LARP_CARD_TIMES=1`) log in `logs/larp_arc_a580_*.log` using Python to rank Top-N compute passes by `ms/frame` (and cross-check `created-shaders.bin` / `%LOCALAPPDATA%\larp\cache\shaders\`).
2. Copy target `.dxbc` files into `<artifact_dir>/scratch/<batch>_audit/` and dump both:
   - Native RDNA2 ISA: `.\target\release\larp.exe dump <file.dxbc>` -> `<batch>_isa/<name>.isa`
   - Translated DXIL IR: `.\target\release\larp.exe translate <dir> --emit-dir <out>` + `dxc.exe -dumpbin <out/*.dxil>` -> `<batch>_dis/<name>.ll`
3. Inspect `!dx.resources`, `annotateHandle`, `dx.op.barrier`, `WaveSize`, and LDS usage before writing HLSL.

## 2. Exact `larp` Interface & Binding Rules (`crates/larp-gpu/src/shader_replace.rs`)
- Start every replacement `shaders/replace/<16hex>.compute.hlsl` with `#include "view_heap_layout.hlsli"`.
- Match `PSV0` bindings **1:1** with the translated shader (no `RTS0`, no extra unused root params):
  - `cbuffer UserData : register(b0, space0) { uint4 ud[N]; };` (`ud[1].x` = `table0`, `ud[1].y` = `table1`; include `ud[2]` / `ud[1].z` only if `b0` actually reads it).
  - `ByteAddressBuffer table_lists : register(t252, space1);`
  - `ByteAddressBuffer view_shifts : register(t253, space1);` (include only if translated shader declares `t253`).
  - `SamplerState sampK : register(sK, space0);` (only samplers actually used).
- Standard safe address helpers:
  - `static const uint MAX_BYTE = 2147483584u; static const uint MAX_ELEMENT = 134217727u;`
  - `list_word(table, byte_off)`: `table_lists.Load(min(((table + byte_off) >> 5u) << 2u, MAX_BYTE))`
  - `view_shift(e)`: `view_shifts.Load(min(e, 2097151u) << 2u)`
  - `shifted(sh, off)`: `uint a = off + sh; return min(a < sh ? off : a, MAX_BYTE);`
  - **Table CBV slots:** check `bool is_heap = (e >> 31u) != 0u;` -> index `min(is_heap ? HEAP_VIEW_SLOT : e, NULL_SLOT)` with base byte offset `is_heap ? (e << 4u) : 0u`.
- **Resource View Types (`host.half_views.clear()`):**
  - `shader_replace::apply` clears `host.half_views`. Verify native title format before choosing typed buffer element type:
    - Native `R16G16B16A16_UINT` / `R16_UINT` (e.g., face-network MatMul tensors): `RWBuffer<uint4>` / `Buffer<uint4>` + hardware `f16tof32`/`f32tof16`.
    - Standard `larp` typed buffers/textures (`TypedBuffer<4xF32>`, `RWTexture2D<4xF32>`): use `Buffer<float4>` / `RWBuffer<float4>` / `Texture2D<float4>` / `RWTexture2D<float4>` with `asuint`/`asfloat`.
    - Image atomics (`atomicBinOp.i32`): `RWTexture2D<uint>`.

## 3. Arc A580 (`Wave=NONE`) Optimization Patterns
- **Never emit `[WaveSize(32)]`**. Keep reductions valid for SIMD8, SIMD16, and SIMD32:
  - Replace `ds_swizzle`/`dpp8`/`permlanex16` wave trees with `WaveActiveMin`/`Max`/`Sum`/`BitOr`/`BitAnd` + `if (WaveIsFirstLane()) Interlocked*(s_var, ...)`.
  - For float min/max atomics across waves (handles negative floats safely), use order-preserving bit encoding:
    `f2u(f) = (u & 0x80000000u) ? ~u : (u | 0x80000000u)`, `u2f(u) = asfloat((u & 0x80000000u) ? (u & 0x7fffffffu) : ~u)`.
  - Replace `v_readfirstlane_b32` on partially active groups with `InterlockedMin(s_first_tid, tid)` or recomputation from `first_tid`.
- **IEEE-754 vs RDNA2 `v_mul_legacy_f32`:** RDNA2 `v_mul_legacy_f32(0, Inf) == 0`, whereas HLSL IEEE-754 produces `NaN`. Always guard `p2 > 0.0f` before `v * rsqrt(p2)`.
- **SLM hygiene:** Pad 2D tiles (`sA[64][17]`, `sA[32][9]`) to avoid bank conflicts; merge independent reductions into the same barrier pair (`2` barriers total whenever possible).

## 4. Build, Validate & Pre-Warm (Mandatory Checklist)
1. **Compile both heap variants (`1,000,000` & `2,097,152`):**
   `cargo build --release --locked -p larp`
2. **Validate with DXC 1.9 & live Arc A580 IGC pipelines:**
   ```powershell
   $env:LARP_HOST_MAX_WAVE='32'; $env:LARP_HOST_MIN_WAVE='8'; $env:LARP_HOST_INTEL='1'
   $env:LARP_SHADER_REPLACE='c:\RDPUserFiles\larp-intel-arc\target\shader-replace'
   $env:LARP_DXIL='C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\dxil.dll'
   .\target\release\larp.exe translate <audit_dir> --validate --pipelines --list
   ```
   Confirm `0 replacements refused`, `100% validated`, and `100% pipelines` created.
3. **Verify `Wave=NONE` and barrier/LDS stats** via Python calling `dxc.exe -dumpbin target\shader-replace\<hash>.compute.dxil`.
4. **Warm only the replaced compute blobs (~11 s):**
   `cmd /c launch_larp_arc_a580.cmd --prebuild-compute`
   Confirm `compiled == N` (only your replaced shaders), `unwritten_blobs=0`, `exit=0`.
5. **Log results** in `docs_intel/ARC_A580_PORT_LOG.md` (English).
