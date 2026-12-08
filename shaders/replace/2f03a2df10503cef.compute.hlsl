#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
SamplerState samp0 : register(s0, space0);
SamplerState samp1 : register(s1, space0);
ByteAddressBuffer table_lists : register(t252, space1);
ByteAddressBuffer view_shifts : register(t253, space1);

static const uint MAX_BYTE = 2147483584u;
static const uint MAX_ELEMENT = 134217727u;

groupshared uint s_min16[16];
groupshared uint s_or_flags;
groupshared uint s_and_flags;
groupshared uint s_any_nonsky;
groupshared uint s_min_ld;
groupshared uint s_max_ld;
groupshared uint s_max_ns_ld;
groupshared uint s_min_key;
groupshared uint s_max_key;
groupshared uint s_final_or;

uint list_word(uint table, uint b) {
    return table_lists.Load(min(((table + b) >> 5u) << 2u, MAX_BYTE));
}

uint view_shift(uint e) {
    return view_shifts.Load(min(e, 2097151u) << 2u);
}

uint shifted(uint sh, uint off) {
    uint a = off + sh;
    return min(a < sh ? off : a, MAX_BYTE);
}

uint f2u(float f) {
    uint u = asuint(f);
    return (u & 0x80000000u) != 0u ? ~u : (u | 0x80000000u);
}

float u2f(uint u) {
    return asfloat((u & 0x80000000u) != 0u ? (u & 0x7fffffffu) : ~u);
}

bool is_disp_material(uint st, uint m_id) {
    uint st3 = st & 3u;
    uint st7 = st & 7u;
    if (st3 == 0u || st7 == 2u) {
        return true;
    }
    if (st3 == 1u) {
        return (m_id != 29u) && (uint(m_id - 21u) > 1u);
    }
    return false;
}

uint stencil_or_flags(uint st) {
    uint st3 = st & 3u;
    uint st7 = st & 7u;
    return ((st >> 1u) & 4u)
         | (st7 == 7u ? 2u : 0u)
         | (st3 == 1u ? 1u : 0u)
         | (st7 == 3u ? 8u : 0u);
}

uint pixel_mask_bits(float d_raw, float g, uint st, uint m_id, float s_val, float inv_rng_c) {
    float p_pos = 0.0f;
    float p_neg = 0.0f;
    bool p_diff = false;
    if (d_raw > 0.0f) {
        float g_pos = saturate(g);
        float base_p = saturate(inv_rng_c * (g_pos + asfloat(0xbca3d70au)));
        p_pos = base_p;
        float g_eff = g;
        if (((st & 8u) == 0u) && (((st & 64u) == 0u) || ((st & 0x47u) == 0x43u))) {
            float g_neg = saturate(-g);
            float w_att = saturate(mad(10.0f, -g_pos, 1.0f));
            g_eff = clamp(mad(-w_att, max(g_neg, s_val), g_pos), -1.0f, 1.0f);
            p_pos = saturate(inv_rng_c * (saturate(g_eff) + asfloat(0xbca3d70au)));
        }
        p_neg = saturate(asfloat(0x3f829cbcu) * (saturate(-g_eff) + asfloat(0xbca3d70au)));
        p_diff = abs(base_p - p_pos) > asfloat(0x3a83126fu);
    }
    uint out_m = 0u;
    if ((st & 3u) == 1u) {
        if (m_id == 29u || uint(m_id - 21u) < 2u) {
            out_m |= 16u;
            p_pos = 0.0f;
            p_neg = 0.0f;
        }
    }
    if (m_id != 0u) {
        out_m |= 32u;
    }
    if (p_pos > asfloat(0x3ca3d70au)) {
        out_m |= 1u;
    }
    if (p_diff || p_neg > asfloat(0x3ca3d70au)) {
        out_m |= 4u;
    }
    return out_m;
}

[numthreads(8, 8, 1)]
void main(uint3 group_id : SV_GroupID, uint3 gtid : SV_GroupThreadID, uint t : SV_GroupIndex) {
    if (t < 16u) {
        s_min16[t] = 0x7f7fffffu;
    }
    if (t == 0u) {
        s_or_flags = 0u;
        s_and_flags = 0xffffffffu;
        s_any_nonsky = 0u;
        s_min_ld = 0xffffffffu;
        s_max_ld = 0u;
        s_max_ns_ld = 0u;
        s_min_key = 0xffffffffu;
        s_max_key = 0u;
        s_final_or = 0u;
    }
    GroupMemoryBarrierWithGroupSync();

    uint table0 = ud[1u].x;
    uint table1 = ud[1u].y;
    uint x = (group_id.x << 3u) + gtid.x;
    uint y = (group_id.y << 3u) + gtid.y;

    uint c0e = list_word(table1, 384u);
    bool c0_heap = (c0e >> 31u) != 0u;
    ByteAddressBuffer cbv0 = ResourceDescriptorHeap[min(c0_heap ? HEAP_VIEW_SLOT : c0e, NULL_SLOT)];
    float4 cb0 = asfloat(cbv0.Load4(min(c0_heap ? (c0e << 4u) : 0u, MAX_BYTE)));

    float2 uv = float2(float((x << 1u) | 1u) * cb0.x, float((y << 1u) | 1u) * cb0.y);
    float proj_p1 = cb0.w + 1.0f;

    Texture2D<float4> tex_depth = ResourceDescriptorHeap[min(list_word(table0, 3520u), NULL_SLOT)];
    Texture2D<float4> tex_stencil = ResourceDescriptorHeap[min(list_word(table0, 1728u), NULL_SLOT)];
    Texture2D<float4> tex_mat = ResourceDescriptorHeap[min(list_word(table0, 2336u), NULL_SLOT)];
    Texture2D<float4> tex_disp = ResourceDescriptorHeap[min(list_word(table0, 4000u), NULL_SLOT)];

    float4 d_raw = tex_depth.GatherRed(samp0, uv);
    uint4 st = asuint(tex_stencil.GatherGreen(samp0, uv));
    float4 mat_f = tex_mat.GatherAlpha(samp0, uv);
    float4 disp_r = tex_disp.GatherRed(samp0, uv);

    uint b300_e = list_word(table0, 768u);
    uint sh_300 = view_shift(b300_e);
    ByteAddressBuffer buf_300 = ResourceDescriptorHeap[min(b300_e, NULL_SLOT)];

    float4 denom = proj_p1 - d_raw;
    float4 lin_d = cb0.z / denom;
    uint4 m_id = uint4(255.0f * mat_f) & 31u;

    float disp_off[4] = { 0.0f, 0.0f, 0.0f, 0.0f };
    bool has_disp[4] = { false, false, false, false };
    bool need_disp = (is_disp_material(st.x, m_id.x) && d_raw.x != 0.0f)
                  || (is_disp_material(st.y, m_id.y) && d_raw.y != 0.0f)
                  || (is_disp_material(st.z, m_id.z) && d_raw.z != 0.0f)
                  || (is_disp_material(st.w, m_id.w) && d_raw.w != 0.0f);
    if (need_disp) {
        float s_scale = asfloat(buf_300.Load(shifted(sh_300, 308u)));
        float d_arr[4] = { d_raw.x, d_raw.y, d_raw.z, d_raw.w };
        float r_arr[4] = { disp_r.x, disp_r.y, disp_r.z, disp_r.w };
        uint st_arr[4] = { st.x, st.y, st.z, st.w };
        uint mid_arr[4] = { m_id.x, m_id.y, m_id.z, m_id.w };
        float ld_arr[4] = { lin_d.x, lin_d.y, lin_d.z, lin_d.w };
        [unroll]
        for (uint k = 0u; k < 4u; ++k) {
            if (is_disp_material(st_arr[k], mid_arr[k]) && d_arr[k] != 0.0f) {
                float u = mad(r_arr[k], 2.0f, -1.0f);
                float off = (asfloat(0x40384a12u) * abs(u)) * u;
                disp_off[k] = s_scale * off;
                has_disp[k] = true;
                ld_arr[k] = mad(-off, s_scale, ld_arr[k]);
            }
        }
        lin_d = float4(ld_arr[0], ld_arr[1], ld_arr[2], ld_arr[3]);
    }

    float min_ld = min(min(lin_d.x, lin_d.y), min(lin_d.z, lin_d.w));
    float max_ld = max(max(lin_d.x, lin_d.y), max(lin_d.z, lin_d.w));

    RWTexture2D<float4> uav_max_ld = ResourceDescriptorHeap[min(list_word(table1, 288u), NULL_SLOT)];
    uav_max_ld[uint2(x, y)] = float4(max_ld, max_ld, max_ld, max_ld);

    uint b0_e = list_word(table1, 0u);
    uint sh_b0 = view_shift(b0_e);
    ByteAddressBuffer buf_b0 = ResourceDescriptorHeap[min(b0_e, NULL_SLOT)];

    float3 rx = asfloat(buf_b0.Load3(shifted(sh_b0, 16u)));
    float3 ry = asfloat(buf_b0.Load3(shifted(sh_b0, 28u)));
    float3 rz = asfloat(buf_b0.Load3(shifted(sh_b0, 40u)));

    float ndc_x = mad(uv.x, 2.0f, -1.0f);
    float ndc_y = mad(uv.y, -2.0f, 1.0f);
    float3 ray = float3(
        mad(rx.x, ndc_x, mad(ndc_y, rx.y, rx.z)),
        mad(ry.x, ndc_x, mad(ndc_y, ry.y, ry.z)),
        mad(rz.x, ndc_x, mad(ndc_y, rz.y, rz.z)));

    float cb_d = (((x ^ y) & 1u) == 0u) ? max_ld : min_ld;
    float3 wpos = ray * cb_d;
    float3 ray_n = ray * rsqrt(dot(ray, ray));

    uint b2c0_e = list_word(table0, 704u);
    uint sh_2c0 = view_shift(b2c0_e);
    ByteAddressBuffer buf_2c0 = ResourceDescriptorHeap[min(b2c0_e, NULL_SLOT)];

    uint vol_n = buf_2c0.Load(shifted(sh_2c0, 1836u));
    uint c = 0u;
    float3 p_vol = float3(0.0f, 0.0f, 0.0f);
    bool out_box = false;
    [loop]
    for (;;) {
        float4 tf = asfloat(buf_2c0.Load4(shifted(sh_2c0, 1200u + (c << 4u))));
        float sz = asfloat(buf_2c0.Load(shifted(sh_2c0, 1292u + (c << 4u))));
        p_vol = float3(mad(tf.w, wpos.x, tf.x), mad(tf.w, wpos.y, tf.y), mad(sz, wpos.z, tf.z));
        out_box = (abs(p_vol.x) > 1.0f) || (abs(p_vol.y) > 1.0f) || (abs(p_vol.z) > 1.0f);
        if (!out_box || (c + 1u) >= vol_n) {
            break;
        }
        c += 1u;
    }

    if (!out_box) {
        uint2 vdim = buf_2c0.Load2(shifted(sh_2c0, 1032u));
        RWBuffer<float4> uav_occ = ResourceDescriptorHeap[min(list_word(table0, 5408u), NULL_SLOT)];
        float3 uvw = mad(p_vol, 0.5f, 0.5f);
        float3 fcoord = mad(float3(float(vdim.x), float(vdim.x), float(vdim.y)), uvw, -0.5f);
        int3 bi = int3(fcoord);
        float4 two_val = asfloat(uint4(2u, 2u, 2u, 2u));
        [unroll]
        for (int dx = 0; dx < 2; ++dx) {
            [unroll]
            for (int dy = 0; dy < 2; ++dy) {
                [unroll]
                for (int dz = 0; dz < 2; ++dz) {
                    int3 ci = bi + int3(dx, dy, dz);
                    if (uint(ci.x) < vdim.x && uint(ci.y) < vdim.x && uint(ci.z) < vdim.y) {
                        if (dot(-ray_n, float3(ci) - fcoord) > 0.0f) {
                            uint idx = ((c * vdim.x + uint(ci.x)) * vdim.x + uint(ci.y)) * vdim.y + uint(ci.z);
                            uav_occ[min(idx, MAX_ELEMENT)] = two_val;
                        }
                    }
                }
            }
        }
    }

    uint f0 = stencil_or_flags(st.x);
    uint f1 = stencil_or_flags(st.y);
    uint f2 = stencil_or_flags(st.z);
    uint f3 = stencil_or_flags(st.w);
    uint q_or = f0 | f1 | f2 | f3;
    uint q_and = (((st.x & 7u) == 7u) ? 45u : f0)
               & (((st.y & 7u) == 7u) ? 45u : f1)
               & (((st.z & 7u) == 7u) ? 45u : f2)
               & (((st.w & 7u) == 7u) ? 45u : f3);

    RWTexture2D<float4> uav_adj = ResourceDescriptorHeap[min(list_word(table1, 320u), NULL_SLOT)];
    float adj0 = has_disp[0] ? mad(1.0f / mad(disp_off[0], -denom.x, cb0.z), -(cb0.z * denom.x), proj_p1) : d_raw.x;
    float adj1 = has_disp[1] ? mad(1.0f / mad(disp_off[1], -denom.y, cb0.z), -(cb0.z * denom.y), proj_p1) : d_raw.y;
    float adj2 = has_disp[2] ? mad(1.0f / mad(disp_off[2], -denom.z, cb0.z), -(cb0.z * denom.z), proj_p1) : d_raw.z;
    float adj3 = has_disp[3] ? mad(1.0f / mad(disp_off[3], -denom.w, cb0.z), -(cb0.z * denom.w), proj_p1) : d_raw.w;

    float s0 = (m_id.x == 6u || (m_id.x == 5u && (st.x & 7u) == 3u)) ? -adj0 : adj0;
    float s1 = (m_id.y == 6u || (m_id.y == 5u && (st.y & 7u) == 3u)) ? -adj1 : adj1;
    float s2 = (m_id.z == 6u || (m_id.z == 5u && (st.z & 7u) == 3u)) ? -adj2 : adj2;
    float s3 = (m_id.w == 6u || (m_id.w == 5u && (st.w & 7u) == 3u)) ? -adj3 : adj3;

    uint px = x << 1u;
    uint py = y << 1u;
    uav_adj[uint2(px, py + 1u)] = float4(s0, s0, s0, s0);
    uav_adj[uint2(px + 1u, py + 1u)] = float4(s1, s1, s1, s1);
    uav_adj[uint2(px + 1u, py)] = float4(s2, s2, s2, s2);
    uav_adj[uint2(px, py)] = float4(s3, s3, s3, s3);

    float min_adj = min(min(min(10000000.0f, adj0), adj1), min(adj2, adj3));
    RWTexture2D<float4> uav_min_d = ResourceDescriptorHeap[min(list_word(table1, 96u), NULL_SLOT)];
    uav_min_d[uint2(x, y)] = float4(min_adj, min_adj, min_adj, min_adj);

    uint qidx = ((gtid.x >> 1u) << 2u) | (gtid.y >> 1u);
    InterlockedMin(s_min16[qidx], asuint(min_adj));

    bool ns0 = (d_raw.x != 0.0f);
    bool ns1 = (d_raw.y != 0.0f);
    bool ns2 = (d_raw.z != 0.0f);
    bool ns3 = (d_raw.w != 0.0f);
    bool has_ns = ns0 || ns1 || ns2 || ns3;
    float max_ns_ld = max(max(ns0 ? lin_d.x : 0.0f, ns1 ? lin_d.y : 0.0f), max(ns2 ? lin_d.z : 0.0f, ns3 ? lin_d.w : 0.0f));

    uint base_xy = ((gtid.x << 9u) | (gtid.y << 1u));
    uint k0 = (f32tof16(lin_d.x) << 16u) | base_xy | 0x0001u;
    uint k1 = (f32tof16(lin_d.y) << 16u) | base_xy | 0x0101u;
    uint k2 = (f32tof16(lin_d.z) << 16u) | base_xy | 0x0100u;
    uint k3 = (f32tof16(lin_d.w) << 16u) | base_xy;

    uint q_min_k = min(min(ns0 ? k0 : 0xffffffffu, ns1 ? k1 : 0xffffffffu), min(ns2 ? k2 : 0xffffffffu, ns3 ? k3 : 0xffffffffu));
    uint q_max_k = max(max(ns0 ? k0 : 0u, ns1 ? k1 : 0u), max(ns2 ? k2 : 0u, ns3 ? k3 : 0u));

    uint final_mask = 0u;
    if (d_raw.x > 0.0f || d_raw.y > 0.0f || d_raw.z > 0.0f || d_raw.w > 0.0f) {
        float4 disp_g = tex_disp.GatherGreen(samp0, uv);
        float s_val = 0.0f;
        if ((st.x & 0x48u) == 0u) {
            uint c1e = list_word(table1, 352u);
            bool c1_heap = (c1e >> 31u) != 0u;
            ByteAddressBuffer cbv1 = ResourceDescriptorHeap[min(c1_heap ? HEAP_VIEW_SLOT : c1e, NULL_SLOT)];
            float2 uv_off = asfloat(cbv1.Load2(min((c1_heap ? (c1e << 4u) : 0u) + 192u, MAX_BYTE)));
            uint3 m_par = buf_2c0.Load3(shifted(sh_2c0, 524u));
            float2 suv = float2(
                mad(f16tof32(m_par.x >> 16u), wpos.x - uv_off.x, f16tof32(m_par.y >> 16u)),
                mad(f16tof32(m_par.x), wpos.y - uv_off.y, f16tof32(m_par.y)));
            Texture2D<float4> tex_env = ResourceDescriptorHeap[min(list_word(table1, 32u), NULL_SLOT)];
            float4 smp = tex_env.SampleLevel(samp1, suv, 0.0f);
            float t0 = saturate(asfloat(0x3f8e38e4u) * (smp.y + asfloat(0xbdcccccd)));
            if ((st.x & 7u) == 4u) {
                t0 = t0 * smp.z;
            }
            if (((m_par.z >> 12u) & 1u) != 0u) {
                s_val = t0;
            }
        }
        uint w1f8 = buf_2c0.Load(shifted(sh_2c0, 504u));
        float inv_rng = 1.0f / (asfloat(0x3ef7c491u) - f16tof32(w1f8 >> 16u));
        float inv_rng_c = isinf(inv_rng) ? abs(inv_rng) : inv_rng;

        final_mask = pixel_mask_bits(d_raw.x, disp_g.x, st.x, m_id.x, s_val, inv_rng_c)
                   | pixel_mask_bits(d_raw.y, disp_g.y, st.y, m_id.y, s_val, inv_rng_c)
                   | pixel_mask_bits(d_raw.z, disp_g.z, st.z, m_id.z, s_val, inv_rng_c)
                   | pixel_mask_bits(d_raw.w, disp_g.w, st.w, m_id.w, s_val, inv_rng_c);
    }

    uint w_or = WaveActiveBitOr(q_or);
    uint w_and = WaveActiveBitAnd(q_and);
    bool w_ns = WaveActiveAnyTrue(has_ns);
    float w_min_ld = WaveActiveMin(min_ld);
    float w_max_ld = WaveActiveMax(max_ld);
    float w_max_ns = WaveActiveMax(max_ns_ld);
    uint w_min_k = WaveActiveMin(q_min_k);
    uint w_max_k = WaveActiveMax(q_max_k);
    uint w_final = WaveActiveBitOr(final_mask);

    if (WaveIsFirstLane()) {
        InterlockedOr(s_or_flags, w_or);
        InterlockedAnd(s_and_flags, w_and);
        if (w_ns) {
            InterlockedOr(s_any_nonsky, 1u);
        }
        InterlockedMin(s_min_ld, f2u(w_min_ld));
        InterlockedMax(s_max_ld, f2u(w_max_ld));
        InterlockedMax(s_max_ns_ld, f2u(w_max_ns));
        InterlockedMin(s_min_key, w_min_k);
        InterlockedMax(s_max_key, w_max_k);
        if (w_final != 0u) {
            InterlockedOr(s_final_or, w_final);
        }
    }

    GroupMemoryBarrierWithGroupSync();

    if (((gtid.x | gtid.y) & 1u) == 0u) {
        float m16 = asfloat(s_min16[qidx]);
        RWTexture2D<float4> uav_min16 = ResourceDescriptorHeap[min(list_word(table1, 160u), NULL_SLOT)];
        uav_min16[uint2(x >> 1u, y >> 1u)] = float4(m16, m16, m16, m16);
    }

    if (t == 0u) {
        float tile_min = u2f(s_min_ld);
        float tile_max = u2f(s_max_ld);
        float tile_ns = (s_any_nonsky != 0u) ? u2f(s_max_ns_ld) : asfloat(buf_b0.Load(shifted(sh_b0, 56u)));
        uint tile_flags = (s_or_flags << 4u) | (((s_and_flags & 32u) != 0u) ? 2u : (s_and_flags & 15u));
        uint packed_xy = ((s_min_key & 0xffffu) << 16u) | (s_max_key & 0xffffu);

        RWTexture2D<float4> uav_minmax = ResourceDescriptorHeap[min(list_word(table1, 64u), NULL_SLOT)];
        RWTexture2D<float4> uav_ns_max = ResourceDescriptorHeap[min(list_word(table1, 224u), NULL_SLOT)];
        RWTexture2D<float4> uav_xy = ResourceDescriptorHeap[min(list_word(table1, 256u), NULL_SLOT)];
        RWTexture2D<float4> uav_flags = ResourceDescriptorHeap[min(list_word(table1, 128u), NULL_SLOT)];

        uav_minmax[group_id.xy] = float4(tile_min, tile_max, 0.0f, 0.0f);
        uav_ns_max[group_id.xy] = float4(tile_ns, tile_ns, tile_ns, tile_ns);
        uav_xy[group_id.xy] = asfloat(uint4(packed_xy, packed_xy, packed_xy, packed_xy));
        uav_flags[group_id.xy] = asfloat(uint4(tile_flags, tile_flags, tile_flags, tile_flags));

        uint f_or = s_final_or;
        if (f_or != 0u) {
            RWTexture2D<uint> uav_coarse = ResourceDescriptorHeap[min(list_word(table1, 192u), NULL_SLOT)];
            InterlockedOr(uav_coarse[uint2(x >> 4u, y >> 4u)], f_or);
        }
    }
}
