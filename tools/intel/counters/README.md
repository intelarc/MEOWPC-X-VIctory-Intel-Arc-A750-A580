# Live hardware counters on Intel Arc

Reads how busy the card's shader units really are while larp runs: units active, stalled and empty, threads started, memory traffic. It uses the Metrics Discovery library that comes with Intel's driver (`igdmd64.dll`). Nothing is injected into the game, no shader is recompiled, and it needed no admin rights on an A750 (driver 32.0.101.9175). Results so far: [`docs_intel/A750_GPU_COUNTERS.md`](../../../docs_intel/A750_GPU_COUNTERS.md).

| File | What it does |
|---|---|
| `oaprobe.cpp` | The reader. Interfaces declared after Intel's public `metrics_discovery_api.h` (MIT) |
| `build.ps1` | Builds `oaprobe.exe` (Visual Studio 2022 C++ tools) |
| `larp-counters.ps1` | One unattended run: start larp, wait for the world, check the window, sample, close |
| `window-shot.ps1` | Saves what the larp window shows and prints its brightness (0-1) |
| `idle.py` | How full the card is over time, from a fine sample |
| `gaps.py` | Each long stretch where the card is nearly empty, with the threads and traffic in it |

## Use

```powershell
tools\intel\counters\build.ps1
```

```powershell
tools\intel\counters\larp-counters.ps1 -Game C:\path\to\game -Data C:\path\to\test-data -Name rt -Out C:\path\to\out
```

`-Data` should be a copy of your data folder: the run may save. `-NoRt` turns ray tracing off, `-Set 'K=V;K=V'` adds switches, `-Exe` picks a build other than `target\release\larp.exe`. Close the game first.

```powershell
python tools\intel\counters\idle.py C:\path\to\out\rt-<time>.csv
```

```powershell
python tools\intel\counters\gaps.py C:\path\to\out\rt-<time>.csv 1 10
```

`1` is the shortest gap to list in ms, `10` the share of units in use that still counts as empty, in percent.

The reader alone, with any game running:

```powershell
tools\intel\counters\oaprobe.exe run RenderBasic 8 1000
```

`oaprobe.exe list` names the metric sets and `oaprobe.exe metrics <Set>` explains one.

## Reading the figures

- `GpuBusy` only says that work is queued. Empty units = 100 - `XveActive` - `XveStall`.
- The counters cover the whole card, so close other programs that draw.
- To tie a gap to a shader, skip it with `LARP_SKIP_PIPELINES` and see whether the gap goes.
- Compare runs only at equal draws a frame, and leave `LARP_FRAME_PROF` off: it gave us a white window.
- Some fields are constant on this driver and mean nothing (`Vdbox*Busy`, `Vebox*Busy` and `AnyComputeEngineBusy` read 100%).
