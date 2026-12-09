// 2809db6c31de483d, compute: CS_GenerateRayBinOffsets (variant A, 64 x 1 x 1).
//
// Each thread processes 8 consecutive sub-bins [tid*8 .. tid*8+7] for ray bin `tid`
// (while tid < dims.x * dims.y): reads ray count `n` from table1+0x00, writes the
// running prefix offset to table1+0x60, and when n != 0 allocates `ceil(n / 32)` work
// items from the global atomic counter at table1+0x40 using wave-size-agnostic
// WaveActiveSum / WaveIsFirstLane / WavePrefixSum, then emits packed 32-bit work-item
// descriptors to table1+0x20.
//
// Written from the console ISA (0x0..0x838) and translated DXIL interface:
// user data b0 space0 (8 dwords: ud[1].y = table1, ud[1].z = group_base.x),
// t252 (table_lists), t253 (view_shifts), no samplers, no [WaveSize(32)], 0 barriers.

#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };

ByteAddressBuffer table_lists : register(t252, space1);
ByteAddressBuffer view_shifts : register(t253, space1);

static const uint MAX_BYTE = 2147483584u;
static const uint MAX_ELEMENT = 134217727u;

uint table_entry(uint table, uint b)
{
    return table_lists.Load(min(((table + b) >> 5u) << 2u, MAX_BYTE));
}

struct Cbv { uint slot; uint base; };
Cbv cbv_of(uint e)
{
    Cbv c;
    bool placed = (e >> 31u) != 0u;
    c.slot = min(placed ? HEAP_VIEW_SLOT : e, NULL_SLOT);
    c.base = placed ? (e << 4u) : 0u;
    return c;
}
uint cbv_u(Cbv c, uint off)
{
    ByteAddressBuffer b = ResourceDescriptorHeap[c.slot];
    return b.Load(min(c.base + off, MAX_BYTE));
}
uint2 cbv_u2(Cbv c, uint off)
{
    ByteAddressBuffer b = ResourceDescriptorHeap[c.slot];
    return b.Load2(min(c.base + off, MAX_BYTE));
}

struct Raw { uint slot; uint shift; };
Raw raw_of(uint e)
{
    Raw r;
    bool placed = (e >> 31u) != 0u;
    r.slot = min(placed ? HEAP_VIEW_SLOT : e, NULL_SLOT);
    r.shift = placed ? (e << 4u) : view_shifts.Load(min(min(e, 2097151u) << 2u, MAX_BYTE));
    return r;
}

[numthreads(64, 1, 1)]
void main(uint3 gid : SV_GroupID, uint gidx : SV_GroupIndex)
{
    uint table1 = ud[1].y;
    uint tid = ((gid.x + ud[1].z) << 6u) + gidx;

    Cbv cb = cbv_of(table_entry(table1, 0x80u));
    uint2 dims = cbv_u2(cb, 0x90u);
    if (tid >= dims.x * dims.y) return;

    uint stride_mul = cbv_u(cb, 0x1f4u);
    uint base_offset = (tid * stride_mul) << 15u;
    uint idx0 = tid << 3u;

    Buffer<float4> counts = ResourceDescriptorHeap[min(table_entry(table1, 0x00u), NULL_SLOT)];
    RWBuffer<float4> work_items = ResourceDescriptorHeap[min(table_entry(table1, 0x20u), NULL_SLOT)];
    Raw counter = raw_of(table_entry(table1, 0x40u));
    RWByteAddressBuffer counter_buf = ResourceDescriptorHeap[counter.slot];
    uint counter_off = min(counter.shift, MAX_BYTE);
    RWBuffer<float4> bin_offsets = ResourceDescriptorHeap[min(table_entry(table1, 0x60u), NULL_SLOT)];

    uint running_sum = 0u;
    for (uint k = 0u; k < 8u; ++k) {
        uint elem = min(idx0 + k, MAX_ELEMENT);
        uint n = asuint(counts.Load(int(elem)).x);
        bin_offsets[elem] = asfloat(running_sum).xxxx;

        if (n != 0u) {
            uint groups = (n + 31u) >> 5u;
            uint wave_total = WaveActiveSum(groups);
            uint wave_base = 0u;
            if (WaveIsFirstLane()) {
                counter_buf.InterlockedAdd(counter_off, wave_total, wave_base);
            }
            uint lane_off = WaveReadLaneFirst(wave_base) + WavePrefixSum(groups);

            if (groups != 0u) {
                uint last_j = groups - 1u;
                uint n_hi = n << 27u;
                for (uint j = 0u; j < groups; ++j) {
                    uint word = (((j << 5u) + running_sum + base_offset) & 0x07ffffffu)
                              | ((j == last_j) ? n_hi : 0u);
                    work_items[min(lane_off + j, MAX_ELEMENT)] = asfloat(word).xxxx;
                }
            }
            running_sum += n;
        }
    }
}
