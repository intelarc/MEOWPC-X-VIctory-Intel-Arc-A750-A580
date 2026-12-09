#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer table_lists : register(t252, space1);
ByteAddressBuffer view_shifts : register(t253, space1);

static const uint MAX_BYTE = 2147483584u;
static const uint MAX_ELEMENT = 134217727u;

groupshared uint s_cand[2];
groupshared uint s_first_tid;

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

float eval_ies(float3 q_rel, float3 dir, float a_off, float a_scale, float b_diff, float b_hi) {
    float z = dot(q_rel, dir);
    float3 r_vec = q_rel - z * dir;
    float r_len = sqrt(dot(r_vec, r_vec));
    float t = saturate(max(0.0f, z - a_off) * a_scale);
    float s = mad(b_diff * (t * t), mad(-2.0f, t, 3.0f), b_hi);
    float u = saturate(s * r_len);
    return mad(-(u * u), mad(-2.0f, u, 3.0f), 1.0f);
}

[numthreads(4, 4, 4)]
void main(uint3 group_id : SV_GroupID, uint3 gtid : SV_GroupThreadID) {
    uint table0 = ud[1u].x;
    uint table1 = ud[1u].y;
    uint tid = (gtid.z << 4u) | (gtid.y << 2u) | gtid.x;

    uint cx = (group_id.x << 2u) | (tid & 1u) | ((tid >> 2u) & 2u);
    uint cy = (group_id.y << 2u) | ((tid >> 1u) & 1u) | ((tid >> 3u) & 2u);
    uint cz_raw = (group_id.z << 2u) | ((tid >> 2u) & 1u) | ((tid >> 4u) & 2u);

    uint ge = list_word(table0, 704u);
    uint g_sh = view_shift(ge);
    ByteAddressBuffer gbuf = ResourceDescriptorHeap[min(ge, NULL_SLOT)];

    int grid_n = int(gbuf.Load(shifted(g_sh, 1772u)));
    int cascade = int(group_id.z << 2u) / grid_n;
    int cz = int(cz_raw) % grid_n;

    bool active = true;
    uint first_tid = 0u;
    if (cascade != 0) {
        int half_n = grid_n >> 1;
        uint lim = uint((grid_n >> 2) - 3);
        active = (uint(int(cx) - half_n) >= lim)
              || (uint(int(cy) - half_n) >= lim)
              || (uint(int(cz) - half_n) >= lim);
        if (tid == 0u) {
            s_first_tid = 64u;
        }
        GroupMemoryBarrierWithGroupSync();
        if (active) {
            InterlockedMin(s_first_tid, tid);
        }
        GroupMemoryBarrierWithGroupSync();
        first_tid = s_first_tid;
        if (first_tid >= 64u) {
            return;
        }
    }

    float3 origin = asfloat(gbuf.Load3(shifted(g_sh, 1756u)));
    float base_extent = asfloat(gbuf.Load(shifted(g_sh, 1784u)));

    uint ce = list_word(table1, 96u);
    bool ce_heap = (ce >> 31u) != 0u;
    ByteAddressBuffer cbv = ResourceDescriptorHeap[min(ce_heap ? HEAP_VIEW_SLOT : ce, NULL_SLOT)];
    uint cb_base = ce_heap ? (ce << 4u) : 0u;
    uint4 cb1000 = cbv.Load4(min(cb_base + 4096u, MAX_BYTE));

    float fn = float(grid_n);
    float inv_n = 1.0f / fn;
    float scale_c = float(1u << (uint(cascade) & 31u));
    float cell_size = inv_n * (2.0f * (0.03125f * base_extent) * scale_c);
    float half_size = 0.5f * cell_size;
    float cluster_radius = asfloat(0x3f5db3d0u) * cell_size;

    float3 pos = mad(half_size * mad((float3(int(cx), int(cy), cz) + 0.5f) * inv_n, 2.0f, -1.0f), fn, origin);
    uint out_base = ((((uint(cascade) * uint(grid_n) + cx) * uint(grid_n) + cy) * uint(grid_n) + uint(cz)) << 3u);

    uint v18 = 0u;
    if (active && ((cb1000.x & 0x10000u) != 0u)) {
        uint num_cascades = gbuf.Load(shifted(g_sh, 1840u));
        uint c = 0u;
        float3 p_vol = float3(0.0f, 0.0f, 0.0f);
        float max_abs = 0.0f;
        [loop]
        for (;;) {
            float scale_xy = asfloat(gbuf.Load(shifted(g_sh, 1600u + (c << 4u))));
            float4 off_sz = asfloat(gbuf.Load4(shifted(g_sh, 1668u + (c << 4u))));
            p_vol = float3(mad(scale_xy, pos.x, off_sz.x), mad(scale_xy, pos.y, off_sz.y), mad(off_sz.w, pos.z, off_sz.z));
            max_abs = max(abs(p_vol.x), max(abs(p_vol.y), abs(p_vol.z)));
            if (max_abs < 1.0f || (c + 1u) >= num_cascades) {
                break;
            }
            c += 1u;
        }
        if (c != (num_cascades - 1u) || max_abs < 1.0f) {
            uint2 dims = gbuf.Load2(shifted(g_sh, 1420u));
            float vox_xy = asfloat(gbuf.Load(shifted(g_sh, 1440u + (c << 4u))));
            float vox_z = asfloat(gbuf.Load(shifted(g_sh, 1520u + (c << 4u))));
            if (cell_size < (vox_xy / float(dims.x)) && cell_size < (vox_z / float(dims.y))) {
                Buffer<float4> voxels = ResourceDescriptorHeap[min(list_word(table0, 96u), NULL_SLOT)];
                float3 uvw = mad(p_vol, 0.5f, 0.5f);
                int3 base_i = int3(floor(mad(float3(float(dims.x), float(dims.x), float(dims.y)), uvw, -0.5f)));
                uint valid = 0u;
                uint masked = 0u;
                [unroll]
                for (int dx = 0; dx < 2; ++dx) {
                    [unroll]
                    for (int dy = 0; dy < 2; ++dy) {
                        [unroll]
                        for (int dz = 0; dz < 2; ++dz) {
                            int3 ci = base_i + int3(dx, dy, dz);
                            if (uint(ci.x) < dims.x && uint(ci.y) < dims.x && uint(ci.z) < dims.y) {
                                uint idx = ((c * dims.x + uint(ci.x)) * dims.x + uint(ci.y)) * dims.y + uint(ci.z);
                                uint val = asuint(voxels[min(idx, MAX_ELEMENT)].x);
                                if (val != 0xffffffffu) {
                                    valid += 1u;
                                    if ((val & 0x1ffe0000u) != 0u) {
                                        masked += 1u;
                                    }
                                }
                            }
                        }
                    }
                }
                if (valid == 8u && masked == 8u) {
                    float3 box_min = float3(f16tof32(cb1000.y), f16tof32(cb1000.y >> 16u), f16tof32(cb1000.w));
                    float3 box_max = float3(f16tof32(cb1000.z), f16tof32(cb1000.z >> 16u), f16tof32(cb1000.w >> 16u));
                    float3 cmin = pos - half_size;
                    float3 cmax = pos + half_size;
                    if (all(box_min <= cmin) && all(box_max >= cmax)) {
                        v18 = 1u;
                    }
                }
            }
        }
    }

    uint v6 = 0x80u;
    if (active && ((cb1000.x & 0x20000u) != 0u)) {
        uint n_groups = cb1000.x & 0xffffu;
        v6 = 0u;
        float3 cmin = pos - half_size;
        float3 cmax = pos + half_size;
        for (uint g = 0u; g < n_groups; ++g) {
            bool inside = true;
            [unroll]
            for (uint k = 0u; k < 4u; ++k) {
                float4 pl = asfloat(cbv.Load4(min(cb_base + (((g << 2u) | k) << 4u), MAX_BYTE)));
                float3 corner = float3(
                    pl.x >= 0.0f ? cmax.x : cmin.x,
                    pl.y >= 0.0f ? cmax.y : cmin.y,
                    pl.z >= 0.0f ? cmax.z : cmin.z);
                if (!(dot(pl.xyz, corner) + pl.w > 0.0f)) {
                    inside = false;
                    break;
                }
            }
            if (inside) {
                v6 = 0x80u;
                break;
            }
        }
    }

    uint n_lights = gbuf.Load(shifted(g_sh, 1776u));
    uint max_lights = min((n_lights + 63u) >> 6u, 4u) << 6u;
    uint masks[8] = { 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u };

    if (max_lights > 0u) {
        uint f_cx = (group_id.x << 2u) | (first_tid & 1u) | ((first_tid >> 2u) & 2u);
        uint f_cy = (group_id.y << 2u) | ((first_tid >> 1u) & 1u) | ((first_tid >> 3u) & 2u);
        int f_cz = int((group_id.z << 2u) | ((first_tid >> 2u) & 1u) | ((first_tid >> 4u) & 2u)) % grid_n;
        float3 first_pos = mad(half_size * mad((float3(int(f_cx), int(f_cy), f_cz) + 0.5f) * inv_n, 2.0f, -1.0f), fn, origin);
        float3 block_center = first_pos + 3.0f * half_size;
        float blk_half = 4.0f * half_size;
        float blk_r = asfloat(0x40ddb3d0u) * half_size;

        Buffer<float4> spheres = ResourceDescriptorHeap[min(list_word(table1, 32u), NULL_SLOT)];
        uint le = list_word(table1, 0u);
        uint l_sh = view_shift(le);
        ByteAddressBuffer lights = ResourceDescriptorHeap[min(le, NULL_SLOT)];

        for (uint batch = 0u; batch < max_lights; batch += 64u) {
            if (tid < 2u) {
                s_cand[tid] = 0u;
            }
            GroupMemoryBarrierWithGroupSync();

            uint li = batch + tid;
            if (active && li < n_lights) {
                float4 sp = spheres[min(li << 1u, MAX_ELEMENT)];
                float3 d = max(abs(block_center - sp.xyz) - blk_half, 0.0f);
                bool hit = dot(d, d) <= sp.w * sp.w;
                if (hit && sp.w < 0.0f) {
                    float4 cn = spheres[min((li << 1u) | 1u, MAX_ELEMENT)];
                    float3 v = block_center - sp.xyz;
                    float proj = dot(v, cn.xyz);
                    float perp = sqrt(mad(-proj, proj, dot(v, v)));
                    float sin_a = sqrt(mad(-cn.w, cn.w, 1.0f));
                    float cone_d = mad(perp, cn.w, -(sin_a * proj));
                    if (proj < -blk_r || proj > (abs(sp.w) + blk_r) || cone_d > blk_r) {
                        hit = false;
                    }
                }
                if (hit) {
                    InterlockedOr(s_cand[tid >> 5u], 1u << (tid & 31u));
                }
            }
            GroupMemoryBarrierWithGroupSync();

            if (active) {
                [unroll]
                for (uint half_i = 0u; half_i < 2u; ++half_i) {
                    uint word_idx = (batch >> 5u) + half_i;
                    uint cand = s_cand[half_i];
                    uint out_bits = 0u;
                    while (cand != 0u) {
                        uint bit = firstbitlow(cand);
                        cand &= cand - 1u;
                        uint light_idx = (word_idx << 5u) + bit;
                        uint off = light_idx << 9u;
                        uint4 h = lights.Load4(shifted(l_sh, off | 20u));
                        if (v18 != 0u && ((h.y & 0x200000u) != 0u)) {
                            continue;
                        }
                        uint4 p_raw = lights.Load4(shifted(l_sh, off));
                        float3 lpos = asfloat(p_raw.xyz);
                        float radius = f16tof32(p_raw.w >> 16u);
                        float3 dir_raw = float3(f16tof32(h.x), f16tof32(h.x >> 16u), f16tof32(h.y));
                        float3 dir = dir_raw * rsqrt(dot(dir_raw, dir_raw));
                        uint ltype = h.y & 0xc0000000u;

                        float3 closest = lpos;
                        if (ltype == 0x80000000u) {
                            float cap_len = f16tof32(lights.Load(shifted(l_sh, off + 44u)) >> 16u);
                            float half_len = 0.5f * cap_len;
                            float t = clamp(dot(pos - lpos, dir), -half_len, half_len);
                            closest = mad(t, dir, lpos);
                        }

                        float3 bmin = (pos - half_size) - lpos;
                        float3 bmax = (pos + half_size) - lpos;
                        bool pass = true;

                        if (ltype == 0x40000000u) {
                            float cos_a = -f16tof32(h.z >> 16u) / f16tof32(h.z);
                            float sin2_a = mad(-cos_a, cos_a, 1.0f);
                            float sin_a = sqrt(sin2_a);
                            float3 rel = pos - lpos;
                            float proj = dot(rel, dir);
                            float perp = sqrt(mad(-proj, proj, dot(rel, rel)));
                            float cone_d = mad(perp, cos_a, -(sin_a * proj));
                            pass = (proj <= radius + cluster_radius)
                                && (proj >= -cluster_radius)
                                && (cone_d <= cluster_radius);
                            if (pass) {
                                float3 corner = float3(
                                    dir.x >= 0.0f ? bmax.x : bmin.x,
                                    dir.y >= 0.0f ? bmax.y : bmin.y,
                                    dir.z >= 0.0f ? bmax.z : bmin.z);
                                pass = dot(dir, corner) > 0.0f;
                            }
                            if (pass) {
                                float max_r2 = sin2_a * (radius * radius);
                                float3 dp = max(abs(rel - proj * dir) - half_size, 0.0f);
                                float dp_proj = dot(dp, dir);
                                float dp_perp2 = mad(-dp_proj, dp_proj, dot(dp, dp));
                                pass = dp_perp2 <= max_r2;
                            }
                            if (pass) {
                                float3 perp_v = rel - proj * dir;
                                float p2 = dot(perp_v, perp_v);
                                float3 q0 = (p2 > 0.0f) ? mad(min(cluster_radius, sqrt(p2)), -(perp_v * rsqrt(p2)), pos) : pos;
                                uint w5c = lights.Load(shifted(l_sh, off + 92u));
                                uint w44 = lights.Load(shifted(l_sh, off + 68u));
                                float a_scale = f16tof32(w5c);
                                float a_off = f16tof32(w5c >> 16u);
                                float b_hi = f16tof32(w44 >> 16u);
                                float b_diff = f16tof32(w44) - b_hi;
                                pass = eval_ies(q0 - lpos, dir, a_off, a_scale, b_diff, b_hi) > 0.0f;
                                if (!pass) {
                                    float3 d_rad = dir * cluster_radius;
                                    pass = eval_ies((q0 + d_rad) - lpos, dir, a_off, a_scale, b_diff, b_hi) > 0.0f;
                                    if (!pass) {
                                        pass = eval_ies((q0 - d_rad) - lpos, dir, a_off, a_scale, b_diff, b_hi) > 0.0f;
                                    }
                                }
                            }
                        }

                        if (pass) {
                            float3 d = max(abs(pos - closest) - half_size, 0.0f);
                            pass = dot(d, d) <= radius * radius;
                        }

                        if (pass && ((h.y & 0x01000000u) != 0u)) {
                            bool inv = (h.y & 0x08000000u) != 0u;
                            uint n_planes = lights.Load(shifted(l_sh, off + 60u)) >> 24u;
                            bool all_pos = true;
                            for (uint k = 0u; k < n_planes; ++k) {
                                float4 pl = asfloat(lights.Load4(shifted(l_sh, off + 144u + (k << 5u))));
                                float3 corner = float3(
                                    ((pl.x >= 0.0f) != inv) ? bmax.x : bmin.x,
                                    ((pl.y >= 0.0f) != inv) ? bmax.y : bmin.y,
                                    ((pl.z >= 0.0f) != inv) ? bmax.z : bmin.z);
                                if (!(dot(pl.xyz, corner) + pl.w > 0.0f)) {
                                    all_pos = false;
                                    break;
                                }
                            }
                            pass = inv ? !all_pos : all_pos;
                        }

                        if (pass) {
                            out_bits |= (1u << bit);
                        }
                    }
                    masks[word_idx] = out_bits;
                }
            }
        }
    }

    if (active) {
        RWBuffer<float4> out_masks = ResourceDescriptorHeap[min(list_word(table1, 64u), NULL_SLOT)];
        uint word_count = min(min((n_lights + 31u) >> 5u, 8u) + 1u, 8u);
        uint hdr = v6;
        for (uint w = 1u; w < word_count; ++w) {
            uint packed = (masks[w] << 8u) | (masks[w - 1u] >> 24u);
            if (packed != 0u) {
                hdr |= (1u << (w - 1u));
                out_masks[min(out_base + w, MAX_ELEMENT)] = asfloat(uint4(packed, packed, packed, packed));
            }
        }
        uint w0 = (masks[0] << 8u) | hdr;
        out_masks[min(out_base, MAX_ELEMENT)] = asfloat(uint4(w0, w0, w0, w0));
    }
}
