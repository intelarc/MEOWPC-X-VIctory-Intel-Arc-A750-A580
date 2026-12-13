# Why the A750 draws ~105 W of 190 W (10-12 Dec 2026)

Larp On Arc runs at about 9-14 fps on an Arc A750 while the card draws only ~105 W. This page is what we measured, what we ruled out and what is still open. The tools are in [`tools/intel/counters`](../tools/intel/counters/README.md).

**Setup unless said otherwise:** A750 8 GB, driver 32.0.101.9175, Windows 11, i7-13700K, Series S profile, 1920x1080 output, XeSS Ultra Performance (renders at 640x368), frame generation off, code of `4e7dad0e9` plus diagnostics that were switched off. The test save loads indoors. Words used below: *measured*, *inferred* (fits the data, not proven), *open*.

## Update, 12 Dec: command allocators, and corrected RT figures
- **Opening command lists held the frame back.** One allocator per host list (`LARP_ALLOCATOR_PER_LIST`, a Battlemage workaround) kept the driver making and freeing memory in `Reset`: 50-60% of the title's render and recording threads' running time. Shared allocators, two runs each on the same turning view: RT on 10.5 / 10.3 -> 11.8 / 12.3 fps, RT off 11.9 / 13.1 -> 17.9 / 18.2 fps (*measured*). Now the default on Alchemist; Battlemage is unchanged.
- **The RT-on figures further down were taken with three lighting shaders missing** (wrongly listed in `warm-bad.txt` by a test build). With them back and allocators shared, one run each:

| Run (A750, Series S, 1080p, XeSS Ultra Performance) | fps median | GpuBusy | XveActive | XveStall | empty |
|---|---|---|---|---|---|
| RT on | 10.6 | 99.6% | 4.6% | 24.6% | ~71% |
| RT off | 16.8 | 99.9% | 7.2% | 29.6% | ~63% |

- With RT off the card is now the limit. Skipping `915ed81e` + `87df9971` gives 17.9 / 17.7 -> 19.3 / 19.5 fps but breaks the picture (black blocks), so ~1.6 fps is the most a faster version could gain.

## Short answer

About **70% of the card's shader units hold no thread at all** on average, with ray tracing on or off (*measured*). The driver's "97% busy" only says that the queue is not empty. The card runs at full clock (2.39 GHz) the whole time.

Memory bandwidth (~24 of 512 GB/s), samplers (0.02% bottleneck) and vertex work (under 5%) are not the limit.

## Hardware counters

Read live with Intel's Metrics Discovery library; nothing is injected and no shader is recompiled.

| Run | fps (median) | Draws a frame | Card busy | Units active | Units stalled | Units empty |
|---|---|---|---|---|---|---|
| RT on, run 1 | 11.2 | ~7,470 | 91-98% | 4.8% | 25.4% | ~70% |
| RT on, run 2 | 11.2 | ~7,440 | 98-99% | 4.8% | 25.6% | ~70% |
| RT off, run 1 | 12.0 | ~7,460 | 82-88% | 5.3% | 23.9% | ~71% |
| RT off, run 2 | 13.2 | ~5,530 | 85-89% | 5.8% | 24.5% | ~70% |
| A580, RT off, XeSS Quality (SEEO) | 18-18.8 | 7,300-8,000 | 99.6% | 14.5% | 45.2% | 40.3% |

The A580 row is not like for like: XeSS Quality gives the card more pixels to work on.

How full the card is over time, from a sample every 0.053 ms (RT on, run 1):

| Units in use (active + stalled) | Share of the time |
|---|---|
| Card idle | 2.3% |
| Under 1% | 25.6% |
| 1-10% | 17.6% |
| 10-30% | 14.7% |
| 30-60% | 17.0% |
| 60% and more | 22.8% (16% active, 69% stalled) |

So the card is mostly empty, and mostly waiting when it is full. With RT off it is completely idle for another 11-16% of the time.

## Three long gaps in a frame

1. **~7-11 ms, about 300 compute threads in all. RT only:** gone with `LARP_RT=0` (*measured*). A candidate is a chain of about 15 small indirect compute shaders that runs three times a frame (`9a6eb0b3`, `3b9d6c2d`, `d7792cca`, `d0130073`, `230256e2`, `9dc1b864`, `44dfb4c9`, `6c86597c` and others, 0.15-0.3 ms each): its place in the frame roughly fits. *Not confirmed.*
2. **~6-8 ms with 2-4 threads on the whole card: `87df99711607dd60` and `915ed81ea580a276`** (`CS_Gather_Classified`, both in the 32 KiB scratch bucket by SEEO's blob parser). The gap goes away when both are skipped with `LARP_SKIP_PIPELINES` (*measured*).
3. **~3.4 ms, up to 8, with no threads and ~16.5 MB written.** In nearly every frame with RT off, some with RT on. A copy or a clear; which one is *open*.

### What removing gap 2 is worth

| Both shaders skipped | fps (median) | Draws | Same-load run without the skip |
|---|---|---|---|
| RT off, run 1 | 12.2 | ~7,460 | 12.0 |
| RT off, run 2 | 12.4 | ~7,500 | 12.0 |
| RT on, run 1 | 12.1 | ~5,430 | none, not comparable |
| RT on, run 2 | 12.5 | ~5,330 | none, not comparable |

With RT off, ~7 ms less card work gave only 0.2-0.4 fps, and the card idled more instead. Something outside the card also paces those frames (*inferred*). The gain with RT on is *open*.

## Work in a frame (per-dispatch timestamps, RT on, 11 Dec)

| Kind | Jobs a frame | Card time a frame |
|---|---|---|
| Compute launched indirectly | 2,154 | 35.3 ms |
| Draws and the layer's own work | 2,412 | 24.5 ms |
| Compute launched directly | 1,095 | 21.7 ms |

- 780 direct dispatches a frame start fewer than 4,096 threads each and take 9.7 ms together. `e30970f1` alone runs ~250 times a frame with one group of 32.
- The work is spread wide: the top 37 kinds are 50% of the card time, the top 133 are 80%.
- Timestamps sit between marks, so these figures cannot show work that overlaps.

## Tried, no gain

| Tried | Result |
|---|---|
| Layer's UAV barriers off (`LARP_UAV_SYNC=off`) | 11.1-11.3 vs 10.8-11.4 fps |
| Joining the fed graphics heap's small copies (gap up to 4 KiB, ~6,000 -> ~115 copies a frame) | RT on 10.6 / 9.6 vs 10.4 / 9.6 fps; RT off 12.4 / 12.4 vs 12.9 / 13.0. Our version re-reads title memory. SEEO's, with a mirror, gained 16.45 -> 17.29 fps on the A580 in a heavier scene |
| Lower memory budget (`--card-budget 5000`) | 10.5-10.9 fps |
| XeLL off | no gain |
| Async compute (`LARP_SUBRENDER_WORKERS=5`) | 9.3-10.9 fps, more spikes. The second queue is a DIRECT one, so the work never overlaps |
| Upstream's CFG simplification and float phi retyping (`3cc15173f`, `c63f5980c`) | 10.1 / 10.2 vs 10.5 fps; Intel's compiler needs 14 s to over a minute on some shaders |
| Native f32 -> f16 | 8 more compiler hangs; not benched |

The processor did not look like the limit by load (busiest thread 42% of a core, ~3.1 of 24 cores in use), but that does not rule out the frame *waiting* on it: see gap 2.

## Profilers with larp on Arc

- **Intel GPA 25.1:** frame capture crashes larp within seconds (5 of 5 runs, access violation in D3D12Core called from `list::clear_rtv`). Injection without the capture layer works: pass `--disable-io-redirect`, or larp's log stays empty.
- **PIX 2612.02 GPU capture (`LARP_PIX=1`):** cached pipelines were compiled again, ~1,020 in 3 minutes on the loading screen. Prebuild into a separate `LARP_CACHE_DIR` first. We have no capture yet.
- **Metrics Discovery** (the tools here) works as a normal user with the game untouched.

## Measuring: traps

- **`LARP_FRAME_PROF=1` runs showed a solid white window** (2 of 2) while the game ran on; 9 of 9 runs without it were normal. Cause *open*.
- **The test save settles at ~7,450 or ~5,450 draws a frame,** at random per run and worth about 1 fps. Compare only runs with equal draws.
- The first 15-20 s in the world are an intro pan. Alternate the builds (A B A B) and give every run's figure.

## Next

1. Find what the card waits for with RT off.
2. Confirm the shaders of the RT gap by skipping them.
3. Test SEEO's `WaveReadLaneFirst` spill fix for `CS_Gather_Classified` with RT on, at equal draws.
