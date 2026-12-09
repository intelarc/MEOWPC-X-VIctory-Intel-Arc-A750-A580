// host_wave.hlsli: the host wave a replacement with ray queries runs in.
//
// The replacements that trace (README "Ray tracing") are written for host waves of 32 lanes:
// [WaveSize(32)], a console wave of 32 as one host wave, one of 64 as two. LARP_HOST_WAVE (32 unless
// the build names another: 16) is the size they declare. With 32 nothing here changes anything: the
// macros below are empty or the value itself, and the compiled container is what it was.
//
// Why 16: Intel's Xe2 cards (Arc B-series) run ray queries 8 or 16 lanes wide. A compute program that
// declares 32 is compiled 32 wide by the driver, and its first dispatch with a ray query does not
// come back: the driver resets the engine and the device is removed (Mesa ANV, December 2026:
// "Engine reset: engine_class=rcs", "Timedout job"). A program that declares 16 runs.
//
// With 16 a console wave of 32 runs as two host waves, each of which sees its own 16 lanes and the
// other 16 as lanes that are not active. The code keeps its console lane numbers:
//
// - WaveGetLaneIndex() is the console lane (0..31): the thread's index in its group, which is what
//   the host lane was with waves of 32 (a host wave holds consecutive threads; the code this was made
//   from says so itself, `first thread & ~31` + lane).
// - WaveActiveBallot(c).x has the wave's bits at its console lanes (the host's ballot moved up by the
//   wave's first console lane): `firstbitlow(ballot) == lane` elects a lane of this host wave, and
//   `countbits(ballot & (lanes below))` ranks within it.
// - WaveReadLaneAt(v, lane) takes a console lane and reads this host wave's lane for it. The lanes the
//   code names are its own wave's: the first set bit of its ballot, or a lane of its own quad of four.
// - WaveReadLaneFirst, WaveActiveSum, WaveActiveMin, WaveActiveMax and WaveActiveCountBits are the
//   host's, over the 16 lanes.
//
// What differs from one wave of 32: what the code does once a wave (an election, a sum, a minimum) it
// does once for each 16 lanes. A lane's own work is the same.
//
// The three places a replacement names this file's macros beside the include:
// - LARP_WAVE_ENTER(i) at the start of `main`, with the thread's SV_GroupIndex;
// - LARP_WAVE_BASE(v) around the group-shared counter that numbers the host waves of a group of 64
//   threads (each wave's lane 0 adds 32 and the wave reads what was there): with 16 the wave's console
//   wave is told by its threads' indices, as four host waves cannot be numbered by one add each;
// - LARP_STORE_OR(slot, ballot) and LARP_STORE_ADD(slot, sum) where a host wave leaves its ballot or
//   its sum in group-shared memory for the group's other wave: with 16 two host waves leave them for
//   one console wave's half, so the slot is cleared and they are combined.

#ifndef LARP_HOST_WAVE_HLSLI
#define LARP_HOST_WAVE_HLSLI

#include "rq_budget.hlsli"

#ifndef LARP_HOST_WAVE
#define LARP_HOST_WAVE 16
#endif

#if LARP_HOST_WAVE == 32

#define LARP_WAVE_ENTER(i)
#define LARP_WAVE_BASE(v) (v)
#define LARP_STORE_OR(slot, v) slot = (v)
#define LARP_STORE_ADD(slot, v) slot = (v)

#else

// The thread's index in its group (SV_GroupIndex), set by LARP_WAVE_ENTER.
static uint larp_thread;

// The console lane of this host wave's lane 0 (0 or 16 with waves of 16).
uint larp_wave_start() { return (larp_thread - WaveGetLaneIndex()) & 31u; }
// This thread's console lane.
uint larp_console_lane() { return larp_thread & 31u; }
// A host ballot at its console lanes.
uint4 larp_console_ballot(uint4 host) { return uint4(host.x << larp_wave_start(), 0u, 0u, 0u); }
// The host lane of a console lane of this wave.
uint larp_host_lane(uint console) { return (console - larp_wave_start()) & (LARP_HOST_WAVE - 1u); }

#define LARP_WAVE_ENTER(i) larp_thread = (i)
#define LARP_WAVE_BASE(v) (larp_thread & 4294967264u)
#define LARP_STORE_OR(slot, v) { if (larp_console_lane() == 0u) { slot = 0u; } GroupMemoryBarrierWithGroupSync(); InterlockedOr(slot, (v)); }
#define LARP_STORE_ADD(slot, v) { if (larp_console_lane() == 0u) { slot = 0u; } GroupMemoryBarrierWithGroupSync(); if (WaveIsFirstLane()) { InterlockedAdd(slot, (v)); } }

// From here on the three names are the console's. A macro's own name in its text is not expanded
// again, so each still ends at the host's intrinsic.
#define WaveGetLaneIndex() larp_console_lane()
#define WaveActiveBallot(c) larp_console_ballot(WaveActiveBallot(c))
#define WaveReadLaneAt(v, lane) WaveReadLaneAt(v, larp_host_lane(lane))

#endif

#endif
