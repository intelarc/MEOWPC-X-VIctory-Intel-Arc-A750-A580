#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[3]; };
SamplerState imm_samp : register(s0, space0);
ByteAddressBuffer table_lists : register(t252, space1);
ByteAddressBuffer view_shifts : register(t253, space1);

static const uint MAX_BYTE = 2147483584u;
static const uint MAX_ELEMENT = 134217727u;

groupshared uint s_flags[2];

uint list_word(uint table, uint b) { return table_lists.Load(((table + b) >> 5u) << 2u); }
uint view_shift(uint e) { return view_shifts.Load(min(e, 2097151u) << 2u); }

uint shifted(uint sh, uint off) {
    uint s = off + sh;
    return min(s < sh ? off : s, MAX_BYTE);
}

uint4 table_cbv(uint entry, uint byte_off) {
    if ((entry & 0x80000000u) != 0u) {
        ByteAddressBuffer heap = ResourceDescriptorHeap[HEAP_VIEW_SLOT];
        return heap.Load4(min((entry << 4u) + byte_off, MAX_BYTE));
    }
    ByteAddressBuffer cb = ResourceDescriptorHeap[min(entry, NULL_SLOT)];
    return cb.Load4(byte_off);
}

bool alpha_matches(float v) {
    uint id = uint(v * 255.0f) & 31u;
    return id == 2u || id == 13u;
}

[numthreads(8, 8, 1)]
void main(uint3 group_id : SV_GroupID, uint3 gtid : SV_GroupThreadID) {
    uint table0 = ud[1u].x;
    uint table1 = ud[1u].y;
    uint mode_flag = ud[2u].y;
    bool is_first = (gtid.x == 0u && gtid.y == 0u);

    if (is_first) {
        s_flags[0] = 0u;
        s_flags[1] = 0u;
    }
    GroupMemoryBarrierWithGroupSync();

    uint x = (group_id.x << 3u) + gtid.x;
    uint y = (group_id.y << 3u) + gtid.y;
    uint x2 = x << 1u;
    uint y2 = y << 1u;

    uint cbv_entry = list_word(table0, 4128u);
    float4 cb30 = asfloat(table_cbv(cbv_entry, 48u));
    uint w_u = uint(cb30.x);
    uint h_u = uint(cb30.y);
    bool live = (x2 < w_u) && (y2 < h_u);

    bool local_f1 = false;
    bool local_f0 = false;
    if (live) {
        float2 uv = float2((float(x) + 0.5f) * (cb30.z + cb30.z), (float(y) + 0.5f) * (cb30.w + cb30.w));
        Texture2D<float4> tex_g = ResourceDescriptorHeap[min(list_word(table1, 32u), NULL_SLOT)];
        uint4 g = asuint(tex_g.GatherGreen(imm_samp, uv));
        local_f1 = (g.x != 0u && (g.x & 4u) == 0u)
                || (g.y != 0u && (g.y & 4u) == 0u)
                || (g.z != 0u && (g.z & 4u) == 0u)
                || (g.w != 0u && (g.w & 4u) == 0u);
        if (local_f1 && mode_flag == 0u) {
            Texture2D<float4> tex_a = ResourceDescriptorHeap[min(list_word(table0, 2272u), NULL_SLOT)];
            float4 a = tex_a.GatherAlpha(imm_samp, uv);
            local_f0 = alpha_matches(a.x) || alpha_matches(a.y) || alpha_matches(a.z) || alpha_matches(a.w);
        }
    }

    if (WaveActiveAnyTrue(local_f1) && WaveIsFirstLane()) {
        s_flags[1] = 1u;
    }
    if (WaveActiveAnyTrue(local_f0) && WaveIsFirstLane()) {
        s_flags[0] = 1u;
    }
    GroupMemoryBarrierWithGroupSync();

    uint flag1 = s_flags[1];
    if (flag1 != 0u) {
        if (is_first) {
            float cb0_x = asfloat(table_cbv(cbv_entry, 0u).x);
            uint packed_half = (y << 16u) | x;
            uint packed_full = (y << 17u) | x2;

            uint cnt_slot = list_word(table1, 128u);
            uint cnt_sh = view_shift(cnt_slot);
            RWByteAddressBuffer cnt_buf = ResourceDescriptorHeap[min(cnt_slot, NULL_SLOT)];

            if (!(cb0_x >= cb30.x)) {
                uint old0, tmp0;
                cnt_buf.InterlockedAdd(shifted(cnt_sh, 64u), 1u, old0);
                cnt_buf.InterlockedAdd(shifted(cnt_sh, 96u), 2u, tmp0);
                RWBuffer<float4> b_half = ResourceDescriptorHeap[min(list_word(table1, 256u), NULL_SLOT)];
                b_half[min(old0, MAX_ELEMENT)] = asfloat(uint4(packed_half, packed_half, packed_half, packed_half));
            }

            uint old1, tmp1;
            cnt_buf.InterlockedAdd(shifted(cnt_sh, 0u), 4u, old1);
            cnt_buf.InterlockedAdd(shifted(cnt_sh, 32u), 8u, tmp1);
            RWBuffer<float4> b_full = ResourceDescriptorHeap[min(list_word(table1, 352u), NULL_SLOT)];
            b_full[min(old1 >> 2u, MAX_ELEMENT)] = asfloat(uint4(packed_full, packed_full, packed_full, packed_full));

            RWTexture2D<uint> mask_hi = ResourceDescriptorHeap[min(list_word(table1, 416u), NULL_SLOT)];
            uint bit_hi = (((y >> 3u) & 24u) | ((x >> 6u) & 7u)) & 31u;
            InterlockedOr(mask_hi[uint2((x >> 9u) & 0x3fffffu, (y >> 8u) & 0x7fffffu)], 1u << bit_hi);

            RWTexture2D<uint> mask_lo = ResourceDescriptorHeap[min(list_word(table1, 384u), NULL_SLOT)];
            uint bit_lo = ((y & 24u) | ((x >> 3u) & 7u)) & 31u;
            InterlockedOr(mask_lo[uint2((x >> 6u) & 0x1ffffffu, (y >> 5u) & 0x3ffffffu)], 1u << bit_lo);

            uint fl_slot = list_word(table1, 64u);
            RWByteAddressBuffer fl_buf = ResourceDescriptorHeap[min(fl_slot, NULL_SLOT)];
            fl_buf.Store(shifted(view_shift(fl_slot), 4u), 1u);

            if (mode_flag == 0u) {
                uint f0 = s_flags[0];
                uint off_base = f0 << 5u;
                uint c2_slot = list_word(table1, 320u);
                uint c2_sh = view_shift(c2_slot);
                RWByteAddressBuffer c2_buf = ResourceDescriptorHeap[min(c2_slot, NULL_SLOT)];
                uint old_a, old_b;
                c2_buf.InterlockedAdd(shifted(c2_sh, off_base), 1u, old_a);
                c2_buf.InterlockedAdd(shifted(c2_sh, off_base + 64u), 4u, old_b);

                RWBuffer<float4> out_full = ResourceDescriptorHeap[min(list_word(table1, f0 == 0u ? 160u : 224u), NULL_SLOT)];
                RWBuffer<float4> out_half = ResourceDescriptorHeap[min(list_word(table1, f0 == 0u ? 288u : 96u), NULL_SLOT)];
                out_full[min(old_b >> 2u, MAX_ELEMENT)] = asfloat(uint4(packed_full, packed_full, packed_full, packed_full));
                out_half[min(old_a, MAX_ELEMENT)] = asfloat(uint4(packed_half, packed_half, packed_half, packed_half));
            }
        }
    } else if (live) {
        float cb0_x = asfloat(table_cbv(cbv_entry, 0u).x);
        RWTexture2D<float4> clear_tex = ResourceDescriptorHeap[min(list_word(table1, 448u), NULL_SLOT)];
        float4 neg1 = asfloat(uint4(0xffffffffu, 0xffffffffu, 0xffffffffu, 0xffffffffu));
        if (cb0_x < cb30.x || cb0_x > cb30.x) {
            clear_tex[uint2(x, y)] = neg1;
        } else {
            clear_tex[uint2(x2, y2)] = neg1;
            clear_tex[uint2(x2 | 1u, y2)] = neg1;
            clear_tex[uint2(x2 | 1u, y2 | 1u)] = neg1;
            clear_tex[uint2(x2, y2 | 1u)] = neg1;
        }
    }

    uint clear_limit = table_cbv(cbv_entry, 784u).z;
    uint linear_idx = (w_u >> 1u) * y + x;
    if (linear_idx < clear_limit) {
        RWBuffer<float4> zbuf = ResourceDescriptorHeap[min(list_word(table1, 192u), NULL_SLOT)];
        zbuf[min(linear_idx, MAX_ELEMENT)] = float4(0.0f, 0.0f, 0.0f, 0.0f);
    }
}
