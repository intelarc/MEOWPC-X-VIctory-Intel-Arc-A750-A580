// Workgroup-wide (64-thread) wave-emulation helpers for Wave=NONE compute
// shaders (`[numthreads(64, 1, 1)]`) running across SIMD8/16/32 on Intel Arc.
// All helpers MUST be called from workgroup-uniform control flow.
#ifndef LARP_GROUP_WAVE64_HLSLI
#define LARP_GROUP_WAVE64_HLSLI

groupshared uint g_w64_u[10];
groupshared uint g_w64_mm[6];
groupshared float g_w64_fa[8];
groupshared float g_w64_fb[8];

bool GroupAll64(bool cond, uint tid)
{
    GroupMemoryBarrierWithGroupSync();
    if (tid == 0u) g_w64_u[6] = 1u;
    GroupMemoryBarrierWithGroupSync();
    if (!WaveActiveAllTrue(cond) && WaveIsFirstLane()) g_w64_u[6] = 0u;
    GroupMemoryBarrierWithGroupSync();
    return g_w64_u[6] != 0u;
}

bool GroupAny64(bool cond, uint tid)
{
    if (tid == 0u) g_w64_u[6] = 0u;
    GroupMemoryBarrierWithGroupSync();
    if (WaveActiveAnyTrue(cond) && WaveIsFirstLane()) g_w64_u[6] = 1u;
    GroupMemoryBarrierWithGroupSync();
    return g_w64_u[6] != 0u;
}

bool GroupAny64Slot(bool cond, uint tid, uint slot)
{
    uint idx = 8u + (slot & 1u);
    if (tid == 0u) g_w64_u[idx] = 0u;
    GroupMemoryBarrierWithGroupSync();
    if (WaveActiveAnyTrue(cond) && WaveIsFirstLane()) g_w64_u[idx] = 1u;
    GroupMemoryBarrierWithGroupSync();
    return g_w64_u[idx] != 0u;
}

uint _w64_f2u(float f)
{
    uint u = asuint(f);
    return (u & 0x80000000u) != 0u ? ~u : (u | 0x80000000u);
}

float _w64_u2f(uint u)
{
    return asfloat((u & 0x80000000u) != 0u ? (u & 0x7fffffffu) : ~u);
}

bool GroupMinMax3Any_64(inout float mn0, inout float mn1, inout float mn2,
                        inout float mx0, inout float mx1, inout float mx2,
                        bool any_cond, uint tid)
{
    if (tid < 3u) g_w64_mm[tid] = 0xffffffffu;
    else if (tid < 6u) g_w64_mm[tid] = 0u;
    else if (tid == 7u) g_w64_u[7] = 0u;
    GroupMemoryBarrierWithGroupSync();
    uint u_mn0 = _w64_f2u(WaveActiveMin(mn0));
    uint u_mn1 = _w64_f2u(WaveActiveMin(mn1));
    uint u_mn2 = _w64_f2u(WaveActiveMin(mn2));
    uint u_mx0 = _w64_f2u(WaveActiveMax(mx0));
    uint u_mx1 = _w64_f2u(WaveActiveMax(mx1));
    uint u_mx2 = _w64_f2u(WaveActiveMax(mx2));
    bool w_any = WaveActiveAnyTrue(any_cond);
    if (WaveIsFirstLane()) {
        uint prev;
        InterlockedMin(g_w64_mm[0], u_mn0, prev);
        InterlockedMin(g_w64_mm[1], u_mn1, prev);
        InterlockedMin(g_w64_mm[2], u_mn2, prev);
        InterlockedMax(g_w64_mm[3], u_mx0, prev);
        InterlockedMax(g_w64_mm[4], u_mx1, prev);
        InterlockedMax(g_w64_mm[5], u_mx2, prev);
        if (w_any) g_w64_u[7] = 1u;
    }
    GroupMemoryBarrierWithGroupSync();
    mn0 = _w64_u2f(g_w64_mm[0]);
    mn1 = _w64_u2f(g_w64_mm[1]);
    mn2 = _w64_u2f(g_w64_mm[2]);
    mx0 = _w64_u2f(g_w64_mm[3]);
    mx1 = _w64_u2f(g_w64_mm[4]);
    mx2 = _w64_u2f(g_w64_mm[5]);
    return g_w64_u[7] != 0u;
}

// Single-pass 2-barrier tile tail reduction: computes active 64-bit ballot,
// flag 64-bit ballot, whether active quantized values differ (min != max),
// and 64-lane sums of z and z^2 simultaneously.
void GroupTileTail_64(bool act, uint qval, float z, float z2, bool flag, uint tid,
                      out uint4 b_act, out bool any_diff,
                      out float sum_z, out float sum_z2, out uint4 b_flag)
{
    if (tid < 8u) {
        g_w64_fa[tid] = 0.0f;
        g_w64_fb[tid] = 0.0f;
        if (tid < 4u) g_w64_u[tid] = 0u;
        else if (tid == 4u) g_w64_u[4] = 0xffffffffu;
        else if (tid == 5u) g_w64_u[5] = 0u;
    }
    GroupMemoryBarrierWithGroupSync();
    uint lo_bit = (tid < 32u) ? (1u << tid) : 0u;
    uint hi_bit = (tid >= 32u) ? (1u << (tid - 32u)) : 0u;
    uint wa_lo = WaveActiveBitOr(act ? lo_bit : 0u);
    uint wa_hi = WaveActiveBitOr(act ? hi_bit : 0u);
    uint wf_lo = WaveActiveBitOr(flag ? lo_bit : 0u);
    uint wf_hi = WaveActiveBitOr(flag ? hi_bit : 0u);
    uint w_qmin = WaveActiveMin(act ? qval : 0xffffffffu);
    uint w_qmax = WaveActiveMax(act ? qval : 0u);
    float wz = WaveActiveSum(z);
    float wz2 = WaveActiveSum(z2);
    uint wid = WaveReadLaneFirst(tid) >> 3u;
    if (WaveIsFirstLane()) {
        uint prev;
        if (wa_lo != 0u) InterlockedOr(g_w64_u[0], wa_lo, prev);
        if (wa_hi != 0u) InterlockedOr(g_w64_u[1], wa_hi, prev);
        if (wf_lo != 0u) InterlockedOr(g_w64_u[2], wf_lo, prev);
        if (wf_hi != 0u) InterlockedOr(g_w64_u[3], wf_hi, prev);
        InterlockedMin(g_w64_u[4], w_qmin, prev);
        InterlockedMax(g_w64_u[5], w_qmax, prev);
        g_w64_fa[wid] = wz;
        g_w64_fb[wid] = wz2;
    }
    GroupMemoryBarrierWithGroupSync();
    b_act = uint4(g_w64_u[0], g_w64_u[1], 0u, 0u);
    b_flag = uint4(g_w64_u[2], g_w64_u[3], 0u, 0u);
    any_diff = g_w64_u[4] != g_w64_u[5];
    sum_z = (g_w64_fa[0] + g_w64_fa[1]) + (g_w64_fa[2] + g_w64_fa[3])
          + (g_w64_fa[4] + g_w64_fa[5]) + (g_w64_fa[6] + g_w64_fa[7]);
    sum_z2 = (g_w64_fb[0] + g_w64_fb[1]) + (g_w64_fb[2] + g_w64_fb[3])
           + (g_w64_fb[4] + g_w64_fb[5]) + (g_w64_fb[6] + g_w64_fb[7]);
}

#endif
