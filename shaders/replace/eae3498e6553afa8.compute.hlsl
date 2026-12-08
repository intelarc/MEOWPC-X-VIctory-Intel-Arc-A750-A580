#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer table_lists : register(t252, space1);
ByteAddressBuffer view_shifts : register(t253, space1);

static const uint MAX_BYTE = 2147483584u;
static const uint MAX_ELEMENT = 134217727u;

groupshared uint s_counts[25];

uint list_word(uint table, uint b) { return table_lists.Load(((table + b) >> 5u) << 2u); }
uint view_shift(uint e) { return view_shifts.Load(min(e, 2097151u) << 2u); }

void divide(uint n, uint d, out uint q, out uint r) {
    precise float rd = 1.0f / float(d);
    precise float rds = 4294966784.0f * rd;
    uint e = uint(rds);
    q = uint((uint64_t(n) * uint64_t(e + uint((uint64_t(e) * uint64_t((0u - d) * e)) >> 32ull))) >> 32ull);
    r = n - q * d;
    if (d <= r) { r -= d; q += 1u; }
    if (d <= r) { r -= d; q += 1u; }
}

[numthreads(1024, 1, 1)]
void main(uint3 group_id : SV_GroupID, uint t : SV_GroupIndex) {
    uint4 u = ud[1u];
    uint table0 = u.x;
    uint table1 = u.y;
    uint group = group_id.x + u.z;

    if (t < 25u) {
        s_counts[t] = 0u;
    }
    GroupMemoryBarrierWithGroupSync();

    uint ce = list_word(table1, 96u);
    bool ce_heap = (ce >> 31u) != 0u;
    ByteAddressBuffer cv = ResourceDescriptorHeap[min(ce_heap ? HEAP_VIEW_SLOT : ce, NULL_SLOT)];
    uint4 k = cv.Load4(min(ce_heap ? (ce << 4u) : 0u, MAX_BYTE));
    uint count = k.y;
    uint width = k.z;

    uint gid = (group << 10u) + t;
    uint x, y;
    divide(gid, width, y, x);

    uint se = list_word(table1, 0u);
    uint ss = view_shift(se);
    ByteAddressBuffer sv = ResourceDescriptorHeap[min(se, NULL_SLOT)];
    float edge_x = asfloat(sv.Load(68u + ss));
    float edge_y = asfloat(sv.Load(72u + ss));

    uint mask = 0u;
    if (edge_x > float(x << 4u) && edge_y > float(y << 4u) && gid < count) {
        RWBuffer<float4> words = ResourceDescriptorHeap[min(list_word(table0, 1920u), NULL_SLOT)];
        uint word = asuint(words[min((count << 1u) + gid, MAX_ELEMENT)].x);
        if ((word & 1u) != 0u) {
            bool b10 = ((word >> 10u) & 1u) != 0u;
            bool b11 = ((word >> 11u) & 1u) != 0u;
            bool b13 = ((word >> 13u) & 1u) != 0u;
            bool a = (word & 0x200u) == 0u && ((word & 16u) | ((k.x >> 8u) & 1u)) != 0u;
            uint c0;
            if ((word & 2u) == 0u) {
                c0 = b11 ? (b10 ? 15u : (a ? 12u : 10u)) : (b10 ? 6u : (a ? 3u : 1u));
            } else {
                c0 = b11 ? (a ? (b10 ? 14u : 11u) : (b10 ? 13u : 9u)) : (a ? (b10 ? 5u : 2u) : (b10 ? 4u : 0u));
            }
            mask = 1u << c0;
            if ((word & 0x2004u) != 0u) {
                uint c1 = (((word >> 6u) & 1u) | 18u) + (b13 ? 2u : 0u);
                mask |= 1u << c1;
            }
        }
    }

    uint wave_mask = WaveActiveBitOr(mask);
    while (wave_mask != 0u) {
        uint c = firstbitlow(wave_mask);
        wave_mask &= wave_mask - 1u;
        uint cnt = WaveActiveCountBits((mask & (1u << c)) != 0u);
        if (WaveIsFirstLane()) {
            InterlockedAdd(s_counts[c], cnt);
        }
    }

    GroupMemoryBarrierWithGroupSync();

    if (t < 25u) {
        uint x0, y0;
        divide(group << 10u, width, y0, x0);
        if (edge_x > float(x0 << 4u) && edge_y > float(y0 << 4u) && (group << 10u) < count) {
            uint be = list_word(table1, 64u);
            uint bs = view_shift(be);
            RWByteAddressBuffer bv = ResourceDescriptorHeap[min(be, NULL_SLOT)];
            uint off = group * 100u + (t << 2u);
            uint off_s = off + bs;
            bv.Store(min(off_s < bs ? off : off_s, MAX_BYTE), s_counts[t]);
        }
    }
}
