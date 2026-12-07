#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer table_lists : register(t252, space1);

static const uint MAX_BYTE = 2147483584u;
static const uint MAX_ELEMENT = 134217727u;

uint table_entry(uint byte_offset) {
    return table_lists.Load(((ud[1].x + byte_offset) >> 5u) << 2u);
}

uint4 table_cbv(uint entry, uint row) {
    if ((entry & 0x80000000u) != 0u) {
        ByteAddressBuffer heap = ResourceDescriptorHeap[HEAP_VIEW_SLOT];
        return heap.Load4(min((entry << 4u) + (row << 4u), MAX_BYTE));
    }
    ByteAddressBuffer cb = ResourceDescriptorHeap[min(entry, NULL_SLOT)];
    return cb.Load4(row << 4u);
}

groupshared uint2 sA[32][9];
groupshared uint2 sB[32][9];

[numthreads(8, 8, 1)]
void main(uint3 group_id : SV_GroupID, uint3 gtid : SV_GroupThreadID) {
    uint cbv_entry = table_entry(96u);
    uint4 row1 = table_cbv(cbv_entry, 1u);
    uint M = row1.x;
    uint K = row1.y;
    uint N = row1.z;
    uint k_tile = row1.w;

    uint k_start = k_tile << 8u;
    uint k_end = min(k_start + 256u, K);
    if (k_start >= k_end) {
        return;
    }

    uint4 row0 = table_cbv(cbv_entry, 0u);
    uint c_base = row0.x << 3u;
    uint a_base = row0.y << 3u;
    uint b_base = row0.z << 3u;

    uint row_base = (group_id.x << 5u) + (gtid.y << 2u);
    uint col_base = (group_id.y << 5u) + (gtid.x << 2u);

    RWBuffer<uint4> bufA = ResourceDescriptorHeap[min(table_entry(0u), NULL_SLOT)];
    RWBuffer<uint4> bufB = ResourceDescriptorHeap[min(table_entry(32u), NULL_SLOT)];

    float4 acc0 = float4(0.0, 0.0, 0.0, 0.0);
    float4 acc1 = float4(0.0, 0.0, 0.0, 0.0);
    float4 acc2 = float4(0.0, 0.0, 0.0, 0.0);
    float4 acc3 = float4(0.0, 0.0, 0.0, 0.0);

    uint ty4 = gtid.y << 2u;
    uint tx4 = gtid.x << 2u;

    for (uint ks = k_start; ks < k_end; ks += 32u) {
        uint k_col = ks + tx4;
        uint rem_k = (k_col < K) ? min(4u, K - k_col) : 0u;
        [unroll]
        for (uint r = 0u; r < 4u; ++r) {
            uint row = row_base + r;
            uint2 packed = uint2(0u, 0u);
            if (row < M && rem_k > 0u) {
                uint idx = a_base + row * K + k_col;
                uint h0 = bufA[min(idx, MAX_ELEMENT)].x & 0xffffu;
                uint h1 = (rem_k >= 2u) ? (bufA[min(idx + 1u, MAX_ELEMENT)].x & 0xffffu) : 0u;
                uint h2 = (rem_k >= 3u) ? (bufA[min(idx + 2u, MAX_ELEMENT)].x & 0xffffu) : 0u;
                uint h3 = (rem_k >= 4u) ? (bufA[min(idx + 3u, MAX_ELEMENT)].x & 0xffffu) : 0u;
                packed.x = h0 | (h1 << 16u);
                packed.y = h2 | (h3 << 16u);
            }
            sA[ty4 + r][gtid.x] = packed;
        }

        uint rem_n = (col_base < N) ? min(4u, N - col_base) : 0u;
        [unroll]
        for (uint d = 0u; d < 4u; ++d) {
            uint k_row = ks + ty4 + d;
            uint2 packed = uint2(0u, 0u);
            if (k_row < K && rem_n > 0u) {
                uint idx = b_base + k_row * N + col_base;
                uint h0 = bufB[min(idx, MAX_ELEMENT)].x & 0xffffu;
                uint h1 = (rem_n >= 2u) ? (bufB[min(idx + 1u, MAX_ELEMENT)].x & 0xffffu) : 0u;
                uint h2 = (rem_n >= 3u) ? (bufB[min(idx + 2u, MAX_ELEMENT)].x & 0xffffu) : 0u;
                uint h3 = (rem_n >= 4u) ? (bufB[min(idx + 3u, MAX_ELEMENT)].x & 0xffffu) : 0u;
                packed.x = h0 | (h1 << 16u);
                packed.y = h2 | (h3 << 16u);
            }
            sB[ty4 + d][gtid.x] = packed;
        }

        GroupMemoryBarrierWithGroupSync();

        for (uint kk = 0u; kk < 8u; ++kk) {
            uint2 a0p = sA[ty4 + 0u][kk];
            uint2 a1p = sA[ty4 + 1u][kk];
            uint2 a2p = sA[ty4 + 2u][kk];
            uint2 a3p = sA[ty4 + 3u][kk];
            uint kb = kk << 2u;

            uint2 bp0 = sB[kb + 0u][gtid.x];
            float4 b0 = float4(f16tof32(bp0.x), f16tof32(bp0.x >> 16u), f16tof32(bp0.y), f16tof32(bp0.y >> 16u));
            acc0 = mad(f16tof32(a0p.x), b0, acc0);
            acc1 = mad(f16tof32(a1p.x), b0, acc1);
            acc2 = mad(f16tof32(a2p.x), b0, acc2);
            acc3 = mad(f16tof32(a3p.x), b0, acc3);

            uint2 bp1 = sB[kb + 1u][gtid.x];
            float4 b1 = float4(f16tof32(bp1.x), f16tof32(bp1.x >> 16u), f16tof32(bp1.y), f16tof32(bp1.y >> 16u));
            acc0 = mad(f16tof32(a0p.x >> 16u), b1, acc0);
            acc1 = mad(f16tof32(a1p.x >> 16u), b1, acc1);
            acc2 = mad(f16tof32(a2p.x >> 16u), b1, acc2);
            acc3 = mad(f16tof32(a3p.x >> 16u), b1, acc3);

            uint2 bp2 = sB[kb + 2u][gtid.x];
            float4 b2 = float4(f16tof32(bp2.x), f16tof32(bp2.x >> 16u), f16tof32(bp2.y), f16tof32(bp2.y >> 16u));
            acc0 = mad(f16tof32(a0p.y), b2, acc0);
            acc1 = mad(f16tof32(a1p.y), b2, acc1);
            acc2 = mad(f16tof32(a2p.y), b2, acc2);
            acc3 = mad(f16tof32(a3p.y), b2, acc3);

            uint2 bp3 = sB[kb + 3u][gtid.x];
            float4 b3 = float4(f16tof32(bp3.x), f16tof32(bp3.x >> 16u), f16tof32(bp3.y), f16tof32(bp3.y >> 16u));
            acc0 = mad(f16tof32(a0p.y >> 16u), b3, acc0);
            acc1 = mad(f16tof32(a1p.y >> 16u), b3, acc1);
            acc2 = mad(f16tof32(a2p.y >> 16u), b3, acc2);
            acc3 = mad(f16tof32(a3p.y >> 16u), b3, acc3);
        }

        GroupMemoryBarrierWithGroupSync();
    }

    if (col_base < N) {
        RWBuffer<uint4> bufC = ResourceDescriptorHeap[min(table_entry(64u), NULL_SLOT)];
        uint rem_n = min(4u, N - col_base);
        float4 acc[4] = { acc0, acc1, acc2, acc3 };
        [unroll]
        for (uint r = 0u; r < 4u; ++r) {
            uint row = row_base + r;
            if (row < M) {
                uint base_idx = c_base + row * N + col_base;
                [unroll]
                for (uint dc = 0u; dc < 4u; ++dc) {
                    if (dc < rem_n) {
                        uint idx = min(base_idx + dc, MAX_ELEMENT);
                        float prev = f16tof32(bufC[idx].x);
                        uint h = f32tof16(prev + acc[r][dc]);
                        bufC[idx] = uint4(h, h, h, h);
                    }
                }
            }
        }
    }
}
