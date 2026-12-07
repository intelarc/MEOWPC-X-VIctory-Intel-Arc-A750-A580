// b22a16a178976e1b, compute: CS_TransposeVecMatMulAlignedOperation (256 x 1 x 1).
//
// Computes a 16-row x 256-column FP16 tile of y[row] += dot(M[row, col..col+255], x[col..col+255])
// (4 subgroups of 64 lanes x 4 rows per subgroup; each lane handles 4 consecutive columns).
// Replaces the translated Wave32 / 16-barrier / software-FP16-rounding form with a wave-size-
// agnostic 1-barrier HLSL implementation so Intel Arc A580 executes at native SIMD16/SIMD8.
//
// Interface (from translation):
//   cbuffer UserData (b0, space0): 8 dwords (ud[1].x = table 0, ud[1].y = Other(260) groupBaseX)
//   t252, space1: table_lists (table 0 +0 mat, +32 vec, +64 out, +96 params CBV)

#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer table_lists : register(t252, space1);

uint table_entry(uint byte_offset) {
    return table_lists.Load(((ud[1].x + byte_offset) >> 5u) << 2u);
}

uint4 table_cbv(uint entry, uint row) {
    if ((entry & 0x80000000u) != 0u) {
        ByteAddressBuffer heap = ResourceDescriptorHeap[HEAP_VIEW_SLOT];
        uint addr = min((entry << 4u) + (row << 4u), 2147483584u);
        return heap.Load4(addr);
    }
    ByteAddressBuffer cb = ResourceDescriptorHeap[min(entry, NULL_SLOT)];
    return cb.Load4(row << 4u);
}

groupshared float4 s_partial[64];

[numthreads(256, 1, 1)]
void main(uint3 group_id : SV_GroupID, uint tid : SV_GroupIndex) {
    uint gid = group_id.x + ud[1].y;

    uint cbv_entry = table_entry(96u);
    uint4 row1 = table_cbv(cbv_entry, 1u);
    uint has_vec = row1.x;
    uint n_cols = row1.y;
    uint m_rows = row1.z;
    uint k_tile = row1.w;

    uint col_tile = k_tile << 8u;
    if (col_tile >= n_cols || (gid << 4u) >= m_rows) {
        return;
    }

    uint4 row0 = table_cbv(cbv_entry, 0u);
    uint out_base = row0.x << 3u;
    uint in_base = row0.y << 3u;
    uint mat_base = row0.z << 3u;

    uint sub = tid >> 6u;
    uint lane = tid & 63u;
    uint col = col_tile + (lane << 2u);

    float4 v = float4(0.0, 0.0, 0.0, 0.0);
    if (col < n_cols && has_vec != 0u) {
        uint rem = min(4u, n_cols - col);
        uint vec_slot = min(table_entry(32u), NULL_SLOT);
        RWBuffer<uint4> vec_buf = ResourceDescriptorHeap[vec_slot];
        uint4 raw = vec_buf[min((in_base + col) >> 2u, 134217727u)];
        v.x = f16tof32(raw.x);
        v.y = (rem >= 2u) ? f16tof32(raw.y) : 0.0;
        v.z = (rem >= 3u) ? f16tof32(raw.z) : 0.0;
        v.w = (rem >= 4u) ? f16tof32(raw.w) : 0.0;
    }

    float d0 = 0.0;
    float d1 = 0.0;
    float d2 = 0.0;
    float d3 = 0.0;
    uint base_row = (gid << 4u) + sub;
    if (col < n_cols && has_vec != 0u) {
        uint mat_slot = min(table_entry(0u), NULL_SLOT);
        RWBuffer<uint4> mat_buf = ResourceDescriptorHeap[mat_slot];
        [unroll]
        for (uint r = 0u; r < 4u; ++r) {
            uint row = base_row + (r << 2u);
            if (row < m_rows) {
                uint idx = (mat_base + row * n_cols + col) >> 2u;
                uint4 raw = mat_buf[min(idx, 134217727u)];
                float4 m = float4(f16tof32(raw.x), f16tof32(raw.y), f16tof32(raw.z), f16tof32(raw.w));
                float dp = dot(v, m);
                if (r == 0u) d0 = dp;
                else if (r == 1u) d1 = dp;
                else if (r == 2u) d2 = dp;
                else d3 = dp;
            }
        }
    }

    uint w_count = WaveGetLaneCount();
    uint waves_per_sub = max(1u, 64u / w_count);
    float4 wsum = float4(
        WaveActiveSum(d0),
        WaveActiveSum(d1),
        WaveActiveSum(d2),
        WaveActiveSum(d3)
    );
    if (WaveIsFirstLane()) {
        s_partial[sub * 16u + (lane / w_count)] = wsum;
    }
    GroupMemoryBarrierWithGroupSync();

    if (tid < 16u) {
        uint out_sub = tid & 3u;
        uint out_r = tid >> 2u;
        uint row = (gid << 4u) + (out_r << 2u) + out_sub;
        if (row < m_rows) {
            float total = 0.0;
            uint sbase = out_sub * 16u;
            for (uint w = 0u; w < waves_per_sub; ++w) {
                total += s_partial[sbase + w][out_r];
            }
            uint out_slot = min(table_entry(64u), NULL_SLOT);
            RWBuffer<uint4> out_buf = ResourceDescriptorHeap[out_slot];
            uint out_idx = min(out_base + row, 134217727u);
            float prev = (k_tile != 0u) ? f16tof32(out_buf[out_idx].x) : 0.0;
            uint h = f32tof16(total + prev);
            out_buf[out_idx] = uint4(h, h, h, h);
        }
    }
}
