// ae0deeafe219c15c (Wave=NONE lifted from unfolded DXIL)
#include "view_heap_layout.hlsli"

struct CB64K { uint4 v[4096]; };
cbuffer CB0 : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer __res_252 : register(t252, space1);
ByteAddressBuffer __res_253 : register(t253, space1);
ByteAddressBuffer __res_255 : register(t255, space1);
SamplerState __smp_0 : register(s0, space0);

groupshared uint g_lds[1152];

[numthreads(64, 1, 1)]
void main(uint3 g_gid : SV_GroupID, uint3 g_gtid : SV_GroupThreadID, uint g_tid : SV_GroupIndex)
{
    uint v3 = 0u;
    uint v7 = 0u;
    uint v8 = 0u;
    uint v9 = 0u;
    uint v10 = 0u;
    uint v12 = 0u;
    uint v17 = 0u;
    uint v29 = 0u;
    uint v41 = 0u;
    uint v84 = 0u;
    uint v87 = 0u;
    uint v88 = 0u;
    bool v90 = false;
    uint v91 = 0u;
    uint v95 = 0u;
    uint v127 = 0u;
    uint v135 = 0u;
    uint v143 = 0u;
    uint v151 = 0u;
    uint v158 = 0u;
    uint v166 = 0u;
    uint v173 = 0u;
    uint v181 = 0u;
    uint v189 = 0u;
    uint v197 = 0u;
    uint v204 = 0u;
    uint v206 = 0u;
    uint v208 = 0u;
    uint v209 = 0u;
    uint v210 = 0u;
    uint v211 = 0u;
    uint v212 = 0u;
    uint v213 = 0u;
    uint v214 = 0u;
    uint v215 = 0u;
    uint v216 = 0u;
    uint v217 = 0u;
    uint v218 = 0u;
    bool v219 = false;
    uint v324 = 0u;
    uint v332 = 0u;
    uint v340 = 0u;
    uint v348 = 0u;
    uint v355 = 0u;
    uint v363 = 0u;
    uint v371 = 0u;
    uint v379 = 0u;
    uint v387 = 0u;
    uint v395 = 0u;
    uint v403 = 0u;
    uint v411 = 0u;
    uint v413 = 0u;
    uint v414 = 0u;
    uint v415 = 0u;
    uint v416 = 0u;
    uint v417 = 0u;
    uint v418 = 0u;
    uint v419 = 0u;
    uint v420 = 0u;
    uint v421 = 0u;
    uint v422 = 0u;
    uint v423 = 0u;
    uint v424 = 0u;
    uint v728 = 0u;
    uint v732 = 0u;
    uint v735 = 0u;
    uint v739 = 0u;
    bool v740 = false;
    uint v750 = 0u;
    uint v757 = 0u;
    uint v759 = 0u;
    uint v760 = 0u;
    bool v761 = false;
    uint v766 = 0u;
    uint v767 = 0u;
    uint v769 = 0u;
    uint v770 = 0u;
    uint v780 = 0u;
    uint v782 = 0u;
    uint v787 = 0u;
    uint v789 = 0u;
    uint v871 = 0u;
    uint v877 = 0u;
    uint v880 = 0u;
    uint v891 = 0u;
    uint v896 = 0u;
    uint v900 = 0u;
    uint v902 = 0u;
    uint v903 = 0u;
    uint v904 = 0u;
    uint v907 = 0u;
    bool v919 = false;
    uint v920 = 0u;
    uint v924 = 0u;
    uint v931 = 0u;
    uint v934 = 0u;
    uint v943 = 0u;
    uint v945 = 0u;
    bool v946 = false;
    uint v954 = 0u;
    uint v961 = 0u;
    uint v968 = 0u;
    uint v970 = 0u;
    uint v971 = 0u;
    uint v972 = 0u;
    bool v973 = false;
    uint v977 = 0u;
    uint v978 = 0u;
    uint v979 = 0u;
    uint v981 = 0u;
    uint v982 = 0u;
    uint v983 = 0u;
    uint v991 = 0u;
    uint v998 = 0u;
    uint v1005 = 0u;
    uint v1012 = 0u;
    uint v1014 = 0u;
    uint v1015 = 0u;
    uint v1016 = 0u;
    uint v1017 = 0u;
    uint v1021 = 0u;
    uint v1022 = 0u;
    uint v1023 = 0u;
    uint v1024 = 0u;
    uint v1026 = 0u;
    uint v1027 = 0u;
    uint v1028 = 0u;
    uint v1029 = 0u;
    uint v1043 = 0u;
    uint v1047 = 0u;
    uint v1051 = 0u;
    uint v1054 = 0u;
    uint v1055 = 0u;
    uint v1056 = 0u;
    uint v1074 = 0u;
    uint v1076 = 0u;
    uint v1078 = 0u;
    uint v1080 = 0u;
    uint v1081 = 0u;
    uint v1082 = 0u;
    uint v1084 = 0u;
    uint v1086 = 0u;
    uint v1093 = 0u;
    uint v1096 = 0u;
    uint v1105 = 0u;
    uint v1107 = 0u;
    bool v1108 = false;
    uint v1116 = 0u;
    uint v1123 = 0u;
    uint v1130 = 0u;
    uint v1132 = 0u;
    uint v1133 = 0u;
    uint v1134 = 0u;
    bool v1135 = false;
    uint v1139 = 0u;
    uint v1140 = 0u;
    uint v1141 = 0u;
    uint v1143 = 0u;
    uint v1144 = 0u;
    uint v1145 = 0u;
    uint v1153 = 0u;
    uint v1160 = 0u;
    uint v1167 = 0u;
    uint v1174 = 0u;
    uint v1176 = 0u;
    uint v1177 = 0u;
    uint v1178 = 0u;
    uint v1179 = 0u;
    uint v1183 = 0u;
    uint v1184 = 0u;
    uint v1185 = 0u;
    uint v1186 = 0u;
    uint v1188 = 0u;
    uint v1189 = 0u;
    uint v1190 = 0u;
    uint v1191 = 0u;
    uint v1205 = 0u;
    uint v1209 = 0u;
    uint v1213 = 0u;
    uint v1216 = 0u;
    uint v1217 = 0u;
    uint v1218 = 0u;
    uint v1236 = 0u;
    uint v1238 = 0u;
    uint v1240 = 0u;
    uint v1242 = 0u;
    uint v1243 = 0u;
    uint v1244 = 0u;
    uint v1246 = 0u;
    uint v1248 = 0u;
    uint v1255 = 0u;
    uint v1258 = 0u;
    uint v1267 = 0u;
    uint v1269 = 0u;
    bool v1270 = false;
    uint v1278 = 0u;
    uint v1285 = 0u;
    uint v1292 = 0u;
    uint v1294 = 0u;
    uint v1295 = 0u;
    uint v1296 = 0u;
    bool v1297 = false;
    uint v1301 = 0u;
    uint v1302 = 0u;
    uint v1303 = 0u;
    uint v1305 = 0u;
    uint v1306 = 0u;
    uint v1307 = 0u;
    uint v1315 = 0u;
    uint v1322 = 0u;
    uint v1329 = 0u;
    uint v1336 = 0u;
    uint v1338 = 0u;
    uint v1339 = 0u;
    uint v1340 = 0u;
    uint v1341 = 0u;
    uint v1345 = 0u;
    uint v1346 = 0u;
    uint v1347 = 0u;
    uint v1348 = 0u;
    uint v1350 = 0u;
    uint v1351 = 0u;
    uint v1352 = 0u;
    uint v1353 = 0u;
    uint v1366 = 0u;
    uint v1371 = 0u;
    uint v1375 = 0u;
    uint v1378 = 0u;
    uint v1379 = 0u;
    uint v1380 = 0u;
    uint v1398 = 0u;
    uint v1400 = 0u;
    uint v1402 = 0u;
    uint v1405 = 0u;
    uint v1412 = 0u;
    uint v1415 = 0u;
    uint v1424 = 0u;
    uint v1426 = 0u;
    bool v1427 = false;
    uint v1435 = 0u;
    uint v1442 = 0u;
    uint v1449 = 0u;
    uint v1451 = 0u;
    uint v1452 = 0u;
    uint v1453 = 0u;
    bool v1454 = false;
    uint v1458 = 0u;
    uint v1459 = 0u;
    uint v1460 = 0u;
    uint v1462 = 0u;
    uint v1463 = 0u;
    uint v1464 = 0u;
    uint v1472 = 0u;
    uint v1479 = 0u;
    uint v1486 = 0u;
    uint v1493 = 0u;
    uint v1495 = 0u;
    uint v1496 = 0u;
    uint v1497 = 0u;
    uint v1498 = 0u;
    uint v1502 = 0u;
    uint v1503 = 0u;
    uint v1504 = 0u;
    uint v1505 = 0u;
    uint v1507 = 0u;
    uint v1508 = 0u;
    uint v1509 = 0u;
    uint v1510 = 0u;
    uint v1524 = 0u;
    uint v1528 = 0u;
    uint v1532 = 0u;
    uint v1535 = 0u;
    uint v1536 = 0u;
    uint v1537 = 0u;
    uint v1555 = 0u;
    uint v1557 = 0u;
    uint v1559 = 0u;
    uint v1561 = 0u;
    uint v1562 = 0u;
    uint v1563 = 0u;
    bool v1565 = false;
    uint v1568 = 0u;
    uint v1571 = 0u;
    uint v1575 = 0u;
    uint v1586 = 0u;
    uint v1588 = 0u;
    uint v1594 = 0u;
    uint v1596 = 0u;
    uint v1598 = 0u;
    uint v1600 = 0u;
    uint v1602 = 0u;
    uint v1605 = 0u;
    uint v1606 = 0u;
    uint v1607 = 0u;
    bool v1608 = false;
    uint v1640 = 0u;
    uint v1643 = 0u;
    uint v1646 = 0u;
    uint v1647 = 0u;
    uint v1652 = 0u;
    uint v1670 = 0u;
    uint v1690 = 0u;
    uint v1707 = 0u;
    uint v1711 = 0u;
    bool v1712 = false;
    uint v1759 = 0u;
    uint v1762 = 0u;
    uint v1777 = 0u;
    uint v1785 = 0u;
    uint v1834 = 0u;
    uint v1836 = 0u;
    uint v1843 = 0u;
    uint v1846 = 0u;
    uint v1848 = 0u;
    uint v1855 = 0u;
    uint v1858 = 0u;
    uint v1867 = 0u;
    uint v1869 = 0u;
    bool v1870 = false;
    uint v1878 = 0u;
    uint v1885 = 0u;
    uint v1892 = 0u;
    uint v1894 = 0u;
    uint v1895 = 0u;
    uint v1896 = 0u;
    bool v1897 = false;
    uint v1901 = 0u;
    uint v1902 = 0u;
    uint v1903 = 0u;
    uint v1905 = 0u;
    uint v1906 = 0u;
    uint v1907 = 0u;
    uint v1915 = 0u;
    uint v1922 = 0u;
    uint v1929 = 0u;
    uint v1936 = 0u;
    uint v1938 = 0u;
    uint v1939 = 0u;
    uint v1940 = 0u;
    uint v1941 = 0u;
    uint v1945 = 0u;
    uint v1946 = 0u;
    uint v1947 = 0u;
    uint v1948 = 0u;
    uint v1950 = 0u;
    uint v1951 = 0u;
    uint v1952 = 0u;
    uint v1953 = 0u;
    uint v1965 = 0u;
    uint v1971 = 0u;
    uint v1975 = 0u;
    uint v1978 = 0u;
    uint v1979 = 0u;
    uint v1980 = 0u;
    uint v1983 = 0u;
    uint v1984 = 0u;
    uint v1985 = 0u;
    uint v2004 = 0u;
    uint v2006 = 0u;
    uint v2008 = 0u;
    uint v2011 = 0u;
    uint v2012 = 0u;
    uint v2013 = 0u;
    uint v2016 = 0u;
    uint v2017 = 0u;
    uint v2018 = 0u;
    uint v2019 = 0u;
    uint v2022 = 0u;
    uint v2026 = 0u;
    uint v2037 = 0u;
    uint v2039 = 0u;
    uint v2045 = 0u;
    uint v2047 = 0u;
    uint v2049 = 0u;
    uint v2051 = 0u;
    uint v2053 = 0u;
    uint v2055 = 0u;
    uint v2056 = 0u;
    uint v2057 = 0u;
    uint v2058 = 0u;
    uint v2059 = 0u;
    uint v2060 = 0u;
    uint v2061 = 0u;
    uint v2062 = 0u;
    uint v2063 = 0u;
    uint v2095 = 0u;
    uint v2098 = 0u;
    uint v2101 = 0u;
    uint v2102 = 0u;
    uint v2107 = 0u;
    uint v2125 = 0u;
    uint v2147 = 0u;
    uint v2166 = 0u;
    uint v2169 = 0u;
    uint v2172 = 0u;
    uint v2218 = 0u;
    uint v2221 = 0u;
    uint v2280 = 0u;
    uint v2282 = 0u;
    uint v2284 = 0u;
    uint v2285 = 0u;
    uint v2287 = 0u;
    uint v2294 = 0u;
    uint v2297 = 0u;
    uint v2306 = 0u;
    uint v2308 = 0u;
    bool v2309 = false;
    uint v2317 = 0u;
    uint v2324 = 0u;
    uint v2331 = 0u;
    uint v2333 = 0u;
    uint v2334 = 0u;
    uint v2335 = 0u;
    bool v2336 = false;
    uint v2340 = 0u;
    uint v2341 = 0u;
    uint v2342 = 0u;
    uint v2344 = 0u;
    uint v2345 = 0u;
    uint v2346 = 0u;
    uint v2354 = 0u;
    uint v2361 = 0u;
    uint v2368 = 0u;
    uint v2375 = 0u;
    uint v2377 = 0u;
    uint v2378 = 0u;
    uint v2379 = 0u;
    uint v2380 = 0u;
    uint v2384 = 0u;
    uint v2385 = 0u;
    uint v2386 = 0u;
    uint v2387 = 0u;
    uint v2389 = 0u;
    uint v2390 = 0u;
    uint v2391 = 0u;
    uint v2392 = 0u;
    uint v2404 = 0u;
    uint v2410 = 0u;
    uint v2414 = 0u;
    uint v2417 = 0u;
    uint v2418 = 0u;
    uint v2419 = 0u;
    uint v2422 = 0u;
    uint v2423 = 0u;
    uint v2424 = 0u;
    uint v2443 = 0u;
    uint v2445 = 0u;
    uint v2447 = 0u;
    uint v2450 = 0u;
    uint v2451 = 0u;
    uint v2452 = 0u;
    uint v2455 = 0u;
    uint v2456 = 0u;
    uint v2457 = 0u;
    uint v2458 = 0u;
    uint v2461 = 0u;
    uint v2465 = 0u;
    uint v2476 = 0u;
    uint v2478 = 0u;
    uint v2484 = 0u;
    uint v2486 = 0u;
    uint v2488 = 0u;
    uint v2490 = 0u;
    uint v2492 = 0u;
    uint v2494 = 0u;
    uint v2495 = 0u;
    uint v2496 = 0u;
    uint v2497 = 0u;
    uint v2498 = 0u;
    uint v2499 = 0u;
    uint v2500 = 0u;
    uint v2501 = 0u;
    uint v2502 = 0u;
    uint v2534 = 0u;
    uint v2537 = 0u;
    uint v2540 = 0u;
    uint v2541 = 0u;
    uint v2546 = 0u;
    uint v2564 = 0u;
    uint v2586 = 0u;
    uint v2605 = 0u;
    uint v2608 = 0u;
    uint v2611 = 0u;
    uint v2657 = 0u;
    uint v2660 = 0u;
    uint v2706 = 0u;
    uint v2714 = 0u;
    uint v2722 = 0u;
    uint v2724 = 0u;
    uint v2725 = 0u;
    uint v2726 = 0u;
    uint v2727 = 0u;
    uint v2728 = 0u;
    uint v2729 = 0u;
    uint v2730 = 0u;
    uint v2731 = 0u;
    uint v2732 = 0u;
    uint v2735 = 0u;
    float v2739 = 0.0f;
    float v2740 = 0.0f;
    float v2742 = 0.0f;
    float v2743 = 0.0f;
    float v2744 = 0.0f;
    float v2745 = 0.0f;
    float v2746 = 0.0f;
    float v2747 = 0.0f;
    float v2748 = 0.0f;
    float v2751 = 0.0f;
    float v2752 = 0.0f;
    float v2753 = 0.0f;
    float v2754 = 0.0f;
    float v2755 = 0.0f;
    bool v2760 = false;
    float v2763 = 0.0f;
    float v2765 = 0.0f;
    bool v2770 = false;
    float v2774 = 0.0f;
    bool v2777 = false;
    float v2783 = 0.0f;
    float v2784 = 0.0f;
    float v2785 = 0.0f;
    float v2787 = 0.0f;
    float v2791 = 0.0f;
    float v2793 = 0.0f;
    float v2794 = 0.0f;
    float v2795 = 0.0f;
    float v2798 = 0.0f;
    float v2799 = 0.0f;
    float v2800 = 0.0f;
    float v2801 = 0.0f;
    float v2802 = 0.0f;
    float v2803 = 0.0f;
    uint v2809 = 0u;
    uint v2811 = 0u;
    uint v2812 = 0u;
    uint v2813 = 0u;
    uint v2826 = 0u;
    uint v3067 = 0u;
    uint v3078 = 0u;
    uint v3147 = 0u;
    uint v3197 = 0u;
    uint v3200 = 0u;
    uint v3233 = 0u;
    uint v3235 = 0u;
    uint v3270 = 0u;
    uint v3272 = 0u;
    uint v3279 = 0u;
    uint v3280 = 0u;
    uint v3321 = 0u;
    uint v3323 = 0u;
    uint v3335 = 0u;
    uint v3343 = 0u;
    uint v3344 = 0u;
    uint v3345 = 0u;
    uint v3347 = 0u;
    uint v3348 = 0u;
    uint v3351 = 0u;
    uint v3352 = 0u;
    uint v3353 = 0u;
    uint v3354 = 0u;
    uint v3355 = 0u;
    uint v3356 = 0u;
    uint v3385 = 0u;
    uint v3386 = 0u;
    uint v3387 = 0u;
    uint v3388 = 0u;
    uint v3389 = 0u;
    uint v3390 = 0u;
    uint v3392 = 0u;
    uint v3393 = 0u;
    uint v3394 = 0u;
    uint v3396 = 0u;
    uint v3397 = 0u;
    uint v3404 = 0u;
    uint v3405 = 0u;
    uint v3406 = 0u;
    uint v3412 = 0u;
    uint v3413 = 0u;
    uint v3414 = 0u;
    uint v3415 = 0u;
    uint v3416 = 0u;
    uint v3417 = 0u;
    uint v3418 = 0u;
    uint v3420 = 0u;
    uint v3421 = 0u;
    uint v3422 = 0u;
    uint v3423 = 0u;
    uint v3429 = 0u;
    uint v3430 = 0u;
    uint v3431 = 0u;
    uint v3432 = 0u;
    uint v3433 = 0u;
    uint v3434 = 0u;
    uint v3435 = 0u;
    uint v3437 = 0u;
    uint v3438 = 0u;
    uint v3439 = 0u;
    uint v3440 = 0u;
    uint v3441 = 0u;
    uint v3442 = 0u;
    uint v3443 = 0u;
    uint v3446 = 0u;
    uint v3447 = 0u;
    uint v3448 = 0u;
    uint v3452 = 0u;
    uint v3453 = 0u;
    uint v3454 = 0u;
    uint v3458 = 0u;
    uint v3459 = 0u;
    uint v3462 = 0u;
    uint v3463 = 0u;
    uint v3465 = 0u;
    uint v3466 = 0u;
    uint v3467 = 0u;
    uint v3468 = 0u;
    uint v3469 = 0u;
    uint v3470 = 0u;
    uint v3471 = 0u;
    uint v3472 = 0u;
    uint v3473 = 0u;
    uint v3474 = 0u;
    uint v3475 = 0u;
    uint v3476 = 0u;
    uint v3477 = 0u;
    uint v3478 = 0u;
    uint v3479 = 0u;
    uint v3480 = 0u;
    uint v3481 = 0u;
    uint v3482 = 0u;
    uint v3483 = 0u;
    uint v3487 = 0u;
    uint v3488 = 0u;
    uint v3489 = 0u;
    uint _tgt = 0u;
    // blk 0 @0
    uint v1 = g_gid.x;
    uint v2 = g_gid.z;
    v3 = g_gtid.x;
    uint4 v6 = ud[1u];
    v7 = v6.y;
    v8 = v6.z;
    v9 = (v8 * 1420u);
    v10 = (v1 << 6u);
    uint v11 = v6.w;
    v12 = (v11 + v2);
    uint v13 = (v9 + 608u);
    uint v14 = (v9 + 580u);
    uint v15 = (v9 + 560u);
    uint v16 = (v9 + 544u);
    v17 = (v10 + v3);
    uint v18 = (v7 + 288u);
    uint v19 = (v18 >> 5u);
    uint v20 = (v19 << 2u);
    uint v23 = min(v20, 0x7fffffc0u);
    float4 v24 = float4(asfloat(__res_252.Load(v23)), 0.0f, 0.0f, 0.0f);
    float v25 = v24.x;
    uint v26 = asuint(v25);
    uint v27 = (v26 >> 31u);
    bool v28 = (v27 != 0u);
    v29 = (v28 ? 1u : v26);
    uint v30 = (v26 << 4u);
    uint v33 = min(v26, HEAP_VIEW_SLOT);
    uint v34 = (v33 << 2u);
    uint v37 = min(v34, 0x7fffffc0u);
    float4 v38 = float4(asfloat(__res_253.Load(v37)), 0.0f, 0.0f, 0.0f);
    float v39 = v38.x;
    uint v40 = asuint(v39);
    v41 = (v28 ? v30 : v40);
    uint v42 = (v13 + v41);
    bool v43 = (v42 < v41);
    uint v44 = (v43 ? v13 : v42);
    uint v45 = min(v44, 0x7fffffc0u);
    ByteAddressBuffer _h1 = ResourceDescriptorHeap[v29];
    float4 v46 = float4(asfloat(_h1.Load(v45)), 0.0f, 0.0f, 0.0f);
    float v47 = v46.x;
    uint v48 = asuint(v47);
    uint v49 = (v14 + v41);
    bool v50 = (v49 < v41);
    uint v51 = (v50 ? v14 : v49);
    uint v52 = min(v51, 0x7fffffc0u);
    ByteAddressBuffer _h2 = ResourceDescriptorHeap[v29];
    float4 v53 = float4(asfloat(_h2.Load(v52)), 0.0f, 0.0f, 0.0f);
    float v54 = v53.x;
    uint v55 = asuint(v54);
    uint v56 = (v15 + v41);
    bool v57 = (v56 < v41);
    uint v58 = (v57 ? v15 : v56);
    uint v59 = min(v58, 0x7fffffc0u);
    ByteAddressBuffer _h3 = ResourceDescriptorHeap[v29];
    float4 v60 = float4(asfloat(_h3.Load(v59)), 0.0f, 0.0f, 0.0f);
    float v61 = v60.x;
    uint v62 = asuint(v61);
    uint v63 = (v7 + 512u);
    uint v64 = (v63 >> 5u);
    uint v65 = (v64 << 2u);
    uint v66 = min(v65, 0x7fffffc0u);
    float4 v67 = float4(asfloat(__res_252.Load(v66)), 0.0f, 0.0f, 0.0f);
    float v68 = v67.x;
    uint v69 = asuint(v68);
    uint v70 = (v69 >> 31u);
    bool v71 = (v70 != 0u);
    uint v72 = (v71 ? 1u : v69);
    uint v73 = (v69 << 4u);
    uint v74 = (v71 ? v73 : 0u);
    uint v77 = min(v74, 0x7fffffc0u);
    ByteAddressBuffer _h4 = ResourceDescriptorHeap[v72];
    float4 v78 = asfloat(_h4.Load4(v77));
    float v79 = v78.x;
    uint v80 = asuint(v79);
    uint v81 = (v16 + v41);
    bool v82 = (v81 < v41);
    uint v83 = (v82 ? v16 : v81);
    v84 = min(v83, 0x7fffffc0u);
    ByteAddressBuffer _h5 = ResourceDescriptorHeap[v29];
    float4 v85 = float4(asfloat(_h5.Load(v84)), 0.0f, 0.0f, 0.0f);
    float v86 = v85.x;
    v87 = asuint(v86);
    v88 = (v48 + v17);
    uint v89 = (v62 + v55);
    v90 = (v80 > v12);
    v91 = (v89 + v17);
    bool v92 = (v12 >= v80);
    v95 = v6.x;
    if (!(v92)) {
        // blk 96 @1
        uint v97 = (v12 * 164u);
        uint v98 = (v97 + 24u);
        uint v99 = (v97 + 48u);
        uint v100 = (v97 + 64u);
        uint v101 = (v7 + 96u);
        uint v102 = (v101 >> 5u);
        uint v103 = (v102 << 2u);
        uint v104 = min(v103, 0x7fffffc0u);
        float4 v105 = float4(asfloat(__res_252.Load(v104)), 0.0f, 0.0f, 0.0f);
        float v106 = v105.x;
        uint v107 = asuint(v106);
        uint v108 = (v107 >> 31u);
        bool v109 = (v108 != 0u);
        uint v110 = (v109 ? 1u : v107);
        uint v111 = (v107 << 4u);
        uint v114 = min(v107, HEAP_VIEW_SLOT);
        uint v115 = (v114 << 2u);
        uint v116 = min(v115, 0x7fffffc0u);
        float4 v117 = float4(asfloat(__res_253.Load(v116)), 0.0f, 0.0f, 0.0f);
        float v118 = v117.x;
        uint v119 = asuint(v118);
        uint v120 = (v109 ? v111 : v119);
        uint v121 = (v97 + v120);
        bool v122 = (v121 < v120);
        uint v123 = (v122 ? v97 : v121);
        uint v124 = min(v123, 0x7fffffc0u);
        ByteAddressBuffer _h6 = ResourceDescriptorHeap[v110];
        float4 v125 = float4(asfloat(_h6.Load(v124)), 0.0f, 0.0f, 0.0f);
        float v126 = v125.x;
        v127 = asuint(v126);
        uint v128 = (v97 + 4u);
        uint v129 = (v128 + v120);
        bool v130 = (v129 < v120);
        uint v131 = (v130 ? v128 : v129);
        uint v132 = min(v131, 0x7fffffc0u);
        ByteAddressBuffer _h7 = ResourceDescriptorHeap[v110];
        float4 v133 = float4(asfloat(_h7.Load(v132)), 0.0f, 0.0f, 0.0f);
        float v134 = v133.x;
        v135 = asuint(v134);
        uint v136 = (v97 + 8u);
        uint v137 = (v136 + v120);
        bool v138 = (v137 < v120);
        uint v139 = (v138 ? v136 : v137);
        uint v140 = min(v139, 0x7fffffc0u);
        ByteAddressBuffer _h8 = ResourceDescriptorHeap[v110];
        float4 v141 = float4(asfloat(_h8.Load(v140)), 0.0f, 0.0f, 0.0f);
        float v142 = v141.x;
        v143 = asuint(v142);
        uint v144 = (v97 + 12u);
        uint v145 = (v144 + v120);
        bool v146 = (v145 < v120);
        uint v147 = (v146 ? v144 : v145);
        uint v148 = min(v147, 0x7fffffc0u);
        ByteAddressBuffer _h9 = ResourceDescriptorHeap[v110];
        float4 v149 = float4(asfloat(_h9.Load(v148)), 0.0f, 0.0f, 0.0f);
        float v150 = v149.x;
        v151 = asuint(v150);
        uint v152 = (v98 + v120);
        bool v153 = (v152 < v120);
        uint v154 = (v153 ? v98 : v152);
        uint v155 = min(v154, 0x7fffffc0u);
        ByteAddressBuffer _h10 = ResourceDescriptorHeap[v110];
        float4 v156 = float4(asfloat(_h10.Load(v155)), 0.0f, 0.0f, 0.0f);
        float v157 = v156.x;
        v158 = asuint(v157);
        uint v159 = (v98 + 4u);
        uint v160 = (v159 + v120);
        bool v161 = (v160 < v120);
        uint v162 = (v161 ? v159 : v160);
        uint v163 = min(v162, 0x7fffffc0u);
        ByteAddressBuffer _h11 = ResourceDescriptorHeap[v110];
        float4 v164 = float4(asfloat(_h11.Load(v163)), 0.0f, 0.0f, 0.0f);
        float v165 = v164.x;
        v166 = asuint(v165);
        uint v167 = (v99 + v120);
        bool v168 = (v167 < v120);
        uint v169 = (v168 ? v99 : v167);
        uint v170 = min(v169, 0x7fffffc0u);
        ByteAddressBuffer _h12 = ResourceDescriptorHeap[v110];
        float4 v171 = float4(asfloat(_h12.Load(v170)), 0.0f, 0.0f, 0.0f);
        float v172 = v171.x;
        v173 = asuint(v172);
        uint v174 = (v99 + 4u);
        uint v175 = (v174 + v120);
        bool v176 = (v175 < v120);
        uint v177 = (v176 ? v174 : v175);
        uint v178 = min(v177, 0x7fffffc0u);
        ByteAddressBuffer _h13 = ResourceDescriptorHeap[v110];
        float4 v179 = float4(asfloat(_h13.Load(v178)), 0.0f, 0.0f, 0.0f);
        float v180 = v179.x;
        v181 = asuint(v180);
        uint v182 = (v99 + 8u);
        uint v183 = (v182 + v120);
        bool v184 = (v183 < v120);
        uint v185 = (v184 ? v182 : v183);
        uint v186 = min(v185, 0x7fffffc0u);
        ByteAddressBuffer _h14 = ResourceDescriptorHeap[v110];
        float4 v187 = float4(asfloat(_h14.Load(v186)), 0.0f, 0.0f, 0.0f);
        float v188 = v187.x;
        v189 = asuint(v188);
        uint v190 = (v99 + 12u);
        uint v191 = (v190 + v120);
        bool v192 = (v191 < v120);
        uint v193 = (v192 ? v190 : v191);
        uint v194 = min(v193, 0x7fffffc0u);
        ByteAddressBuffer _h15 = ResourceDescriptorHeap[v110];
        float4 v195 = float4(asfloat(_h15.Load(v194)), 0.0f, 0.0f, 0.0f);
        float v196 = v195.x;
        v197 = asuint(v196);
        uint v198 = (v100 + v120);
        bool v199 = (v198 < v120);
        uint v200 = (v199 ? v100 : v198);
        uint v201 = min(v200, 0x7fffffc0u);
        ByteAddressBuffer _h16 = ResourceDescriptorHeap[v110];
        float4 v202 = float4(asfloat(_h16.Load(v201)), 0.0f, 0.0f, 0.0f);
        float v203 = v202.x;
        v204 = asuint(v203);
        v208 = v158;
        v209 = v166;
        v210 = v173;
        v211 = v181;
        v212 = v189;
        v213 = v197;
        v214 = v127;
        v215 = v135;
        v216 = v143;
        v217 = v151;
        v218 = v204;
    } else {
        // blk 205 @2
        v206 = reversebits(1u);
        v208 = 0u;
        v209 = 0xffffffffu;
        v210 = 0u;
        v211 = 0xffffffffu;
        v212 = 0xffffffffu;
        v213 = 0u;
        v214 = 0u;
        v215 = 0u;
        v216 = 0u;
        v217 = 0u;
        v218 = v206;
    }
    // blk 207 @3
    v219 = (0u == v3);
    if (!(v219)) {
        // blk 220 @4
    } else {
        // blk 221 @5
        uint v222 = (v8 * 12u);
        uint v223 = (v7 + 192u);
        uint v224 = (v223 >> 5u);
        uint v225 = (v224 << 2u);
        uint v226 = min(v225, 0x7fffffc0u);
        float4 v227 = float4(asfloat(__res_252.Load(v226)), 0.0f, 0.0f, 0.0f);
        float v228 = v227.x;
        uint v229 = asuint(v228);
        uint v232 = min(v8, 0x07ffffffu);
        Buffer<float4> _h17 = ResourceDescriptorHeap[v229];
        float4 v233 = _h17.Load(v232);
        float v234 = v233.x;
        uint v235 = asuint(v234);
        uint v236 = (v7 + 256u);
        uint v237 = (v236 >> 5u);
        uint v238 = (v237 << 2u);
        uint v239 = min(v238, 0x7fffffc0u);
        float4 v240 = float4(asfloat(__res_252.Load(v239)), 0.0f, 0.0f, 0.0f);
        float v241 = v240.x;
        uint v242 = asuint(v241);
        uint v243 = (v242 >> 31u);
        bool v244 = (v243 != 0u);
        uint v245 = (v244 ? 1u : v242);
        uint v246 = (v242 << 4u);
        uint v249 = min(v242, HEAP_VIEW_SLOT);
        uint v250 = (v249 << 2u);
        uint v251 = min(v250, 0x7fffffc0u);
        float4 v252 = float4(asfloat(__res_253.Load(v251)), 0.0f, 0.0f, 0.0f);
        float v253 = v252.x;
        uint v254 = asuint(v253);
        uint v255 = (v244 ? v246 : v254);
        uint v256 = (v222 + v255);
        bool v257 = (v256 < v255);
        uint v258 = (v257 ? v222 : v256);
        uint v259 = min(v258, 0x7fffffc0u);
        ByteAddressBuffer _h18 = ResourceDescriptorHeap[v245];
        float4 v260 = float4(asfloat(_h18.Load(v259)), 0.0f, 0.0f, 0.0f);
        float v261 = v260.x;
        uint v262 = asuint(v261);
        uint v263 = (v222 + 4u);
        uint v264 = (v263 + v255);
        bool v265 = (v264 < v255);
        uint v266 = (v265 ? v263 : v264);
        uint v267 = min(v266, 0x7fffffc0u);
        ByteAddressBuffer _h19 = ResourceDescriptorHeap[v245];
        float4 v268 = float4(asfloat(_h19.Load(v267)), 0.0f, 0.0f, 0.0f);
        float v269 = v268.x;
        uint v270 = asuint(v269);
        uint v271 = (v9 + 564u);
        uint v272 = (v271 + v41);
        bool v273 = (v272 < v41);
        uint v274 = (v273 ? v271 : v272);
        uint v275 = min(v274, 0x7fffffc0u);
        ByteAddressBuffer _h20 = ResourceDescriptorHeap[v29];
        float4 v276 = float4(asfloat(_h20.Load(v275)), 0.0f, 0.0f, 0.0f);
        float v277 = v276.x;
        uint v278 = asuint(v277);
        uint v279 = (v262 - v270);
        uint v280 = WaveReadLaneFirst(v235);
        uint v281 = (v279 + v280);
        uint v282 = 3u;
        g_lds[v282] = 0u;
        uint v283 = 4u;
        g_lds[v283] = 0u;
        uint v284 = 1u;
        g_lds[v284] = 0u;
        uint v285 = 2u;
        g_lds[v285] = v278;
        uint v286 = 5u;
        g_lds[v286] = 0u;
        uint v287 = 6u;
        g_lds[v287] = v270;
        uint v288 = 0u;
        g_lds[v288] = v281;
    }
    // blk 289 @6
    GroupMemoryBarrierWithGroupSync();
    bool v290 = (v87 > v3);
    if (!(v290)) {
        // blk 291 @7
    } else {
        // blk 292 @8
        if (!(v90)) {
            // blk 293 @9
            v413 = 0u;
            v414 = 0u;
            v415 = 0u;
            v416 = 0u;
            v417 = 0u;
            v418 = 0x3f800000u;
            v419 = 0x3f800000u;
            v420 = 0u;
            v421 = 0u;
            v422 = 0x3f800000u;
            v423 = 0u;
            v424 = 0u;
        } else {
            // blk 294 @10
            uint v295 = (v12 * 164u);
            uint v296 = (v295 + 148u);
            uint v297 = (v295 + 116u);
            uint v298 = (v7 + 96u);
            uint v299 = (v298 >> 5u);
            uint v300 = (v299 << 2u);
            uint v301 = min(v300, 0x7fffffc0u);
            float4 v302 = float4(asfloat(__res_252.Load(v301)), 0.0f, 0.0f, 0.0f);
            float v303 = v302.x;
            uint v304 = asuint(v303);
            uint v305 = (v304 >> 31u);
            bool v306 = (v305 != 0u);
            uint v307 = (v306 ? 1u : v304);
            uint v308 = (v304 << 4u);
            uint v311 = min(v304, HEAP_VIEW_SLOT);
            uint v312 = (v311 << 2u);
            uint v313 = min(v312, 0x7fffffc0u);
            float4 v314 = float4(asfloat(__res_253.Load(v313)), 0.0f, 0.0f, 0.0f);
            float v315 = v314.x;
            uint v316 = asuint(v315);
            uint v317 = (v306 ? v308 : v316);
            uint v318 = (v296 + v317);
            bool v319 = (v318 < v317);
            uint v320 = (v319 ? v296 : v318);
            uint v321 = min(v320, 0x7fffffc0u);
            ByteAddressBuffer _h21 = ResourceDescriptorHeap[v307];
            float4 v322 = float4(asfloat(_h21.Load(v321)), 0.0f, 0.0f, 0.0f);
            float v323 = v322.x;
            v324 = asuint(v323);
            uint v325 = (v296 + 4u);
            uint v326 = (v325 + v317);
            bool v327 = (v326 < v317);
            uint v328 = (v327 ? v325 : v326);
            uint v329 = min(v328, 0x7fffffc0u);
            ByteAddressBuffer _h22 = ResourceDescriptorHeap[v307];
            float4 v330 = float4(asfloat(_h22.Load(v329)), 0.0f, 0.0f, 0.0f);
            float v331 = v330.x;
            v332 = asuint(v331);
            uint v333 = (v296 + 8u);
            uint v334 = (v333 + v317);
            bool v335 = (v334 < v317);
            uint v336 = (v335 ? v333 : v334);
            uint v337 = min(v336, 0x7fffffc0u);
            ByteAddressBuffer _h23 = ResourceDescriptorHeap[v307];
            float4 v338 = float4(asfloat(_h23.Load(v337)), 0.0f, 0.0f, 0.0f);
            float v339 = v338.x;
            v340 = asuint(v339);
            uint v341 = (v296 + 12u);
            uint v342 = (v341 + v317);
            bool v343 = (v342 < v317);
            uint v344 = (v343 ? v341 : v342);
            uint v345 = min(v344, 0x7fffffc0u);
            ByteAddressBuffer _h24 = ResourceDescriptorHeap[v307];
            float4 v346 = float4(asfloat(_h24.Load(v345)), 0.0f, 0.0f, 0.0f);
            float v347 = v346.x;
            v348 = asuint(v347);
            uint v349 = (v297 + v317);
            bool v350 = (v349 < v317);
            uint v351 = (v350 ? v297 : v349);
            uint v352 = min(v351, 0x7fffffc0u);
            ByteAddressBuffer _h25 = ResourceDescriptorHeap[v307];
            float4 v353 = float4(asfloat(_h25.Load(v352)), 0.0f, 0.0f, 0.0f);
            float v354 = v353.x;
            v355 = asuint(v354);
            uint v356 = (v297 + 4u);
            uint v357 = (v356 + v317);
            bool v358 = (v357 < v317);
            uint v359 = (v358 ? v356 : v357);
            uint v360 = min(v359, 0x7fffffc0u);
            ByteAddressBuffer _h26 = ResourceDescriptorHeap[v307];
            float4 v361 = float4(asfloat(_h26.Load(v360)), 0.0f, 0.0f, 0.0f);
            float v362 = v361.x;
            v363 = asuint(v362);
            uint v364 = (v297 + 8u);
            uint v365 = (v364 + v317);
            bool v366 = (v365 < v317);
            uint v367 = (v366 ? v364 : v365);
            uint v368 = min(v367, 0x7fffffc0u);
            ByteAddressBuffer _h27 = ResourceDescriptorHeap[v307];
            float4 v369 = float4(asfloat(_h27.Load(v368)), 0.0f, 0.0f, 0.0f);
            float v370 = v369.x;
            v371 = asuint(v370);
            uint v372 = (v297 + 12u);
            uint v373 = (v372 + v317);
            bool v374 = (v373 < v317);
            uint v375 = (v374 ? v372 : v373);
            uint v376 = min(v375, 0x7fffffc0u);
            ByteAddressBuffer _h28 = ResourceDescriptorHeap[v307];
            float4 v377 = float4(asfloat(_h28.Load(v376)), 0.0f, 0.0f, 0.0f);
            float v378 = v377.x;
            v379 = asuint(v378);
            uint v380 = (v297 + 16u);
            uint v381 = (v380 + v317);
            bool v382 = (v381 < v317);
            uint v383 = (v382 ? v380 : v381);
            uint v384 = min(v383, 0x7fffffc0u);
            ByteAddressBuffer _h29 = ResourceDescriptorHeap[v307];
            float4 v385 = float4(asfloat(_h29.Load(v384)), 0.0f, 0.0f, 0.0f);
            float v386 = v385.x;
            v387 = asuint(v386);
            uint v388 = (v297 + 20u);
            uint v389 = (v388 + v317);
            bool v390 = (v389 < v317);
            uint v391 = (v390 ? v388 : v389);
            uint v392 = min(v391, 0x7fffffc0u);
            ByteAddressBuffer _h30 = ResourceDescriptorHeap[v307];
            float4 v393 = float4(asfloat(_h30.Load(v392)), 0.0f, 0.0f, 0.0f);
            float v394 = v393.x;
            v395 = asuint(v394);
            uint v396 = (v297 + 24u);
            uint v397 = (v396 + v317);
            bool v398 = (v397 < v317);
            uint v399 = (v398 ? v396 : v397);
            uint v400 = min(v399, 0x7fffffc0u);
            ByteAddressBuffer _h31 = ResourceDescriptorHeap[v307];
            float4 v401 = float4(asfloat(_h31.Load(v400)), 0.0f, 0.0f, 0.0f);
            float v402 = v401.x;
            v403 = asuint(v402);
            uint v404 = (v297 + 28u);
            uint v405 = (v404 + v317);
            bool v406 = (v405 < v317);
            uint v407 = (v406 ? v404 : v405);
            uint v408 = min(v407, 0x7fffffc0u);
            ByteAddressBuffer _h32 = ResourceDescriptorHeap[v307];
            float4 v409 = float4(asfloat(_h32.Load(v408)), 0.0f, 0.0f, 0.0f);
            float v410 = v409.x;
            v411 = asuint(v410);
            v413 = v348;
            v414 = v379;
            v415 = v324;
            v416 = v387;
            v417 = v403;
            v418 = v355;
            v419 = v395;
            v420 = v371;
            v421 = v411;
            v422 = v340;
            v423 = v363;
            v424 = v332;
        }
        // blk 412 @11
        uint v425 = (v8 << 4u);
        uint v426 = (v425 + v3);
        uint v427 = (v3 << 2u);
        uint v428 = (v3 << 3u);
        uint v429 = (v428 + v427);
        uint v430 = (1244u + v429);
        uint v431 = (v426 * 40u);
        uint v432 = (v431 + 16u);
        uint v433 = (v7 + 32u);
        uint v434 = (v433 >> 5u);
        uint v435 = (v434 << 2u);
        uint v436 = min(v435, 0x7fffffc0u);
        float4 v437 = float4(asfloat(__res_252.Load(v436)), 0.0f, 0.0f, 0.0f);
        float v438 = v437.x;
        uint v439 = asuint(v438);
        uint v440 = (v439 >> 31u);
        bool v441 = (v440 != 0u);
        uint v442 = (v441 ? 1u : v439);
        uint v443 = (v439 << 4u);
        uint v444 = min(v439, HEAP_VIEW_SLOT);
        uint v445 = (v444 << 2u);
        uint v446 = min(v445, 0x7fffffc0u);
        float4 v447 = float4(asfloat(__res_253.Load(v446)), 0.0f, 0.0f, 0.0f);
        float v448 = v447.x;
        uint v449 = asuint(v448);
        uint v450 = (v441 ? v443 : v449);
        uint v451 = (v432 + v450);
        bool v452 = (v451 < v450);
        uint v453 = (v452 ? v432 : v451);
        uint v456 = min(v453, 0x7fffffc0u);
        ByteAddressBuffer _h33 = ResourceDescriptorHeap[v442];
        float4 v457 = float4(asfloat(_h33.Load3(v456)), 0.0f);
        float v458 = v457.x;
        uint v459 = asuint(v458);
        float v460 = v457.y;
        uint v461 = asuint(v460);
        float v462 = v457.z;
        uint v463 = asuint(v462);
        uint v464 = (v431 + v450);
        bool v465 = (v464 < v450);
        uint v466 = (v465 ? v431 : v464);
        uint v467 = min(v466, 0x7fffffc0u);
        ByteAddressBuffer _h34 = ResourceDescriptorHeap[v442];
        float4 v468 = float4(asfloat(_h34.Load3(v467)), 0.0f);
        float v469 = v468.x;
        float v470 = v468.y;
        float v471 = v468.z;
        uint v472 = (v431 + 28u);
        uint v473 = (v472 + v450);
        bool v474 = (v473 < v450);
        uint v475 = (v474 ? v472 : v473);
        uint v476 = min(v475, 0x7fffffc0u);
        ByteAddressBuffer _h35 = ResourceDescriptorHeap[v442];
        float4 v477 = float4(asfloat(_h35.Load3(v476)), 0.0f);
        float v478 = v477.x;
        uint v479 = asuint(v478);
        float v480 = v477.y;
        uint v481 = asuint(v480);
        float v482 = v477.z;
        uint v483 = asuint(v482);
        uint v484 = (v431 + 12u);
        uint v485 = (v484 + v450);
        bool v486 = (v485 < v450);
        uint v487 = (v486 ? v484 : v485);
        uint v488 = min(v487, 0x7fffffc0u);
        ByteAddressBuffer _h36 = ResourceDescriptorHeap[v442];
        float4 v489 = float4(asfloat(_h36.Load(v488)), 0.0f, 0.0f, 0.0f);
        float v490 = v489.x;
        uint v491 = asuint(v490);
        float v492 = (1.0f / v460);
        float v493 = asfloat(v417);
        float v494 = asfloat(v421);
        float v495 = mad(v471, v493, v494);
        float v496 = asfloat(v420);
        float v497 = asfloat(v414);
        float v498 = mad(v471, v496, v497);
        float v499 = asfloat(v422);
        float v500 = asfloat(v413);
        float v501 = mad(v471, v499, v500);
        uint v502 = (v429 + 924u);
        uint v503 = (v502 >> 2u);
        uint v504 = v503;
        g_lds[v504] = v459;
        uint v505 = (v429 + 928u);
        uint v506 = (v505 >> 2u);
        uint v507 = v506;
        g_lds[v507] = v461;
        float v508 = (1.0f / v458);
        float v509 = asfloat(v419);
        float v510 = mad(v470, v509, v495);
        float v511 = asfloat(v423);
        float v512 = mad(v470, v511, v498);
        float v513 = asfloat(v424);
        float v514 = mad(v470, v513, v501);
        float v515 = (1.0f / v480);
        float v516 = asfloat(v416);
        float v517 = mad(v469, v516, v510);
        uint v518 = asuint(v517);
        float v519 = asfloat(v418);
        float v520 = mad(v469, v519, v512);
        uint v521 = asuint(v520);
        float v522 = asfloat(v415);
        float v523 = mad(v469, v522, v514);
        uint v524 = asuint(v523);
        float v525 = (1.0f / v462);
        float v526 = mad(v490, v492, v517);
        uint v527 = asuint(v526);
        float v528 = mad(v490, v508, v520);
        uint v529 = asuint(v528);
        uint v530 = (v430 >> 2u);
        uint v531 = v530;
        g_lds[v531] = v521;
        uint v532 = (v430 + 4u);
        uint v533 = (v532 >> 2u);
        uint v534 = v533;
        g_lds[v534] = v518;
        float v535 = (1.0f / v478);
        float v536 = (-v490);
        float v537 = mad(v515, v536, v517);
        uint v538 = asuint(v537);
        float v539 = (1.0f / v482);
        float v540 = mad(v490, v525, v523);
        uint v541 = asuint(v540);
        float v542 = min(v526, v537);
        uint v543 = (v527 | v538);
        uint v544 = (v543 & 0x7fffffffu);
        bool v545 = (v544 == 0u);
        float v546 = asfloat(v543);
        float v547 = (v545 ? v546 : v542);
        uint v548 = asuint(v547);
        float v549 = max(v526, v537);
        uint v550 = (v527 & v538);
        float v551 = asfloat(v550);
        float v552 = (v545 ? v551 : v549);
        uint v553 = asuint(v552);
        float v554 = mad(v535, v536, v520);
        uint v555 = asuint(v554);
        uint v556 = (932u + v429);
        float v557 = (v552 + v547);
        float v558 = min(v528, v554);
        uint v559 = (v529 | v555);
        uint v560 = (v559 & 0x7fffffffu);
        bool v561 = (v560 == 0u);
        float v562 = asfloat(v559);
        float v563 = (v561 ? v562 : v558);
        uint v564 = asuint(v563);
        float v565 = mad(v539, v536, v523);
        uint v566 = asuint(v565);
        float v567 = max(v528, v554);
        uint v568 = (v529 & v555);
        float v569 = asfloat(v568);
        float v570 = (v561 ? v569 : v567);
        uint v571 = asuint(v570);
        float v572 = mad(-0.5f, v557, v517);
        uint v573 = (v556 >> 2u);
        uint v574 = v573;
        g_lds[v574] = v463;
        uint v575 = (v556 + 320u);
        uint v576 = (v575 >> 2u);
        uint v577 = v576;
        g_lds[v577] = v524;
        float v578 = mad(-0.5f, v557, v547);
        float v579 = min(v540, v565);
        uint v580 = (v541 | v566);
        uint v581 = (v580 & 0x7fffffffu);
        bool v582 = (v581 == 0u);
        float v583 = asfloat(v580);
        float v584 = (v582 ? v583 : v579);
        uint v585 = asuint(v584);
        float v586 = (v570 + v563);
        float v587 = max(v540, v565);
        uint v588 = (v541 & v566);
        float v589 = asfloat(v588);
        float v590 = (v582 ? v589 : v587);
        uint v591 = asuint(v590);
        float v592 = (v572 * v572);
        float v593 = mad(-0.5f, v557, v552);
        uint v594 = (v429 + 412u);
        uint v595 = (v594 >> 2u);
        uint v596 = v595;
        g_lds[v596] = v564;
        uint v597 = (v429 + 416u);
        uint v598 = (v597 >> 2u);
        uint v599 = v598;
        g_lds[v599] = v548;
        float v600 = mad(-0.5f, v586, v520);
        float v601 = (v590 + v584);
        float v602 = mad(-0.5f, v586, v563);
        float v603 = mad(-0.5f, v586, v570);
        float v604 = (v600 * v600);
        float v605 = mad(-0.5f, v601, v584);
        float v606 = mad(v600, v600, v592);
        float v607 = mad(-0.5f, v601, v590);
        float v608 = mad(-0.5f, v601, v523);
        float v609 = mad(v578, v578, v604);
        float v610 = mad(v593, v593, v604);
        float v611 = mad(v605, v605, v606);
        uint v612 = asuint(v611);
        float v613 = mad(v607, v607, v606);
        uint v614 = asuint(v613);
        float v615 = mad(v602, v602, v592);
        float v616 = mad(v603, v603, v592);
        float v617 = mad(v608, v608, v609);
        uint v618 = asuint(v617);
        float v619 = mad(v608, v608, v610);
        uint v620 = asuint(v619);
        float v621 = max(v611, 0.0f);
        uint v622 = (v612 & 0x7fffffffu);
        bool v623 = (v622 == 0u);
        float v624 = (v623 ? 0.0f : v621);
        float v625 = max(v624, v613);
        uint v626 = asuint(v624);
        uint v627 = (v626 | v614);
        uint v628 = (v627 & 0x7fffffffu);
        bool v629 = (v628 == 0u);
        uint v630 = (v626 & v614);
        float v631 = asfloat(v630);
        float v632 = (v629 ? v631 : v625);
        uint v633 = asuint(v632);
        float v634 = mad(v608, v608, v615);
        uint v635 = asuint(v634);
        float v636 = mad(v608, v608, v616);
        uint v637 = asuint(v636);
        float v638 = (v490 * v490);
        uint v639 = asuint(v638);
        float v640 = max(v632, v617);
        uint v641 = (v633 | v618);
        uint v642 = (v641 & 0x7fffffffu);
        bool v643 = (v642 == 0u);
        uint v644 = (v633 & v618);
        float v645 = asfloat(v644);
        float v646 = (v643 ? v645 : v640);
        float v647 = max(v646, v619);
        uint v648 = asuint(v646);
        uint v649 = (v648 | v620);
        uint v650 = (v649 & 0x7fffffffu);
        bool v651 = (v650 == 0u);
        uint v652 = (v648 & v620);
        float v653 = asfloat(v652);
        float v654 = (v651 ? v653 : v647);
        uint v655 = asuint(v654);
        float v656 = (0.5f * v601);
        uint v657 = asuint(v656);
        uint v658 = (1116u + v427);
        uint v659 = (v429 + 732u);
        uint v660 = (v659 >> 2u);
        uint v661 = v660;
        g_lds[v661] = v479;
        uint v662 = (v429 + 736u);
        uint v663 = (v662 >> 2u);
        uint v664 = v663;
        g_lds[v664] = v481;
        float v665 = max(v654, v634);
        uint v666 = (v655 | v635);
        uint v667 = (v666 & 0x7fffffffu);
        bool v668 = (v667 == 0u);
        uint v669 = (v655 & v635);
        float v670 = asfloat(v669);
        float v671 = (v668 ? v670 : v665);
        float v672 = max(v671, v636);
        uint v673 = asuint(v671);
        uint v674 = (v673 | v637);
        uint v675 = (v674 & 0x7fffffffu);
        bool v676 = (v675 == 0u);
        uint v677 = (v673 & v637);
        float v678 = asfloat(v677);
        float v679 = (v676 ? v678 : v672);
        uint v680 = asuint(v679);
        float v681 = (0.5f * v586);
        uint v682 = asuint(v681);
        uint v683 = (v658 >> 2u);
        uint v684 = v683;
        g_lds[v684] = v639;
        uint v685 = (v658 + 64u);
        uint v686 = (v685 >> 2u);
        uint v687 = v686;
        g_lds[v687] = v491;
        float v688 = (0.5f * v557);
        uint v689 = asuint(v688);
        float v690 = sqrt(v679);
        uint v691 = asuint(v690);
        uint v692 = (v429 + 420u);
        uint v693 = (v692 >> 2u);
        uint v694 = v693;
        g_lds[v694] = v585;
        uint v695 = (v429 + 740u);
        uint v696 = (v695 >> 2u);
        uint v697 = v696;
        g_lds[v697] = v483;
        uint v698 = (v429 + 220u);
        uint v699 = (v698 >> 2u);
        uint v700 = v699;
        g_lds[v700] = v571;
        uint v701 = (v429 + 224u);
        uint v702 = (v701 >> 2u);
        uint v703 = v702;
        g_lds[v703] = v553;
        uint v704 = (v429 + 28u);
        uint v705 = (v704 >> 2u);
        uint v706 = v705;
        g_lds[v706] = v682;
        uint v707 = (v429 + 32u);
        uint v708 = (v707 >> 2u);
        uint v709 = v708;
        g_lds[v709] = v689;
        uint v710 = (v427 + 604u);
        uint v711 = (v710 >> 2u);
        uint v712 = v711;
        g_lds[v712] = v680;
        uint v713 = (v427 + 668u);
        uint v714 = (v713 >> 2u);
        uint v715 = v714;
        g_lds[v715] = v691;
        uint v716 = (v429 + 36u);
        uint v717 = (v716 >> 2u);
        uint v718 = v717;
        g_lds[v718] = v657;
        uint v719 = (v429 + 228u);
        uint v720 = (v719 >> 2u);
        uint v721 = v720;
        g_lds[v721] = v591;
    }
    // blk 722 @12
    GroupMemoryBarrierWithGroupSync();
    bool v723 = (v10 >= v210);
    if (!(v723)) {
        // blk 724 @13
        bool v725 = (v210 > v17);
        if (!(v725)) {
            // blk 726 @14
        } else {
            // blk 727 @15
            v728 = (v214 << 5u);
            uint v729 = (v218 & 8u);
            bool v730 = (v729 == 0u);
            if (!(v730)) {
                // blk 731 @16
                v732 = (v728 >> 5u);
                uint v733 = min(v732, HEAP_VIEW_SLOT);
                uint v734 = (v733 << 2u);
                v735 = min(v734, 0x7fffffc0u);
                float4 v736 = float4(asfloat(__res_255.Load(v735)), 0.0f, 0.0f, 0.0f);
                float v737 = v736.x;
                uint v738 = asuint(v737);
                v739 = (v738 & 0x3fffffffu);
                v740 = (v739 != 0u);
                if (v740) {
                    // blk 741 @17
                    float4 v744 = float4(asfloat(__res_253.Load(v735)), 0.0f, 0.0f, 0.0f);
                    float v745 = v744.x;
                    uint v746 = asuint(v745);
                    uint v747 = min(v746, 0x7fffffc0u);
                    ByteAddressBuffer _h37 = ResourceDescriptorHeap[v732];
                    float4 v748 = float4(asfloat(_h37.Load(v747)), 0.0f, 0.0f, 0.0f);
                    float v749 = v748.x;
                    v750 = asuint(v749);
                    uint v751 = (4u + v746);
                    bool v752 = (v751 < v746);
                    uint v753 = (v752 ? 4u : v751);
                    uint v754 = min(v753, 0x7fffffc0u);
                    ByteAddressBuffer _h38 = ResourceDescriptorHeap[v732];
                    float4 v755 = float4(asfloat(_h38.Load(v754)), 0.0f, 0.0f, 0.0f);
                    float v756 = v755.x;
                    v757 = asuint(v756);
                    v759 = v750;
                    v760 = v757;
                } else {
                    v759 = 0u;
                    v760 = 0u;
                }
                // blk 758 @18
                v761 = (v739 == 0u);
                if (v761) {
                    // blk 762 @19
                    ConstantBuffer<CB64K> _h39 = ResourceDescriptorHeap[v732];
                    uint4 v765 = _h39.v[0u];
                    v766 = v765.x;
                    v767 = v765.y;
                    v769 = v766;
                    v770 = v767;
                } else {
                    v769 = v759;
                    v770 = v760;
                }
                // blk 768 @20
                if (v740) {
                    // blk 771 @21
                    float4 v774 = float4(asfloat(__res_253.Load(v735)), 0.0f, 0.0f, 0.0f);
                    float v775 = v774.x;
                    uint v776 = asuint(v775);
                    uint v777 = min(v776, 0x7fffffc0u);
                    ByteAddressBuffer _h40 = ResourceDescriptorHeap[v732];
                    float4 v778 = float4(asfloat(_h40.Load(v777)), 0.0f, 0.0f, 0.0f);
                    float v779 = v778.x;
                    v780 = asuint(v779);
                    v782 = v780;
                } else {
                    v782 = 0u;
                }
                // blk 781 @22
                if (v761) {
                    // blk 783 @23
                    ConstantBuffer<CB64K> _h41 = ResourceDescriptorHeap[v732];
                    uint4 v786 = _h41.v[0u];
                    v787 = v786.x;
                    v789 = v787;
                } else {
                    v789 = v782;
                }
                // blk 788 @24
                uint v790 = (v769 << 4u);
                uint v791 = (v789 << 4u);
                uint v792 = (v770 << 2u);
                uint v793 = (v791 & 0x001ffff0u);
                uint v794 = (v790 & 0x001ffff0u);
                uint v795 = (v793 | 12u);
                uint v796 = (v794 | 12u);
                uint v797 = (v17 << 2u);
                uint v798 = (v797 + v795);
                uint v799 = (v796 + v792);
                float4 v800 = float4(asfloat(__res_253.Load(v735)), 0.0f, 0.0f, 0.0f);
                float v801 = v800.x;
                uint v802 = asuint(v801);
                uint v803 = (v798 + v802);
                bool v804 = (v803 < v802);
                uint v805 = (v804 ? v798 : v803);
                uint v808 = min(v805, 0x7fffffc0u);
                ByteAddressBuffer _h42 = ResourceDescriptorHeap[v732];
                float4 v809 = float4(asfloat(_h42.Load(v808)), 0.0f, 0.0f, 0.0f);
                float v810 = v809.x;
                uint v811 = asuint(v810);
                uint v812 = (v811 >> 17u);
                uint v813 = (v811 << 1u);
                uint v814 = (v811 >> 6u);
                uint v815 = (v811 >> 13u);
                uint v816 = (32752u & v812);
                uint v817 = (254u & v813);
                uint v818 = (254u & v814);
                uint v819 = (254u & v815);
                uint v820 = (12u + v816);
                uint v821 = (v820 + v802);
                bool v822 = (v821 < v802);
                uint v823 = (v822 ? v820 : v821);
                uint v824 = min(v823, 0x7fffffc0u);
                ByteAddressBuffer _h43 = ResourceDescriptorHeap[v732];
                float4 v825 = float4(asfloat(_h43.Load2(v824)), 0.0f, 0.0f);
                float v826 = v825.x;
                uint v827 = asuint(v826);
                float v828 = v825.y;
                uint v829 = asuint(v828);
                uint v830 = (65535u & v829);
                uint v831 = (v827 << 2u);
                uint v832 = (v831 & 65536u);
                uint v833 = (v832 | v830);
                uint v834 = (v833 << 1u);
                uint v835 = (v834 + v799);
                uint v836 = (v835 + v817);
                uint v837 = (v835 + v818);
                uint v838 = (v835 + v819);
                uint v839 = (0x7ffffffcu & v836);
                uint v840 = (0x7ffffffcu & v837);
                uint v841 = (0x7ffffffcu & v838);
                uint v842 = (v836 >> 1u);
                uint v843 = (v838 >> 1u);
                uint v844 = (v839 + v802);
                bool v845 = (v844 < v802);
                uint v846 = (v845 ? v839 : v844);
                uint v847 = min(v846, 0x7fffffc0u);
                ByteAddressBuffer _h44 = ResourceDescriptorHeap[v732];
                float4 v848 = float4(asfloat(_h44.Load(v847)), 0.0f, 0.0f, 0.0f);
                float v849 = v848.x;
                uint v850 = asuint(v849);
                uint v851 = (v840 + v802);
                bool v852 = (v851 < v802);
                uint v853 = (v852 ? v840 : v851);
                uint v854 = min(v853, 0x7fffffc0u);
                ByteAddressBuffer _h45 = ResourceDescriptorHeap[v732];
                float4 v855 = float4(asfloat(_h45.Load(v854)), 0.0f, 0.0f, 0.0f);
                float v856 = v855.x;
                uint v857 = asuint(v856);
                uint v858 = (v841 + v802);
                bool v859 = (v858 < v802);
                uint v860 = (v859 ? v841 : v858);
                uint v861 = min(v860, 0x7fffffc0u);
                ByteAddressBuffer _h46 = ResourceDescriptorHeap[v732];
                float4 v862 = float4(asfloat(_h46.Load(v861)), 0.0f, 0.0f, 0.0f);
                float v863 = v862.x;
                uint v864 = asuint(v863);
                uint v865 = (1u & v842);
                uint v866 = (1u & v843);
                bool v867 = (1u == v865);
                uint v868 = (v850 >> 16u);
                uint v869 = (65535u & v850);
                uint v870 = (v857 >> 16u);
                v871 = (v867 ? v868 : v869);
                uint v872 = (v837 >> 1u);
                uint v873 = (65535u & v857);
                uint v874 = (1u & v872);
                bool v875 = (1u == v874);
                uint v876 = (65535u & v864);
                v877 = (v875 ? v870 : v873);
                uint v878 = (v864 >> 16u);
                bool v879 = (1u == v866);
                v880 = (v879 ? v878 : v876);
                v902 = v871;
                v903 = v880;
                v904 = v877;
            } else {
                // blk 881 @25
                uint v882 = (v17 << 1u);
                uint v883 = (v882 + v17);
                uint v884 = (1u + v883);
                uint v885 = (v728 >> 5u);
                uint v888 = min(v883, 0x07ffffffu);
                Buffer<float4> _h47 = ResourceDescriptorHeap[v885];
                float4 v889 = _h47.Load(v888);
                float v890 = v889.x;
                v891 = asuint(v890);
                uint v892 = (2u + v883);
                uint v893 = min(v884, 0x07ffffffu);
                Buffer<float4> _h48 = ResourceDescriptorHeap[v885];
                float4 v894 = _h48.Load(v893);
                float v895 = v894.x;
                v896 = asuint(v895);
                uint v897 = min(v892, 0x07ffffffu);
                Buffer<float4> _h49 = ResourceDescriptorHeap[v885];
                float4 v898 = _h49.Load(v897);
                float v899 = v898.x;
                v900 = asuint(v899);
                v902 = v891;
                v903 = v900;
                v904 = v896;
            }
            // blk 901 @26
            uint v905 = (v9 + 12u);
            uint v906 = (v902 * v216);
            v907 = (v217 + v906);
            uint v908 = (v905 + v41);
            bool v909 = (v908 < v41);
            uint v910 = (v909 ? v905 : v908);
            uint v911 = min(v910, 0x7fffffc0u);
            ByteAddressBuffer _h50 = ResourceDescriptorHeap[v29];
            float4 v912 = float4(asfloat(_h50.Load(v911)), 0.0f, 0.0f, 0.0f);
            float v913 = v912.x;
            uint v914 = asuint(v913);
            uint v915 = (v914 & 16u);
            bool v916 = (v915 == 0u);
            bool v917 = (v211 != 0xffffffffu);
            uint v918 = (v218 & 2u);
            v919 = (v918 == 0u);
            v920 = (v215 << 5u);
            uint v921 = (v917 && v916);
            if (!(v921)) {
                // blk 922 @27
                if (!(v919)) {
                    // blk 923 @28
                    v924 = (v920 >> 5u);
                    uint v925 = min(v924, HEAP_VIEW_SLOT);
                    uint v926 = (v925 << 2u);
                    uint v927 = min(v926, 0x7fffffc0u);
                    float4 v928 = float4(asfloat(__res_255.Load(v927)), 0.0f, 0.0f, 0.0f);
                    float v929 = v928.x;
                    uint v930 = asuint(v929);
                    v931 = (v930 & 0x3fffffffu);
                    float4 v932 = float4(asfloat(__res_253.Load(v927)), 0.0f, 0.0f, 0.0f);
                    float v933 = v932.x;
                    v934 = asuint(v933);
                    uint v935 = (v907 + v934);
                    bool v936 = (v935 < v934);
                    uint v937 = (v936 ? v907 : v935);
                    uint v940 = min(v937, 0x7fffffc0u);
                    ByteAddressBuffer _h51 = ResourceDescriptorHeap[v924];
                    float4 v941 = float4(asfloat(_h51.Load2(v940)), 0.0f, 0.0f);
                    float v942 = v941.x;
                    v943 = asuint(v942);
                    float v944 = v941.y;
                    v945 = asuint(v944);
                    v946 = (v931 != 0u);
                    if (v946) {
                        // blk 947 @29
                        uint v948 = (112u + v934);
                        bool v949 = (v948 < v934);
                        uint v950 = (v949 ? 112u : v948);
                        uint v951 = min(v950, 0x7fffffc0u);
                        ByteAddressBuffer _h52 = ResourceDescriptorHeap[v924];
                        float4 v952 = float4(asfloat(_h52.Load(v951)), 0.0f, 0.0f, 0.0f);
                        float v953 = v952.x;
                        v954 = asuint(v953);
                        uint v955 = (116u + v934);
                        bool v956 = (v955 < v934);
                        uint v957 = (v956 ? 116u : v955);
                        uint v958 = min(v957, 0x7fffffc0u);
                        ByteAddressBuffer _h53 = ResourceDescriptorHeap[v924];
                        float4 v959 = float4(asfloat(_h53.Load(v958)), 0.0f, 0.0f, 0.0f);
                        float v960 = v959.x;
                        v961 = asuint(v960);
                        uint v962 = (120u + v934);
                        bool v963 = (v962 < v934);
                        uint v964 = (v963 ? 120u : v962);
                        uint v965 = min(v964, 0x7fffffc0u);
                        ByteAddressBuffer _h54 = ResourceDescriptorHeap[v924];
                        float4 v966 = float4(asfloat(_h54.Load(v965)), 0.0f, 0.0f, 0.0f);
                        float v967 = v966.x;
                        v968 = asuint(v967);
                        v970 = v954;
                        v971 = v961;
                        v972 = v968;
                    } else {
                        v970 = 0u;
                        v971 = 0u;
                        v972 = 0u;
                    }
                    // blk 969 @30
                    v973 = (v931 == 0u);
                    if (v973) {
                        // blk 974 @31
                        ConstantBuffer<CB64K> _h55 = ResourceDescriptorHeap[v924];
                        uint4 v976 = _h55.v[7u];
                        v977 = v976.x;
                        v978 = v976.y;
                        v979 = v976.z;
                        v981 = v977;
                        v982 = v978;
                        v983 = v979;
                    } else {
                        v981 = v970;
                        v982 = v971;
                        v983 = v972;
                    }
                    // blk 980 @32
                    if (v946) {
                        // blk 984 @33
                        uint v985 = (96u + v934);
                        bool v986 = (v985 < v934);
                        uint v987 = (v986 ? 96u : v985);
                        uint v988 = min(v987, 0x7fffffc0u);
                        ByteAddressBuffer _h56 = ResourceDescriptorHeap[v924];
                        float4 v989 = float4(asfloat(_h56.Load(v988)), 0.0f, 0.0f, 0.0f);
                        float v990 = v989.x;
                        v991 = asuint(v990);
                        uint v992 = (100u + v934);
                        bool v993 = (v992 < v934);
                        uint v994 = (v993 ? 100u : v992);
                        uint v995 = min(v994, 0x7fffffc0u);
                        ByteAddressBuffer _h57 = ResourceDescriptorHeap[v924];
                        float4 v996 = float4(asfloat(_h57.Load(v995)), 0.0f, 0.0f, 0.0f);
                        float v997 = v996.x;
                        v998 = asuint(v997);
                        uint v999 = (104u + v934);
                        bool v1000 = (v999 < v934);
                        uint v1001 = (v1000 ? 104u : v999);
                        uint v1002 = min(v1001, 0x7fffffc0u);
                        ByteAddressBuffer _h58 = ResourceDescriptorHeap[v924];
                        float4 v1003 = float4(asfloat(_h58.Load(v1002)), 0.0f, 0.0f, 0.0f);
                        float v1004 = v1003.x;
                        v1005 = asuint(v1004);
                        uint v1006 = (108u + v934);
                        bool v1007 = (v1006 < v934);
                        uint v1008 = (v1007 ? 108u : v1006);
                        uint v1009 = min(v1008, 0x7fffffc0u);
                        ByteAddressBuffer _h59 = ResourceDescriptorHeap[v924];
                        float4 v1010 = float4(asfloat(_h59.Load(v1009)), 0.0f, 0.0f, 0.0f);
                        float v1011 = v1010.x;
                        v1012 = asuint(v1011);
                        v1014 = v991;
                        v1015 = v998;
                        v1016 = v1005;
                        v1017 = v1012;
                    } else {
                        v1014 = 0u;
                        v1015 = 0u;
                        v1016 = 0u;
                        v1017 = 0u;
                    }
                    // blk 1013 @34
                    if (v973) {
                        // blk 1018 @35
                        ConstantBuffer<CB64K> _h60 = ResourceDescriptorHeap[v924];
                        uint4 v1020 = _h60.v[6u];
                        v1021 = v1020.x;
                        v1022 = v1020.y;
                        v1023 = v1020.z;
                        v1024 = v1020.w;
                        v1026 = v1021;
                        v1027 = v1022;
                        v1028 = v1023;
                        v1029 = v1024;
                    } else {
                        v1026 = v1014;
                        v1027 = v1015;
                        v1028 = v1016;
                        v1029 = v1017;
                    }
                    do { // tgt @40
                        // blk 1025 @36
                        bool v1030 = (v1029 == 0u);
                        uint v1031 = (v945 << 8u);
                        uint v1032 = (v945 >> 16u);
                        float v1033 = (float)(v1032);
                        uint v1034 = (v943 & 255u);
                        uint v1035 = (v1031 & 0x00ffff00u);
                        uint v1036 = (v1034 | v1035);
                        uint v1037 = (v943 >> 8u);
                        float v1038 = (float)(v1036);
                        float v1039 = (float)(v1037);
                        float v1040 = asfloat(v983);
                        float v1041 = asfloat(v1028);
                        float v1042 = mad(v1033, v1040, v1041);
                        v1043 = asuint(v1042);
                        float v1044 = asfloat(v982);
                        float v1045 = asfloat(v1027);
                        float v1046 = mad(v1038, v1044, v1045);
                        v1047 = asuint(v1046);
                        float v1048 = asfloat(v981);
                        float v1049 = asfloat(v1026);
                        float v1050 = mad(v1039, v1048, v1049);
                        v1051 = asuint(v1050);
                        if (!(v1030)) {
                            // blk 1052 @37
                            bool v1053 = (v1029 == 1u);
                            v1054 = (v1053 ? v1047 : v1051);
                            v1055 = (v1053 ? v1043 : v1047);
                            v1056 = (v1053 ? v1051 : v1043);
                            v1080 = v1054;
                            v1081 = v1055;
                            v1082 = v1056;
                            break;
                        }
                        // blk 1057 @38
                        v1080 = v1043;
                        v1081 = v1047;
                        v1082 = v1051;
                    } while (false); // end do @40
                } else {
                    // blk 1058 @39
                    uint v1059 = (v920 >> 5u);
                    uint v1060 = min(v1059, HEAP_VIEW_SLOT);
                    uint v1061 = (v1060 << 2u);
                    uint v1062 = min(v1061, 0x7fffffc0u);
                    float4 v1063 = float4(asfloat(__res_253.Load(v1062)), 0.0f, 0.0f, 0.0f);
                    float v1064 = v1063.x;
                    uint v1065 = asuint(v1064);
                    uint v1066 = (v907 + v1065);
                    bool v1067 = (v1066 < v1065);
                    uint v1068 = (v1067 ? v907 : v1066);
                    uint v1071 = min(v1068, 0x7fffffc0u);
                    ByteAddressBuffer _h61 = ResourceDescriptorHeap[v1059];
                    float4 v1072 = float4(asfloat(_h61.Load3(v1071)), 0.0f);
                    float v1073 = v1072.x;
                    v1074 = asuint(v1073);
                    float v1075 = v1072.y;
                    v1076 = asuint(v1075);
                    float v1077 = v1072.z;
                    v1078 = asuint(v1077);
                    v1080 = v1074;
                    v1081 = v1076;
                    v1082 = v1078;
                }
                // blk 1079 @40
                uint v1083 = (v904 * v216);
                v1084 = (v217 + v1083);
                if (!(v919)) {
                    // blk 1085 @41
                    v1086 = (v920 >> 5u);
                    uint v1087 = min(v1086, HEAP_VIEW_SLOT);
                    uint v1088 = (v1087 << 2u);
                    uint v1089 = min(v1088, 0x7fffffc0u);
                    float4 v1090 = float4(asfloat(__res_255.Load(v1089)), 0.0f, 0.0f, 0.0f);
                    float v1091 = v1090.x;
                    uint v1092 = asuint(v1091);
                    v1093 = (v1092 & 0x3fffffffu);
                    float4 v1094 = float4(asfloat(__res_253.Load(v1089)), 0.0f, 0.0f, 0.0f);
                    float v1095 = v1094.x;
                    v1096 = asuint(v1095);
                    uint v1097 = (v1084 + v1096);
                    bool v1098 = (v1097 < v1096);
                    uint v1099 = (v1098 ? v1084 : v1097);
                    uint v1102 = min(v1099, 0x7fffffc0u);
                    ByteAddressBuffer _h62 = ResourceDescriptorHeap[v1086];
                    float4 v1103 = float4(asfloat(_h62.Load2(v1102)), 0.0f, 0.0f);
                    float v1104 = v1103.x;
                    v1105 = asuint(v1104);
                    float v1106 = v1103.y;
                    v1107 = asuint(v1106);
                    v1108 = (v1093 != 0u);
                    if (v1108) {
                        // blk 1109 @42
                        uint v1110 = (112u + v1096);
                        bool v1111 = (v1110 < v1096);
                        uint v1112 = (v1111 ? 112u : v1110);
                        uint v1113 = min(v1112, 0x7fffffc0u);
                        ByteAddressBuffer _h63 = ResourceDescriptorHeap[v1086];
                        float4 v1114 = float4(asfloat(_h63.Load(v1113)), 0.0f, 0.0f, 0.0f);
                        float v1115 = v1114.x;
                        v1116 = asuint(v1115);
                        uint v1117 = (116u + v1096);
                        bool v1118 = (v1117 < v1096);
                        uint v1119 = (v1118 ? 116u : v1117);
                        uint v1120 = min(v1119, 0x7fffffc0u);
                        ByteAddressBuffer _h64 = ResourceDescriptorHeap[v1086];
                        float4 v1121 = float4(asfloat(_h64.Load(v1120)), 0.0f, 0.0f, 0.0f);
                        float v1122 = v1121.x;
                        v1123 = asuint(v1122);
                        uint v1124 = (120u + v1096);
                        bool v1125 = (v1124 < v1096);
                        uint v1126 = (v1125 ? 120u : v1124);
                        uint v1127 = min(v1126, 0x7fffffc0u);
                        ByteAddressBuffer _h65 = ResourceDescriptorHeap[v1086];
                        float4 v1128 = float4(asfloat(_h65.Load(v1127)), 0.0f, 0.0f, 0.0f);
                        float v1129 = v1128.x;
                        v1130 = asuint(v1129);
                        v1132 = v1116;
                        v1133 = v1123;
                        v1134 = v1130;
                    } else {
                        v1132 = 0u;
                        v1133 = 0u;
                        v1134 = 0u;
                    }
                    // blk 1131 @43
                    v1135 = (v1093 == 0u);
                    if (v1135) {
                        // blk 1136 @44
                        ConstantBuffer<CB64K> _h66 = ResourceDescriptorHeap[v1086];
                        uint4 v1138 = _h66.v[7u];
                        v1139 = v1138.x;
                        v1140 = v1138.y;
                        v1141 = v1138.z;
                        v1143 = v1139;
                        v1144 = v1140;
                        v1145 = v1141;
                    } else {
                        v1143 = v1132;
                        v1144 = v1133;
                        v1145 = v1134;
                    }
                    // blk 1142 @45
                    if (v1108) {
                        // blk 1146 @46
                        uint v1147 = (96u + v1096);
                        bool v1148 = (v1147 < v1096);
                        uint v1149 = (v1148 ? 96u : v1147);
                        uint v1150 = min(v1149, 0x7fffffc0u);
                        ByteAddressBuffer _h67 = ResourceDescriptorHeap[v1086];
                        float4 v1151 = float4(asfloat(_h67.Load(v1150)), 0.0f, 0.0f, 0.0f);
                        float v1152 = v1151.x;
                        v1153 = asuint(v1152);
                        uint v1154 = (100u + v1096);
                        bool v1155 = (v1154 < v1096);
                        uint v1156 = (v1155 ? 100u : v1154);
                        uint v1157 = min(v1156, 0x7fffffc0u);
                        ByteAddressBuffer _h68 = ResourceDescriptorHeap[v1086];
                        float4 v1158 = float4(asfloat(_h68.Load(v1157)), 0.0f, 0.0f, 0.0f);
                        float v1159 = v1158.x;
                        v1160 = asuint(v1159);
                        uint v1161 = (104u + v1096);
                        bool v1162 = (v1161 < v1096);
                        uint v1163 = (v1162 ? 104u : v1161);
                        uint v1164 = min(v1163, 0x7fffffc0u);
                        ByteAddressBuffer _h69 = ResourceDescriptorHeap[v1086];
                        float4 v1165 = float4(asfloat(_h69.Load(v1164)), 0.0f, 0.0f, 0.0f);
                        float v1166 = v1165.x;
                        v1167 = asuint(v1166);
                        uint v1168 = (108u + v1096);
                        bool v1169 = (v1168 < v1096);
                        uint v1170 = (v1169 ? 108u : v1168);
                        uint v1171 = min(v1170, 0x7fffffc0u);
                        ByteAddressBuffer _h70 = ResourceDescriptorHeap[v1086];
                        float4 v1172 = float4(asfloat(_h70.Load(v1171)), 0.0f, 0.0f, 0.0f);
                        float v1173 = v1172.x;
                        v1174 = asuint(v1173);
                        v1176 = v1153;
                        v1177 = v1160;
                        v1178 = v1167;
                        v1179 = v1174;
                    } else {
                        v1176 = 0u;
                        v1177 = 0u;
                        v1178 = 0u;
                        v1179 = 0u;
                    }
                    // blk 1175 @47
                    if (v1135) {
                        // blk 1180 @48
                        ConstantBuffer<CB64K> _h71 = ResourceDescriptorHeap[v1086];
                        uint4 v1182 = _h71.v[6u];
                        v1183 = v1182.x;
                        v1184 = v1182.y;
                        v1185 = v1182.z;
                        v1186 = v1182.w;
                        v1188 = v1183;
                        v1189 = v1184;
                        v1190 = v1185;
                        v1191 = v1186;
                    } else {
                        v1188 = v1176;
                        v1189 = v1177;
                        v1190 = v1178;
                        v1191 = v1179;
                    }
                    do { // tgt @53
                        // blk 1187 @49
                        bool v1192 = (v1191 == 0u);
                        uint v1193 = (v1107 << 8u);
                        uint v1194 = (v1107 >> 16u);
                        float v1195 = (float)(v1194);
                        uint v1196 = (v1105 & 255u);
                        uint v1197 = (v1193 & 0x00ffff00u);
                        uint v1198 = (v1196 | v1197);
                        uint v1199 = (v1105 >> 8u);
                        float v1200 = (float)(v1198);
                        float v1201 = (float)(v1199);
                        float v1202 = asfloat(v1145);
                        float v1203 = asfloat(v1190);
                        float v1204 = mad(v1195, v1202, v1203);
                        v1205 = asuint(v1204);
                        float v1206 = asfloat(v1144);
                        float v1207 = asfloat(v1189);
                        float v1208 = mad(v1200, v1206, v1207);
                        v1209 = asuint(v1208);
                        float v1210 = asfloat(v1143);
                        float v1211 = asfloat(v1188);
                        float v1212 = mad(v1201, v1210, v1211);
                        v1213 = asuint(v1212);
                        if (!(v1192)) {
                            // blk 1214 @50
                            bool v1215 = (v1191 == 1u);
                            v1216 = (v1215 ? v1209 : v1213);
                            v1217 = (v1215 ? v1205 : v1209);
                            v1218 = (v1215 ? v1213 : v1205);
                            v1242 = v1216;
                            v1243 = v1217;
                            v1244 = v1218;
                            break;
                        }
                        // blk 1219 @51
                        v1242 = v1205;
                        v1243 = v1209;
                        v1244 = v1213;
                    } while (false); // end do @53
                } else {
                    // blk 1220 @52
                    uint v1221 = (v920 >> 5u);
                    uint v1222 = min(v1221, HEAP_VIEW_SLOT);
                    uint v1223 = (v1222 << 2u);
                    uint v1224 = min(v1223, 0x7fffffc0u);
                    float4 v1225 = float4(asfloat(__res_253.Load(v1224)), 0.0f, 0.0f, 0.0f);
                    float v1226 = v1225.x;
                    uint v1227 = asuint(v1226);
                    uint v1228 = (v1084 + v1227);
                    bool v1229 = (v1228 < v1227);
                    uint v1230 = (v1229 ? v1084 : v1228);
                    uint v1233 = min(v1230, 0x7fffffc0u);
                    ByteAddressBuffer _h72 = ResourceDescriptorHeap[v1221];
                    float4 v1234 = float4(asfloat(_h72.Load3(v1233)), 0.0f);
                    float v1235 = v1234.x;
                    v1236 = asuint(v1235);
                    float v1237 = v1234.y;
                    v1238 = asuint(v1237);
                    float v1239 = v1234.z;
                    v1240 = asuint(v1239);
                    v1242 = v1236;
                    v1243 = v1238;
                    v1244 = v1240;
                }
                do { // tgt @199
                    // blk 1241 @53
                    uint v1245 = (v903 * v216);
                    v1246 = (v217 + v1245);
                    if (!(v919)) {
                        // blk 1247 @54
                        v1248 = (v920 >> 5u);
                        uint v1249 = min(v1248, HEAP_VIEW_SLOT);
                        uint v1250 = (v1249 << 2u);
                        uint v1251 = min(v1250, 0x7fffffc0u);
                        float4 v1252 = float4(asfloat(__res_255.Load(v1251)), 0.0f, 0.0f, 0.0f);
                        float v1253 = v1252.x;
                        uint v1254 = asuint(v1253);
                        v1255 = (v1254 & 0x3fffffffu);
                        float4 v1256 = float4(asfloat(__res_253.Load(v1251)), 0.0f, 0.0f, 0.0f);
                        float v1257 = v1256.x;
                        v1258 = asuint(v1257);
                        uint v1259 = (v1246 + v1258);
                        bool v1260 = (v1259 < v1258);
                        uint v1261 = (v1260 ? v1246 : v1259);
                        uint v1264 = min(v1261, 0x7fffffc0u);
                        ByteAddressBuffer _h73 = ResourceDescriptorHeap[v1248];
                        float4 v1265 = float4(asfloat(_h73.Load2(v1264)), 0.0f, 0.0f);
                        float v1266 = v1265.x;
                        v1267 = asuint(v1266);
                        float v1268 = v1265.y;
                        v1269 = asuint(v1268);
                        v1270 = (v1255 != 0u);
                        if (v1270) {
                            // blk 1271 @55
                            uint v1272 = (112u + v1258);
                            bool v1273 = (v1272 < v1258);
                            uint v1274 = (v1273 ? 112u : v1272);
                            uint v1275 = min(v1274, 0x7fffffc0u);
                            ByteAddressBuffer _h74 = ResourceDescriptorHeap[v1248];
                            float4 v1276 = float4(asfloat(_h74.Load(v1275)), 0.0f, 0.0f, 0.0f);
                            float v1277 = v1276.x;
                            v1278 = asuint(v1277);
                            uint v1279 = (116u + v1258);
                            bool v1280 = (v1279 < v1258);
                            uint v1281 = (v1280 ? 116u : v1279);
                            uint v1282 = min(v1281, 0x7fffffc0u);
                            ByteAddressBuffer _h75 = ResourceDescriptorHeap[v1248];
                            float4 v1283 = float4(asfloat(_h75.Load(v1282)), 0.0f, 0.0f, 0.0f);
                            float v1284 = v1283.x;
                            v1285 = asuint(v1284);
                            uint v1286 = (120u + v1258);
                            bool v1287 = (v1286 < v1258);
                            uint v1288 = (v1287 ? 120u : v1286);
                            uint v1289 = min(v1288, 0x7fffffc0u);
                            ByteAddressBuffer _h76 = ResourceDescriptorHeap[v1248];
                            float4 v1290 = float4(asfloat(_h76.Load(v1289)), 0.0f, 0.0f, 0.0f);
                            float v1291 = v1290.x;
                            v1292 = asuint(v1291);
                            v1294 = v1278;
                            v1295 = v1285;
                            v1296 = v1292;
                        } else {
                            v1294 = 0u;
                            v1295 = 0u;
                            v1296 = 0u;
                        }
                        // blk 1293 @56
                        v1297 = (v1255 == 0u);
                        if (v1297) {
                            // blk 1298 @57
                            ConstantBuffer<CB64K> _h77 = ResourceDescriptorHeap[v1248];
                            uint4 v1300 = _h77.v[7u];
                            v1301 = v1300.x;
                            v1302 = v1300.y;
                            v1303 = v1300.z;
                            v1305 = v1301;
                            v1306 = v1302;
                            v1307 = v1303;
                        } else {
                            v1305 = v1294;
                            v1306 = v1295;
                            v1307 = v1296;
                        }
                        // blk 1304 @58
                        if (v1270) {
                            // blk 1308 @59
                            uint v1309 = (96u + v1258);
                            bool v1310 = (v1309 < v1258);
                            uint v1311 = (v1310 ? 96u : v1309);
                            uint v1312 = min(v1311, 0x7fffffc0u);
                            ByteAddressBuffer _h78 = ResourceDescriptorHeap[v1248];
                            float4 v1313 = float4(asfloat(_h78.Load(v1312)), 0.0f, 0.0f, 0.0f);
                            float v1314 = v1313.x;
                            v1315 = asuint(v1314);
                            uint v1316 = (100u + v1258);
                            bool v1317 = (v1316 < v1258);
                            uint v1318 = (v1317 ? 100u : v1316);
                            uint v1319 = min(v1318, 0x7fffffc0u);
                            ByteAddressBuffer _h79 = ResourceDescriptorHeap[v1248];
                            float4 v1320 = float4(asfloat(_h79.Load(v1319)), 0.0f, 0.0f, 0.0f);
                            float v1321 = v1320.x;
                            v1322 = asuint(v1321);
                            uint v1323 = (104u + v1258);
                            bool v1324 = (v1323 < v1258);
                            uint v1325 = (v1324 ? 104u : v1323);
                            uint v1326 = min(v1325, 0x7fffffc0u);
                            ByteAddressBuffer _h80 = ResourceDescriptorHeap[v1248];
                            float4 v1327 = float4(asfloat(_h80.Load(v1326)), 0.0f, 0.0f, 0.0f);
                            float v1328 = v1327.x;
                            v1329 = asuint(v1328);
                            uint v1330 = (108u + v1258);
                            bool v1331 = (v1330 < v1258);
                            uint v1332 = (v1331 ? 108u : v1330);
                            uint v1333 = min(v1332, 0x7fffffc0u);
                            ByteAddressBuffer _h81 = ResourceDescriptorHeap[v1248];
                            float4 v1334 = float4(asfloat(_h81.Load(v1333)), 0.0f, 0.0f, 0.0f);
                            float v1335 = v1334.x;
                            v1336 = asuint(v1335);
                            v1338 = v1315;
                            v1339 = v1322;
                            v1340 = v1329;
                            v1341 = v1336;
                        } else {
                            v1338 = 0u;
                            v1339 = 0u;
                            v1340 = 0u;
                            v1341 = 0u;
                        }
                        // blk 1337 @60
                        if (v1297) {
                            // blk 1342 @61
                            ConstantBuffer<CB64K> _h82 = ResourceDescriptorHeap[v1248];
                            uint4 v1344 = _h82.v[6u];
                            v1345 = v1344.x;
                            v1346 = v1344.y;
                            v1347 = v1344.z;
                            v1348 = v1344.w;
                            v1350 = v1345;
                            v1351 = v1346;
                            v1352 = v1347;
                            v1353 = v1348;
                        } else {
                            v1350 = v1338;
                            v1351 = v1339;
                            v1352 = v1340;
                            v1353 = v1341;
                        }
                        // blk 1349 @62
                        bool v1354 = (v1353 == 0u);
                        uint v1355 = (v1269 << 8u);
                        uint v1356 = (v1267 >> 8u);
                        uint v1357 = (v1269 >> 16u);
                        float v1358 = (float)(v1357);
                        uint v1359 = (v1267 & 255u);
                        uint v1360 = (v1355 & 0x00ffff00u);
                        uint v1361 = (v1359 | v1360);
                        float v1362 = (float)(v1356);
                        float v1363 = asfloat(v1307);
                        float v1364 = asfloat(v1352);
                        float v1365 = mad(v1358, v1363, v1364);
                        v1366 = asuint(v1365);
                        float v1367 = (float)(v1361);
                        float v1368 = asfloat(v1305);
                        float v1369 = asfloat(v1350);
                        float v1370 = mad(v1362, v1368, v1369);
                        v1371 = asuint(v1370);
                        float v1372 = asfloat(v1306);
                        float v1373 = asfloat(v1351);
                        float v1374 = mad(v1367, v1372, v1373);
                        v1375 = asuint(v1374);
                        if (!(v1354)) {
                            // blk 1376 @63
                            bool v1377 = (v1353 == 1u);
                            v1378 = (v1377 ? v1375 : v1371);
                            v1379 = (v1377 ? v1366 : v1375);
                            v1380 = (v1377 ? v1371 : v1366);
                            v2724 = v1080;
                            v2725 = v1081;
                            v2726 = v1082;
                            v2727 = v1242;
                            v2728 = v1243;
                            v2729 = v1244;
                            v2730 = v1378;
                            v2731 = v1379;
                            v2732 = v1380;
                            break;
                        }
                        // blk 1381 @64
                        v2724 = v1080;
                        v2725 = v1081;
                        v2726 = v1082;
                        v2727 = v1242;
                        v2728 = v1243;
                        v2729 = v1244;
                        v2730 = v1366;
                        v2731 = v1375;
                        v2732 = v1371;
                        break;
                    }
                    // blk 1382 @65
                    uint v1383 = (v920 >> 5u);
                    uint v1384 = min(v1383, HEAP_VIEW_SLOT);
                    uint v1385 = (v1384 << 2u);
                    uint v1386 = min(v1385, 0x7fffffc0u);
                    float4 v1387 = float4(asfloat(__res_253.Load(v1386)), 0.0f, 0.0f, 0.0f);
                    float v1388 = v1387.x;
                    uint v1389 = asuint(v1388);
                    uint v1390 = (v1246 + v1389);
                    bool v1391 = (v1390 < v1389);
                    uint v1392 = (v1391 ? v1246 : v1390);
                    uint v1395 = min(v1392, 0x7fffffc0u);
                    ByteAddressBuffer _h83 = ResourceDescriptorHeap[v1383];
                    float4 v1396 = float4(asfloat(_h83.Load3(v1395)), 0.0f);
                    float v1397 = v1396.x;
                    v1398 = asuint(v1397);
                    float v1399 = v1396.y;
                    v1400 = asuint(v1399);
                    float v1401 = v1396.z;
                    v1402 = asuint(v1401);
                    v2724 = v1080;
                    v2725 = v1081;
                    v2726 = v1082;
                    v2727 = v1242;
                    v2728 = v1243;
                    v2729 = v1244;
                    v2730 = v1398;
                    v2731 = v1400;
                    v2732 = v1402;
                } while (false); // end do @199
            } else {
                // blk 1403 @66
                if (!(v919)) {
                    // blk 1404 @67
                    v1405 = (v920 >> 5u);
                    uint v1406 = min(v1405, HEAP_VIEW_SLOT);
                    uint v1407 = (v1406 << 2u);
                    uint v1408 = min(v1407, 0x7fffffc0u);
                    float4 v1409 = float4(asfloat(__res_255.Load(v1408)), 0.0f, 0.0f, 0.0f);
                    float v1410 = v1409.x;
                    uint v1411 = asuint(v1410);
                    v1412 = (v1411 & 0x3fffffffu);
                    float4 v1413 = float4(asfloat(__res_253.Load(v1408)), 0.0f, 0.0f, 0.0f);
                    float v1414 = v1413.x;
                    v1415 = asuint(v1414);
                    uint v1416 = (v907 + v1415);
                    bool v1417 = (v1416 < v1415);
                    uint v1418 = (v1417 ? v907 : v1416);
                    uint v1421 = min(v1418, 0x7fffffc0u);
                    ByteAddressBuffer _h84 = ResourceDescriptorHeap[v1405];
                    float4 v1422 = float4(asfloat(_h84.Load2(v1421)), 0.0f, 0.0f);
                    float v1423 = v1422.x;
                    v1424 = asuint(v1423);
                    float v1425 = v1422.y;
                    v1426 = asuint(v1425);
                    v1427 = (v1412 != 0u);
                    if (v1427) {
                        // blk 1428 @68
                        uint v1429 = (112u + v1415);
                        bool v1430 = (v1429 < v1415);
                        uint v1431 = (v1430 ? 112u : v1429);
                        uint v1432 = min(v1431, 0x7fffffc0u);
                        ByteAddressBuffer _h85 = ResourceDescriptorHeap[v1405];
                        float4 v1433 = float4(asfloat(_h85.Load(v1432)), 0.0f, 0.0f, 0.0f);
                        float v1434 = v1433.x;
                        v1435 = asuint(v1434);
                        uint v1436 = (116u + v1415);
                        bool v1437 = (v1436 < v1415);
                        uint v1438 = (v1437 ? 116u : v1436);
                        uint v1439 = min(v1438, 0x7fffffc0u);
                        ByteAddressBuffer _h86 = ResourceDescriptorHeap[v1405];
                        float4 v1440 = float4(asfloat(_h86.Load(v1439)), 0.0f, 0.0f, 0.0f);
                        float v1441 = v1440.x;
                        v1442 = asuint(v1441);
                        uint v1443 = (120u + v1415);
                        bool v1444 = (v1443 < v1415);
                        uint v1445 = (v1444 ? 120u : v1443);
                        uint v1446 = min(v1445, 0x7fffffc0u);
                        ByteAddressBuffer _h87 = ResourceDescriptorHeap[v1405];
                        float4 v1447 = float4(asfloat(_h87.Load(v1446)), 0.0f, 0.0f, 0.0f);
                        float v1448 = v1447.x;
                        v1449 = asuint(v1448);
                        v1451 = v1435;
                        v1452 = v1442;
                        v1453 = v1449;
                    } else {
                        v1451 = 0u;
                        v1452 = 0u;
                        v1453 = 0u;
                    }
                    // blk 1450 @69
                    v1454 = (v1412 == 0u);
                    if (v1454) {
                        // blk 1455 @70
                        ConstantBuffer<CB64K> _h88 = ResourceDescriptorHeap[v1405];
                        uint4 v1457 = _h88.v[7u];
                        v1458 = v1457.x;
                        v1459 = v1457.y;
                        v1460 = v1457.z;
                        v1462 = v1458;
                        v1463 = v1459;
                        v1464 = v1460;
                    } else {
                        v1462 = v1451;
                        v1463 = v1452;
                        v1464 = v1453;
                    }
                    // blk 1461 @71
                    if (v1427) {
                        // blk 1465 @72
                        uint v1466 = (96u + v1415);
                        bool v1467 = (v1466 < v1415);
                        uint v1468 = (v1467 ? 96u : v1466);
                        uint v1469 = min(v1468, 0x7fffffc0u);
                        ByteAddressBuffer _h89 = ResourceDescriptorHeap[v1405];
                        float4 v1470 = float4(asfloat(_h89.Load(v1469)), 0.0f, 0.0f, 0.0f);
                        float v1471 = v1470.x;
                        v1472 = asuint(v1471);
                        uint v1473 = (100u + v1415);
                        bool v1474 = (v1473 < v1415);
                        uint v1475 = (v1474 ? 100u : v1473);
                        uint v1476 = min(v1475, 0x7fffffc0u);
                        ByteAddressBuffer _h90 = ResourceDescriptorHeap[v1405];
                        float4 v1477 = float4(asfloat(_h90.Load(v1476)), 0.0f, 0.0f, 0.0f);
                        float v1478 = v1477.x;
                        v1479 = asuint(v1478);
                        uint v1480 = (104u + v1415);
                        bool v1481 = (v1480 < v1415);
                        uint v1482 = (v1481 ? 104u : v1480);
                        uint v1483 = min(v1482, 0x7fffffc0u);
                        ByteAddressBuffer _h91 = ResourceDescriptorHeap[v1405];
                        float4 v1484 = float4(asfloat(_h91.Load(v1483)), 0.0f, 0.0f, 0.0f);
                        float v1485 = v1484.x;
                        v1486 = asuint(v1485);
                        uint v1487 = (108u + v1415);
                        bool v1488 = (v1487 < v1415);
                        uint v1489 = (v1488 ? 108u : v1487);
                        uint v1490 = min(v1489, 0x7fffffc0u);
                        ByteAddressBuffer _h92 = ResourceDescriptorHeap[v1405];
                        float4 v1491 = float4(asfloat(_h92.Load(v1490)), 0.0f, 0.0f, 0.0f);
                        float v1492 = v1491.x;
                        v1493 = asuint(v1492);
                        v1495 = v1472;
                        v1496 = v1479;
                        v1497 = v1486;
                        v1498 = v1493;
                    } else {
                        v1495 = 0u;
                        v1496 = 0u;
                        v1497 = 0u;
                        v1498 = 0u;
                    }
                    // blk 1494 @73
                    if (v1454) {
                        // blk 1499 @74
                        ConstantBuffer<CB64K> _h93 = ResourceDescriptorHeap[v1405];
                        uint4 v1501 = _h93.v[6u];
                        v1502 = v1501.x;
                        v1503 = v1501.y;
                        v1504 = v1501.z;
                        v1505 = v1501.w;
                        v1507 = v1502;
                        v1508 = v1503;
                        v1509 = v1504;
                        v1510 = v1505;
                    } else {
                        v1507 = v1495;
                        v1508 = v1496;
                        v1509 = v1497;
                        v1510 = v1498;
                    }
                    do { // tgt @79
                        // blk 1506 @75
                        bool v1511 = (v1510 == 0u);
                        uint v1512 = (v1426 << 8u);
                        uint v1513 = (v1424 >> 8u);
                        uint v1514 = (v1426 >> 16u);
                        float v1515 = (float)(v1514);
                        uint v1516 = (v1424 & 255u);
                        uint v1517 = (v1512 & 0x00ffff00u);
                        uint v1518 = (v1516 | v1517);
                        float v1519 = (float)(v1513);
                        float v1520 = (float)(v1518);
                        float v1521 = asfloat(v1464);
                        float v1522 = asfloat(v1509);
                        float v1523 = mad(v1515, v1521, v1522);
                        v1524 = asuint(v1523);
                        float v1525 = asfloat(v1462);
                        float v1526 = asfloat(v1507);
                        float v1527 = mad(v1519, v1525, v1526);
                        v1528 = asuint(v1527);
                        float v1529 = asfloat(v1463);
                        float v1530 = asfloat(v1508);
                        float v1531 = mad(v1520, v1529, v1530);
                        v1532 = asuint(v1531);
                        if (!(v1511)) {
                            // blk 1533 @76
                            bool v1534 = (v1510 == 1u);
                            v1535 = (v1534 ? v1532 : v1528);
                            v1536 = (v1534 ? v1524 : v1532);
                            v1537 = (v1534 ? v1528 : v1524);
                            v1561 = v1535;
                            v1562 = v1536;
                            v1563 = v1537;
                            break;
                        }
                        // blk 1538 @77
                        v1561 = v1524;
                        v1562 = v1532;
                        v1563 = v1528;
                    } while (false); // end do @79
                } else {
                    // blk 1539 @78
                    uint v1540 = (v920 >> 5u);
                    uint v1541 = min(v1540, HEAP_VIEW_SLOT);
                    uint v1542 = (v1541 << 2u);
                    uint v1543 = min(v1542, 0x7fffffc0u);
                    float4 v1544 = float4(asfloat(__res_253.Load(v1543)), 0.0f, 0.0f, 0.0f);
                    float v1545 = v1544.x;
                    uint v1546 = asuint(v1545);
                    uint v1547 = (v907 + v1546);
                    bool v1548 = (v1547 < v1546);
                    uint v1549 = (v1548 ? v907 : v1547);
                    uint v1552 = min(v1549, 0x7fffffc0u);
                    ByteAddressBuffer _h94 = ResourceDescriptorHeap[v1540];
                    float4 v1553 = float4(asfloat(_h94.Load3(v1552)), 0.0f);
                    float v1554 = v1553.x;
                    v1555 = asuint(v1554);
                    float v1556 = v1553.y;
                    v1557 = asuint(v1556);
                    float v1558 = v1553.z;
                    v1559 = asuint(v1558);
                    v1561 = v1555;
                    v1562 = v1557;
                    v1563 = v1559;
                }
                // blk 1560 @79
                uint v1564 = (v218 & 24u);
                v1565 = (v1564 == 24u);
                bool v1566 = (v1564 != 24u);
                if (!(v1566)) {
                    // blk 1567 @80
                    v1568 = (v728 >> 5u);
                    uint v1569 = min(v1568, HEAP_VIEW_SLOT);
                    uint v1570 = (v1569 << 2u);
                    v1571 = min(v1570, 0x7fffffc0u);
                    float4 v1572 = float4(asfloat(__res_255.Load(v1571)), 0.0f, 0.0f, 0.0f);
                    float v1573 = v1572.x;
                    uint v1574 = asuint(v1573);
                    v1575 = (v1574 & 0x3fffffffu);
                    bool v1576 = (v1575 != 0u);
                    if (v1576) {
                        // blk 1577 @81
                        float4 v1580 = float4(asfloat(__res_253.Load(v1571)), 0.0f, 0.0f, 0.0f);
                        float v1581 = v1580.x;
                        uint v1582 = asuint(v1581);
                        uint v1583 = min(v1582, 0x7fffffc0u);
                        ByteAddressBuffer _h95 = ResourceDescriptorHeap[v1568];
                        float4 v1584 = float4(asfloat(_h95.Load(v1583)), 0.0f, 0.0f, 0.0f);
                        float v1585 = v1584.x;
                        v1586 = asuint(v1585);
                        v1588 = v1586;
                    } else {
                        v1588 = 0u;
                    }
                    // blk 1587 @82
                    bool v1589 = (v1575 == 0u);
                    if (v1589) {
                        // blk 1590 @83
                        ConstantBuffer<CB64K> _h96 = ResourceDescriptorHeap[v1568];
                        uint4 v1593 = _h96.v[0u];
                        v1594 = v1593.x;
                        v1596 = v1594;
                    } else {
                        v1596 = v1588;
                    }
                    // blk 1595 @84
                    uint v1597 = (v1596 >> 30u);
                    v1598 = (v1597 & 1u);
                    uint v1599 = (v1596 >> 29u);
                    v1600 = (v1599 & 1u);
                    uint v1601 = (v1596 >> 17u);
                    v1602 = (v1601 & 4095u);
                    v1605 = v1602;
                    v1606 = v1600;
                    v1607 = v1598;
                } else {
                    // blk 1603 @85
                    v1605 = 0u;
                    v1606 = 0u;
                    v1607 = 0u;
                }
                // blk 1604 @86
                v1608 = (asint(v209) > asint(0xffffffffu));
                bool v1609 = (asint(v209) < asint(0u));
                if (!(v1609)) {
                    // blk 1610 @87
                    bool v1611 = (v1607 == 0u);
                    if (!(v1611)) {
                        // blk 1612 @88
                        bool v1613 = (v1606 != 0u);
                        if (!(v1613)) {
                            // blk 1614 @89
                            uint v1615 = (v1605 & 31u);
                            bool v1616 = (v1605 != 0u);
                            uint v1617 = (v902 << v1615);
                            uint v1618 = (v1616 ? 65535u : 255u);
                            uint v1619 = (v209 + v1617);
                            uint v1620 = (0xfffffffcu & v1619);
                            uint v1621 = (v1619 << 3u);
                            uint v1622 = (v920 >> 5u);
                            uint v1623 = min(v1622, HEAP_VIEW_SLOT);
                            uint v1624 = (v1623 << 2u);
                            uint v1625 = min(v1624, 0x7fffffc0u);
                            float4 v1626 = float4(asfloat(__res_253.Load(v1625)), 0.0f, 0.0f, 0.0f);
                            float v1627 = v1626.x;
                            uint v1628 = asuint(v1627);
                            uint v1629 = (v1620 + v1628);
                            bool v1630 = (v1629 < v1628);
                            uint v1631 = (v1630 ? v1620 : v1629);
                            uint v1634 = min(v1631, 0x7fffffc0u);
                            ByteAddressBuffer _h97 = ResourceDescriptorHeap[v1622];
                            float4 v1635 = float4(asfloat(_h97.Load(v1634)), 0.0f, 0.0f, 0.0f);
                            float v1636 = v1635.x;
                            uint v1637 = asuint(v1636);
                            uint v1638 = (24u & v1621);
                            uint v1639 = (v1637 >> v1638);
                            v1640 = (v1618 & v1639);
                            v1643 = v1640;
                        } else {
                            // blk 1641 @90
                            v1643 = v1605;
                        }
                        // blk 1642 @91
                        v1646 = v1643;
                        v1647 = 0xffffffffu;
                    } else {
                        // blk 1644 @92
                        v1646 = 0u;
                        v1647 = 0u;
                    }
                    do { // tgt @101
                        // blk 1645 @93
                        bool v1648 = (0xffffffffu == v1647);
                        if (!(v1648)) {
                            // blk 1649 @94
                            uint v1650 = (v902 * v208);
                            bool v1651 = (v208 != 4u);
                            v1652 = (v209 + v1650);
                            if (!(v1651)) {
                                // blk 1653 @95
                                uint v1654 = (v920 >> 5u);
                                uint v1655 = min(v1654, HEAP_VIEW_SLOT);
                                uint v1656 = (v1655 << 2u);
                                uint v1657 = min(v1656, 0x7fffffc0u);
                                float4 v1658 = float4(asfloat(__res_253.Load(v1657)), 0.0f, 0.0f, 0.0f);
                                float v1659 = v1658.x;
                                uint v1660 = asuint(v1659);
                                uint v1661 = (v1652 + v1660);
                                bool v1662 = (v1661 < v1660);
                                uint v1663 = (v1662 ? v1652 : v1661);
                                uint v1666 = min(v1663, 0x7fffffc0u);
                                ByteAddressBuffer _h98 = ResourceDescriptorHeap[v1654];
                                float4 v1667 = float4(asfloat(_h98.Load(v1666)), 0.0f, 0.0f, 0.0f);
                                float v1668 = v1667.x;
                                uint v1669 = asuint(v1668);
                                v1670 = (v1669 & 255u);
                                v1711 = v1670;
                                break;
                            }
                            // blk 1671 @96
                            bool v1672 = (v208 != 8u);
                            if (!(v1672)) {
                                // blk 1673 @97
                                uint v1674 = (v920 >> 5u);
                                uint v1675 = min(v1674, HEAP_VIEW_SLOT);
                                uint v1676 = (v1675 << 2u);
                                uint v1677 = min(v1676, 0x7fffffc0u);
                                float4 v1678 = float4(asfloat(__res_253.Load(v1677)), 0.0f, 0.0f, 0.0f);
                                float v1679 = v1678.x;
                                uint v1680 = asuint(v1679);
                                uint v1681 = (v1652 + v1680);
                                bool v1682 = (v1681 < v1680);
                                uint v1683 = (v1682 ? v1652 : v1681);
                                uint v1686 = min(v1683, 0x7fffffc0u);
                                ByteAddressBuffer _h99 = ResourceDescriptorHeap[v1674];
                                float4 v1687 = float4(asfloat(_h99.Load(v1686)), 0.0f, 0.0f, 0.0f);
                                float v1688 = v1687.x;
                                uint v1689 = asuint(v1688);
                                v1690 = (65535u & v1689);
                                v1711 = v1690;
                                break;
                            }
                            // blk 1691 @98
                            uint v1692 = (v920 >> 5u);
                            uint v1693 = min(v1692, HEAP_VIEW_SLOT);
                            uint v1694 = (v1693 << 2u);
                            uint v1695 = min(v1694, 0x7fffffc0u);
                            float4 v1696 = float4(asfloat(__res_253.Load(v1695)), 0.0f, 0.0f, 0.0f);
                            float v1697 = v1696.x;
                            uint v1698 = asuint(v1697);
                            uint v1699 = (v1652 + v1698);
                            bool v1700 = (v1699 < v1698);
                            uint v1701 = (v1700 ? v1652 : v1699);
                            uint v1704 = min(v1701, 0x7fffffc0u);
                            ByteAddressBuffer _h100 = ResourceDescriptorHeap[v1692];
                            float4 v1705 = float4(asfloat(_h100.Load(v1704)), 0.0f, 0.0f, 0.0f);
                            float v1706 = v1705.x;
                            v1707 = asuint(v1706);
                            v1711 = v1707;
                            break;
                        }
                        // blk 1708 @99
                        v1711 = v1646;
                    } while (false); // end do @101
                } else {
                    // blk 1709 @100
                    v1711 = 0u;
                }
                // blk 1710 @101
                v1712 = (v212 == 0xffffffffu);
                if (!(v1712)) {
                    // blk 1713 @102
                    uint v1714 = (v213 + v1711);
                    uint v1715 = (v1714 >> 2u);
                    uint v1716 = (15u & v1714);
                    uint v1717 = (0xfffff000u & v1714);
                    uint v1718 = (1020u & v1715);
                    uint v1719 = (1u << v1716);
                    uint v1720 = (v212 + v1718);
                    uint v1721 = (v95 + 2752u);
                    uint v1722 = (v1721 >> 5u);
                    uint v1723 = (v1722 << 2u);
                    uint v1724 = min(v1723, 0x7fffffc0u);
                    float4 v1725 = float4(asfloat(__res_252.Load(v1724)), 0.0f, 0.0f, 0.0f);
                    float v1726 = v1725.x;
                    uint v1727 = asuint(v1726);
                    uint v1728 = (v1727 >> 31u);
                    bool v1729 = (v1728 != 0u);
                    uint v1730 = (v1729 ? 1u : v1727);
                    uint v1731 = (v1727 << 4u);
                    uint v1732 = min(v1727, HEAP_VIEW_SLOT);
                    uint v1733 = (v1732 << 2u);
                    uint v1734 = min(v1733, 0x7fffffc0u);
                    float4 v1735 = float4(asfloat(__res_253.Load(v1734)), 0.0f, 0.0f, 0.0f);
                    float v1736 = v1735.x;
                    uint v1737 = asuint(v1736);
                    uint v1738 = (v1729 ? v1731 : v1737);
                    uint v1739 = (v1720 + v1738);
                    bool v1740 = (v1739 < v1738);
                    uint v1741 = (v1740 ? v1720 : v1739);
                    uint v1744 = min(v1741, 0x7fffffc0u);
                    ByteAddressBuffer _h101 = ResourceDescriptorHeap[v1730];
                    float4 v1745 = float4(asfloat(_h101.Load(v1744)), 0.0f, 0.0f, 0.0f);
                    float v1746 = v1745.x;
                    uint v1747 = asuint(v1746);
                    uint v1748 = (v1747 << 16u);
                    uint v1749 = (v1748 >> 16u);
                    uint v1750 = (v1749 & v1719);
                    bool v1751 = (0u != v1750);
                    uint v1752 = (0xffffffffu + v1719);
                    uint v1753 = (v1749 & v1752);
                    uint v1754 = (v1747 >> 16u);
                    uint v1755 = countbits(v1753);
                    uint v1756 = (v1754 + v1755);
                    uint v1757 = (v1756 + 1u);
                    uint v1758 = (v1757 | v1717);
                    v1759 = (v1751 ? v1758 : v1717);
                    v1762 = v1759;
                } else {
                    // blk 1760 @103
                    v1762 = v1711;
                }
                do { // tgt @128
                    do { // tgt @123
                        do { // tgt @122
                            do { // tgt @121
                                do { // tgt @119
                                    // blk 1761 @104
                                    float v1763 = (float)(v1762);
                                    uint v1764 = (uint)(v1763);
                                    uint v1765 = (4095u & v1764);
                                    uint v1766 = (v211 + v1765);
                                    uint v1767 = (v1766 * 48u);
                                    uint v1768 = (v95 + 160u);
                                    uint v1769 = (v1768 >> 5u);
                                    uint v1770 = (v1769 << 2u);
                                    uint v1771 = min(v1770, 0x7fffffc0u);
                                    float4 v1772 = float4(asfloat(__res_252.Load(v1771)), 0.0f, 0.0f, 0.0f);
                                    float v1773 = v1772.x;
                                    uint v1774 = asuint(v1773);
                                    uint v1775 = (v1774 >> 31u);
                                    bool v1776 = (v1775 != 0u);
                                    v1777 = (v1776 ? 1u : v1774);
                                    uint v1778 = (v1774 << 4u);
                                    uint v1779 = min(v1774, HEAP_VIEW_SLOT);
                                    uint v1780 = (v1779 << 2u);
                                    uint v1781 = min(v1780, 0x7fffffc0u);
                                    float4 v1782 = float4(asfloat(__res_253.Load(v1781)), 0.0f, 0.0f, 0.0f);
                                    float v1783 = v1782.x;
                                    uint v1784 = asuint(v1783);
                                    v1785 = (v1776 ? v1778 : v1784);
                                    uint v1786 = (v1767 + v1785);
                                    bool v1787 = (v1786 < v1785);
                                    uint v1788 = (v1787 ? v1767 : v1786);
                                    uint v1791 = min(v1788, 0x7fffffc0u);
                                    ByteAddressBuffer _h102 = ResourceDescriptorHeap[v1777];
                                    float4 v1792 = asfloat(_h102.Load4(v1791));
                                    float v1793 = v1792.x;
                                    float v1794 = v1792.y;
                                    float v1795 = v1792.z;
                                    float v1796 = v1792.w;
                                    uint v1797 = (v1767 + 16u);
                                    uint v1798 = (v1797 + v1785);
                                    bool v1799 = (v1798 < v1785);
                                    uint v1800 = (v1799 ? v1797 : v1798);
                                    uint v1801 = min(v1800, 0x7fffffc0u);
                                    ByteAddressBuffer _h103 = ResourceDescriptorHeap[v1777];
                                    float4 v1802 = asfloat(_h103.Load4(v1801));
                                    float v1803 = v1802.x;
                                    float v1804 = v1802.y;
                                    float v1805 = v1802.z;
                                    float v1806 = v1802.w;
                                    uint v1807 = (v1767 + 32u);
                                    uint v1808 = (v1807 + v1785);
                                    bool v1809 = (v1808 < v1785);
                                    uint v1810 = (v1809 ? v1807 : v1808);
                                    uint v1811 = min(v1810, 0x7fffffc0u);
                                    ByteAddressBuffer _h104 = ResourceDescriptorHeap[v1777];
                                    float4 v1812 = asfloat(_h104.Load4(v1811));
                                    float v1813 = v1812.x;
                                    float v1814 = v1812.y;
                                    float v1815 = v1812.z;
                                    float v1816 = v1812.w;
                                    float v1817 = asfloat(v1561);
                                    float v1818 = (v1793 * v1817);
                                    bool v1819 = (v1793 == 0.0f);
                                    bool v1820 = (v1817 == 0.0f);
                                    uint v1821 = (v1819 || v1820);
                                    float v1822 = (v1821 ? 0.0f : v1818);
                                    float v1823 = (v1803 * v1817);
                                    bool v1824 = (v1803 == 0.0f);
                                    uint v1825 = (v1824 || v1820);
                                    float v1826 = (v1825 ? 0.0f : v1823);
                                    float v1827 = asfloat(v1562);
                                    float v1828 = mad(v1794, v1827, v1822);
                                    float v1829 = mad(v1804, v1827, v1826);
                                    float v1830 = asfloat(v1563);
                                    float v1831 = mad(v1795, v1830, v1828);
                                    float v1832 = mad(v1805, v1830, v1829);
                                    float v1833 = (v1831 + v1796);
                                    v1834 = asuint(v1833);
                                    float v1835 = (v1832 + v1806);
                                    v1836 = asuint(v1835);
                                    float v1837 = (v1813 * v1817);
                                    bool v1838 = (v1813 == 0.0f);
                                    uint v1839 = (v1838 || v1820);
                                    float v1840 = (v1839 ? 0.0f : v1837);
                                    uint v1841 = (v904 * v216);
                                    float v1842 = mad(v1814, v1827, v1840);
                                    v1843 = (v217 + v1841);
                                    float v1844 = mad(v1815, v1830, v1842);
                                    float v1845 = (v1844 + v1816);
                                    v1846 = asuint(v1845);
                                    if (v919) {
                                        break;
                                    }
                                    // blk 1847 @105
                                    v1848 = (v920 >> 5u);
                                    uint v1849 = min(v1848, HEAP_VIEW_SLOT);
                                    uint v1850 = (v1849 << 2u);
                                    uint v1851 = min(v1850, 0x7fffffc0u);
                                    float4 v1852 = float4(asfloat(__res_255.Load(v1851)), 0.0f, 0.0f, 0.0f);
                                    float v1853 = v1852.x;
                                    uint v1854 = asuint(v1853);
                                    v1855 = (v1854 & 0x3fffffffu);
                                    float4 v1856 = float4(asfloat(__res_253.Load(v1851)), 0.0f, 0.0f, 0.0f);
                                    float v1857 = v1856.x;
                                    v1858 = asuint(v1857);
                                    uint v1859 = (v1843 + v1858);
                                    bool v1860 = (v1859 < v1858);
                                    uint v1861 = (v1860 ? v1843 : v1859);
                                    uint v1864 = min(v1861, 0x7fffffc0u);
                                    ByteAddressBuffer _h105 = ResourceDescriptorHeap[v1848];
                                    float4 v1865 = float4(asfloat(_h105.Load2(v1864)), 0.0f, 0.0f);
                                    float v1866 = v1865.x;
                                    v1867 = asuint(v1866);
                                    float v1868 = v1865.y;
                                    v1869 = asuint(v1868);
                                    v1870 = (v1855 != 0u);
                                    if (v1870) {
                                        // blk 1871 @106
                                        uint v1872 = (112u + v1858);
                                        bool v1873 = (v1872 < v1858);
                                        uint v1874 = (v1873 ? 112u : v1872);
                                        uint v1875 = min(v1874, 0x7fffffc0u);
                                        ByteAddressBuffer _h106 = ResourceDescriptorHeap[v1848];
                                        float4 v1876 = float4(asfloat(_h106.Load(v1875)), 0.0f, 0.0f, 0.0f);
                                        float v1877 = v1876.x;
                                        v1878 = asuint(v1877);
                                        uint v1879 = (116u + v1858);
                                        bool v1880 = (v1879 < v1858);
                                        uint v1881 = (v1880 ? 116u : v1879);
                                        uint v1882 = min(v1881, 0x7fffffc0u);
                                        ByteAddressBuffer _h107 = ResourceDescriptorHeap[v1848];
                                        float4 v1883 = float4(asfloat(_h107.Load(v1882)), 0.0f, 0.0f, 0.0f);
                                        float v1884 = v1883.x;
                                        v1885 = asuint(v1884);
                                        uint v1886 = (120u + v1858);
                                        bool v1887 = (v1886 < v1858);
                                        uint v1888 = (v1887 ? 120u : v1886);
                                        uint v1889 = min(v1888, 0x7fffffc0u);
                                        ByteAddressBuffer _h108 = ResourceDescriptorHeap[v1848];
                                        float4 v1890 = float4(asfloat(_h108.Load(v1889)), 0.0f, 0.0f, 0.0f);
                                        float v1891 = v1890.x;
                                        v1892 = asuint(v1891);
                                        v1894 = v1878;
                                        v1895 = v1885;
                                        v1896 = v1892;
                                    } else {
                                        v1894 = 0u;
                                        v1895 = 0u;
                                        v1896 = 0u;
                                    }
                                    // blk 1893 @107
                                    v1897 = (v1855 == 0u);
                                    if (v1897) {
                                        // blk 1898 @108
                                        ConstantBuffer<CB64K> _h109 = ResourceDescriptorHeap[v1848];
                                        uint4 v1900 = _h109.v[7u];
                                        v1901 = v1900.x;
                                        v1902 = v1900.y;
                                        v1903 = v1900.z;
                                        v1905 = v1901;
                                        v1906 = v1902;
                                        v1907 = v1903;
                                    } else {
                                        v1905 = v1894;
                                        v1906 = v1895;
                                        v1907 = v1896;
                                    }
                                    // blk 1904 @109
                                    if (v1870) {
                                        // blk 1908 @110
                                        uint v1909 = (96u + v1858);
                                        bool v1910 = (v1909 < v1858);
                                        uint v1911 = (v1910 ? 96u : v1909);
                                        uint v1912 = min(v1911, 0x7fffffc0u);
                                        ByteAddressBuffer _h110 = ResourceDescriptorHeap[v1848];
                                        float4 v1913 = float4(asfloat(_h110.Load(v1912)), 0.0f, 0.0f, 0.0f);
                                        float v1914 = v1913.x;
                                        v1915 = asuint(v1914);
                                        uint v1916 = (100u + v1858);
                                        bool v1917 = (v1916 < v1858);
                                        uint v1918 = (v1917 ? 100u : v1916);
                                        uint v1919 = min(v1918, 0x7fffffc0u);
                                        ByteAddressBuffer _h111 = ResourceDescriptorHeap[v1848];
                                        float4 v1920 = float4(asfloat(_h111.Load(v1919)), 0.0f, 0.0f, 0.0f);
                                        float v1921 = v1920.x;
                                        v1922 = asuint(v1921);
                                        uint v1923 = (104u + v1858);
                                        bool v1924 = (v1923 < v1858);
                                        uint v1925 = (v1924 ? 104u : v1923);
                                        uint v1926 = min(v1925, 0x7fffffc0u);
                                        ByteAddressBuffer _h112 = ResourceDescriptorHeap[v1848];
                                        float4 v1927 = float4(asfloat(_h112.Load(v1926)), 0.0f, 0.0f, 0.0f);
                                        float v1928 = v1927.x;
                                        v1929 = asuint(v1928);
                                        uint v1930 = (108u + v1858);
                                        bool v1931 = (v1930 < v1858);
                                        uint v1932 = (v1931 ? 108u : v1930);
                                        uint v1933 = min(v1932, 0x7fffffc0u);
                                        ByteAddressBuffer _h113 = ResourceDescriptorHeap[v1848];
                                        float4 v1934 = float4(asfloat(_h113.Load(v1933)), 0.0f, 0.0f, 0.0f);
                                        float v1935 = v1934.x;
                                        v1936 = asuint(v1935);
                                        v1938 = v1915;
                                        v1939 = v1922;
                                        v1940 = v1929;
                                        v1941 = v1936;
                                    } else {
                                        v1938 = 0u;
                                        v1939 = 0u;
                                        v1940 = 0u;
                                        v1941 = 0u;
                                    }
                                    // blk 1937 @111
                                    if (v1897) {
                                        // blk 1942 @112
                                        ConstantBuffer<CB64K> _h114 = ResourceDescriptorHeap[v1848];
                                        uint4 v1944 = _h114.v[6u];
                                        v1945 = v1944.x;
                                        v1946 = v1944.y;
                                        v1947 = v1944.z;
                                        v1948 = v1944.w;
                                        v1950 = v1945;
                                        v1951 = v1946;
                                        v1952 = v1947;
                                        v1953 = v1948;
                                    } else {
                                        v1950 = v1938;
                                        v1951 = v1939;
                                        v1952 = v1940;
                                        v1953 = v1941;
                                    }
                                    // blk 1949 @113
                                    bool v1954 = (v1953 == 0u);
                                    uint v1955 = (v1869 << 8u);
                                    uint v1956 = (v1869 >> 16u);
                                    float v1957 = (float)(v1956);
                                    uint v1958 = (v1867 & 255u);
                                    uint v1959 = (v1955 & 0x00ffff00u);
                                    uint v1960 = (v1958 | v1959);
                                    uint v1961 = (v1867 >> 8u);
                                    float v1962 = asfloat(v1907);
                                    float v1963 = asfloat(v1952);
                                    float v1964 = mad(v1957, v1962, v1963);
                                    v1965 = asuint(v1964);
                                    float v1966 = (float)(v1960);
                                    float v1967 = (float)(v1961);
                                    float v1968 = asfloat(v1906);
                                    float v1969 = asfloat(v1951);
                                    float v1970 = mad(v1966, v1968, v1969);
                                    v1971 = asuint(v1970);
                                    float v1972 = asfloat(v1905);
                                    float v1973 = asfloat(v1950);
                                    float v1974 = mad(v1967, v1972, v1973);
                                    v1975 = asuint(v1974);
                                    if (!(v1954)) {
                                        // blk 1976 @114
                                        bool v1977 = (v1953 == 1u);
                                        v1978 = (v1977 ? v1971 : v1975);
                                        v1979 = (v1977 ? v1965 : v1971);
                                        v1980 = (v1977 ? v1975 : v1965);
                                        v1983 = v1978;
                                        v1984 = v1979;
                                        v1985 = v1980;
                                    } else {
                                        // blk 1981 @115
                                        v1983 = v1965;
                                        v1984 = v1971;
                                        v1985 = v1975;
                                    }
                                    do { // tgt @118
                                        // blk 1982 @116
                                        if (v1565) {
                                            break;
                                        }
                                        // blk 1986 @117
                                        v2011 = v1983;
                                        v2012 = v1984;
                                        v2013 = v1985;
                                        _tgt = 121u; break;
                                    } while (false); // end do @118
                                    if (_tgt == 118u) _tgt = 0u; else if (_tgt != 0u) break;
                                    // blk 1987 @118
                                    v2016 = v1983;
                                    v2017 = v1984;
                                    v2018 = v1985;
                                    _tgt = 123u; break;
                                } while (false); // end do @119
                                if (_tgt == 119u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 1988 @119
                                uint v1989 = (v920 >> 5u);
                                uint v1990 = min(v1989, HEAP_VIEW_SLOT);
                                uint v1991 = (v1990 << 2u);
                                uint v1992 = min(v1991, 0x7fffffc0u);
                                float4 v1993 = float4(asfloat(__res_253.Load(v1992)), 0.0f, 0.0f, 0.0f);
                                float v1994 = v1993.x;
                                uint v1995 = asuint(v1994);
                                uint v1996 = (v1843 + v1995);
                                bool v1997 = (v1996 < v1995);
                                uint v1998 = (v1997 ? v1843 : v1996);
                                uint v2001 = min(v1998, 0x7fffffc0u);
                                ByteAddressBuffer _h115 = ResourceDescriptorHeap[v1989];
                                float4 v2002 = float4(asfloat(_h115.Load3(v2001)), 0.0f);
                                float v2003 = v2002.x;
                                v2004 = asuint(v2003);
                                float v2005 = v2002.y;
                                v2006 = asuint(v2005);
                                float v2007 = v2002.z;
                                v2008 = asuint(v2007);
                                if (v1565) {
                                    _tgt = 122u; break;
                                }
                                // blk 2009 @120
                                v2011 = v2004;
                                v2012 = v2006;
                                v2013 = v2008;
                            } while (false); // end do @121
                            if (_tgt == 121u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 2010 @121
                            v2055 = 0u;
                            v2056 = v2011;
                            v2057 = v2012;
                            v2058 = v2013;
                            v2059 = 0u;
                            v2060 = 0u;
                            _tgt = 128u; break;
                        } while (false); // end do @122
                        if (_tgt == 122u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 2014 @122
                        v2016 = v2004;
                        v2017 = v2006;
                        v2018 = v2008;
                    } while (false); // end do @123
                    if (_tgt == 123u) _tgt = 0u; else if (_tgt != 0u) break;
                    // blk 2015 @123
                    v2019 = (v728 >> 5u);
                    uint v2020 = min(v2019, HEAP_VIEW_SLOT);
                    uint v2021 = (v2020 << 2u);
                    v2022 = min(v2021, 0x7fffffc0u);
                    float4 v2023 = float4(asfloat(__res_255.Load(v2022)), 0.0f, 0.0f, 0.0f);
                    float v2024 = v2023.x;
                    uint v2025 = asuint(v2024);
                    v2026 = (v2025 & 0x3fffffffu);
                    bool v2027 = (v2026 != 0u);
                    if (v2027) {
                        // blk 2028 @124
                        float4 v2031 = float4(asfloat(__res_253.Load(v2022)), 0.0f, 0.0f, 0.0f);
                        float v2032 = v2031.x;
                        uint v2033 = asuint(v2032);
                        uint v2034 = min(v2033, 0x7fffffc0u);
                        ByteAddressBuffer _h116 = ResourceDescriptorHeap[v2019];
                        float4 v2035 = float4(asfloat(_h116.Load(v2034)), 0.0f, 0.0f, 0.0f);
                        float v2036 = v2035.x;
                        v2037 = asuint(v2036);
                        v2039 = v2037;
                    } else {
                        v2039 = 0u;
                    }
                    // blk 2038 @125
                    bool v2040 = (v2026 == 0u);
                    if (v2040) {
                        // blk 2041 @126
                        ConstantBuffer<CB64K> _h117 = ResourceDescriptorHeap[v2019];
                        uint4 v2044 = _h117.v[0u];
                        v2045 = v2044.x;
                        v2047 = v2045;
                    } else {
                        v2047 = v2039;
                    }
                    // blk 2046 @127
                    uint v2048 = (v2047 >> 30u);
                    v2049 = (v2048 & 1u);
                    uint v2050 = (v2047 >> 29u);
                    v2051 = (v2050 & 1u);
                    uint v2052 = (v2047 >> 17u);
                    v2053 = (v2052 & 4095u);
                    v2055 = v2049;
                    v2056 = v2016;
                    v2057 = v2017;
                    v2058 = v2018;
                    v2059 = v2051;
                    v2060 = v2053;
                } while (false); // end do @128
                if (_tgt == 128u) _tgt = 0u;
                do { // tgt @151
                    do { // tgt @150
                        do { // tgt @149
                            do { // tgt @147
                                do { // tgt @130
                                    // blk 2054 @128
                                    v2061 = WaveReadLaneFirst(v2055);
                                    v2062 = WaveReadLaneFirst(v2059);
                                    v2063 = WaveReadLaneFirst(v2060);
                                    if (v1608) {
                                        break;
                                    }
                                    // blk 2064 @129
                                    v2169 = 0u;
                                    _tgt = 147u; break;
                                } while (false); // end do @130
                                if (_tgt == 130u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 2065 @130
                                bool v2066 = (v2061 == 0u);
                                if (!(v2066)) {
                                    // blk 2067 @131
                                    bool v2068 = (v2062 != 0u);
                                    if (!(v2068)) {
                                        // blk 2069 @132
                                        uint v2070 = (v2063 & 31u);
                                        bool v2071 = (v2063 != 0u);
                                        uint v2072 = (v904 << v2070);
                                        uint v2073 = (v2071 ? 65535u : 255u);
                                        uint v2074 = (v209 + v2072);
                                        uint v2075 = (0xfffffffcu & v2074);
                                        uint v2076 = (v2074 << 3u);
                                        uint v2077 = (v920 >> 5u);
                                        uint v2078 = min(v2077, HEAP_VIEW_SLOT);
                                        uint v2079 = (v2078 << 2u);
                                        uint v2080 = min(v2079, 0x7fffffc0u);
                                        float4 v2081 = float4(asfloat(__res_253.Load(v2080)), 0.0f, 0.0f, 0.0f);
                                        float v2082 = v2081.x;
                                        uint v2083 = asuint(v2082);
                                        uint v2084 = (v2075 + v2083);
                                        bool v2085 = (v2084 < v2083);
                                        uint v2086 = (v2085 ? v2075 : v2084);
                                        uint v2089 = min(v2086, 0x7fffffc0u);
                                        ByteAddressBuffer _h118 = ResourceDescriptorHeap[v2077];
                                        float4 v2090 = float4(asfloat(_h118.Load(v2089)), 0.0f, 0.0f, 0.0f);
                                        float v2091 = v2090.x;
                                        uint v2092 = asuint(v2091);
                                        uint v2093 = (24u & v2076);
                                        uint v2094 = (v2092 >> v2093);
                                        v2095 = (v2073 & v2094);
                                        v2098 = v2095;
                                    } else {
                                        // blk 2096 @133
                                        v2098 = v2063;
                                    }
                                    // blk 2097 @134
                                    v2101 = v2098;
                                    v2102 = 0xffffffffu;
                                } else {
                                    // blk 2099 @135
                                    v2101 = 0u;
                                    v2102 = 0u;
                                }
                                do { // tgt @146
                                    // blk 2100 @136
                                    bool v2103 = (0xffffffffu == v2102);
                                    if (v2103) {
                                        break;
                                    }
                                    do { // tgt @141
                                        // blk 2104 @137
                                        uint v2105 = (v904 * v208);
                                        bool v2106 = (v208 != 4u);
                                        v2107 = (v209 + v2105);
                                        if (v2106) {
                                            break;
                                        }
                                        do { // tgt @140
                                            // blk 2108 @138
                                            uint v2109 = (v920 >> 5u);
                                            uint v2110 = min(v2109, HEAP_VIEW_SLOT);
                                            uint v2111 = (v2110 << 2u);
                                            uint v2112 = min(v2111, 0x7fffffc0u);
                                            float4 v2113 = float4(asfloat(__res_253.Load(v2112)), 0.0f, 0.0f, 0.0f);
                                            float v2114 = v2113.x;
                                            uint v2115 = asuint(v2114);
                                            uint v2116 = (v2107 + v2115);
                                            bool v2117 = (v2116 < v2115);
                                            uint v2118 = (v2117 ? v2107 : v2116);
                                            uint v2121 = min(v2118, 0x7fffffc0u);
                                            ByteAddressBuffer _h119 = ResourceDescriptorHeap[v2109];
                                            float4 v2122 = float4(asfloat(_h119.Load(v2121)), 0.0f, 0.0f, 0.0f);
                                            float v2123 = v2122.x;
                                            uint v2124 = asuint(v2123);
                                            v2125 = (v2124 & 255u);
                                            if (v1712) {
                                                break;
                                            }
                                            // blk 2126 @139
                                            v2172 = v2125;
                                            _tgt = 149u; break;
                                        } while (false); // end do @140
                                        if (_tgt == 140u) _tgt = 0u; else if (_tgt != 0u) break;
                                        // blk 2127 @140
                                        v2221 = v2125;
                                        _tgt = 151u; break;
                                    } while (false); // end do @141
                                    if (_tgt == 141u) _tgt = 0u; else if (_tgt != 0u) break;
                                    do { // tgt @145
                                        // blk 2128 @141
                                        bool v2129 = (v208 != 8u);
                                        if (v2129) {
                                            break;
                                        }
                                        do { // tgt @144
                                            // blk 2130 @142
                                            uint v2131 = (v920 >> 5u);
                                            uint v2132 = min(v2131, HEAP_VIEW_SLOT);
                                            uint v2133 = (v2132 << 2u);
                                            uint v2134 = min(v2133, 0x7fffffc0u);
                                            float4 v2135 = float4(asfloat(__res_253.Load(v2134)), 0.0f, 0.0f, 0.0f);
                                            float v2136 = v2135.x;
                                            uint v2137 = asuint(v2136);
                                            uint v2138 = (v2107 + v2137);
                                            bool v2139 = (v2138 < v2137);
                                            uint v2140 = (v2139 ? v2107 : v2138);
                                            uint v2143 = min(v2140, 0x7fffffc0u);
                                            ByteAddressBuffer _h120 = ResourceDescriptorHeap[v2131];
                                            float4 v2144 = float4(asfloat(_h120.Load(v2143)), 0.0f, 0.0f, 0.0f);
                                            float v2145 = v2144.x;
                                            uint v2146 = asuint(v2145);
                                            v2147 = (65535u & v2146);
                                            if (v1712) {
                                                break;
                                            }
                                            // blk 2148 @143
                                            v2172 = v2147;
                                            _tgt = 149u; break;
                                        } while (false); // end do @144
                                        if (_tgt == 144u) _tgt = 0u; else if (_tgt != 0u) break;
                                        // blk 2149 @144
                                        v2221 = v2147;
                                        _tgt = 151u; break;
                                    } while (false); // end do @145
                                    if (_tgt == 145u) _tgt = 0u; else if (_tgt != 0u) break;
                                    // blk 2150 @145
                                    uint v2151 = (v920 >> 5u);
                                    uint v2152 = min(v2151, HEAP_VIEW_SLOT);
                                    uint v2153 = (v2152 << 2u);
                                    uint v2154 = min(v2153, 0x7fffffc0u);
                                    float4 v2155 = float4(asfloat(__res_253.Load(v2154)), 0.0f, 0.0f, 0.0f);
                                    float v2156 = v2155.x;
                                    uint v2157 = asuint(v2156);
                                    uint v2158 = (v2107 + v2157);
                                    bool v2159 = (v2158 < v2157);
                                    uint v2160 = (v2159 ? v2107 : v2158);
                                    uint v2163 = min(v2160, 0x7fffffc0u);
                                    ByteAddressBuffer _h121 = ResourceDescriptorHeap[v2151];
                                    float4 v2164 = float4(asfloat(_h121.Load(v2163)), 0.0f, 0.0f, 0.0f);
                                    float v2165 = v2164.x;
                                    v2166 = asuint(v2165);
                                    v2169 = v2166;
                                    _tgt = 147u; break;
                                } while (false); // end do @146
                                if (_tgt == 146u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 2167 @146
                                v2169 = v2101;
                            } while (false); // end do @147
                            if (_tgt == 147u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 2168 @147
                            if (v1712) {
                                _tgt = 150u; break;
                            }
                            // blk 2170 @148
                            v2172 = v2169;
                        } while (false); // end do @149
                        if (_tgt == 149u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 2171 @149
                        uint v2173 = (v213 + v2172);
                        uint v2174 = (v2173 >> 2u);
                        uint v2175 = (15u & v2173);
                        uint v2176 = (0xfffff000u & v2173);
                        uint v2177 = (1020u & v2174);
                        uint v2178 = (1u << v2175);
                        uint v2179 = (v212 + v2177);
                        uint v2180 = (v95 + 2752u);
                        uint v2181 = (v2180 >> 5u);
                        uint v2182 = (v2181 << 2u);
                        uint v2183 = min(v2182, 0x7fffffc0u);
                        float4 v2184 = float4(asfloat(__res_252.Load(v2183)), 0.0f, 0.0f, 0.0f);
                        float v2185 = v2184.x;
                        uint v2186 = asuint(v2185);
                        uint v2187 = (v2186 >> 31u);
                        bool v2188 = (v2187 != 0u);
                        uint v2189 = (v2188 ? 1u : v2186);
                        uint v2190 = (v2186 << 4u);
                        uint v2191 = min(v2186, HEAP_VIEW_SLOT);
                        uint v2192 = (v2191 << 2u);
                        uint v2193 = min(v2192, 0x7fffffc0u);
                        float4 v2194 = float4(asfloat(__res_253.Load(v2193)), 0.0f, 0.0f, 0.0f);
                        float v2195 = v2194.x;
                        uint v2196 = asuint(v2195);
                        uint v2197 = (v2188 ? v2190 : v2196);
                        uint v2198 = (v2179 + v2197);
                        bool v2199 = (v2198 < v2197);
                        uint v2200 = (v2199 ? v2179 : v2198);
                        uint v2203 = min(v2200, 0x7fffffc0u);
                        ByteAddressBuffer _h122 = ResourceDescriptorHeap[v2189];
                        float4 v2204 = float4(asfloat(_h122.Load(v2203)), 0.0f, 0.0f, 0.0f);
                        float v2205 = v2204.x;
                        uint v2206 = asuint(v2205);
                        uint v2207 = (v2206 << 16u);
                        uint v2208 = (v2207 >> 16u);
                        uint v2209 = (v2208 & v2178);
                        bool v2210 = (0u != v2209);
                        uint v2211 = (0xffffffffu + v2178);
                        uint v2212 = (v2208 & v2211);
                        uint v2213 = (v2206 >> 16u);
                        uint v2214 = countbits(v2212);
                        uint v2215 = (v2213 + v2214);
                        uint v2216 = (v2215 + 1u);
                        uint v2217 = (v2216 | v2176);
                        v2218 = (v2210 ? v2217 : v2176);
                        v2221 = v2218;
                        _tgt = 151u; break;
                    } while (false); // end do @150
                    if (_tgt == 150u) _tgt = 0u; else if (_tgt != 0u) break;
                    // blk 2219 @150
                    v2221 = v2169;
                } while (false); // end do @151
                if (_tgt == 151u) _tgt = 0u;
                do { // tgt @175
                    do { // tgt @170
                        do { // tgt @169
                            do { // tgt @168
                                do { // tgt @166
                                    // blk 2220 @151
                                    float v2222 = (float)(v2221);
                                    uint v2223 = (uint)(v2222);
                                    uint v2224 = (4095u & v2223);
                                    uint v2225 = (v211 + v2224);
                                    uint v2226 = (v2225 * 48u);
                                    uint v2227 = (v2226 + v1785);
                                    bool v2228 = (v2227 < v1785);
                                    uint v2229 = (v2228 ? v2226 : v2227);
                                    uint v2230 = min(v2229, 0x7fffffc0u);
                                    ByteAddressBuffer _h123 = ResourceDescriptorHeap[v1777];
                                    float4 v2231 = asfloat(_h123.Load4(v2230));
                                    float v2232 = v2231.x;
                                    float v2233 = v2231.y;
                                    float v2234 = v2231.z;
                                    float v2235 = v2231.w;
                                    uint v2236 = (v2226 + 16u);
                                    uint v2237 = (v2236 + v1785);
                                    bool v2238 = (v2237 < v1785);
                                    uint v2239 = (v2238 ? v2236 : v2237);
                                    uint v2240 = min(v2239, 0x7fffffc0u);
                                    ByteAddressBuffer _h124 = ResourceDescriptorHeap[v1777];
                                    float4 v2241 = asfloat(_h124.Load4(v2240));
                                    float v2242 = v2241.x;
                                    float v2243 = v2241.y;
                                    float v2244 = v2241.z;
                                    float v2245 = v2241.w;
                                    uint v2246 = (v2226 + 32u);
                                    uint v2247 = (v2246 + v1785);
                                    bool v2248 = (v2247 < v1785);
                                    uint v2249 = (v2248 ? v2246 : v2247);
                                    uint v2250 = min(v2249, 0x7fffffc0u);
                                    ByteAddressBuffer _h125 = ResourceDescriptorHeap[v1777];
                                    float4 v2251 = asfloat(_h125.Load4(v2250));
                                    float v2252 = v2251.x;
                                    float v2253 = v2251.y;
                                    float v2254 = v2251.z;
                                    float v2255 = v2251.w;
                                    float v2256 = asfloat(v2056);
                                    float v2257 = (v2232 * v2256);
                                    bool v2258 = (v2232 == 0.0f);
                                    bool v2259 = (v2256 == 0.0f);
                                    uint v2260 = (v2258 || v2259);
                                    float v2261 = (v2260 ? 0.0f : v2257);
                                    float v2262 = (v2242 * v2256);
                                    bool v2263 = (v2242 == 0.0f);
                                    uint v2264 = (v2263 || v2259);
                                    float v2265 = (v2264 ? 0.0f : v2262);
                                    float v2266 = (v2252 * v2256);
                                    bool v2267 = (v2252 == 0.0f);
                                    uint v2268 = (v2267 || v2259);
                                    float v2269 = (v2268 ? 0.0f : v2266);
                                    float v2270 = asfloat(v2057);
                                    float v2271 = mad(v2233, v2270, v2261);
                                    float v2272 = mad(v2243, v2270, v2265);
                                    float v2273 = mad(v2253, v2270, v2269);
                                    uint v2274 = (v903 * v216);
                                    float v2275 = asfloat(v2058);
                                    float v2276 = mad(v2234, v2275, v2271);
                                    float v2277 = mad(v2244, v2275, v2272);
                                    float v2278 = mad(v2254, v2275, v2273);
                                    float v2279 = (v2276 + v2235);
                                    v2280 = asuint(v2279);
                                    float v2281 = (v2277 + v2245);
                                    v2282 = asuint(v2281);
                                    float v2283 = (v2278 + v2255);
                                    v2284 = asuint(v2283);
                                    v2285 = (v217 + v2274);
                                    if (v919) {
                                        break;
                                    }
                                    // blk 2286 @152
                                    v2287 = (v920 >> 5u);
                                    uint v2288 = min(v2287, HEAP_VIEW_SLOT);
                                    uint v2289 = (v2288 << 2u);
                                    uint v2290 = min(v2289, 0x7fffffc0u);
                                    float4 v2291 = float4(asfloat(__res_255.Load(v2290)), 0.0f, 0.0f, 0.0f);
                                    float v2292 = v2291.x;
                                    uint v2293 = asuint(v2292);
                                    v2294 = (v2293 & 0x3fffffffu);
                                    float4 v2295 = float4(asfloat(__res_253.Load(v2290)), 0.0f, 0.0f, 0.0f);
                                    float v2296 = v2295.x;
                                    v2297 = asuint(v2296);
                                    uint v2298 = (v2285 + v2297);
                                    bool v2299 = (v2298 < v2297);
                                    uint v2300 = (v2299 ? v2285 : v2298);
                                    uint v2303 = min(v2300, 0x7fffffc0u);
                                    ByteAddressBuffer _h126 = ResourceDescriptorHeap[v2287];
                                    float4 v2304 = float4(asfloat(_h126.Load2(v2303)), 0.0f, 0.0f);
                                    float v2305 = v2304.x;
                                    v2306 = asuint(v2305);
                                    float v2307 = v2304.y;
                                    v2308 = asuint(v2307);
                                    v2309 = (v2294 != 0u);
                                    if (v2309) {
                                        // blk 2310 @153
                                        uint v2311 = (112u + v2297);
                                        bool v2312 = (v2311 < v2297);
                                        uint v2313 = (v2312 ? 112u : v2311);
                                        uint v2314 = min(v2313, 0x7fffffc0u);
                                        ByteAddressBuffer _h127 = ResourceDescriptorHeap[v2287];
                                        float4 v2315 = float4(asfloat(_h127.Load(v2314)), 0.0f, 0.0f, 0.0f);
                                        float v2316 = v2315.x;
                                        v2317 = asuint(v2316);
                                        uint v2318 = (116u + v2297);
                                        bool v2319 = (v2318 < v2297);
                                        uint v2320 = (v2319 ? 116u : v2318);
                                        uint v2321 = min(v2320, 0x7fffffc0u);
                                        ByteAddressBuffer _h128 = ResourceDescriptorHeap[v2287];
                                        float4 v2322 = float4(asfloat(_h128.Load(v2321)), 0.0f, 0.0f, 0.0f);
                                        float v2323 = v2322.x;
                                        v2324 = asuint(v2323);
                                        uint v2325 = (120u + v2297);
                                        bool v2326 = (v2325 < v2297);
                                        uint v2327 = (v2326 ? 120u : v2325);
                                        uint v2328 = min(v2327, 0x7fffffc0u);
                                        ByteAddressBuffer _h129 = ResourceDescriptorHeap[v2287];
                                        float4 v2329 = float4(asfloat(_h129.Load(v2328)), 0.0f, 0.0f, 0.0f);
                                        float v2330 = v2329.x;
                                        v2331 = asuint(v2330);
                                        v2333 = v2317;
                                        v2334 = v2324;
                                        v2335 = v2331;
                                    } else {
                                        v2333 = 0u;
                                        v2334 = 0u;
                                        v2335 = 0u;
                                    }
                                    // blk 2332 @154
                                    v2336 = (v2294 == 0u);
                                    if (v2336) {
                                        // blk 2337 @155
                                        ConstantBuffer<CB64K> _h130 = ResourceDescriptorHeap[v2287];
                                        uint4 v2339 = _h130.v[7u];
                                        v2340 = v2339.x;
                                        v2341 = v2339.y;
                                        v2342 = v2339.z;
                                        v2344 = v2340;
                                        v2345 = v2341;
                                        v2346 = v2342;
                                    } else {
                                        v2344 = v2333;
                                        v2345 = v2334;
                                        v2346 = v2335;
                                    }
                                    // blk 2343 @156
                                    if (v2309) {
                                        // blk 2347 @157
                                        uint v2348 = (96u + v2297);
                                        bool v2349 = (v2348 < v2297);
                                        uint v2350 = (v2349 ? 96u : v2348);
                                        uint v2351 = min(v2350, 0x7fffffc0u);
                                        ByteAddressBuffer _h131 = ResourceDescriptorHeap[v2287];
                                        float4 v2352 = float4(asfloat(_h131.Load(v2351)), 0.0f, 0.0f, 0.0f);
                                        float v2353 = v2352.x;
                                        v2354 = asuint(v2353);
                                        uint v2355 = (100u + v2297);
                                        bool v2356 = (v2355 < v2297);
                                        uint v2357 = (v2356 ? 100u : v2355);
                                        uint v2358 = min(v2357, 0x7fffffc0u);
                                        ByteAddressBuffer _h132 = ResourceDescriptorHeap[v2287];
                                        float4 v2359 = float4(asfloat(_h132.Load(v2358)), 0.0f, 0.0f, 0.0f);
                                        float v2360 = v2359.x;
                                        v2361 = asuint(v2360);
                                        uint v2362 = (104u + v2297);
                                        bool v2363 = (v2362 < v2297);
                                        uint v2364 = (v2363 ? 104u : v2362);
                                        uint v2365 = min(v2364, 0x7fffffc0u);
                                        ByteAddressBuffer _h133 = ResourceDescriptorHeap[v2287];
                                        float4 v2366 = float4(asfloat(_h133.Load(v2365)), 0.0f, 0.0f, 0.0f);
                                        float v2367 = v2366.x;
                                        v2368 = asuint(v2367);
                                        uint v2369 = (108u + v2297);
                                        bool v2370 = (v2369 < v2297);
                                        uint v2371 = (v2370 ? 108u : v2369);
                                        uint v2372 = min(v2371, 0x7fffffc0u);
                                        ByteAddressBuffer _h134 = ResourceDescriptorHeap[v2287];
                                        float4 v2373 = float4(asfloat(_h134.Load(v2372)), 0.0f, 0.0f, 0.0f);
                                        float v2374 = v2373.x;
                                        v2375 = asuint(v2374);
                                        v2377 = v2354;
                                        v2378 = v2361;
                                        v2379 = v2368;
                                        v2380 = v2375;
                                    } else {
                                        v2377 = 0u;
                                        v2378 = 0u;
                                        v2379 = 0u;
                                        v2380 = 0u;
                                    }
                                    // blk 2376 @158
                                    if (v2336) {
                                        // blk 2381 @159
                                        ConstantBuffer<CB64K> _h135 = ResourceDescriptorHeap[v2287];
                                        uint4 v2383 = _h135.v[6u];
                                        v2384 = v2383.x;
                                        v2385 = v2383.y;
                                        v2386 = v2383.z;
                                        v2387 = v2383.w;
                                        v2389 = v2384;
                                        v2390 = v2385;
                                        v2391 = v2386;
                                        v2392 = v2387;
                                    } else {
                                        v2389 = v2377;
                                        v2390 = v2378;
                                        v2391 = v2379;
                                        v2392 = v2380;
                                    }
                                    // blk 2388 @160
                                    bool v2393 = (v2392 == 0u);
                                    uint v2394 = (v2308 << 8u);
                                    uint v2395 = (v2308 >> 16u);
                                    float v2396 = (float)(v2395);
                                    uint v2397 = (v2306 & 255u);
                                    uint v2398 = (v2394 & 0x00ffff00u);
                                    uint v2399 = (v2397 | v2398);
                                    uint v2400 = (v2306 >> 8u);
                                    float v2401 = asfloat(v2346);
                                    float v2402 = asfloat(v2391);
                                    float v2403 = mad(v2396, v2401, v2402);
                                    v2404 = asuint(v2403);
                                    float v2405 = (float)(v2399);
                                    float v2406 = (float)(v2400);
                                    float v2407 = asfloat(v2345);
                                    float v2408 = asfloat(v2390);
                                    float v2409 = mad(v2405, v2407, v2408);
                                    v2410 = asuint(v2409);
                                    float v2411 = asfloat(v2344);
                                    float v2412 = asfloat(v2389);
                                    float v2413 = mad(v2406, v2411, v2412);
                                    v2414 = asuint(v2413);
                                    if (!(v2393)) {
                                        // blk 2415 @161
                                        bool v2416 = (v2392 == 1u);
                                        v2417 = (v2416 ? v2410 : v2414);
                                        v2418 = (v2416 ? v2404 : v2410);
                                        v2419 = (v2416 ? v2414 : v2404);
                                        v2422 = v2417;
                                        v2423 = v2418;
                                        v2424 = v2419;
                                    } else {
                                        // blk 2420 @162
                                        v2422 = v2404;
                                        v2423 = v2410;
                                        v2424 = v2414;
                                    }
                                    do { // tgt @165
                                        // blk 2421 @163
                                        if (v1565) {
                                            break;
                                        }
                                        // blk 2425 @164
                                        v2450 = v2422;
                                        v2451 = v2423;
                                        v2452 = v2424;
                                        _tgt = 168u; break;
                                    } while (false); // end do @165
                                    if (_tgt == 165u) _tgt = 0u; else if (_tgt != 0u) break;
                                    // blk 2426 @165
                                    v2455 = v2422;
                                    v2456 = v2423;
                                    v2457 = v2424;
                                    _tgt = 170u; break;
                                } while (false); // end do @166
                                if (_tgt == 166u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 2427 @166
                                uint v2428 = (v920 >> 5u);
                                uint v2429 = min(v2428, HEAP_VIEW_SLOT);
                                uint v2430 = (v2429 << 2u);
                                uint v2431 = min(v2430, 0x7fffffc0u);
                                float4 v2432 = float4(asfloat(__res_253.Load(v2431)), 0.0f, 0.0f, 0.0f);
                                float v2433 = v2432.x;
                                uint v2434 = asuint(v2433);
                                uint v2435 = (v2285 + v2434);
                                bool v2436 = (v2435 < v2434);
                                uint v2437 = (v2436 ? v2285 : v2435);
                                uint v2440 = min(v2437, 0x7fffffc0u);
                                ByteAddressBuffer _h136 = ResourceDescriptorHeap[v2428];
                                float4 v2441 = float4(asfloat(_h136.Load3(v2440)), 0.0f);
                                float v2442 = v2441.x;
                                v2443 = asuint(v2442);
                                float v2444 = v2441.y;
                                v2445 = asuint(v2444);
                                float v2446 = v2441.z;
                                v2447 = asuint(v2446);
                                if (v1565) {
                                    _tgt = 169u; break;
                                }
                                // blk 2448 @167
                                v2450 = v2443;
                                v2451 = v2445;
                                v2452 = v2447;
                            } while (false); // end do @168
                            if (_tgt == 168u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 2449 @168
                            v2494 = 0u;
                            v2495 = 0u;
                            v2496 = 0u;
                            v2497 = v2450;
                            v2498 = v2451;
                            v2499 = v2452;
                            _tgt = 175u; break;
                        } while (false); // end do @169
                        if (_tgt == 169u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 2453 @169
                        v2455 = v2443;
                        v2456 = v2445;
                        v2457 = v2447;
                    } while (false); // end do @170
                    if (_tgt == 170u) _tgt = 0u; else if (_tgt != 0u) break;
                    // blk 2454 @170
                    v2458 = (v728 >> 5u);
                    uint v2459 = min(v2458, HEAP_VIEW_SLOT);
                    uint v2460 = (v2459 << 2u);
                    v2461 = min(v2460, 0x7fffffc0u);
                    float4 v2462 = float4(asfloat(__res_255.Load(v2461)), 0.0f, 0.0f, 0.0f);
                    float v2463 = v2462.x;
                    uint v2464 = asuint(v2463);
                    v2465 = (v2464 & 0x3fffffffu);
                    bool v2466 = (v2465 != 0u);
                    if (v2466) {
                        // blk 2467 @171
                        float4 v2470 = float4(asfloat(__res_253.Load(v2461)), 0.0f, 0.0f, 0.0f);
                        float v2471 = v2470.x;
                        uint v2472 = asuint(v2471);
                        uint v2473 = min(v2472, 0x7fffffc0u);
                        ByteAddressBuffer _h137 = ResourceDescriptorHeap[v2458];
                        float4 v2474 = float4(asfloat(_h137.Load(v2473)), 0.0f, 0.0f, 0.0f);
                        float v2475 = v2474.x;
                        v2476 = asuint(v2475);
                        v2478 = v2476;
                    } else {
                        v2478 = 0u;
                    }
                    // blk 2477 @172
                    bool v2479 = (v2465 == 0u);
                    if (v2479) {
                        // blk 2480 @173
                        ConstantBuffer<CB64K> _h138 = ResourceDescriptorHeap[v2458];
                        uint4 v2483 = _h138.v[0u];
                        v2484 = v2483.x;
                        v2486 = v2484;
                    } else {
                        v2486 = v2478;
                    }
                    // blk 2485 @174
                    uint v2487 = (v2486 >> 30u);
                    v2488 = (v2487 & 1u);
                    uint v2489 = (v2486 >> 29u);
                    v2490 = (v2489 & 1u);
                    uint v2491 = (v2486 >> 17u);
                    v2492 = (v2491 & 4095u);
                    v2494 = v2488;
                    v2495 = v2490;
                    v2496 = v2492;
                    v2497 = v2455;
                    v2498 = v2456;
                    v2499 = v2457;
                } while (false); // end do @175
                if (_tgt == 175u) _tgt = 0u;
                do { // tgt @198
                    do { // tgt @197
                        do { // tgt @196
                            do { // tgt @194
                                do { // tgt @177
                                    // blk 2493 @175
                                    v2500 = WaveReadLaneFirst(v2494);
                                    v2501 = WaveReadLaneFirst(v2495);
                                    v2502 = WaveReadLaneFirst(v2496);
                                    if (v1608) {
                                        break;
                                    }
                                    // blk 2503 @176
                                    v2608 = 0u;
                                    _tgt = 194u; break;
                                } while (false); // end do @177
                                if (_tgt == 177u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 2504 @177
                                bool v2505 = (v2500 == 0u);
                                if (!(v2505)) {
                                    // blk 2506 @178
                                    bool v2507 = (v2501 != 0u);
                                    if (!(v2507)) {
                                        // blk 2508 @179
                                        uint v2509 = (v2502 & 31u);
                                        bool v2510 = (v2502 != 0u);
                                        uint v2511 = (v903 << v2509);
                                        uint v2512 = (v2510 ? 65535u : 255u);
                                        uint v2513 = (v209 + v2511);
                                        uint v2514 = (0xfffffffcu & v2513);
                                        uint v2515 = (v2513 << 3u);
                                        uint v2516 = (v920 >> 5u);
                                        uint v2517 = min(v2516, HEAP_VIEW_SLOT);
                                        uint v2518 = (v2517 << 2u);
                                        uint v2519 = min(v2518, 0x7fffffc0u);
                                        float4 v2520 = float4(asfloat(__res_253.Load(v2519)), 0.0f, 0.0f, 0.0f);
                                        float v2521 = v2520.x;
                                        uint v2522 = asuint(v2521);
                                        uint v2523 = (v2514 + v2522);
                                        bool v2524 = (v2523 < v2522);
                                        uint v2525 = (v2524 ? v2514 : v2523);
                                        uint v2528 = min(v2525, 0x7fffffc0u);
                                        ByteAddressBuffer _h139 = ResourceDescriptorHeap[v2516];
                                        float4 v2529 = float4(asfloat(_h139.Load(v2528)), 0.0f, 0.0f, 0.0f);
                                        float v2530 = v2529.x;
                                        uint v2531 = asuint(v2530);
                                        uint v2532 = (24u & v2515);
                                        uint v2533 = (v2531 >> v2532);
                                        v2534 = (v2512 & v2533);
                                        v2537 = v2534;
                                    } else {
                                        // blk 2535 @180
                                        v2537 = v2502;
                                    }
                                    // blk 2536 @181
                                    v2540 = 0xffffffffu;
                                    v2541 = v2537;
                                } else {
                                    // blk 2538 @182
                                    v2540 = 0u;
                                    v2541 = 0u;
                                }
                                do { // tgt @193
                                    // blk 2539 @183
                                    bool v2542 = (0xffffffffu == v2540);
                                    if (v2542) {
                                        break;
                                    }
                                    do { // tgt @188
                                        // blk 2543 @184
                                        uint v2544 = (v903 * v208);
                                        bool v2545 = (v208 != 4u);
                                        v2546 = (v209 + v2544);
                                        if (v2545) {
                                            break;
                                        }
                                        do { // tgt @187
                                            // blk 2547 @185
                                            uint v2548 = (v920 >> 5u);
                                            uint v2549 = min(v2548, HEAP_VIEW_SLOT);
                                            uint v2550 = (v2549 << 2u);
                                            uint v2551 = min(v2550, 0x7fffffc0u);
                                            float4 v2552 = float4(asfloat(__res_253.Load(v2551)), 0.0f, 0.0f, 0.0f);
                                            float v2553 = v2552.x;
                                            uint v2554 = asuint(v2553);
                                            uint v2555 = (v2546 + v2554);
                                            bool v2556 = (v2555 < v2554);
                                            uint v2557 = (v2556 ? v2546 : v2555);
                                            uint v2560 = min(v2557, 0x7fffffc0u);
                                            ByteAddressBuffer _h140 = ResourceDescriptorHeap[v2548];
                                            float4 v2561 = float4(asfloat(_h140.Load(v2560)), 0.0f, 0.0f, 0.0f);
                                            float v2562 = v2561.x;
                                            uint v2563 = asuint(v2562);
                                            v2564 = (v2563 & 255u);
                                            if (v1712) {
                                                break;
                                            }
                                            // blk 2565 @186
                                            v2611 = v2564;
                                            _tgt = 196u; break;
                                        } while (false); // end do @187
                                        if (_tgt == 187u) _tgt = 0u; else if (_tgt != 0u) break;
                                        // blk 2566 @187
                                        v2660 = v2564;
                                        _tgt = 198u; break;
                                    } while (false); // end do @188
                                    if (_tgt == 188u) _tgt = 0u; else if (_tgt != 0u) break;
                                    do { // tgt @192
                                        // blk 2567 @188
                                        bool v2568 = (v208 != 8u);
                                        if (v2568) {
                                            break;
                                        }
                                        do { // tgt @191
                                            // blk 2569 @189
                                            uint v2570 = (v920 >> 5u);
                                            uint v2571 = min(v2570, HEAP_VIEW_SLOT);
                                            uint v2572 = (v2571 << 2u);
                                            uint v2573 = min(v2572, 0x7fffffc0u);
                                            float4 v2574 = float4(asfloat(__res_253.Load(v2573)), 0.0f, 0.0f, 0.0f);
                                            float v2575 = v2574.x;
                                            uint v2576 = asuint(v2575);
                                            uint v2577 = (v2546 + v2576);
                                            bool v2578 = (v2577 < v2576);
                                            uint v2579 = (v2578 ? v2546 : v2577);
                                            uint v2582 = min(v2579, 0x7fffffc0u);
                                            ByteAddressBuffer _h141 = ResourceDescriptorHeap[v2570];
                                            float4 v2583 = float4(asfloat(_h141.Load(v2582)), 0.0f, 0.0f, 0.0f);
                                            float v2584 = v2583.x;
                                            uint v2585 = asuint(v2584);
                                            v2586 = (65535u & v2585);
                                            if (v1712) {
                                                break;
                                            }
                                            // blk 2587 @190
                                            v2611 = v2586;
                                            _tgt = 196u; break;
                                        } while (false); // end do @191
                                        if (_tgt == 191u) _tgt = 0u; else if (_tgt != 0u) break;
                                        // blk 2588 @191
                                        v2660 = v2586;
                                        _tgt = 198u; break;
                                    } while (false); // end do @192
                                    if (_tgt == 192u) _tgt = 0u; else if (_tgt != 0u) break;
                                    // blk 2589 @192
                                    uint v2590 = (v920 >> 5u);
                                    uint v2591 = min(v2590, HEAP_VIEW_SLOT);
                                    uint v2592 = (v2591 << 2u);
                                    uint v2593 = min(v2592, 0x7fffffc0u);
                                    float4 v2594 = float4(asfloat(__res_253.Load(v2593)), 0.0f, 0.0f, 0.0f);
                                    float v2595 = v2594.x;
                                    uint v2596 = asuint(v2595);
                                    uint v2597 = (v2546 + v2596);
                                    bool v2598 = (v2597 < v2596);
                                    uint v2599 = (v2598 ? v2546 : v2597);
                                    uint v2602 = min(v2599, 0x7fffffc0u);
                                    ByteAddressBuffer _h142 = ResourceDescriptorHeap[v2590];
                                    float4 v2603 = float4(asfloat(_h142.Load(v2602)), 0.0f, 0.0f, 0.0f);
                                    float v2604 = v2603.x;
                                    v2605 = asuint(v2604);
                                    v2608 = v2605;
                                    _tgt = 194u; break;
                                } while (false); // end do @193
                                if (_tgt == 193u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 2606 @193
                                v2608 = v2541;
                            } while (false); // end do @194
                            if (_tgt == 194u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 2607 @194
                            if (v1712) {
                                _tgt = 197u; break;
                            }
                            // blk 2609 @195
                            v2611 = v2608;
                        } while (false); // end do @196
                        if (_tgt == 196u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 2610 @196
                        uint v2612 = (v213 + v2611);
                        uint v2613 = (v2612 >> 2u);
                        uint v2614 = (15u & v2612);
                        uint v2615 = (0xfffff000u & v2612);
                        uint v2616 = (1020u & v2613);
                        uint v2617 = (1u << v2614);
                        uint v2618 = (v212 + v2616);
                        uint v2619 = (v95 + 2752u);
                        uint v2620 = (v2619 >> 5u);
                        uint v2621 = (v2620 << 2u);
                        uint v2622 = min(v2621, 0x7fffffc0u);
                        float4 v2623 = float4(asfloat(__res_252.Load(v2622)), 0.0f, 0.0f, 0.0f);
                        float v2624 = v2623.x;
                        uint v2625 = asuint(v2624);
                        uint v2626 = (v2625 >> 31u);
                        bool v2627 = (v2626 != 0u);
                        uint v2628 = (v2627 ? 1u : v2625);
                        uint v2629 = (v2625 << 4u);
                        uint v2630 = min(v2625, HEAP_VIEW_SLOT);
                        uint v2631 = (v2630 << 2u);
                        uint v2632 = min(v2631, 0x7fffffc0u);
                        float4 v2633 = float4(asfloat(__res_253.Load(v2632)), 0.0f, 0.0f, 0.0f);
                        float v2634 = v2633.x;
                        uint v2635 = asuint(v2634);
                        uint v2636 = (v2627 ? v2629 : v2635);
                        uint v2637 = (v2618 + v2636);
                        bool v2638 = (v2637 < v2636);
                        uint v2639 = (v2638 ? v2618 : v2637);
                        uint v2642 = min(v2639, 0x7fffffc0u);
                        ByteAddressBuffer _h143 = ResourceDescriptorHeap[v2628];
                        float4 v2643 = float4(asfloat(_h143.Load(v2642)), 0.0f, 0.0f, 0.0f);
                        float v2644 = v2643.x;
                        uint v2645 = asuint(v2644);
                        uint v2646 = (v2645 << 16u);
                        uint v2647 = (v2646 >> 16u);
                        uint v2648 = (v2647 & v2617);
                        bool v2649 = (0u != v2648);
                        uint v2650 = (0xffffffffu + v2617);
                        uint v2651 = (v2647 & v2650);
                        uint v2652 = (v2645 >> 16u);
                        uint v2653 = countbits(v2651);
                        uint v2654 = (v2652 + v2653);
                        uint v2655 = (v2654 + 1u);
                        uint v2656 = (v2655 | v2615);
                        v2657 = (v2649 ? v2656 : v2615);
                        v2660 = v2657;
                        _tgt = 198u; break;
                    } while (false); // end do @197
                    if (_tgt == 197u) _tgt = 0u; else if (_tgt != 0u) break;
                    // blk 2658 @197
                    v2660 = v2608;
                } while (false); // end do @198
                if (_tgt == 198u) _tgt = 0u;
                // blk 2659 @198
                float v2661 = (float)(v2660);
                uint v2662 = (uint)(v2661);
                uint v2663 = (4095u & v2662);
                uint v2664 = (v211 + v2663);
                uint v2665 = (v2664 * 48u);
                uint v2666 = (v2665 + v1785);
                bool v2667 = (v2666 < v1785);
                uint v2668 = (v2667 ? v2665 : v2666);
                uint v2669 = min(v2668, 0x7fffffc0u);
                ByteAddressBuffer _h144 = ResourceDescriptorHeap[v1777];
                float4 v2670 = asfloat(_h144.Load4(v2669));
                float v2671 = v2670.x;
                float v2672 = v2670.y;
                float v2673 = v2670.z;
                float v2674 = v2670.w;
                uint v2675 = (v2665 + 16u);
                uint v2676 = (v2675 + v1785);
                bool v2677 = (v2676 < v1785);
                uint v2678 = (v2677 ? v2675 : v2676);
                uint v2679 = min(v2678, 0x7fffffc0u);
                ByteAddressBuffer _h145 = ResourceDescriptorHeap[v1777];
                float4 v2680 = asfloat(_h145.Load4(v2679));
                float v2681 = v2680.x;
                float v2682 = v2680.y;
                float v2683 = v2680.z;
                float v2684 = v2680.w;
                uint v2685 = (v2665 + 32u);
                uint v2686 = (v2685 + v1785);
                bool v2687 = (v2686 < v1785);
                uint v2688 = (v2687 ? v2685 : v2686);
                uint v2689 = min(v2688, 0x7fffffc0u);
                ByteAddressBuffer _h146 = ResourceDescriptorHeap[v1777];
                float4 v2690 = asfloat(_h146.Load4(v2689));
                float v2691 = v2690.x;
                float v2692 = v2690.y;
                float v2693 = v2690.z;
                float v2694 = v2690.w;
                float v2695 = asfloat(v2497);
                float v2696 = (v2671 * v2695);
                bool v2697 = (v2671 == 0.0f);
                bool v2698 = (v2695 == 0.0f);
                uint v2699 = (v2697 || v2698);
                float v2700 = (v2699 ? 0.0f : v2696);
                float v2701 = asfloat(v2498);
                float v2702 = mad(v2672, v2701, v2700);
                float v2703 = asfloat(v2499);
                float v2704 = mad(v2673, v2703, v2702);
                float v2705 = (v2704 + v2674);
                v2706 = asuint(v2705);
                float v2707 = (v2681 * v2695);
                bool v2708 = (v2681 == 0.0f);
                uint v2709 = (v2708 || v2698);
                float v2710 = (v2709 ? 0.0f : v2707);
                float v2711 = mad(v2682, v2701, v2710);
                float v2712 = mad(v2683, v2703, v2711);
                float v2713 = (v2712 + v2684);
                v2714 = asuint(v2713);
                float v2715 = (v2691 * v2695);
                bool v2716 = (v2691 == 0.0f);
                uint v2717 = (v2716 || v2698);
                float v2718 = (v2717 ? 0.0f : v2715);
                float v2719 = mad(v2692, v2701, v2718);
                float v2720 = mad(v2693, v2703, v2719);
                float v2721 = (v2720 + v2694);
                v2722 = asuint(v2721);
                v2724 = v1834;
                v2725 = v1836;
                v2726 = v1846;
                v2727 = v2280;
                v2728 = v2282;
                v2729 = v2284;
                v2730 = v2706;
                v2731 = v2714;
                v2732 = v2722;
            }
            do { // tgt @213
                // blk 2723 @199
                ByteAddressBuffer _h147 = ResourceDescriptorHeap[v29];
                float4 v2733 = float4(asfloat(_h147.Load(v84)), 0.0f, 0.0f, 0.0f);
                float v2734 = v2733.x;
                v2735 = asuint(v2734);
                bool v2736 = (v2735 == 0u);
                if (!(v2736)) {
                    // blk 2737 @200
                    float v2738 = (float)(v2735);
                    v2739 = asfloat(v2732);
                    v2740 = asfloat(v2726);
                    float v2741 = (v2739 - v2740);
                    v2742 = asfloat(v2725);
                    v2743 = asfloat(v2731);
                    v2744 = (v2742 - v2743);
                    v2745 = asfloat(v2728);
                    v2746 = (v2743 - v2745);
                    v2747 = asfloat(v2730);
                    v2748 = asfloat(v2724);
                    float v2749 = (v2747 - v2748);
                    float v2750 = (1.0f / v2738);
                    v2751 = asfloat(v2727);
                    v2752 = (v2751 - v2748);
                    v2753 = (v2745 - v2742);
                    v2754 = asfloat(v2729);
                    v2755 = (v2754 - v2740);
                    float v2756 = (v2743 - v2742);
                    float v2757 = (v2746 * v2746);
                    float v2758 = (v2741 * v2752);
                    bool v2759 = (v2741 == 0.0f);
                    v2760 = (v2752 == 0.0f);
                    uint v2761 = (v2759 || v2760);
                    float v2762 = (v2761 ? 0.0f : v2758);
                    v2763 = (v2747 - v2751);
                    float v2764 = (v2744 * v2744);
                    v2765 = (v2748 - v2747);
                    float v2766 = (asfloat(0x4f7ffffeu) * v2750);
                    float v2767 = (v2753 * v2753);
                    float v2768 = (v2756 * v2755);
                    bool v2769 = (v2756 == 0.0f);
                    v2770 = (v2755 == 0.0f);
                    uint v2771 = (v2769 || v2770);
                    float v2772 = (v2771 ? 0.0f : v2768);
                    float v2773 = (-v2762);
                    v2774 = mad(v2749, v2755, v2773);
                    float v2775 = (v2749 * v2753);
                    bool v2776 = (v2749 == 0.0f);
                    v2777 = (v2753 == 0.0f);
                    uint v2778 = (v2776 || v2777);
                    float v2779 = (v2778 ? 0.0f : v2775);
                    uint v2780 = (uint)(v2766);
                    float v2781 = mad(v2752, v2752, v2767);
                    float v2782 = (-v2772);
                    v2783 = mad(v2741, v2753, v2782);
                    v2784 = (v2774 * v2774);
                    v2785 = (v2740 - v2739);
                    float v2786 = mad(v2765, v2765, v2764);
                    v2787 = (v2739 - v2754);
                    float v2788 = mad(v2763, v2763, v2757);
                    uint v2789 = WaveReadLaneFirst(v2780);
                    float v2790 = (-v2779);
                    v2791 = mad(v2756, v2752, v2790);
                    float v2792 = mad(v2783, v2783, v2784);
                    v2793 = mad(v2755, v2755, v2781);
                    v2794 = mad(v2787, v2787, v2788);
                    v2795 = mad(v2785, v2785, v2786);
                    uint v2796 = (0u - v2735);
                    uint v2797 = (v2796 * v2789);
                    v2798 = (v2791 * v2791);
                    v2799 = (v2783 * v2783);
                    v2800 = mad(v2791, v2791, v2792);
                    v2801 = (v2795 * v2795);
                    v2802 = (v2794 * v2794);
                    v2803 = (v2793 * v2793);
                    uint64_t v2804 = (uint64_t)(v2789);
                    uint64_t v2805 = (uint64_t)(v2797);
                    uint64_t v2806 = (v2804 * v2805);
                    uint64_t v2807 = (v2806 >> 32ULL);
                    uint v2808 = (uint)(v2807);
                    v2809 = (v2789 + v2808);
                    v2811 = 0u;
                    v2812 = 0u;
                    v2813 = v88;
                    do { // tgt @205
                        do { // tgt @204
                            while (true) { // loop L2810
                                uint v3069 = 0u;
                                uint v3070 = 0u;
                                uint v3072 = 0u;
                                // blk 2810 @201
                                uint64_t v2814 = (uint64_t)(v2813);
                                uint64_t v2815 = (uint64_t)(v2809);
                                uint64_t v2816 = (v2814 * v2815);
                                uint64_t v2817 = (v2816 >> 32ULL);
                                uint v2818 = (uint)(v2817);
                                uint v2819 = (v2818 * v2735);
                                uint v2820 = (v2813 - v2819);
                                uint v2821 = (v2820 - v2735);
                                bool v2822 = (v2735 <= v2820);
                                uint v2823 = (v2822 ? v2821 : v2820);
                                uint v2824 = (v2823 - v2735);
                                bool v2825 = (v2735 <= v2823);
                                v2826 = (v2825 ? v2824 : v2823);
                                uint v2827 = (v2826 << 2u);
                                uint v2828 = (v2826 << 3u);
                                uint v2829 = (v2828 + v2827);
                                uint v2830 = (1244u + v2829);
                                uint v2831 = (v2830 >> 2u);
                                uint v2832 = v2831;
                                uint v2833 = g_lds[v2832];
                                uint v2834 = (v2830 + 4u);
                                uint v2835 = (v2834 >> 2u);
                                uint v2836 = v2835;
                                uint v2837 = g_lds[v2836];
                                uint v2838 = (v2829 + 1252u);
                                uint v2839 = (v2838 >> 2u);
                                uint v2840 = v2839;
                                uint v2841 = g_lds[v2840];
                                uint v2842 = (v2827 + 1116u);
                                uint v2843 = (v2842 >> 2u);
                                uint v2844 = v2843;
                                uint v2845 = g_lds[v2844];
                                float v2846 = asfloat(v2837);
                                float v2847 = (v2742 - v2846);
                                float v2848 = (v2745 - v2846);
                                float v2849 = asfloat(v2833);
                                float v2850 = (v2751 - v2849);
                                float v2851 = (v2748 - v2849);
                                float v2852 = (v2743 - v2846);
                                float v2853 = (v2847 * v2847);
                                float v2854 = (v2847 * v2848);
                                bool v2855 = (v2847 == 0.0f);
                                bool v2856 = (v2848 == 0.0f);
                                uint v2857 = (v2855 || v2856);
                                float v2858 = (v2857 ? 0.0f : v2854);
                                float v2859 = asfloat(v2841);
                                float v2860 = (v2754 - v2859);
                                float v2861 = (v2740 - v2859);
                                float v2862 = (v2848 * v2848);
                                float v2863 = mad(v2851, v2851, v2853);
                                float v2864 = mad(v2851, v2850, v2858);
                                float v2865 = (v2847 * v2852);
                                bool v2866 = (v2852 == 0.0f);
                                uint v2867 = (v2855 || v2866);
                                float v2868 = (v2867 ? 0.0f : v2865);
                                float v2869 = (v2747 - v2849);
                                float v2870 = (v2848 * v2852);
                                uint v2871 = (v2856 || v2866);
                                float v2872 = (v2871 ? 0.0f : v2870);
                                float v2873 = (v2852 * v2852);
                                float v2874 = mad(v2861, v2861, v2863);
                                float v2875 = mad(v2861, v2860, v2864);
                                float v2876 = mad(v2850, v2850, v2862);
                                float v2877 = (v2739 - v2859);
                                float v2878 = mad(v2850, v2869, v2872);
                                float v2879 = mad(v2851, v2869, v2868);
                                float v2880 = (v2875 - v2874);
                                float v2881 = mad(v2869, v2869, v2873);
                                float v2882 = (v2847 * v2774);
                                bool v2883 = (v2774 == 0.0f);
                                uint v2884 = (v2855 || v2883);
                                float v2885 = (v2884 ? 0.0f : v2882);
                                float v2886 = mad(v2860, v2860, v2876);
                                float v2887 = mad(v2860, v2877, v2878);
                                float v2888 = (v2880 * v2753);
                                bool v2889 = (v2880 == 0.0f);
                                uint v2890 = (v2889 || v2777);
                                float v2891 = (v2890 ? 0.0f : v2888);
                                float v2892 = mad(v2877, v2877, v2881);
                                float v2893 = mad(v2861, v2877, v2879);
                                float v2894 = mad(v2851, v2783, v2885);
                                float v2895 = (v2880 * v2752);
                                uint v2896 = (v2889 || v2760);
                                float v2897 = (v2896 ? 0.0f : v2895);
                                float v2898 = (-v2891);
                                float v2899 = mad(v2793, v2847, v2898);
                                float v2900 = (v2887 - v2886);
                                float v2901 = (v2893 - v2892);
                                float v2902 = (v2880 * v2755);
                                uint v2903 = (v2889 || v2770);
                                float v2904 = (v2903 ? 0.0f : v2902);
                                float v2905 = (-v2897);
                                float v2906 = mad(v2793, v2851, v2905);
                                float v2907 = (v2899 * v2899);
                                float v2908 = (v2900 * v2746);
                                bool v2909 = (v2900 == 0.0f);
                                bool v2910 = (v2746 == 0.0f);
                                uint v2911 = (v2909 || v2910);
                                float v2912 = (v2911 ? 0.0f : v2908);
                                float v2913 = mad(v2861, v2791, v2894);
                                float v2914 = (v2901 * v2785);
                                bool v2915 = (v2901 == 0.0f);
                                bool v2916 = (v2785 == 0.0f);
                                uint v2917 = (v2915 || v2916);
                                float v2918 = (v2917 ? 0.0f : v2914);
                                float v2919 = (v2901 * v2765);
                                bool v2920 = (v2765 == 0.0f);
                                uint v2921 = (v2915 || v2920);
                                float v2922 = (v2921 ? 0.0f : v2919);
                                float v2923 = (v2901 * v2744);
                                bool v2924 = (v2744 == 0.0f);
                                uint v2925 = (v2915 || v2924);
                                float v2926 = (v2925 ? 0.0f : v2923);
                                float v2927 = (v2900 * v2787);
                                bool v2928 = (v2787 == 0.0f);
                                uint v2929 = (v2909 || v2928);
                                float v2930 = (v2929 ? 0.0f : v2927);
                                float v2931 = (v2900 * v2763);
                                bool v2932 = (v2763 == 0.0f);
                                uint v2933 = (v2909 || v2932);
                                float v2934 = (v2933 ? 0.0f : v2931);
                                float v2935 = (v2913 * v2913);
                                float v2936 = asfloat(v2845);
                                float v2937 = (v2800 * v2936);
                                bool v2938 = (v2800 == 0.0f);
                                bool v2939 = (v2936 == 0.0f);
                                uint v2940 = (v2938 || v2939);
                                float v2941 = (v2940 ? 0.0f : v2937);
                                float v2942 = (-v2922);
                                float v2943 = mad(v2795, v2869, v2942);
                                float v2944 = (-v2904);
                                float v2945 = mad(v2793, v2861, v2944);
                                float v2946 = mad(v2906, v2906, v2907);
                                float v2947 = (-v2934);
                                float v2948 = mad(v2794, v2850, v2947);
                                float v2949 = (-v2912);
                                float v2950 = mad(v2794, v2848, v2949);
                                float v2951 = (-v2930);
                                float v2952 = mad(v2794, v2860, v2951);
                                float v2953 = (-v2926);
                                float v2954 = mad(v2795, v2852, v2953);
                                float v2955 = (-v2918);
                                float v2956 = mad(v2795, v2877, v2955);
                                bool v2957 = (v2893 > v2892);
                                bool v2958 = (v2892 > v2936);
                                bool v2959 = (v2875 > v2886);
                                bool v2960 = (v2875 > v2874);
                                bool v2961 = (v2874 > v2936);
                                bool v2962 = (v2886 > v2936);
                                bool v2963 = (v2893 > v2874);
                                bool v2964 = (v2887 > v2892);
                                bool v2965 = (v2887 > v2886);
                                float v2966 = (-v2956);
                                float v2967 = mad(v2795, v2860, v2966);
                                float v2968 = (-v2952);
                                float v2969 = mad(v2794, v2861, v2968);
                                float v2970 = (v2803 * v2936);
                                bool v2971 = (v2803 == 0.0f);
                                uint v2972 = (v2971 || v2939);
                                float v2973 = (v2972 ? 0.0f : v2970);
                                float v2974 = mad(v2945, v2945, v2946);
                                bool v2975 = (v2935 > v2941);
                                float v2976 = (-v2954);
                                float v2977 = mad(v2795, v2848, v2976);
                                float v2978 = (-v2943);
                                float v2979 = mad(v2795, v2850, v2978);
                                float v2980 = (-v2950);
                                float v2981 = mad(v2794, v2847, v2980);
                                float v2982 = (-v2948);
                                float v2983 = mad(v2794, v2851, v2982);
                                bool v2984 = (v2974 > v2973);
                                float v2985 = (-v2899);
                                float v2986 = mad(v2793, v2852, v2985);
                                float v2987 = (-v2906);
                                float v2988 = mad(v2793, v2869, v2987);
                                float v2989 = (-v2945);
                                float v2990 = mad(v2793, v2877, v2989);
                                float v2991 = (v2899 * v2986);
                                bool v2992 = (v2899 == 0.0f);
                                bool v2993 = (v2986 == 0.0f);
                                uint v2994 = (v2992 || v2993);
                                float v2995 = (v2994 ? 0.0f : v2991);
                                float v2996 = mad(v2906, v2988, v2995);
                                float v2997 = mad(v2945, v2990, v2996);
                                bool v2998 = (0.0f < v2997);
                                uint v2999 = (v2998 ? 0xffffffffu : 0u);
                                uint v3000 = (v2984 ? v2999 : 0u);
                                float v3001 = (v2950 * v2950);
                                float v3002 = (v2802 * v2936);
                                bool v3003 = (v2802 == 0.0f);
                                uint v3004 = (v3003 || v2939);
                                float v3005 = (v3004 ? 0.0f : v3002);
                                float v3006 = mad(v2948, v2948, v3001);
                                float v3007 = mad(v2952, v2952, v3006);
                                bool v3008 = (v3007 > v3005);
                                float v3009 = (v2950 * v2981);
                                bool v3010 = (v2950 == 0.0f);
                                bool v3011 = (v2981 == 0.0f);
                                uint v3012 = (v3010 || v3011);
                                float v3013 = (v3012 ? 0.0f : v3009);
                                float v3014 = mad(v2948, v2983, v3013);
                                float v3015 = mad(v2952, v2969, v3014);
                                bool v3016 = (0.0f < v3015);
                                uint v3017 = (v3016 ? 0xffffffffu : 0u);
                                uint v3018 = (v3008 ? v3017 : 0u);
                                float v3019 = (v2954 * v2954);
                                float v3020 = (v2801 * v2936);
                                bool v3021 = (v2801 == 0.0f);
                                uint v3022 = (v3021 || v2939);
                                float v3023 = (v3022 ? 0.0f : v3020);
                                float v3024 = mad(v2943, v2943, v3019);
                                float v3025 = mad(v2956, v2956, v3024);
                                bool v3026 = (v3025 > v3023);
                                float v3027 = (v2954 * v2977);
                                bool v3028 = (v2954 == 0.0f);
                                bool v3029 = (v2977 == 0.0f);
                                uint v3030 = (v3028 || v3029);
                                float v3031 = (v3030 ? 0.0f : v3027);
                                float v3032 = mad(v2943, v2979, v3031);
                                float v3033 = mad(v2956, v2967, v3032);
                                bool v3034 = (0.0f < v3033);
                                uint v3035 = (v3034 ? 0xffffffffu : 0u);
                                uint v3036 = (v3026 ? v3035 : 0u);
                                bool v3037 = (0xffffffffu == v3000);
                                bool v3038 = (0xffffffffu == v3018);
                                bool v3039 = (0xffffffffu == v3036);
                                uint v3040 = (v2960 != true);
                                bool v3041 = (v2961 ? v3040 : true);
                                bool v3042 = (v2963 ? v3041 : true);
                                uint v3043 = (v2957 != true);
                                bool v3044 = (v2958 ? v3043 : true);
                                bool v3045 = (v2960 ? false : v3044);
                                bool v3046 = (v2961 ? v3045 : v3044);
                                bool v3047 = (v2963 ? v3046 : v3044);
                                bool v3048 = (v2964 ? v3047 : v3042);
                                uint v3049 = (v2959 != true);
                                bool v3050 = (v2962 ? v3049 : true);
                                bool v3051 = (v2960 ? false : v3049);
                                bool v3052 = (v2961 ? v3051 : v3049);
                                bool v3053 = (v2962 ? v3052 : v3041);
                                bool v3054 = (v2963 ? v3053 : v3050);
                                bool v3055 = (v2959 ? false : v3044);
                                bool v3056 = (v2962 ? v3055 : v3044);
                                bool v3057 = (v2960 ? false : v3055);
                                bool v3058 = (v2961 ? v3057 : v3055);
                                bool v3059 = (v2962 ? v3058 : v3046);
                                bool v3060 = (v2963 ? v3059 : v3056);
                                bool v3061 = (v2964 ? v3060 : v3054);
                                bool v3062 = (v2965 ? v3061 : v3048);
                                bool v3063 = (v2975 ? false : v3062);
                                bool v3064 = (v3037 ? false : v3063);
                                bool v3065 = (v3038 ? false : v3064);
                                bool v3066 = (v3039 ? false : v3065);
                                v3067 = (v3066 ? 0xffffffffu : v3036);
                                if (v3066) {
                                    _tgt = 204u; break;
                                }
                                // blk 3068 @202
                                v3069 = (1u + v2826);
                                v3070 = (v2812 + 1u);
                                bool v3071 = (v3070 >= v2735);
                                v3072 = (v2811 + 1u);
                                bool v3073 = (v3072 >= 4096u);
                                uint v3074 = (v3071 || v3073);
                                if (v3074) {
                                    break;
                                } else {
                                    v2811 = v3072;
                                    v2812 = v3070;
                                    v2813 = v3069;
                                    continue;
                                }
                            } // end while L2810
                            if (_tgt == 203u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 3075 @203
                            v3078 = 0u;
                            _tgt = 205u; break;
                        } while (false); // end do @204
                        if (_tgt == 204u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 3076 @204
                        v3078 = v3067;
                    } while (false); // end do @205
                    if (_tgt == 205u) _tgt = 0u; else if (_tgt != 0u) break;
                    // blk 3077 @205
                    bool v3079 = (0xffffffffu == v3078);
                    if (!(v3079)) {
                        // blk 3080 @206
                    } else {
                        // blk 3081 @207
                        float v3082 = (v2784 + v2798);
                        uint v3083 = (v17 << 8u);
                        uint v3084 = (v3083 >> 8u);
                        uint v3085 = (0x00c083c5u * v3084);
                        uint v3086 = (v3085 + 0x3c6ef35fu);
                        uint v3087 = (v2826 << 8u);
                        uint v3088 = (v3087 >> 8u);
                        uint v3089 = (0x00c083c5u * v3088);
                        uint v3090 = (v3089 + 0x3c6ef35fu);
                        float v3091 = (v3082 + v2799);
                        float v3092 = sqrt(v3091);
                        float v3093 = (v3092 * 0.5f);
                        uint v3094 = asuint(v3093);
                        uint v3095 = (0x7f800000u & v3094);
                        bool v3096 = (0x7f800000u != v3095);
                        uint v3097 = (v3096 ? v3094 : 0u);
                        uint v3098 = 2u;
                        uint v3099 = g_lds[v3098];
                        float v3100 = asfloat(v3097);
                        float v3101 = asfloat(v3099);
                        float v3102 = (v3100 * v3101);
                        bool v3103 = (v3100 == 0.0f);
                        bool v3104 = (v3101 == 0.0f);
                        uint v3105 = (v3103 || v3104);
                        float v3106 = (v3105 ? 0.0f : v3102);
                        uint v3107 = (v88 << 8u);
                        uint v3108 = (v3107 >> 8u);
                        uint v3109 = (0x00c083c5u * v3108);
                        uint v3110 = (v3109 + 0x3c6ef35fu);
                        uint v3111 = (v3086 << 8u);
                        uint v3112 = (v3111 >> 8u);
                        uint v3113 = (v3090 << 8u);
                        uint v3114 = (v3113 >> 8u);
                        uint v3115 = (v3112 * v3114);
                        uint v3116 = (v3115 + v3110);
                        uint v3117 = (v3116 << 8u);
                        uint v3118 = (v3117 >> 8u);
                        uint v3119 = (v3118 * v3114);
                        uint v3120 = (v3119 + v3086);
                        uint v3121 = (v3116 >> 12u);
                        uint v3122 = (v3120 << 8u);
                        uint v3123 = (v3122 >> 8u);
                        uint v3124 = (v3118 * v3123);
                        uint v3125 = (v3124 + v3090);
                        uint v3126 = (v3120 >> 12u);
                        uint v3127 = (v3121 ^ v3116);
                        uint v3128 = (v3125 >> 12u);
                        uint v3129 = (v3126 ^ v3120);
                        uint v3130 = (v3128 ^ v3125);
                        uint v3131 = (v3129 << 8u);
                        uint v3132 = (v3131 >> 8u);
                        uint v3133 = (v3130 << 8u);
                        uint v3134 = (v3133 >> 8u);
                        uint v3135 = (v3132 * v3134);
                        uint v3136 = (v3135 + v3127);
                        float v3137 = floor(v3106);
                        float v3138 = frac(v3106);
                        bool v3139 = (v3138 >= 1.0f);
                        float v3140 = (v3139 ? asfloat(0x3f7fffffu) : v3138);
                        uint v3141 = (0x00ffffffu & v3136);
                        uint v3142 = (uint)(v3137);
                        float v3143 = (float)(v3141);
                        float v3144 = (asfloat(0x33800000u) * v3143);
                        bool v3145 = (v3144 < v3140);
                        uint v3146 = (v3145 ? 1u : 0u);
                        v3147 = (v3142 + v3146);
                        bool v3148 = (0u != v3147);
                        if (!(v3148)) {
                            // blk 3149 @208
                        } else {
                            // blk 3150 @209
                            uint v3151 = 5u;
                            uint v3152;
                            InterlockedAdd(g_lds[v3151], 1u, v3152);
                            uint v3153 = 3u;
                            uint v3154;
                            InterlockedAdd(g_lds[v3153], v3147, v3154);
                            uint v3155 = (v3152 << 2u);
                            uint v3156 = (v3152 << 5u);
                            uint v3157 = (v3156 + v3155);
                            uint v3158 = (1436u + v3155);
                            uint v3159 = (1956u + v3157);
                            uint v3160 = (1948u + v3157);
                            uint v3161 = (1972u + v3157);
                            uint v3162 = (1964u + v3157);
                            uint v3163 = (v3157 + 1980u);
                            uint v3164 = (v3163 >> 2u);
                            uint v3165 = v3164;
                            g_lds[v3165] = v2732;
                            uint v3166 = (v3159 >> 2u);
                            uint v3167 = v3166;
                            g_lds[v3167] = v2726;
                            uint v3168 = (v3159 + 4u);
                            uint v3169 = (v3168 >> 2u);
                            uint v3170 = v3169;
                            g_lds[v3170] = v2727;
                            uint v3171 = (v3160 >> 2u);
                            uint v3172 = v3171;
                            g_lds[v3172] = v2724;
                            uint v3173 = (v3160 + 4u);
                            uint v3174 = (v3173 >> 2u);
                            uint v3175 = v3174;
                            g_lds[v3175] = v2725;
                            uint v3176 = (v3161 >> 2u);
                            uint v3177 = v3176;
                            g_lds[v3177] = v2730;
                            uint v3178 = (v3161 + 4u);
                            uint v3179 = (v3178 >> 2u);
                            uint v3180 = v3179;
                            g_lds[v3180] = v2731;
                            uint v3181 = (v3162 >> 2u);
                            uint v3182 = v3181;
                            g_lds[v3182] = v2728;
                            uint v3183 = (v3162 + 4u);
                            uint v3184 = (v3183 >> 2u);
                            uint v3185 = v3184;
                            g_lds[v3185] = v2729;
                            uint v3186 = (v3158 >> 2u);
                            uint v3187 = v3186;
                            g_lds[v3187] = v17;
                            uint v3188 = (v3158 + 256u);
                            uint v3189 = (v3188 >> 2u);
                            uint v3190 = v3189;
                            g_lds[v3190] = v3147;
                        }
                        // blk 3191 @210
                    }
                    // blk 3192 @211
                    break;
                }
                // blk 3193 @212
            } while (false); // end do @213
        }
        // blk 3194 @213
    } else {
        // blk 3195 @214
    }
    // blk 3196 @215
    GroupMemoryBarrierWithGroupSync();
    v3197 = 5u;
    uint v3198 = g_lds[v3197];
    bool v3199 = (0u != v3198);
    v3200 = (v3199 ? 1u : 0u);
    if (!(v90)) {
        // blk 3201 @216
        v3235 = 0xffffffffu;
    } else {
        // blk 3202 @217
        uint v3203 = (v12 * 164u);
        uint v3204 = (v3203 + 48u);
        uint v3205 = (v7 + 96u);
        uint v3206 = (v3205 >> 5u);
        uint v3207 = (v3206 << 2u);
        uint v3208 = min(v3207, 0x7fffffc0u);
        float4 v3209 = float4(asfloat(__res_252.Load(v3208)), 0.0f, 0.0f, 0.0f);
        float v3210 = v3209.x;
        uint v3211 = asuint(v3210);
        uint v3212 = (v3211 >> 31u);
        bool v3213 = (v3212 != 0u);
        uint v3214 = (v3213 ? 1u : v3211);
        uint v3215 = (v3211 << 4u);
        uint v3218 = min(v3211, HEAP_VIEW_SLOT);
        uint v3219 = (v3218 << 2u);
        uint v3220 = min(v3219, 0x7fffffc0u);
        float4 v3221 = float4(asfloat(__res_253.Load(v3220)), 0.0f, 0.0f, 0.0f);
        float v3222 = v3221.x;
        uint v3223 = asuint(v3222);
        uint v3224 = (v3213 ? v3215 : v3223);
        uint v3225 = (v3204 + v3224);
        bool v3226 = (v3225 < v3224);
        uint v3227 = (v3226 ? v3204 : v3225);
        uint v3228 = min(v3227, 0x7fffffc0u);
        ByteAddressBuffer _h148 = ResourceDescriptorHeap[v3214];
        float4 v3229 = float4(asfloat(_h148.Load(v3228)), 0.0f, 0.0f, 0.0f);
        float v3230 = v3229.x;
        uint v3231 = asuint(v3230);
        bool v3232 = (v3231 == 0u);
        v3233 = (v3232 ? 0xffffffffu : 0u);
        v3235 = v3233;
    }
    do { // tgt @227
        do { // tgt @226
            do { // tgt @225
                // blk 3234 @218
                bool v3236 = (0xffffffffu == v3235);
                if (v3236) {
                    break;
                }
                // blk 3237 @219
                if (!(v90)) {
                    // blk 3238 @220
                    v3272 = 0xffffffffu;
                } else {
                    // blk 3239 @221
                    uint v3240 = (v12 * 164u);
                    uint v3241 = (v3240 + 64u);
                    uint v3242 = (v7 + 96u);
                    uint v3243 = (v3242 >> 5u);
                    uint v3244 = (v3243 << 2u);
                    uint v3245 = min(v3244, 0x7fffffc0u);
                    float4 v3246 = float4(asfloat(__res_252.Load(v3245)), 0.0f, 0.0f, 0.0f);
                    float v3247 = v3246.x;
                    uint v3248 = asuint(v3247);
                    uint v3249 = (v3248 >> 31u);
                    bool v3250 = (v3249 != 0u);
                    uint v3251 = (v3250 ? 1u : v3248);
                    uint v3252 = (v3248 << 4u);
                    uint v3255 = min(v3248, HEAP_VIEW_SLOT);
                    uint v3256 = (v3255 << 2u);
                    uint v3257 = min(v3256, 0x7fffffc0u);
                    float4 v3258 = float4(asfloat(__res_253.Load(v3257)), 0.0f, 0.0f, 0.0f);
                    float v3259 = v3258.x;
                    uint v3260 = asuint(v3259);
                    uint v3261 = (v3250 ? v3252 : v3260);
                    uint v3262 = (v3241 + v3261);
                    bool v3263 = (v3262 < v3261);
                    uint v3264 = (v3263 ? v3241 : v3262);
                    uint v3265 = min(v3264, 0x7fffffc0u);
                    ByteAddressBuffer _h149 = ResourceDescriptorHeap[v3251];
                    float4 v3266 = float4(asfloat(_h149.Load(v3265)), 0.0f, 0.0f, 0.0f);
                    float v3267 = v3266.x;
                    uint v3268 = asuint(v3267);
                    bool v3269 = (asint(v3268) < asint(0u));
                    v3270 = (v3269 ? 0xffffffffu : 0u);
                    v3272 = v3270;
                }
                do { // tgt @224
                    // blk 3271 @222
                    bool v3273 = (0xffffffffu == v3272);
                    if (v3273) {
                        break;
                    }
                    // blk 3274 @223
                    v3279 = v3200;
                    _tgt = 227u; break;
                } while (false); // end do @224
                if (_tgt == 224u) _tgt = 0u; else if (_tgt != 0u) break;
                // blk 3275 @224
                _tgt = 226u; break;
            } while (false); // end do @225
            if (_tgt == 225u) _tgt = 0u; else if (_tgt != 0u) break;
            // blk 3276 @225
        } while (false); // end do @226
        if (_tgt == 226u) _tgt = 0u; else if (_tgt != 0u) break;
        // blk 3277 @226
        v3279 = 0u;
    } while (false); // end do @227
    if (_tgt == 227u) _tgt = 0u;
    // blk 3278 @227
    v3280 = WaveReadLaneFirst(v3279);
    if (!(v219)) {
        // blk 3281 @228
    } else {
        do { // tgt @234
            // blk 3282 @229
            bool v3283 = (v3280 == 0u);
            if (!(v3283)) {
                // blk 3284 @230
                uint v3285 = 0u;
                uint v3286 = g_lds[v3285];
                uint v3287 = 3u;
                uint v3288 = g_lds[v3287];
                uint v3289 = (v8 * 4u);
                uint v3290 = (v7 + 448u);
                uint v3291 = (v3290 >> 5u);
                uint v3292 = (v3291 << 2u);
                uint v3293 = min(v3292, 0x7fffffc0u);
                float4 v3294 = float4(asfloat(__res_252.Load(v3293)), 0.0f, 0.0f, 0.0f);
                float v3295 = v3294.x;
                uint v3296 = asuint(v3295);
                uint v3297 = (v3296 >> 31u);
                bool v3298 = (v3297 != 0u);
                uint v3299 = (v3296 << 4u);
                uint v3300 = min(v3296, HEAP_VIEW_SLOT);
                uint v3301 = (v3300 << 2u);
                uint v3302 = min(v3301, 0x7fffffc0u);
                float4 v3303 = float4(asfloat(__res_253.Load(v3302)), 0.0f, 0.0f, 0.0f);
                float v3304 = v3303.x;
                uint v3305 = asuint(v3304);
                uint v3306 = (v3298 ? v3299 : v3305);
                uint v3307 = (v3289 + v3306);
                bool v3308 = (v3307 < v3306);
                uint v3309 = (v3308 ? v3289 : v3307);
                uint v3312 = min(v3309, 0x7fffffc0u);
                RWByteAddressBuffer _h150 = ResourceDescriptorHeap[v3296];
                uint v3313 = 0u;
                _h150.InterlockedAdd(v3312, v3288, v3313);
                uint v3314 = 6u;
                uint v3315 = g_lds[v3314];
                uint v3316 = (v3315 + v3313);
                uint v3317 = (v3288 + v3313);
                g_lds[v3314] = v3316;
                bool v3318 = (v3317 > v3286);
                uint v3319 = (v3286 - v3313);
                bool v3320 = (v3286 >= v3313);
                v3321 = (v3318 ? 0u : v3286);
                uint v3322 = (v3320 ? v3319 : 0u);
                v3323 = (v3318 ? v3322 : v3313);
                if (v3318) {
                    // blk 3324 @231
                    uint v3325 = (v3321 + 12u);
                    uint v3326 = (v3325 >> 2u);
                    uint v3327 = v3326;
                    g_lds[v3327] = v3323;
                }
                // blk 3328 @232
                uint v3329 = 4u;
                uint v3330;
                InterlockedMin(g_lds[v3329], 1024u, v3330);
                break;
            }
            // blk 3331 @233
            uint v3332 = 3u;
            g_lds[v3332] = 0u;
        } while (false); // end do @234
    }
    // blk 3333 @234
    GroupMemoryBarrierWithGroupSync();
    bool v3334 = (v3280 == 0u);
    v3335 = 3u;
    uint v3336 = g_lds[v3335];
    bool v3337 = (0u == v3336);
    uint v3338 = (v3337 || v3334);
    if (v3338) {
        return;
    }
    // blk 3339 @235
    uint v3340 = g_lds[v3197];
    uint v3341 = (v88 >> 16u);
    uint v3342 = (v88 ^ v3341);
    v3343 = (v9 + 1020u);
    v3344 = (v12 * 164u);
    v3345 = (v9 + 1016u);
    uint v3346 = (61u ^ v3342);
    v3347 = (v3344 + 24u);
    v3348 = (v9 + 1012u);
    uint v3349 = (v3346 << 3u);
    uint v3350 = (v3349 + v3346);
    v3351 = (v9 + 1240u);
    v3352 = (v3344 + 52u);
    v3353 = (v9 + 1008u);
    v3354 = (v9 + 448u);
    v3355 = (v9 + 444u);
    v3356 = (v9 + 440u);
    float v3357 = (float)(v3340);
    uint v3358 = (0u - v3340);
    uint v3359 = (v7 + 480u);
    uint v3360 = (v3359 >> 5u);
    uint v3361 = (v3360 << 2u);
    uint v3362 = min(v3361, 0x7fffffc0u);
    float4 v3363 = float4(asfloat(__res_252.Load(v3362)), 0.0f, 0.0f, 0.0f);
    float v3364 = v3363.x;
    uint v3365 = asuint(v3364);
    uint v3366 = (v3365 >> 31u);
    bool v3367 = (v3366 != 0u);
    uint v3368 = (v3367 ? 1u : v3365);
    uint v3369 = (v3365 << 4u);
    uint v3370 = (v3367 ? v3369 : 0u);
    uint v3373 = min(v3370, 0x7fffffc0u);
    ByteAddressBuffer _h151 = ResourceDescriptorHeap[v3368];
    float4 v3374 = asfloat(_h151.Load4(v3373));
    float v3375 = v3374.x;
    uint v3376 = asuint(v3375);
    float v3377 = v3374.y;
    uint v3378 = asuint(v3377);
    uint v3379 = (v3370 + 32u);
    uint v3380 = min(v3379, 0x7fffffc0u);
    ByteAddressBuffer _h152 = ResourceDescriptorHeap[v3368];
    float4 v3381 = asfloat(_h152.Load4(v3380));
    float v3382 = v3381.x;
    uint v3383 = asuint(v3382);
    float v3384 = (1.0f / v3357);
    v3385 = (v9 + 1072u);
    v3386 = (v9 + 1088u);
    v3387 = (v9 + 48u);
    v3388 = (v9 + 32u);
    v3389 = (v9 + 516u);
    v3390 = (v9 + 1084u);
    float v3391 = (asfloat(0x4f7ffffeu) * v3384);
    v3392 = (v9 + 484u);
    v3393 = (v9 + 468u);
    v3394 = (v9 + 200u);
    uint v3395 = (uint)(v3391);
    v3396 = (v9 + 452u);
    v3397 = (v9 + 540u);
    uint v3398 = (v3376 << 2u);
    uint v3399 = (v3358 * v3395);
    uint v3400 = (v3378 & 31u);
    uint v3401 = (v3378 << 2u);
    uint v3402 = (v3383 & 31u);
    uint v3403 = (v3383 << 2u);
    v3404 = (v9 + 532u);
    v3405 = (v9 + 1108u);
    v3406 = (v9 + 1104u);
    uint64_t v3407 = (uint64_t)(v3395);
    uint64_t v3408 = (uint64_t)(v3399);
    uint64_t v3409 = (v3407 * v3408);
    uint64_t v3410 = (v3409 >> 32ULL);
    uint v3411 = (uint)(v3410);
    v3412 = (v9 + 1052u);
    v3413 = (v9 + 1048u);
    v3414 = (v9 + 1044u);
    v3415 = (v9 + 1040u);
    v3416 = (v9 + 1036u);
    v3417 = (v9 + 1032u);
    v3418 = (v9 + 1028u);
    uint v3419 = (v3395 + v3411);
    v3420 = (v9 + 1024u);
    v3421 = (v9 + 604u);
    v3422 = (v9 + 612u);
    v3423 = (v9 + 904u);
    uint64_t v3424 = (uint64_t)(v3);
    uint64_t v3425 = (uint64_t)(v3419);
    uint64_t v3426 = (v3424 * v3425);
    uint64_t v3427 = (v3426 >> 32ULL);
    uint v3428 = (uint)(v3427);
    v3429 = (v9 + 296u);
    v3430 = (v9 + 280u);
    v3431 = (v9 + 264u);
    v3432 = (v9 + 916u);
    v3433 = (v9 + 1400u);
    v3434 = (v9 + 1252u);
    v3435 = (v9 + 400u);
    uint v3436 = (v3428 * v3340);
    v3437 = (v9 + 312u);
    v3438 = (v9 + 616u);
    v3439 = (v9 + 600u);
    v3440 = (v9 + 344u);
    v3441 = (v9 + 328u);
    v3442 = (v9 + 320u);
    v3443 = (v9 + 60u);
    uint v3444 = (v3 - v3436);
    uint v3445 = (v3350 >> 4u);
    v3446 = (v9 + 44u);
    v3447 = (v9 + 28u);
    v3448 = (v9 + 172u);
    uint v3449 = (v3444 - v3340);
    bool v3450 = (v3444 >= v3340);
    uint v3451 = (v3445 ^ v3350);
    v3452 = (v9 + 156u);
    v3453 = (v9 + 140u);
    v3454 = (v9 + 204u);
    uint v3455 = (v3450 ? v3449 : v3444);
    uint v3456 = (v3451 * 0x27d4eb2du);
    uint v3457 = (v3376 & 31u);
    v3458 = (v9 + 188u);
    v3459 = (v9 + 408u);
    uint v3460 = (v3455 - v3340);
    bool v3461 = (v3455 >= v3340);
    v3462 = (v9 + 376u);
    v3463 = (v9 + 360u);
    uint v3464 = (v3456 >> 15u);
    v3465 = (v9 + 392u);
    v3466 = (v3461 ? v3460 : v3455);
    v3467 = (v9 + 552u);
    v3468 = (v3464 ^ v3456);
    v3469 = (v3383 >> 2u);
    v3470 = (v3383 & 15u);
    v3471 = (v3383 >> 4u);
    v3472 = (v3378 >> 2u);
    v3473 = (v3378 & 15u);
    v3474 = (v3378 >> 4u);
    v3475 = (v3376 >> 2u);
    v3476 = (v3376 & 15u);
    v3477 = (v3376 >> 4u);
    v3478 = (v3403 & 12u);
    v3479 = (1u << v3402);
    v3480 = (v3401 & 12u);
    v3481 = (1u << v3400);
    v3482 = (v3398 & 12u);
    v3483 = (1u << v3457);
    v3487 = 0u;
    v3488 = 0u;
    v3489 = v3466;
    while (true) { // loop L3486
        uint v3499 = 0u;
        uint v3500 = 0u;
        uint v3504 = 0u;
        uint v3512 = 0u;
        uint v3517 = 0u;
        uint v3519 = 0u;
        uint v3520 = 0u;
        uint v3525 = 0u;
        uint v3526 = 0u;
        uint v3536 = 0u;
        float v3601 = 0.0f;
        float v3602 = 0.0f;
        uint v3607 = 0u;
        float v3614 = 0.0f;
        float v3615 = 0.0f;
        float v3616 = 0.0f;
        uint v3645 = 0u;
        uint v3647 = 0u;
        uint v3648 = 0u;
        uint v3649 = 0u;
        uint v3678 = 0u;
        uint v3686 = 0u;
        uint v3694 = 0u;
        uint v3702 = 0u;
        uint v3709 = 0u;
        uint v3717 = 0u;
        uint v3724 = 0u;
        uint v3732 = 0u;
        uint v3740 = 0u;
        uint v3748 = 0u;
        uint v3750 = 0u;
        uint v3751 = 0u;
        uint v3752 = 0u;
        uint v3753 = 0u;
        uint v3754 = 0u;
        uint v3755 = 0u;
        uint v3756 = 0u;
        uint v3757 = 0u;
        uint v3758 = 0u;
        uint v3759 = 0u;
        uint v3762 = 0u;
        uint v3763 = 0u;
        uint v3764 = 0u;
        uint v3765 = 0u;
        uint v3766 = 0u;
        uint v3768 = 0u;
        uint v3808 = 0u;
        bool v3826 = false;
        uint v3832 = 0u;
        uint v3833 = 0u;
        uint v3834 = 0u;
        uint v3836 = 0u;
        uint v3838 = 0u;
        uint v3841 = 0u;
        uint v3845 = 0u;
        bool v3846 = false;
        uint v3856 = 0u;
        uint v3863 = 0u;
        uint v3865 = 0u;
        uint v3866 = 0u;
        bool v3867 = false;
        uint v3872 = 0u;
        uint v3873 = 0u;
        uint v3875 = 0u;
        uint v3876 = 0u;
        uint v3881 = 0u;
        uint v3891 = 0u;
        uint v3893 = 0u;
        uint v3898 = 0u;
        uint v3900 = 0u;
        uint v3977 = 0u;
        uint v3982 = 0u;
        uint v3986 = 0u;
        uint v3998 = 0u;
        uint v4002 = 0u;
        uint v4006 = 0u;
        uint v4008 = 0u;
        uint v4009 = 0u;
        uint v4010 = 0u;
        bool v4013 = false;
        uint v4014 = 0u;
        uint v4015 = 0u;
        uint v4017 = 0u;
        uint v4024 = 0u;
        uint v4027 = 0u;
        uint v4036 = 0u;
        uint v4038 = 0u;
        bool v4039 = false;
        uint v4047 = 0u;
        uint v4054 = 0u;
        uint v4061 = 0u;
        uint v4068 = 0u;
        uint v4070 = 0u;
        uint v4071 = 0u;
        uint v4072 = 0u;
        uint v4073 = 0u;
        bool v4074 = false;
        uint v4078 = 0u;
        uint v4079 = 0u;
        uint v4080 = 0u;
        uint v4081 = 0u;
        uint v4083 = 0u;
        uint v4084 = 0u;
        uint v4085 = 0u;
        uint v4086 = 0u;
        uint v4094 = 0u;
        uint v4101 = 0u;
        uint v4108 = 0u;
        uint v4110 = 0u;
        uint v4111 = 0u;
        uint v4112 = 0u;
        uint v4116 = 0u;
        uint v4117 = 0u;
        uint v4118 = 0u;
        uint v4120 = 0u;
        uint v4121 = 0u;
        uint v4122 = 0u;
        uint v4136 = 0u;
        uint v4140 = 0u;
        uint v4144 = 0u;
        uint v4147 = 0u;
        uint v4148 = 0u;
        uint v4149 = 0u;
        uint v4167 = 0u;
        uint v4169 = 0u;
        uint v4171 = 0u;
        uint v4173 = 0u;
        uint v4174 = 0u;
        uint v4175 = 0u;
        bool v4177 = false;
        uint v4180 = 0u;
        uint v4183 = 0u;
        uint v4187 = 0u;
        uint v4198 = 0u;
        uint v4200 = 0u;
        uint v4206 = 0u;
        uint v4208 = 0u;
        uint v4210 = 0u;
        uint v4212 = 0u;
        uint v4214 = 0u;
        uint v4217 = 0u;
        uint v4218 = 0u;
        uint v4219 = 0u;
        bool v4220 = false;
        uint v4252 = 0u;
        uint v4255 = 0u;
        uint v4258 = 0u;
        uint v4259 = 0u;
        uint v4264 = 0u;
        uint v4282 = 0u;
        uint v4302 = 0u;
        uint v4319 = 0u;
        uint v4323 = 0u;
        bool v4324 = false;
        uint v4371 = 0u;
        uint v4374 = 0u;
        uint v4387 = 0u;
        uint v4395 = 0u;
        float v4427 = 0.0f;
        bool v4430 = false;
        uint v4439 = 0u;
        uint v4442 = 0u;
        uint v4445 = 0u;
        float v4446 = 0.0f;
        uint v4455 = 0u;
        float v4456 = 0.0f;
        float v4461 = 0.0f;
        float v4462 = 0.0f;
        uint v4464 = 0u;
        float v4465 = 0.0f;
        uint v4467 = 0u;
        uint v4474 = 0u;
        uint v4477 = 0u;
        uint v4486 = 0u;
        uint v4488 = 0u;
        bool v4489 = false;
        uint v4497 = 0u;
        uint v4504 = 0u;
        uint v4511 = 0u;
        uint v4518 = 0u;
        uint v4520 = 0u;
        uint v4521 = 0u;
        uint v4522 = 0u;
        uint v4523 = 0u;
        bool v4524 = false;
        uint v4528 = 0u;
        uint v4529 = 0u;
        uint v4530 = 0u;
        uint v4531 = 0u;
        uint v4533 = 0u;
        uint v4534 = 0u;
        uint v4535 = 0u;
        uint v4536 = 0u;
        uint v4544 = 0u;
        uint v4551 = 0u;
        uint v4558 = 0u;
        uint v4560 = 0u;
        uint v4561 = 0u;
        uint v4562 = 0u;
        uint v4566 = 0u;
        uint v4567 = 0u;
        uint v4568 = 0u;
        uint v4570 = 0u;
        uint v4571 = 0u;
        uint v4572 = 0u;
        uint v4586 = 0u;
        uint v4590 = 0u;
        uint v4594 = 0u;
        uint v4597 = 0u;
        uint v4598 = 0u;
        uint v4599 = 0u;
        uint v4617 = 0u;
        uint v4619 = 0u;
        uint v4621 = 0u;
        uint v4623 = 0u;
        uint v4624 = 0u;
        uint v4625 = 0u;
        uint v4628 = 0u;
        uint v4631 = 0u;
        uint v4635 = 0u;
        uint v4646 = 0u;
        uint v4648 = 0u;
        uint v4654 = 0u;
        uint v4656 = 0u;
        uint v4658 = 0u;
        uint v4660 = 0u;
        uint v4662 = 0u;
        uint v4664 = 0u;
        uint v4665 = 0u;
        uint v4666 = 0u;
        uint v4667 = 0u;
        uint v4668 = 0u;
        uint v4669 = 0u;
        uint v4701 = 0u;
        uint v4704 = 0u;
        uint v4707 = 0u;
        uint v4708 = 0u;
        uint v4713 = 0u;
        uint v4731 = 0u;
        uint v4751 = 0u;
        uint v4770 = 0u;
        uint v4775 = 0u;
        uint v4778 = 0u;
        uint v4824 = 0u;
        uint v4827 = 0u;
        uint v4831 = 0u;
        float v4862 = 0.0f;
        uint v4870 = 0u;
        uint v4873 = 0u;
        uint v4876 = 0u;
        uint v4879 = 0u;
        float v4880 = 0.0f;
        float v4882 = 0.0f;
        float v4884 = 0.0f;
        float v4891 = 0.0f;
        float v4898 = 0.0f;
        uint v4900 = 0u;
        uint v4907 = 0u;
        uint v4910 = 0u;
        uint v4919 = 0u;
        uint v4921 = 0u;
        bool v4922 = false;
        uint v4930 = 0u;
        uint v4937 = 0u;
        uint v4944 = 0u;
        uint v4951 = 0u;
        uint v4953 = 0u;
        uint v4954 = 0u;
        uint v4955 = 0u;
        uint v4956 = 0u;
        bool v4957 = false;
        uint v4961 = 0u;
        uint v4962 = 0u;
        uint v4963 = 0u;
        uint v4964 = 0u;
        uint v4966 = 0u;
        uint v4967 = 0u;
        uint v4968 = 0u;
        uint v4969 = 0u;
        uint v4977 = 0u;
        uint v4984 = 0u;
        uint v4991 = 0u;
        uint v4993 = 0u;
        uint v4994 = 0u;
        uint v4995 = 0u;
        uint v4999 = 0u;
        uint v5000 = 0u;
        uint v5001 = 0u;
        uint v5003 = 0u;
        uint v5004 = 0u;
        uint v5005 = 0u;
        uint v5019 = 0u;
        uint v5023 = 0u;
        uint v5027 = 0u;
        uint v5030 = 0u;
        uint v5031 = 0u;
        uint v5032 = 0u;
        uint v5050 = 0u;
        uint v5052 = 0u;
        uint v5054 = 0u;
        uint v5056 = 0u;
        uint v5057 = 0u;
        uint v5058 = 0u;
        uint v5061 = 0u;
        uint v5064 = 0u;
        uint v5068 = 0u;
        uint v5079 = 0u;
        uint v5081 = 0u;
        uint v5087 = 0u;
        uint v5089 = 0u;
        uint v5091 = 0u;
        uint v5093 = 0u;
        uint v5095 = 0u;
        uint v5097 = 0u;
        uint v5098 = 0u;
        uint v5099 = 0u;
        uint v5100 = 0u;
        uint v5101 = 0u;
        uint v5102 = 0u;
        uint v5134 = 0u;
        uint v5137 = 0u;
        uint v5140 = 0u;
        uint v5141 = 0u;
        uint v5146 = 0u;
        uint v5164 = 0u;
        uint v5184 = 0u;
        uint v5203 = 0u;
        uint v5208 = 0u;
        uint v5211 = 0u;
        uint v5257 = 0u;
        uint v5260 = 0u;
        uint v5355 = 0u;
        uint v5358 = 0u;
        uint v5364 = 0u;
        uint v5370 = 0u;
        float v5396 = 0.0f;
        float v5402 = 0.0f;
        float v5405 = 0.0f;
        bool v5418 = false;
        uint v5419 = 0u;
        uint v5421 = 0u;
        uint v5422 = 0u;
        uint v5423 = 0u;
        float v5430 = 0.0f;
        float v5434 = 0.0f;
        float v5438 = 0.0f;
        uint v5469 = 0u;
        uint v5477 = 0u;
        uint v5485 = 0u;
        uint v5493 = 0u;
        uint v5500 = 0u;
        uint v5508 = 0u;
        uint v5516 = 0u;
        uint v5524 = 0u;
        uint v5532 = 0u;
        uint v5540 = 0u;
        uint v5548 = 0u;
        uint v5556 = 0u;
        uint v5558 = 0u;
        uint v5559 = 0u;
        uint v5560 = 0u;
        uint v5561 = 0u;
        uint v5562 = 0u;
        uint v5563 = 0u;
        uint v5564 = 0u;
        uint v5565 = 0u;
        uint v5566 = 0u;
        uint v5567 = 0u;
        uint v5568 = 0u;
        uint v5569 = 0u;
        uint v5573 = 0u;
        uint v5638 = 0u;
        uint v5640 = 0u;
        uint v5642 = 0u;
        float v5650 = 0.0f;
        uint v5651 = 0u;
        float v5652 = 0.0f;
        uint v5653 = 0u;
        float v5654 = 0.0f;
        uint v5655 = 0u;
        uint v5671 = 0u;
        uint v5675 = 0u;
        uint v5676 = 0u;
        uint v5677 = 0u;
        uint v5777 = 0u;
        uint v5785 = 0u;
        uint v5812 = 0u;
        uint v5847 = 0u;
        uint v5850 = 0u;
        uint v5864 = 0u;
        uint v5869 = 0u;
        uint v5872 = 0u;
        uint v5873 = 0u;
        uint v5882 = 0u;
        uint v6121 = 0u;
        uint v6127 = 0u;
        uint v6133 = 0u;
        float v6164 = 0.0f;
        float v6190 = 0.0f;
        float v6222 = 0.0f;
        float v6224 = 0.0f;
        uint v6228 = 0u;
        float v6251 = 0.0f;
        float v6260 = 0.0f;
        float v6269 = 0.0f;
        float v6271 = 0.0f;
        uint v6278 = 0u;
        uint v6304 = 0u;
        uint v6307 = 0u;
        uint v6308 = 0u;
        uint v6326 = 0u;
        uint v6328 = 0u;
        uint v6335 = 0u;
        uint v6478 = 0u;
        uint v6483 = 0u;
        uint v6488 = 0u;
        uint v6510 = 0u;
        uint v6520 = 0u;
        uint v6524 = 0u;
        uint v6531 = 0u;
        uint v6538 = 0u;
        uint v6545 = 0u;
        uint v6552 = 0u;
        float v6558 = 0.0f;
        float v6565 = 0.0f;
        float v6572 = 0.0f;
        uint v6576 = 0u;
        float v6582 = 0.0f;
        float v6589 = 0.0f;
        float v6596 = 0.0f;
        float v6605 = 0.0f;
        uint v6639 = 0u;
        float v6645 = 0.0f;
        uint v6672 = 0u;
        uint v6674 = 0u;
        uint v6675 = 0u;
        uint v6676 = 0u;
        uint v6707 = 0u;
        bool v6715 = false;
        uint v6726 = 0u;
        uint v6728 = 0u;
        uint v6730 = 0u;
        uint v6732 = 0u;
        uint v6734 = 0u;
        uint v6786 = 0u;
        uint v6790 = 0u;
        uint v6791 = 0u;
        uint v6793 = 0u;
        uint v6796 = 0u;
        uint v6800 = 0u;
        bool v6801 = false;
        uint v6811 = 0u;
        uint v6818 = 0u;
        uint v6820 = 0u;
        uint v6821 = 0u;
        bool v6822 = false;
        uint v6827 = 0u;
        uint v6828 = 0u;
        uint v6830 = 0u;
        uint v6831 = 0u;
        uint v6836 = 0u;
        uint v6846 = 0u;
        uint v6848 = 0u;
        uint v6853 = 0u;
        uint v6855 = 0u;
        uint v6932 = 0u;
        uint v6938 = 0u;
        uint v6941 = 0u;
        uint v6953 = 0u;
        uint v6957 = 0u;
        uint v6961 = 0u;
        uint v6963 = 0u;
        uint v6964 = 0u;
        uint v6965 = 0u;
        bool v6971 = false;
        float v6973 = 0.0f;
        float v6975 = 0.0f;
        uint v6978 = 0u;
        uint v6979 = 0u;
        uint v6980 = 0u;
        uint v6982 = 0u;
        uint v6989 = 0u;
        uint v6992 = 0u;
        uint v7001 = 0u;
        uint v7003 = 0u;
        bool v7004 = false;
        uint v7012 = 0u;
        uint v7019 = 0u;
        uint v7026 = 0u;
        uint v7033 = 0u;
        uint v7035 = 0u;
        uint v7036 = 0u;
        uint v7037 = 0u;
        uint v7038 = 0u;
        bool v7039 = false;
        uint v7043 = 0u;
        uint v7044 = 0u;
        uint v7045 = 0u;
        uint v7046 = 0u;
        uint v7048 = 0u;
        uint v7049 = 0u;
        uint v7050 = 0u;
        uint v7051 = 0u;
        uint v7059 = 0u;
        uint v7066 = 0u;
        uint v7073 = 0u;
        uint v7075 = 0u;
        uint v7076 = 0u;
        uint v7077 = 0u;
        uint v7081 = 0u;
        uint v7082 = 0u;
        uint v7083 = 0u;
        uint v7085 = 0u;
        uint v7086 = 0u;
        uint v7087 = 0u;
        uint v7101 = 0u;
        uint v7105 = 0u;
        uint v7109 = 0u;
        uint v7112 = 0u;
        uint v7113 = 0u;
        uint v7114 = 0u;
        uint v7132 = 0u;
        uint v7134 = 0u;
        uint v7136 = 0u;
        uint v7138 = 0u;
        uint v7139 = 0u;
        uint v7140 = 0u;
        uint v7142 = 0u;
        uint v7144 = 0u;
        uint v7151 = 0u;
        uint v7154 = 0u;
        uint v7163 = 0u;
        uint v7165 = 0u;
        bool v7166 = false;
        uint v7174 = 0u;
        uint v7181 = 0u;
        uint v7188 = 0u;
        uint v7195 = 0u;
        uint v7197 = 0u;
        uint v7198 = 0u;
        uint v7199 = 0u;
        uint v7200 = 0u;
        bool v7201 = false;
        uint v7205 = 0u;
        uint v7206 = 0u;
        uint v7207 = 0u;
        uint v7208 = 0u;
        uint v7210 = 0u;
        uint v7211 = 0u;
        uint v7212 = 0u;
        uint v7213 = 0u;
        uint v7221 = 0u;
        uint v7228 = 0u;
        uint v7235 = 0u;
        uint v7237 = 0u;
        uint v7238 = 0u;
        uint v7239 = 0u;
        uint v7243 = 0u;
        uint v7244 = 0u;
        uint v7245 = 0u;
        uint v7247 = 0u;
        uint v7248 = 0u;
        uint v7249 = 0u;
        uint v7263 = 0u;
        uint v7267 = 0u;
        uint v7271 = 0u;
        uint v7274 = 0u;
        uint v7275 = 0u;
        uint v7276 = 0u;
        uint v7294 = 0u;
        uint v7296 = 0u;
        uint v7298 = 0u;
        uint v7300 = 0u;
        uint v7301 = 0u;
        uint v7302 = 0u;
        uint v7304 = 0u;
        uint v7306 = 0u;
        uint v7313 = 0u;
        uint v7316 = 0u;
        uint v7325 = 0u;
        uint v7327 = 0u;
        bool v7328 = false;
        uint v7336 = 0u;
        uint v7343 = 0u;
        uint v7350 = 0u;
        uint v7357 = 0u;
        uint v7359 = 0u;
        uint v7360 = 0u;
        uint v7361 = 0u;
        uint v7362 = 0u;
        bool v7363 = false;
        uint v7367 = 0u;
        uint v7368 = 0u;
        uint v7369 = 0u;
        uint v7370 = 0u;
        uint v7372 = 0u;
        uint v7373 = 0u;
        uint v7374 = 0u;
        uint v7375 = 0u;
        uint v7383 = 0u;
        uint v7390 = 0u;
        uint v7397 = 0u;
        uint v7399 = 0u;
        uint v7400 = 0u;
        uint v7401 = 0u;
        uint v7405 = 0u;
        uint v7406 = 0u;
        uint v7407 = 0u;
        uint v7409 = 0u;
        uint v7410 = 0u;
        uint v7411 = 0u;
        uint v7425 = 0u;
        uint v7429 = 0u;
        uint v7433 = 0u;
        uint v7436 = 0u;
        uint v7437 = 0u;
        uint v7438 = 0u;
        uint v7456 = 0u;
        uint v7458 = 0u;
        uint v7460 = 0u;
        uint v7462 = 0u;
        uint v7463 = 0u;
        uint v7464 = 0u;
        uint v7496 = 0u;
        uint v7502 = 0u;
        uint v7508 = 0u;
        uint v7510 = 0u;
        uint v7511 = 0u;
        uint v7512 = 0u;
        uint v7513 = 0u;
        uint v7521 = 0u;
        uint v7523 = 0u;
        uint v7524 = 0u;
        uint v7525 = 0u;
        float v7616 = 0.0f;
        uint v7617 = 0u;
        float v7618 = 0.0f;
        uint v7619 = 0u;
        float v7620 = 0.0f;
        uint v7621 = 0u;
        uint v7650 = 0u;
        uint v7652 = 0u;
        uint v7654 = 0u;
        uint v7657 = 0u;
        uint v7658 = 0u;
        uint v7659 = 0u;
        float v7793 = 0.0f;
        float v7798 = 0.0f;
        float v7803 = 0.0f;
        float v7808 = 0.0f;
        float v7813 = 0.0f;
        float v7818 = 0.0f;
        bool v7821 = false;
        uint v7825 = 0u;
        uint v7832 = 0u;
        float v7838 = 0.0f;
        uint v7839 = 0u;
        uint v7842 = 0u;
        uint v7844 = 0u;
        uint v7845 = 0u;
        float v7879 = 0.0f;
        uint v7880 = 0u;
        uint v7905 = 0u;
        uint v7908 = 0u;
        uint v7917 = 0u;
        uint v7922 = 0u;
        uint v7924 = 0u;
        float v7925 = 0.0f;
        uint v7926 = 0u;
        float v7927 = 0.0f;
        uint v7953 = 0u;
        uint v7961 = 0u;
        uint v7969 = 0u;
        float v7998 = 0.0f;
        bool v8002 = false;
        float v8004 = 0.0f;
        float v8011 = 0.0f;
        float v8012 = 0.0f;
        uint v8014 = 0u;
        uint v8068 = 0u;
        uint v8070 = 0u;
        uint v8072 = 0u;
        uint v8074 = 0u;
        uint v8075 = 0u;
        uint v8076 = 0u;
        uint v8083 = 0u;
        bool v8084 = false;
        uint v8094 = 0u;
        uint v8096 = 0u;
        uint v8097 = 0u;
        uint v8098 = 0u;
        uint v8099 = 0u;
        uint v8100 = 0u;
        uint v8101 = 0u;
        uint v8102 = 0u;
        uint v8103 = 0u;
        uint v8242 = 0u;
        uint v8243 = 0u;
        uint v8244 = 0u;
        uint v8245 = 0u;
        uint v8246 = 0u;
        uint v8247 = 0u;
        uint v8255 = 0u;
        uint v8256 = 0u;
        uint v8257 = 0u;
        uint v8258 = 0u;
        uint v8259 = 0u;
        uint v8260 = 0u;
        uint v8267 = 0u;
        bool v8268 = false;
        uint v8271 = 0u;
        uint v8272 = 0u;
        uint v8273 = 0u;
        uint v8274 = 0u;
        uint v8297 = 0u;
        float v8314 = 0.0f;
        uint v8375 = 0u;
        uint v8377 = 0u;
        uint v8379 = 0u;
        uint v8386 = 0u;
        uint v8393 = 0u;
        uint v8400 = 0u;
        uint v8405 = 0u;
        uint v8406 = 0u;
        uint v8407 = 0u;
        uint v8408 = 0u;
        uint v8409 = 0u;
        uint v8410 = 0u;
        float v8417 = 0.0f;
        float v8424 = 0.0f;
        float v8431 = 0.0f;
        uint v8434 = 0u;
        uint v8436 = 0u;
        float v8437 = 0.0f;
        uint v8438 = 0u;
        float v8439 = 0.0f;
        uint v8493 = 0u;
        uint v8495 = 0u;
        uint v8497 = 0u;
        uint v8499 = 0u;
        uint v8500 = 0u;
        uint v8501 = 0u;
        uint v8504 = 0u;
        uint v8505 = 0u;
        uint v8506 = 0u;
        uint v8507 = 0u;
        uint v8508 = 0u;
        uint v8509 = 0u;
        uint v8510 = 0u;
        uint v8511 = 0u;
        uint v8650 = 0u;
        uint v8651 = 0u;
        uint v8652 = 0u;
        uint v8653 = 0u;
        uint v8654 = 0u;
        uint v8655 = 0u;
        uint v8668 = 0u;
        uint v8669 = 0u;
        uint v8670 = 0u;
        uint v8671 = 0u;
        uint v8672 = 0u;
        uint v8673 = 0u;
        uint v8674 = 0u;
        uint v8675 = 0u;
        uint v8676 = 0u;
        uint v8677 = 0u;
        uint v8700 = 0u;
        float v8717 = 0.0f;
        uint v8778 = 0u;
        uint v8780 = 0u;
        uint v8782 = 0u;
        uint v8789 = 0u;
        uint v8796 = 0u;
        uint v8803 = 0u;
        uint v8807 = 0u;
        uint v8808 = 0u;
        uint v8809 = 0u;
        uint v8810 = 0u;
        uint v8811 = 0u;
        uint v8812 = 0u;
        float v8825 = 0.0f;
        uint v8826 = 0u;
        float v8827 = 0.0f;
        uint v8828 = 0u;
        float v8829 = 0.0f;
        uint v8830 = 0u;
        uint v8837 = 0u;
        uint v8917 = 0u;
        uint v8919 = 0u;
        uint v8921 = 0u;
        uint v9003 = 0u;
        uint v9005 = 0u;
        uint v9007 = 0u;
        uint v9010 = 0u;
        uint v9011 = 0u;
        uint v9012 = 0u;
        float v9040 = 0.0f;
        uint v9041 = 0u;
        float v9047 = 0.0f;
        uint v9048 = 0u;
        float v9054 = 0.0f;
        uint v9055 = 0u;
        uint v9068 = 0u;
        uint v9073 = 0u;
        uint v9078 = 0u;
        uint v9081 = 0u;
        uint v9082 = 0u;
        uint v9083 = 0u;
        float v9106 = 0.0f;
        uint v9107 = 0u;
        float v9113 = 0.0f;
        uint v9114 = 0u;
        float v9119 = 0.0f;
        uint v9120 = 0u;
        float v9125 = 0.0f;
        uint v9126 = 0u;
        bool v9128 = false;
        bool v9132 = false;
        bool v9136 = false;
        uint v9141 = 0u;
        float v9142 = 0.0f;
        uint v9143 = 0u;
        float v9144 = 0.0f;
        uint v9145 = 0u;
        float v9146 = 0.0f;
        uint v9147 = 0u;
        uint v9163 = 0u;
        uint v9165 = 0u;
        float v9166 = 0.0f;
        uint v9167 = 0u;
        float v9168 = 0.0f;
        uint v9169 = 0u;
        float v9187 = 0.0f;
        uint v9241 = 0u;
        uint v9243 = 0u;
        uint v9245 = 0u;
        uint v9247 = 0u;
        uint v9249 = 0u;
        uint v9250 = 0u;
        uint v9251 = 0u;
        uint v9252 = 0u;
        uint v9255 = 0u;
        uint v9256 = 0u;
        uint v9257 = 0u;
        uint v9258 = 0u;
        uint v9259 = 0u;
        uint v9260 = 0u;
        uint v9261 = 0u;
        uint v9262 = 0u;
        uint v9263 = 0u;
        uint v9264 = 0u;
        uint v9418 = 0u;
        uint v9419 = 0u;
        uint v9420 = 0u;
        uint v9421 = 0u;
        uint v9422 = 0u;
        uint v9423 = 0u;
        uint v9424 = 0u;
        uint v9425 = 0u;
        uint v9438 = 0u;
        uint v9439 = 0u;
        uint v9440 = 0u;
        uint v9441 = 0u;
        uint v9442 = 0u;
        uint v9443 = 0u;
        uint v9444 = 0u;
        uint v9445 = 0u;
        uint v9446 = 0u;
        uint v9447 = 0u;
        uint v9448 = 0u;
        uint v9449 = 0u;
        uint v9472 = 0u;
        float v9489 = 0.0f;
        uint v9555 = 0u;
        uint v9557 = 0u;
        uint v9559 = 0u;
        uint v9561 = 0u;
        uint v9568 = 0u;
        uint v9575 = 0u;
        uint v9582 = 0u;
        uint v9589 = 0u;
        uint v9593 = 0u;
        uint v9594 = 0u;
        uint v9595 = 0u;
        uint v9596 = 0u;
        uint v9597 = 0u;
        uint v9598 = 0u;
        uint v9599 = 0u;
        uint v9600 = 0u;
        float v9659 = 0.0f;
        uint v9660 = 0u;
        float v9667 = 0.0f;
        uint v9668 = 0u;
        float v9675 = 0.0f;
        uint v9676 = 0u;
        float v9685 = 0.0f;
        float v9692 = 0.0f;
        float v9696 = 0.0f;
        float v9700 = 0.0f;
        uint v9805 = 0u;
        uint v9809 = 0u;
        uint v9811 = 0u;
        uint v9815 = 0u;
        uint v9817 = 0u;
        uint v9819 = 0u;
        uint v9822 = 0u;
        uint v9823 = 0u;
        uint v9824 = 0u;
        uint v9825 = 0u;
        uint v9826 = 0u;
        uint v9827 = 0u;
        float v9856 = 0.0f;
        float v9862 = 0.0f;
        uint v9864 = 0u;
        uint v9866 = 0u;
        uint v9868 = 0u;
        uint v9870 = 0u;
        uint v9872 = 0u;
        uint v9874 = 0u;
        uint v9990 = 0u;
        uint v9997 = 0u;
        uint v10003 = 0u;
        uint v10009 = 0u;
        uint v10014 = 0u;
        uint v10015 = 0u;
        uint v10016 = 0u;
        uint v10017 = 0u;
        uint v10018 = 0u;
        uint v10019 = 0u;
        uint v10020 = 0u;
        uint v10021 = 0u;
        uint v10022 = 0u;
        uint v10023 = 0u;
        uint v10024 = 0u;
        uint v10025 = 0u;
        uint v10026 = 0u;
        bool v10032 = false;
        float v10060 = 0.0f;
        float v10067 = 0.0f;
        float v10074 = 0.0f;
        bool v10087 = false;
        float v10097 = 0.0f;
        float v10104 = 0.0f;
        float v10111 = 0.0f;
        uint v10118 = 0u;
        float v10125 = 0.0f;
        float v10132 = 0.0f;
        float v10139 = 0.0f;
        uint v10160 = 0u;
        uint v10168 = 0u;
        float v10171 = 0.0f;
        float v10172 = 0.0f;
        float v10173 = 0.0f;
        uint v10175 = 0u;
        uint v10178 = 0u;
        uint v10179 = 0u;
        uint v10180 = 0u;
        uint v10181 = 0u;
        uint v10182 = 0u;
        uint v10183 = 0u;
        uint v10186 = 0u;
        uint v10187 = 0u;
        uint v10188 = 0u;
        uint v10189 = 0u;
        uint v10190 = 0u;
        uint v10191 = 0u;
        uint v10192 = 0u;
        uint v10193 = 0u;
        uint v10194 = 0u;
        float v10218 = 0.0f;
        uint v10219 = 0u;
        float v10221 = 0.0f;
        uint v10222 = 0u;
        float v10224 = 0.0f;
        uint v10225 = 0u;
        uint v10313 = 0u;
        uint v10318 = 0u;
        uint v10323 = 0u;
        uint v10325 = 0u;
        uint v10326 = 0u;
        uint v10327 = 0u;
        uint v10347 = 0u;
        uint v10349 = 0u;
        uint v10351 = 0u;
        uint v10354 = 0u;
        uint v10355 = 0u;
        uint v10356 = 0u;
        uint v10449 = 0u;
        uint v10450 = 0u;
        uint v10458 = 0u;
        // blk 3486 @236
        uint v3490 = (v3489 << 2u);
        uint v3491 = (v3490 + 1692u);
        uint v3492 = (v3491 >> 2u);
        uint v3493 = v3492;
        uint v3494;
        InterlockedAdd(g_lds[v3493], 0xffffffffu, v3494);
        bool v3495 = (asint(1u) > asint(v3494));
        if (!(v3495)) {
            // blk 3496 @237
            v3519 = v3489;
            v3520 = 0u;
        } else {
            // blk 3497 @238
            v3499 = 0u;
            v3500 = v3489;
            while (true) { // loop L3498
                uint v10466 = 0u;
                // blk 3498 @239
                bool v3501 = (asint(1u) > asint(v3500));
                uint v3502 = g_lds[v3197];
                uint v3503 = (v3501 ? v3502 : v3500);
                v3504 = (0xffffffffu + v3503);
                uint v3505 = (v3504 << 2u);
                bool v3506 = (v3504 == v3466);
                uint v3507 = (v3505 + 1692u);
                uint v3508 = (v3507 >> 2u);
                uint v3509 = v3508;
                uint v3510;
                InterlockedAdd(g_lds[v3509], 0xffffffffu, v3510);
                bool v3511 = (asint(0u) < asint(v3510));
                v3512 = (v3506 ? 0xffffffffu : 0u);
                uint v3513 = (v3506 != true);
                bool v3514 = (v3511 ? false : v3513);
                if (!(v3514)) {
                    break;
                }
                // blk 10465 @240
                v10466 = (v3499 + 1u);
                bool v10467 = (v10466 < 4096u);
                if (v10467) {
                    v3499 = v10466;
                    v3500 = v3504;
                    continue;
                } else {
                    return;
                }
            } // end while L3498
            // blk 3515 @241
            bool v3516 = (0xffffffffu == v3512);
            v3517 = (v3516 ? 1u : 0u);
            v3519 = v3504;
            v3520 = v3517;
        }
        // blk 3518 @242
        bool v3521 = (0u == v3520);
        if (!(v3521)) {
            // blk 3522 @243
            v10449 = v3488;
            v10450 = v3520;
        } else {
            // blk 3523 @244
            uint v3524 = 1u;
            InterlockedAdd(g_lds[v3524], 1u, v3525);
            v3526 = g_lds[v3335];
            bool v3527 = (v3525 < v3526);
            if (!(v3527)) {
                // blk 3528 @245
            } else {
                // blk 3529 @246
                float v3530 = (float)(v3526);
                uint v3531 = (v3519 << 2u);
                float v3532 = (1.0f / v3530);
                uint v3533 = (v3531 + 1436u);
                uint v3534 = (v3533 >> 2u);
                uint v3535 = v3534;
                v3536 = g_lds[v3535];
                float v3537 = (float)(v3525);
                float v3538 = (v3537 * v3532);
                bool v3539 = (v3537 == 0.0f);
                bool v3540 = (v3532 == 0.0f);
                uint v3541 = (v3539 || v3540);
                float v3542 = (v3541 ? 0.0f : v3538);
                uint v3543 = (v3465 + v41);
                bool v3544 = (v3543 < v41);
                uint v3545 = (v3544 ? v3465 : v3543);
                uint v3546 = min(v3545, 0x7fffffc0u);
                ByteAddressBuffer _h153 = ResourceDescriptorHeap[v29];
                float4 v3547 = float4(asfloat(_h153.Load(v3546)), 0.0f, 0.0f, 0.0f);
                float v3548 = v3547.x;
                uint v3549 = (v3465 + 4u);
                uint v3550 = (v3549 + v41);
                bool v3551 = (v3550 < v41);
                uint v3552 = (v3551 ? v3549 : v3550);
                uint v3553 = min(v3552, 0x7fffffc0u);
                ByteAddressBuffer _h154 = ResourceDescriptorHeap[v29];
                float4 v3554 = float4(asfloat(_h154.Load(v3553)), 0.0f, 0.0f, 0.0f);
                float v3555 = v3554.x;
                uint v3556 = (v3462 + v41);
                bool v3557 = (v3556 < v41);
                uint v3558 = (v3557 ? v3462 : v3556);
                uint v3559 = min(v3558, 0x7fffffc0u);
                ByteAddressBuffer _h155 = ResourceDescriptorHeap[v29];
                float4 v3560 = float4(asfloat(_h155.Load(v3559)), 0.0f, 0.0f, 0.0f);
                float v3561 = v3560.x;
                uint v3562 = (v3462 + 4u);
                uint v3563 = (v3562 + v41);
                bool v3564 = (v3563 < v41);
                uint v3565 = (v3564 ? v3562 : v3563);
                uint v3566 = min(v3565, 0x7fffffc0u);
                ByteAddressBuffer _h156 = ResourceDescriptorHeap[v29];
                float4 v3567 = float4(asfloat(_h156.Load(v3566)), 0.0f, 0.0f, 0.0f);
                float v3568 = v3567.x;
                uint v3569 = (v3462 + 8u);
                uint v3570 = (v3569 + v41);
                bool v3571 = (v3570 < v41);
                uint v3572 = (v3571 ? v3569 : v3570);
                uint v3573 = min(v3572, 0x7fffffc0u);
                ByteAddressBuffer _h157 = ResourceDescriptorHeap[v29];
                float4 v3574 = float4(asfloat(_h157.Load(v3573)), 0.0f, 0.0f, 0.0f);
                float v3575 = v3574.x;
                uint v3576 = (v3463 + v41);
                bool v3577 = (v3576 < v41);
                uint v3578 = (v3577 ? v3463 : v3576);
                uint v3579 = min(v3578, 0x7fffffc0u);
                ByteAddressBuffer _h158 = ResourceDescriptorHeap[v29];
                float4 v3580 = float4(asfloat(_h158.Load(v3579)), 0.0f, 0.0f, 0.0f);
                float v3581 = v3580.x;
                uint v3582 = (v3463 + 4u);
                uint v3583 = (v3582 + v41);
                bool v3584 = (v3583 < v41);
                uint v3585 = (v3584 ? v3582 : v3583);
                uint v3586 = min(v3585, 0x7fffffc0u);
                ByteAddressBuffer _h159 = ResourceDescriptorHeap[v29];
                float4 v3587 = float4(asfloat(_h159.Load(v3586)), 0.0f, 0.0f, 0.0f);
                float v3588 = v3587.x;
                uint v3589 = (v3463 + 8u);
                uint v3590 = (v3589 + v41);
                bool v3591 = (v3590 < v41);
                uint v3592 = (v3591 ? v3589 : v3590);
                uint v3593 = min(v3592, 0x7fffffc0u);
                ByteAddressBuffer _h160 = ResourceDescriptorHeap[v29];
                float4 v3594 = float4(asfloat(_h160.Load(v3593)), 0.0f, 0.0f, 0.0f);
                float v3595 = v3594.x;
                uint v3596 = (v3467 + v41);
                bool v3597 = (v3596 < v41);
                uint v3598 = (v3597 ? v3467 : v3596);
                uint v3599 = min(v3598, 0x7fffffc0u);
                ByteAddressBuffer _h161 = ResourceDescriptorHeap[v29];
                float4 v3600 = float4(asfloat(_h161.Load(v3599)), 0.0f, 0.0f, 0.0f);
                v3601 = v3600.x;
                v3602 = mad(v3555, v3542, v3548);
                float v3603 = round(127.0f);
                float v3604 = max(v3603, 0.0f);
                float v3605 = min(v3604, 255.0f);
                uint v3606 = (uint)(v3605);
                v3607 = (v3606 << 24u);
                float v3608 = (v3561 - v3581);
                float v3609 = (v3581 - v3561);
                float v3610 = (v3568 - v3588);
                float v3611 = (v3588 - v3568);
                float v3612 = (v3575 - v3595);
                float v3613 = (v3595 - v3575);
                v3614 = mad(v3609, v3602, v3608);
                v3615 = mad(v3611, v3602, v3610);
                v3616 = mad(v3613, v3602, v3612);
                if (!(v90)) {
                    // blk 3617 @247
                    v3647 = 0xffffffffu;
                } else {
                    // blk 3618 @248
                    uint v3619 = (v7 + 96u);
                    uint v3620 = (v3619 >> 5u);
                    uint v3621 = (v3620 << 2u);
                    uint v3622 = min(v3621, 0x7fffffc0u);
                    float4 v3623 = float4(asfloat(__res_252.Load(v3622)), 0.0f, 0.0f, 0.0f);
                    float v3624 = v3623.x;
                    uint v3625 = asuint(v3624);
                    uint v3626 = (v3625 >> 31u);
                    bool v3627 = (v3626 != 0u);
                    uint v3628 = (v3627 ? 1u : v3625);
                    uint v3629 = (v3625 << 4u);
                    uint v3632 = min(v3625, HEAP_VIEW_SLOT);
                    uint v3633 = (v3632 << 2u);
                    uint v3634 = min(v3633, 0x7fffffc0u);
                    float4 v3635 = float4(asfloat(__res_253.Load(v3634)), 0.0f, 0.0f, 0.0f);
                    float v3636 = v3635.x;
                    uint v3637 = asuint(v3636);
                    uint v3638 = (v3627 ? v3629 : v3637);
                    uint v3639 = (v3352 + v3638);
                    bool v3640 = (v3639 < v3638);
                    uint v3641 = (v3640 ? v3352 : v3639);
                    uint v3642 = min(v3641, 0x7fffffc0u);
                    ByteAddressBuffer _h162 = ResourceDescriptorHeap[v3628];
                    float4 v3643 = float4(asfloat(_h162.Load(v3642)), 0.0f, 0.0f, 0.0f);
                    float v3644 = v3643.x;
                    v3645 = asuint(v3644);
                    v3647 = v3645;
                }
                // blk 3646 @249
                v3648 = WaveReadLaneFirst(v3647);
                v3649 = reversebits(1u);
                if (!(v90)) {
                    // blk 3650 @250
                    v3750 = 0xffffffffu;
                    v3751 = 0u;
                    v3752 = v3649;
                    v3753 = 0xffffffffu;
                    v3754 = 0xffffffffu;
                    v3755 = 0u;
                    v3756 = 0u;
                    v3757 = 0u;
                    v3758 = 0u;
                    v3759 = 0u;
                } else {
                    // blk 3651 @251
                    uint v3652 = (v7 + 96u);
                    uint v3653 = (v3652 >> 5u);
                    uint v3654 = (v3653 << 2u);
                    uint v3655 = min(v3654, 0x7fffffc0u);
                    float4 v3656 = float4(asfloat(__res_252.Load(v3655)), 0.0f, 0.0f, 0.0f);
                    float v3657 = v3656.x;
                    uint v3658 = asuint(v3657);
                    uint v3659 = (v3658 >> 31u);
                    bool v3660 = (v3659 != 0u);
                    uint v3661 = (v3660 ? 1u : v3658);
                    uint v3662 = (v3658 << 4u);
                    uint v3665 = min(v3658, HEAP_VIEW_SLOT);
                    uint v3666 = (v3665 << 2u);
                    uint v3667 = min(v3666, 0x7fffffc0u);
                    float4 v3668 = float4(asfloat(__res_253.Load(v3667)), 0.0f, 0.0f, 0.0f);
                    float v3669 = v3668.x;
                    uint v3670 = asuint(v3669);
                    uint v3671 = (v3660 ? v3662 : v3670);
                    uint v3672 = (v3352 + v3671);
                    bool v3673 = (v3672 < v3671);
                    uint v3674 = (v3673 ? v3352 : v3672);
                    uint v3675 = min(v3674, 0x7fffffc0u);
                    ByteAddressBuffer _h163 = ResourceDescriptorHeap[v3661];
                    float4 v3676 = float4(asfloat(_h163.Load(v3675)), 0.0f, 0.0f, 0.0f);
                    float v3677 = v3676.x;
                    v3678 = asuint(v3677);
                    uint v3679 = (v3352 + 4u);
                    uint v3680 = (v3679 + v3671);
                    bool v3681 = (v3680 < v3671);
                    uint v3682 = (v3681 ? v3679 : v3680);
                    uint v3683 = min(v3682, 0x7fffffc0u);
                    ByteAddressBuffer _h164 = ResourceDescriptorHeap[v3661];
                    float4 v3684 = float4(asfloat(_h164.Load(v3683)), 0.0f, 0.0f, 0.0f);
                    float v3685 = v3684.x;
                    v3686 = asuint(v3685);
                    uint v3687 = (v3352 + 8u);
                    uint v3688 = (v3687 + v3671);
                    bool v3689 = (v3688 < v3671);
                    uint v3690 = (v3689 ? v3687 : v3688);
                    uint v3691 = min(v3690, 0x7fffffc0u);
                    ByteAddressBuffer _h165 = ResourceDescriptorHeap[v3661];
                    float4 v3692 = float4(asfloat(_h165.Load(v3691)), 0.0f, 0.0f, 0.0f);
                    float v3693 = v3692.x;
                    v3694 = asuint(v3693);
                    uint v3695 = (v3352 + 12u);
                    uint v3696 = (v3695 + v3671);
                    bool v3697 = (v3696 < v3671);
                    uint v3698 = (v3697 ? v3695 : v3696);
                    uint v3699 = min(v3698, 0x7fffffc0u);
                    ByteAddressBuffer _h166 = ResourceDescriptorHeap[v3661];
                    float4 v3700 = float4(asfloat(_h166.Load(v3699)), 0.0f, 0.0f, 0.0f);
                    float v3701 = v3700.x;
                    v3702 = asuint(v3701);
                    uint v3703 = (v3347 + v3671);
                    bool v3704 = (v3703 < v3671);
                    uint v3705 = (v3704 ? v3347 : v3703);
                    uint v3706 = min(v3705, 0x7fffffc0u);
                    ByteAddressBuffer _h167 = ResourceDescriptorHeap[v3661];
                    float4 v3707 = float4(asfloat(_h167.Load(v3706)), 0.0f, 0.0f, 0.0f);
                    float v3708 = v3707.x;
                    v3709 = asuint(v3708);
                    uint v3710 = (v3347 + 4u);
                    uint v3711 = (v3710 + v3671);
                    bool v3712 = (v3711 < v3671);
                    uint v3713 = (v3712 ? v3710 : v3711);
                    uint v3714 = min(v3713, 0x7fffffc0u);
                    ByteAddressBuffer _h168 = ResourceDescriptorHeap[v3661];
                    float4 v3715 = float4(asfloat(_h168.Load(v3714)), 0.0f, 0.0f, 0.0f);
                    float v3716 = v3715.x;
                    v3717 = asuint(v3716);
                    uint v3718 = (v3344 + v3671);
                    bool v3719 = (v3718 < v3671);
                    uint v3720 = (v3719 ? v3344 : v3718);
                    uint v3721 = min(v3720, 0x7fffffc0u);
                    ByteAddressBuffer _h169 = ResourceDescriptorHeap[v3661];
                    float4 v3722 = float4(asfloat(_h169.Load(v3721)), 0.0f, 0.0f, 0.0f);
                    float v3723 = v3722.x;
                    v3724 = asuint(v3723);
                    uint v3725 = (v3344 + 4u);
                    uint v3726 = (v3725 + v3671);
                    bool v3727 = (v3726 < v3671);
                    uint v3728 = (v3727 ? v3725 : v3726);
                    uint v3729 = min(v3728, 0x7fffffc0u);
                    ByteAddressBuffer _h170 = ResourceDescriptorHeap[v3661];
                    float4 v3730 = float4(asfloat(_h170.Load(v3729)), 0.0f, 0.0f, 0.0f);
                    float v3731 = v3730.x;
                    v3732 = asuint(v3731);
                    uint v3733 = (v3344 + 8u);
                    uint v3734 = (v3733 + v3671);
                    bool v3735 = (v3734 < v3671);
                    uint v3736 = (v3735 ? v3733 : v3734);
                    uint v3737 = min(v3736, 0x7fffffc0u);
                    ByteAddressBuffer _h171 = ResourceDescriptorHeap[v3661];
                    float4 v3738 = float4(asfloat(_h171.Load(v3737)), 0.0f, 0.0f, 0.0f);
                    float v3739 = v3738.x;
                    v3740 = asuint(v3739);
                    uint v3741 = (v3344 + 12u);
                    uint v3742 = (v3741 + v3671);
                    bool v3743 = (v3742 < v3671);
                    uint v3744 = (v3743 ? v3741 : v3742);
                    uint v3745 = min(v3744, 0x7fffffc0u);
                    ByteAddressBuffer _h172 = ResourceDescriptorHeap[v3661];
                    float4 v3746 = float4(asfloat(_h172.Load(v3745)), 0.0f, 0.0f, 0.0f);
                    float v3747 = v3746.x;
                    v3748 = asuint(v3747);
                    v3750 = v3678;
                    v3751 = v3694;
                    v3752 = v3702;
                    v3753 = v3686;
                    v3754 = v3717;
                    v3755 = v3748;
                    v3756 = v3732;
                    v3757 = v3724;
                    v3758 = v3709;
                    v3759 = v3740;
                }
                // blk 3749 @252
                uint v3760 = (v9 + 12u);
                uint v3761 = (v3468 * 0x915f77f5u);
                v3762 = WaveReadLaneFirst(v3752);
                v3763 = WaveReadLaneFirst(v3753);
                v3764 = WaveReadLaneFirst(v3754);
                v3765 = WaveReadLaneFirst(v3756);
                v3766 = WaveReadLaneFirst(v3758);
                uint v3767 = (0xa85303ffu + v3761);
                v3768 = (0x3c6ef35fu + v3761);
                uint v3769 = (v3767 * 0x915f77f5u);
                uint v3770 = (v3767 >> 16u);
                uint v3771 = (0xb43f8a20u + v3769);
                uint v3772 = (v3771 >> 16u);
                uint v3773 = (v3772 ^ v3771);
                uint v3774 = (v3773 * 0x915f77f5u);
                uint v3775 = (v3770 ^ v3767);
                uint v3776 = (v3775 + v3774);
                uint v3777 = (v3776 >> 16u);
                uint v3778 = (v3777 ^ v3776);
                uint v3779 = (v3778 * 0x915f77f5u);
                uint v3780 = (0xde475386u + v3779);
                uint v3781 = (v3780 * 0x915f77f5u);
                uint v3782 = (v3780 >> 16u);
                uint v3783 = (0x22e0122bu + v3781);
                uint v3784 = (v3783 >> 16u);
                uint v3785 = (v3784 ^ v3783);
                uint v3786 = (v3785 * 0x915f77f5u);
                uint v3787 = (v3782 ^ v3780);
                uint v3788 = (v3787 + v3786);
                uint v3789 = (61u ^ v3788);
                uint v3790 = (v3789 << 3u);
                uint v3791 = (v3790 + v3789);
                uint v3792 = (v3791 >> 4u);
                uint v3793 = (v3792 ^ v3791);
                uint v3794 = (v3793 * 0x27d4eb2du);
                uint v3795 = (v3794 >> 15u);
                uint v3796 = (v3795 ^ v3794);
                uint v3797 = (v3796 << 16u);
                uint v3798 = (v3797 >> 16u);
                float v3799 = (float)(v3798);
                uint v3800 = (v3796 >> 16u);
                float v3801 = (float)(v3800);
                uint v3802 = (v3760 + v41);
                bool v3803 = (v3802 < v41);
                uint v3804 = (v3803 ? v3760 : v3802);
                uint v3805 = min(v3804, 0x7fffffc0u);
                ByteAddressBuffer _h173 = ResourceDescriptorHeap[v29];
                float4 v3806 = float4(asfloat(_h173.Load(v3805)), 0.0f, 0.0f, 0.0f);
                float v3807 = v3806.x;
                v3808 = asuint(v3807);
                float v3809 = (asfloat(0x37800080u) * v3799);
                uint v3810 = asuint(v3809);
                float v3811 = (v3799 + v3801);
                float v3812 = mad(asfloat(0xb7800080u), v3799, 1.0f);
                uint v3813 = asuint(v3812);
                float v3814 = mad(asfloat(0xb7800080u), v3801, 1.0f);
                uint v3815 = asuint(v3814);
                float v3816 = (asfloat(0x37800080u) * v3811);
                bool v3817 = (1.0f < v3816);
                float v3818 = (asfloat(0x37800080u) * v3801);
                uint v3819 = asuint(v3818);
                uint v3820 = (v3817 ? v3813 : v3810);
                uint v3821 = (v3817 ? v3815 : v3819);
                uint v3822 = (v3808 >> 2u);
                uint v3823 = (1u & v3822);
                float v3824 = asfloat(v3820);
                float v3825 = (1.0f - v3824);
                v3826 = (v3823 == 1u);
                uint v3827 = WaveReadLaneFirst(v3757);
                uint v3828 = (v3762 & 8u);
                float v3829 = asfloat(v3821);
                float v3830 = (v3825 - v3829);
                uint v3831 = asuint(v3830);
                v3832 = (v3826 ? 0x3eaaaaabu : v3820);
                v3833 = (v3826 ? 0x3eaaaaabu : v3821);
                v3834 = (v3827 << 5u);
                bool v3835 = (v3828 == 0u);
                v3836 = (v3826 ? 0x3eaaaaabu : v3831);
                if (!(v3835)) {
                    // blk 3837 @253
                    v3838 = (v3834 >> 5u);
                    uint v3839 = min(v3838, HEAP_VIEW_SLOT);
                    uint v3840 = (v3839 << 2u);
                    v3841 = min(v3840, 0x7fffffc0u);
                    float4 v3842 = float4(asfloat(__res_255.Load(v3841)), 0.0f, 0.0f, 0.0f);
                    float v3843 = v3842.x;
                    uint v3844 = asuint(v3843);
                    v3845 = (v3844 & 0x3fffffffu);
                    v3846 = (v3845 != 0u);
                    if (v3846) {
                        // blk 3847 @254
                        float4 v3850 = float4(asfloat(__res_253.Load(v3841)), 0.0f, 0.0f, 0.0f);
                        float v3851 = v3850.x;
                        uint v3852 = asuint(v3851);
                        uint v3853 = min(v3852, 0x7fffffc0u);
                        ByteAddressBuffer _h174 = ResourceDescriptorHeap[v3838];
                        float4 v3854 = float4(asfloat(_h174.Load(v3853)), 0.0f, 0.0f, 0.0f);
                        float v3855 = v3854.x;
                        v3856 = asuint(v3855);
                        uint v3857 = (4u + v3852);
                        bool v3858 = (v3857 < v3852);
                        uint v3859 = (v3858 ? 4u : v3857);
                        uint v3860 = min(v3859, 0x7fffffc0u);
                        ByteAddressBuffer _h175 = ResourceDescriptorHeap[v3838];
                        float4 v3861 = float4(asfloat(_h175.Load(v3860)), 0.0f, 0.0f, 0.0f);
                        float v3862 = v3861.x;
                        v3863 = asuint(v3862);
                        v3865 = v3856;
                        v3866 = v3863;
                    } else {
                        v3865 = 0u;
                        v3866 = 0u;
                    }
                    // blk 3864 @255
                    v3867 = (v3845 == 0u);
                    if (v3867) {
                        // blk 3868 @256
                        ConstantBuffer<CB64K> _h176 = ResourceDescriptorHeap[v3838];
                        uint4 v3871 = _h176.v[0u];
                        v3872 = v3871.x;
                        v3873 = v3871.y;
                        v3875 = v3872;
                        v3876 = v3873;
                    } else {
                        v3875 = v3865;
                        v3876 = v3866;
                    }
                    // blk 3874 @257
                    uint v3877 = (v3875 << 4u);
                    uint v3878 = (v3876 << 2u);
                    uint v3879 = (v3877 & 0x001ffff0u);
                    uint v3880 = (v3879 | 12u);
                    v3881 = (v3880 + v3878);
                    if (v3846) {
                        // blk 3882 @258
                        float4 v3885 = float4(asfloat(__res_253.Load(v3841)), 0.0f, 0.0f, 0.0f);
                        float v3886 = v3885.x;
                        uint v3887 = asuint(v3886);
                        uint v3888 = min(v3887, 0x7fffffc0u);
                        ByteAddressBuffer _h177 = ResourceDescriptorHeap[v3838];
                        float4 v3889 = float4(asfloat(_h177.Load(v3888)), 0.0f, 0.0f, 0.0f);
                        float v3890 = v3889.x;
                        v3891 = asuint(v3890);
                        v3893 = v3891;
                    } else {
                        v3893 = 0u;
                    }
                    // blk 3892 @259
                    if (v3867) {
                        // blk 3894 @260
                        ConstantBuffer<CB64K> _h178 = ResourceDescriptorHeap[v3838];
                        uint4 v3897 = _h178.v[0u];
                        v3898 = v3897.x;
                        v3900 = v3898;
                    } else {
                        v3900 = v3893;
                    }
                    // blk 3899 @261
                    uint v3901 = (v3900 << 4u);
                    uint v3902 = (v3901 & 0x001ffff0u);
                    uint v3903 = (v3902 | 12u);
                    uint v3904 = (v3536 << 2u);
                    uint v3905 = (v3904 + v3903);
                    float4 v3906 = float4(asfloat(__res_253.Load(v3841)), 0.0f, 0.0f, 0.0f);
                    float v3907 = v3906.x;
                    uint v3908 = asuint(v3907);
                    uint v3909 = (v3905 + v3908);
                    bool v3910 = (v3909 < v3908);
                    uint v3911 = (v3910 ? v3905 : v3909);
                    uint v3914 = min(v3911, 0x7fffffc0u);
                    ByteAddressBuffer _h179 = ResourceDescriptorHeap[v3838];
                    float4 v3915 = float4(asfloat(_h179.Load(v3914)), 0.0f, 0.0f, 0.0f);
                    float v3916 = v3915.x;
                    uint v3917 = asuint(v3916);
                    uint v3918 = (v3917 >> 17u);
                    uint v3919 = (v3917 << 1u);
                    uint v3920 = (v3917 >> 6u);
                    uint v3921 = (v3917 >> 13u);
                    uint v3922 = (32752u & v3918);
                    uint v3923 = (254u & v3919);
                    uint v3924 = (254u & v3920);
                    uint v3925 = (254u & v3921);
                    uint v3926 = (12u + v3922);
                    uint v3927 = (v3926 + v3908);
                    bool v3928 = (v3927 < v3908);
                    uint v3929 = (v3928 ? v3926 : v3927);
                    uint v3930 = min(v3929, 0x7fffffc0u);
                    ByteAddressBuffer _h180 = ResourceDescriptorHeap[v3838];
                    float4 v3931 = float4(asfloat(_h180.Load2(v3930)), 0.0f, 0.0f);
                    float v3932 = v3931.x;
                    uint v3933 = asuint(v3932);
                    float v3934 = v3931.y;
                    uint v3935 = asuint(v3934);
                    uint v3936 = (65535u & v3935);
                    uint v3937 = (v3933 << 2u);
                    uint v3938 = (v3937 & 65536u);
                    uint v3939 = (v3938 | v3936);
                    uint v3940 = (v3939 << 1u);
                    uint v3941 = (v3940 + v3881);
                    uint v3942 = (v3941 + v3923);
                    uint v3943 = (v3941 + v3924);
                    uint v3944 = (v3941 + v3925);
                    uint v3945 = (0x7ffffffcu & v3942);
                    uint v3946 = (0x7ffffffcu & v3943);
                    uint v3947 = (0x7ffffffcu & v3944);
                    uint v3948 = (v3942 >> 1u);
                    uint v3949 = (v3944 >> 1u);
                    uint v3950 = (v3945 + v3908);
                    bool v3951 = (v3950 < v3908);
                    uint v3952 = (v3951 ? v3945 : v3950);
                    uint v3953 = min(v3952, 0x7fffffc0u);
                    ByteAddressBuffer _h181 = ResourceDescriptorHeap[v3838];
                    float4 v3954 = float4(asfloat(_h181.Load(v3953)), 0.0f, 0.0f, 0.0f);
                    float v3955 = v3954.x;
                    uint v3956 = asuint(v3955);
                    uint v3957 = (v3946 + v3908);
                    bool v3958 = (v3957 < v3908);
                    uint v3959 = (v3958 ? v3946 : v3957);
                    uint v3960 = min(v3959, 0x7fffffc0u);
                    ByteAddressBuffer _h182 = ResourceDescriptorHeap[v3838];
                    float4 v3961 = float4(asfloat(_h182.Load(v3960)), 0.0f, 0.0f, 0.0f);
                    float v3962 = v3961.x;
                    uint v3963 = asuint(v3962);
                    uint v3964 = (v3947 + v3908);
                    bool v3965 = (v3964 < v3908);
                    uint v3966 = (v3965 ? v3947 : v3964);
                    uint v3967 = min(v3966, 0x7fffffc0u);
                    ByteAddressBuffer _h183 = ResourceDescriptorHeap[v3838];
                    float4 v3968 = float4(asfloat(_h183.Load(v3967)), 0.0f, 0.0f, 0.0f);
                    float v3969 = v3968.x;
                    uint v3970 = asuint(v3969);
                    uint v3971 = (1u & v3948);
                    uint v3972 = (1u & v3949);
                    bool v3973 = (1u == v3971);
                    uint v3974 = (v3956 >> 16u);
                    uint v3975 = (65535u & v3956);
                    uint v3976 = (v3963 >> 16u);
                    v3977 = (v3973 ? v3974 : v3975);
                    uint v3978 = (v3943 >> 1u);
                    uint v3979 = (65535u & v3963);
                    uint v3980 = (1u & v3978);
                    bool v3981 = (1u == v3980);
                    v3982 = (v3981 ? v3976 : v3979);
                    uint v3983 = (v3970 >> 16u);
                    uint v3984 = (65535u & v3970);
                    bool v3985 = (1u == v3972);
                    v3986 = (v3985 ? v3983 : v3984);
                    v4008 = v3986;
                    v4009 = v3977;
                    v4010 = v3982;
                } else {
                    // blk 3987 @262
                    uint v3988 = (v3536 << 1u);
                    uint v3989 = (v3988 + v3536);
                    uint v3990 = (1u + v3989);
                    uint v3991 = (2u + v3989);
                    uint v3992 = (v3834 >> 5u);
                    uint v3995 = min(v3990, 0x07ffffffu);
                    Buffer<float4> _h184 = ResourceDescriptorHeap[v3992];
                    float4 v3996 = _h184.Load(v3995);
                    float v3997 = v3996.x;
                    v3998 = asuint(v3997);
                    uint v3999 = min(v3991, 0x07ffffffu);
                    Buffer<float4> _h185 = ResourceDescriptorHeap[v3992];
                    float4 v4000 = _h185.Load(v3999);
                    float v4001 = v4000.x;
                    v4002 = asuint(v4001);
                    uint v4003 = min(v3989, 0x07ffffffu);
                    Buffer<float4> _h186 = ResourceDescriptorHeap[v3992];
                    float4 v4004 = _h186.Load(v4003);
                    float v4005 = v4004.x;
                    v4006 = asuint(v4005);
                    v4008 = v4002;
                    v4009 = v4006;
                    v4010 = v3998;
                }
                // blk 4007 @263
                uint v4011 = (v4009 * v3759);
                uint v4012 = (v3762 & 2u);
                v4013 = (v4012 == 0u);
                v4014 = (v3765 << 5u);
                v4015 = (v3755 + v4011);
                if (!(v4013)) {
                    // blk 4016 @264
                    v4017 = (v4014 >> 5u);
                    uint v4018 = min(v4017, HEAP_VIEW_SLOT);
                    uint v4019 = (v4018 << 2u);
                    uint v4020 = min(v4019, 0x7fffffc0u);
                    float4 v4021 = float4(asfloat(__res_255.Load(v4020)), 0.0f, 0.0f, 0.0f);
                    float v4022 = v4021.x;
                    uint v4023 = asuint(v4022);
                    v4024 = (v4023 & 0x3fffffffu);
                    float4 v4025 = float4(asfloat(__res_253.Load(v4020)), 0.0f, 0.0f, 0.0f);
                    float v4026 = v4025.x;
                    v4027 = asuint(v4026);
                    uint v4028 = (v4015 + v4027);
                    bool v4029 = (v4028 < v4027);
                    uint v4030 = (v4029 ? v4015 : v4028);
                    uint v4033 = min(v4030, 0x7fffffc0u);
                    ByteAddressBuffer _h187 = ResourceDescriptorHeap[v4017];
                    float4 v4034 = float4(asfloat(_h187.Load2(v4033)), 0.0f, 0.0f);
                    float v4035 = v4034.x;
                    v4036 = asuint(v4035);
                    float v4037 = v4034.y;
                    v4038 = asuint(v4037);
                    v4039 = (v4024 != 0u);
                    if (v4039) {
                        // blk 4040 @265
                        uint v4041 = (96u + v4027);
                        bool v4042 = (v4041 < v4027);
                        uint v4043 = (v4042 ? 96u : v4041);
                        uint v4044 = min(v4043, 0x7fffffc0u);
                        ByteAddressBuffer _h188 = ResourceDescriptorHeap[v4017];
                        float4 v4045 = float4(asfloat(_h188.Load(v4044)), 0.0f, 0.0f, 0.0f);
                        float v4046 = v4045.x;
                        v4047 = asuint(v4046);
                        uint v4048 = (100u + v4027);
                        bool v4049 = (v4048 < v4027);
                        uint v4050 = (v4049 ? 100u : v4048);
                        uint v4051 = min(v4050, 0x7fffffc0u);
                        ByteAddressBuffer _h189 = ResourceDescriptorHeap[v4017];
                        float4 v4052 = float4(asfloat(_h189.Load(v4051)), 0.0f, 0.0f, 0.0f);
                        float v4053 = v4052.x;
                        v4054 = asuint(v4053);
                        uint v4055 = (104u + v4027);
                        bool v4056 = (v4055 < v4027);
                        uint v4057 = (v4056 ? 104u : v4055);
                        uint v4058 = min(v4057, 0x7fffffc0u);
                        ByteAddressBuffer _h190 = ResourceDescriptorHeap[v4017];
                        float4 v4059 = float4(asfloat(_h190.Load(v4058)), 0.0f, 0.0f, 0.0f);
                        float v4060 = v4059.x;
                        v4061 = asuint(v4060);
                        uint v4062 = (108u + v4027);
                        bool v4063 = (v4062 < v4027);
                        uint v4064 = (v4063 ? 108u : v4062);
                        uint v4065 = min(v4064, 0x7fffffc0u);
                        ByteAddressBuffer _h191 = ResourceDescriptorHeap[v4017];
                        float4 v4066 = float4(asfloat(_h191.Load(v4065)), 0.0f, 0.0f, 0.0f);
                        float v4067 = v4066.x;
                        v4068 = asuint(v4067);
                        v4070 = v4047;
                        v4071 = v4054;
                        v4072 = v4061;
                        v4073 = v4068;
                    } else {
                        v4070 = 0u;
                        v4071 = 0u;
                        v4072 = 0u;
                        v4073 = 0u;
                    }
                    // blk 4069 @266
                    v4074 = (v4024 == 0u);
                    if (v4074) {
                        // blk 4075 @267
                        ConstantBuffer<CB64K> _h192 = ResourceDescriptorHeap[v4017];
                        uint4 v4077 = _h192.v[6u];
                        v4078 = v4077.x;
                        v4079 = v4077.y;
                        v4080 = v4077.z;
                        v4081 = v4077.w;
                        v4083 = v4078;
                        v4084 = v4079;
                        v4085 = v4080;
                        v4086 = v4081;
                    } else {
                        v4083 = v4070;
                        v4084 = v4071;
                        v4085 = v4072;
                        v4086 = v4073;
                    }
                    // blk 4082 @268
                    if (v4039) {
                        // blk 4087 @269
                        uint v4088 = (112u + v4027);
                        bool v4089 = (v4088 < v4027);
                        uint v4090 = (v4089 ? 112u : v4088);
                        uint v4091 = min(v4090, 0x7fffffc0u);
                        ByteAddressBuffer _h193 = ResourceDescriptorHeap[v4017];
                        float4 v4092 = float4(asfloat(_h193.Load(v4091)), 0.0f, 0.0f, 0.0f);
                        float v4093 = v4092.x;
                        v4094 = asuint(v4093);
                        uint v4095 = (116u + v4027);
                        bool v4096 = (v4095 < v4027);
                        uint v4097 = (v4096 ? 116u : v4095);
                        uint v4098 = min(v4097, 0x7fffffc0u);
                        ByteAddressBuffer _h194 = ResourceDescriptorHeap[v4017];
                        float4 v4099 = float4(asfloat(_h194.Load(v4098)), 0.0f, 0.0f, 0.0f);
                        float v4100 = v4099.x;
                        v4101 = asuint(v4100);
                        uint v4102 = (120u + v4027);
                        bool v4103 = (v4102 < v4027);
                        uint v4104 = (v4103 ? 120u : v4102);
                        uint v4105 = min(v4104, 0x7fffffc0u);
                        ByteAddressBuffer _h195 = ResourceDescriptorHeap[v4017];
                        float4 v4106 = float4(asfloat(_h195.Load(v4105)), 0.0f, 0.0f, 0.0f);
                        float v4107 = v4106.x;
                        v4108 = asuint(v4107);
                        v4110 = v4094;
                        v4111 = v4101;
                        v4112 = v4108;
                    } else {
                        v4110 = 0u;
                        v4111 = 0u;
                        v4112 = 0u;
                    }
                    // blk 4109 @270
                    if (v4074) {
                        // blk 4113 @271
                        ConstantBuffer<CB64K> _h196 = ResourceDescriptorHeap[v4017];
                        uint4 v4115 = _h196.v[7u];
                        v4116 = v4115.x;
                        v4117 = v4115.y;
                        v4118 = v4115.z;
                        v4120 = v4116;
                        v4121 = v4117;
                        v4122 = v4118;
                    } else {
                        v4120 = v4110;
                        v4121 = v4111;
                        v4122 = v4112;
                    }
                    do { // tgt @276
                        // blk 4119 @272
                        bool v4123 = (v4086 == 0u);
                        uint v4124 = (v4038 << 8u);
                        uint v4125 = (v4036 >> 8u);
                        uint v4126 = (v4036 & 255u);
                        uint v4127 = (v4124 & 0x00ffff00u);
                        uint v4128 = (v4126 | v4127);
                        float v4129 = (float)(v4125);
                        uint v4130 = (v4038 >> 16u);
                        float v4131 = (float)(v4130);
                        float v4132 = (float)(v4128);
                        float v4133 = asfloat(v4120);
                        float v4134 = asfloat(v4083);
                        float v4135 = mad(v4129, v4133, v4134);
                        v4136 = asuint(v4135);
                        float v4137 = asfloat(v4122);
                        float v4138 = asfloat(v4085);
                        float v4139 = mad(v4131, v4137, v4138);
                        v4140 = asuint(v4139);
                        float v4141 = asfloat(v4121);
                        float v4142 = asfloat(v4084);
                        float v4143 = mad(v4132, v4141, v4142);
                        v4144 = asuint(v4143);
                        if (!(v4123)) {
                            // blk 4145 @273
                            bool v4146 = (v4086 == 1u);
                            v4147 = (v4146 ? v4144 : v4136);
                            v4148 = (v4146 ? v4140 : v4144);
                            v4149 = (v4146 ? v4136 : v4140);
                            v4173 = v4147;
                            v4174 = v4148;
                            v4175 = v4149;
                            break;
                        }
                        // blk 4150 @274
                        v4173 = v4140;
                        v4174 = v4144;
                        v4175 = v4136;
                    } while (false); // end do @276
                } else {
                    // blk 4151 @275
                    uint v4152 = (v4014 >> 5u);
                    uint v4153 = min(v4152, HEAP_VIEW_SLOT);
                    uint v4154 = (v4153 << 2u);
                    uint v4155 = min(v4154, 0x7fffffc0u);
                    float4 v4156 = float4(asfloat(__res_253.Load(v4155)), 0.0f, 0.0f, 0.0f);
                    float v4157 = v4156.x;
                    uint v4158 = asuint(v4157);
                    uint v4159 = (v4015 + v4158);
                    bool v4160 = (v4159 < v4158);
                    uint v4161 = (v4160 ? v4015 : v4159);
                    uint v4164 = min(v4161, 0x7fffffc0u);
                    ByteAddressBuffer _h197 = ResourceDescriptorHeap[v4152];
                    float4 v4165 = float4(asfloat(_h197.Load3(v4164)), 0.0f);
                    float v4166 = v4165.x;
                    v4167 = asuint(v4166);
                    float v4168 = v4165.y;
                    v4169 = asuint(v4168);
                    float v4170 = v4165.z;
                    v4171 = asuint(v4170);
                    v4173 = v4167;
                    v4174 = v4169;
                    v4175 = v4171;
                }
                // blk 4172 @276
                uint v4176 = (v3762 & 24u);
                v4177 = (v4176 == 24u);
                bool v4178 = (v4176 != 24u);
                if (!(v4178)) {
                    // blk 4179 @277
                    v4180 = (v3834 >> 5u);
                    uint v4181 = min(v4180, HEAP_VIEW_SLOT);
                    uint v4182 = (v4181 << 2u);
                    v4183 = min(v4182, 0x7fffffc0u);
                    float4 v4184 = float4(asfloat(__res_255.Load(v4183)), 0.0f, 0.0f, 0.0f);
                    float v4185 = v4184.x;
                    uint v4186 = asuint(v4185);
                    v4187 = (v4186 & 0x3fffffffu);
                    bool v4188 = (v4187 != 0u);
                    if (v4188) {
                        // blk 4189 @278
                        float4 v4192 = float4(asfloat(__res_253.Load(v4183)), 0.0f, 0.0f, 0.0f);
                        float v4193 = v4192.x;
                        uint v4194 = asuint(v4193);
                        uint v4195 = min(v4194, 0x7fffffc0u);
                        ByteAddressBuffer _h198 = ResourceDescriptorHeap[v4180];
                        float4 v4196 = float4(asfloat(_h198.Load(v4195)), 0.0f, 0.0f, 0.0f);
                        float v4197 = v4196.x;
                        v4198 = asuint(v4197);
                        v4200 = v4198;
                    } else {
                        v4200 = 0u;
                    }
                    // blk 4199 @279
                    bool v4201 = (v4187 == 0u);
                    if (v4201) {
                        // blk 4202 @280
                        ConstantBuffer<CB64K> _h199 = ResourceDescriptorHeap[v4180];
                        uint4 v4205 = _h199.v[0u];
                        v4206 = v4205.x;
                        v4208 = v4206;
                    } else {
                        v4208 = v4200;
                    }
                    // blk 4207 @281
                    uint v4209 = (v4208 >> 30u);
                    v4210 = (v4209 & 1u);
                    uint v4211 = (v4208 >> 29u);
                    v4212 = (v4211 & 1u);
                    uint v4213 = (v4208 >> 17u);
                    v4214 = (v4213 & 4095u);
                    v4217 = v4212;
                    v4218 = v4210;
                    v4219 = v4214;
                } else {
                    // blk 4215 @282
                    v4217 = 0u;
                    v4218 = 0u;
                    v4219 = 0u;
                }
                // blk 4216 @283
                v4220 = (asint(v3764) > asint(0xffffffffu));
                bool v4221 = (asint(v3764) < asint(0u));
                if (!(v4221)) {
                    // blk 4222 @284
                    bool v4223 = (v4218 == 0u);
                    if (!(v4223)) {
                        // blk 4224 @285
                        bool v4225 = (v4217 != 0u);
                        if (!(v4225)) {
                            // blk 4226 @286
                            uint v4227 = (v4219 & 31u);
                            bool v4228 = (v4219 != 0u);
                            uint v4229 = (v4009 << v4227);
                            uint v4230 = (v3764 + v4229);
                            uint v4231 = (0xfffffffcu & v4230);
                            uint v4232 = (v4230 << 3u);
                            uint v4233 = (24u & v4232);
                            uint v4234 = (v4014 >> 5u);
                            uint v4235 = min(v4234, HEAP_VIEW_SLOT);
                            uint v4236 = (v4235 << 2u);
                            uint v4237 = min(v4236, 0x7fffffc0u);
                            float4 v4238 = float4(asfloat(__res_253.Load(v4237)), 0.0f, 0.0f, 0.0f);
                            float v4239 = v4238.x;
                            uint v4240 = asuint(v4239);
                            uint v4241 = (v4231 + v4240);
                            bool v4242 = (v4241 < v4240);
                            uint v4243 = (v4242 ? v4231 : v4241);
                            uint v4246 = min(v4243, 0x7fffffc0u);
                            ByteAddressBuffer _h200 = ResourceDescriptorHeap[v4234];
                            float4 v4247 = float4(asfloat(_h200.Load(v4246)), 0.0f, 0.0f, 0.0f);
                            float v4248 = v4247.x;
                            uint v4249 = asuint(v4248);
                            uint v4250 = (v4228 ? 65535u : 255u);
                            uint v4251 = (v4249 >> v4233);
                            v4252 = (v4250 & v4251);
                            v4255 = v4252;
                        } else {
                            // blk 4253 @287
                            v4255 = v4219;
                        }
                        // blk 4254 @288
                        v4258 = v4255;
                        v4259 = 0xffffffffu;
                    } else {
                        // blk 4256 @289
                        v4258 = 0u;
                        v4259 = 0u;
                    }
                    do { // tgt @298
                        // blk 4257 @290
                        bool v4260 = (0xffffffffu == v4259);
                        if (!(v4260)) {
                            // blk 4261 @291
                            uint v4262 = (v4009 * v3766);
                            bool v4263 = (v3766 != 4u);
                            v4264 = (v3764 + v4262);
                            if (!(v4263)) {
                                // blk 4265 @292
                                uint v4266 = (v4014 >> 5u);
                                uint v4267 = min(v4266, HEAP_VIEW_SLOT);
                                uint v4268 = (v4267 << 2u);
                                uint v4269 = min(v4268, 0x7fffffc0u);
                                float4 v4270 = float4(asfloat(__res_253.Load(v4269)), 0.0f, 0.0f, 0.0f);
                                float v4271 = v4270.x;
                                uint v4272 = asuint(v4271);
                                uint v4273 = (v4264 + v4272);
                                bool v4274 = (v4273 < v4272);
                                uint v4275 = (v4274 ? v4264 : v4273);
                                uint v4278 = min(v4275, 0x7fffffc0u);
                                ByteAddressBuffer _h201 = ResourceDescriptorHeap[v4266];
                                float4 v4279 = float4(asfloat(_h201.Load(v4278)), 0.0f, 0.0f, 0.0f);
                                float v4280 = v4279.x;
                                uint v4281 = asuint(v4280);
                                v4282 = (v4281 & 255u);
                                v4323 = v4282;
                                break;
                            }
                            // blk 4283 @293
                            bool v4284 = (v3766 != 8u);
                            if (!(v4284)) {
                                // blk 4285 @294
                                uint v4286 = (v4014 >> 5u);
                                uint v4287 = min(v4286, HEAP_VIEW_SLOT);
                                uint v4288 = (v4287 << 2u);
                                uint v4289 = min(v4288, 0x7fffffc0u);
                                float4 v4290 = float4(asfloat(__res_253.Load(v4289)), 0.0f, 0.0f, 0.0f);
                                float v4291 = v4290.x;
                                uint v4292 = asuint(v4291);
                                uint v4293 = (v4264 + v4292);
                                bool v4294 = (v4293 < v4292);
                                uint v4295 = (v4294 ? v4264 : v4293);
                                uint v4298 = min(v4295, 0x7fffffc0u);
                                ByteAddressBuffer _h202 = ResourceDescriptorHeap[v4286];
                                float4 v4299 = float4(asfloat(_h202.Load(v4298)), 0.0f, 0.0f, 0.0f);
                                float v4300 = v4299.x;
                                uint v4301 = asuint(v4300);
                                v4302 = (65535u & v4301);
                                v4323 = v4302;
                                break;
                            }
                            // blk 4303 @295
                            uint v4304 = (v4014 >> 5u);
                            uint v4305 = min(v4304, HEAP_VIEW_SLOT);
                            uint v4306 = (v4305 << 2u);
                            uint v4307 = min(v4306, 0x7fffffc0u);
                            float4 v4308 = float4(asfloat(__res_253.Load(v4307)), 0.0f, 0.0f, 0.0f);
                            float v4309 = v4308.x;
                            uint v4310 = asuint(v4309);
                            uint v4311 = (v4264 + v4310);
                            bool v4312 = (v4311 < v4310);
                            uint v4313 = (v4312 ? v4264 : v4311);
                            uint v4316 = min(v4313, 0x7fffffc0u);
                            ByteAddressBuffer _h203 = ResourceDescriptorHeap[v4304];
                            float4 v4317 = float4(asfloat(_h203.Load(v4316)), 0.0f, 0.0f, 0.0f);
                            float v4318 = v4317.x;
                            v4319 = asuint(v4318);
                            v4323 = v4319;
                            break;
                        }
                        // blk 4320 @296
                        v4323 = v4258;
                    } while (false); // end do @298
                } else {
                    // blk 4321 @297
                    v4323 = 0u;
                }
                // blk 4322 @298
                v4324 = (v3763 == 0xffffffffu);
                if (!(v4324)) {
                    // blk 4325 @299
                    uint v4326 = (v3751 + v4323);
                    uint v4327 = (v4326 >> 2u);
                    uint v4328 = (15u & v4326);
                    uint v4329 = (0xfffff000u & v4326);
                    uint v4330 = (1020u & v4327);
                    uint v4331 = (1u << v4328);
                    uint v4332 = (v3763 + v4330);
                    uint v4333 = (v95 + 2752u);
                    uint v4334 = (v4333 >> 5u);
                    uint v4335 = (v4334 << 2u);
                    uint v4336 = min(v4335, 0x7fffffc0u);
                    float4 v4337 = float4(asfloat(__res_252.Load(v4336)), 0.0f, 0.0f, 0.0f);
                    float v4338 = v4337.x;
                    uint v4339 = asuint(v4338);
                    uint v4340 = (v4339 >> 31u);
                    bool v4341 = (v4340 != 0u);
                    uint v4342 = (v4341 ? 1u : v4339);
                    uint v4343 = (v4339 << 4u);
                    uint v4344 = min(v4339, HEAP_VIEW_SLOT);
                    uint v4345 = (v4344 << 2u);
                    uint v4346 = min(v4345, 0x7fffffc0u);
                    float4 v4347 = float4(asfloat(__res_253.Load(v4346)), 0.0f, 0.0f, 0.0f);
                    float v4348 = v4347.x;
                    uint v4349 = asuint(v4348);
                    uint v4350 = (v4341 ? v4343 : v4349);
                    uint v4351 = (v4332 + v4350);
                    bool v4352 = (v4351 < v4350);
                    uint v4353 = (v4352 ? v4332 : v4351);
                    uint v4356 = min(v4353, 0x7fffffc0u);
                    ByteAddressBuffer _h204 = ResourceDescriptorHeap[v4342];
                    float4 v4357 = float4(asfloat(_h204.Load(v4356)), 0.0f, 0.0f, 0.0f);
                    float v4358 = v4357.x;
                    uint v4359 = asuint(v4358);
                    uint v4360 = (v4359 << 16u);
                    uint v4361 = (v4360 >> 16u);
                    uint v4362 = (v4361 & v4331);
                    bool v4363 = (0u != v4362);
                    uint v4364 = (0xffffffffu + v4331);
                    uint v4365 = (v4361 & v4364);
                    uint v4366 = (v4359 >> 16u);
                    uint v4367 = countbits(v4365);
                    uint v4368 = (v4366 + v4367);
                    uint v4369 = (v4368 + 1u);
                    uint v4370 = (v4369 | v4329);
                    v4371 = (v4363 ? v4370 : v4329);
                    v4374 = v4371;
                } else {
                    // blk 4372 @300
                    v4374 = v4323;
                }
                // blk 4373 @301
                uint v4375 = (4095u & v4374);
                uint v4376 = (v3750 + v4375);
                uint v4377 = (v4376 * 48u);
                uint v4378 = (v95 + 160u);
                uint v4379 = (v4378 >> 5u);
                uint v4380 = (v4379 << 2u);
                uint v4381 = min(v4380, 0x7fffffc0u);
                float4 v4382 = float4(asfloat(__res_252.Load(v4381)), 0.0f, 0.0f, 0.0f);
                float v4383 = v4382.x;
                uint v4384 = asuint(v4383);
                uint v4385 = (v4384 >> 31u);
                bool v4386 = (v4385 != 0u);
                v4387 = (v4386 ? 1u : v4384);
                uint v4388 = (v4384 << 4u);
                uint v4389 = min(v4384, HEAP_VIEW_SLOT);
                uint v4390 = (v4389 << 2u);
                uint v4391 = min(v4390, 0x7fffffc0u);
                float4 v4392 = float4(asfloat(__res_253.Load(v4391)), 0.0f, 0.0f, 0.0f);
                float v4393 = v4392.x;
                uint v4394 = asuint(v4393);
                v4395 = (v4386 ? v4388 : v4394);
                uint v4396 = (v4377 + v4395);
                bool v4397 = (v4396 < v4395);
                uint v4398 = (v4397 ? v4377 : v4396);
                uint v4401 = min(v4398, 0x7fffffc0u);
                ByteAddressBuffer _h205 = ResourceDescriptorHeap[v4387];
                float4 v4402 = asfloat(_h205.Load4(v4401));
                float v4403 = v4402.x;
                float v4404 = v4402.y;
                float v4405 = v4402.z;
                float v4406 = v4402.w;
                uint v4407 = (v4377 + 16u);
                uint v4408 = (v4407 + v4395);
                bool v4409 = (v4408 < v4395);
                uint v4410 = (v4409 ? v4407 : v4408);
                uint v4411 = min(v4410, 0x7fffffc0u);
                ByteAddressBuffer _h206 = ResourceDescriptorHeap[v4387];
                float4 v4412 = asfloat(_h206.Load4(v4411));
                float v4413 = v4412.x;
                float v4414 = v4412.y;
                float v4415 = v4412.z;
                float v4416 = v4412.w;
                uint v4417 = (v4377 + 32u);
                uint v4418 = (v4417 + v4395);
                bool v4419 = (v4418 < v4395);
                uint v4420 = (v4419 ? v4417 : v4418);
                uint v4421 = min(v4420, 0x7fffffc0u);
                ByteAddressBuffer _h207 = ResourceDescriptorHeap[v4387];
                float4 v4422 = asfloat(_h207.Load4(v4421));
                float v4423 = v4422.x;
                float v4424 = v4422.y;
                float v4425 = v4422.z;
                float v4426 = v4422.w;
                v4427 = asfloat(v4173);
                float v4428 = (v4403 * v4427);
                bool v4429 = (v4403 == 0.0f);
                v4430 = (v4427 == 0.0f);
                uint v4431 = (v4429 || v4430);
                float v4432 = (v4431 ? 0.0f : v4428);
                float v4433 = (v4413 * v4427);
                bool v4434 = (v4413 == 0.0f);
                uint v4435 = (v4434 || v4430);
                float v4436 = (v4435 ? 0.0f : v4433);
                bool v4437 = (0.0f < v4403);
                bool v4438 = (0.0f > v4403);
                v4439 = (v4437 || v4438);
                bool v4440 = (0.0f < v4404);
                bool v4441 = (0.0f > v4404);
                v4442 = (v4440 || v4441);
                bool v4443 = (0.0f < v4405);
                bool v4444 = (0.0f > v4405);
                v4445 = (v4443 || v4444);
                v4446 = asfloat(v4174);
                float v4447 = mad(v4404, v4446, v4432);
                float v4448 = mad(v4414, v4446, v4436);
                float v4449 = (v4423 * v4427);
                bool v4450 = (v4423 == 0.0f);
                uint v4451 = (v4450 || v4430);
                float v4452 = (v4451 ? 0.0f : v4449);
                bool v4453 = (0.0f < v4406);
                bool v4454 = (0.0f > v4406);
                v4455 = (v4453 || v4454);
                v4456 = asfloat(v4175);
                float v4457 = mad(v4405, v4456, v4447);
                float v4458 = mad(v4415, v4456, v4448);
                float v4459 = mad(v4424, v4446, v4452);
                uint v4460 = (v4010 * v3759);
                v4461 = (v4457 + v4406);
                v4462 = (v4458 + v4416);
                float v4463 = mad(v4425, v4456, v4459);
                v4464 = (v3755 + v4460);
                v4465 = (v4463 + v4426);
                if (!(v4013)) {
                    // blk 4466 @302
                    v4467 = (v4014 >> 5u);
                    uint v4468 = min(v4467, HEAP_VIEW_SLOT);
                    uint v4469 = (v4468 << 2u);
                    uint v4470 = min(v4469, 0x7fffffc0u);
                    float4 v4471 = float4(asfloat(__res_255.Load(v4470)), 0.0f, 0.0f, 0.0f);
                    float v4472 = v4471.x;
                    uint v4473 = asuint(v4472);
                    v4474 = (v4473 & 0x3fffffffu);
                    float4 v4475 = float4(asfloat(__res_253.Load(v4470)), 0.0f, 0.0f, 0.0f);
                    float v4476 = v4475.x;
                    v4477 = asuint(v4476);
                    uint v4478 = (v4464 + v4477);
                    bool v4479 = (v4478 < v4477);
                    uint v4480 = (v4479 ? v4464 : v4478);
                    uint v4483 = min(v4480, 0x7fffffc0u);
                    ByteAddressBuffer _h208 = ResourceDescriptorHeap[v4467];
                    float4 v4484 = float4(asfloat(_h208.Load2(v4483)), 0.0f, 0.0f);
                    float v4485 = v4484.x;
                    v4486 = asuint(v4485);
                    float v4487 = v4484.y;
                    v4488 = asuint(v4487);
                    v4489 = (v4474 != 0u);
                    if (v4489) {
                        // blk 4490 @303
                        uint v4491 = (96u + v4477);
                        bool v4492 = (v4491 < v4477);
                        uint v4493 = (v4492 ? 96u : v4491);
                        uint v4494 = min(v4493, 0x7fffffc0u);
                        ByteAddressBuffer _h209 = ResourceDescriptorHeap[v4467];
                        float4 v4495 = float4(asfloat(_h209.Load(v4494)), 0.0f, 0.0f, 0.0f);
                        float v4496 = v4495.x;
                        v4497 = asuint(v4496);
                        uint v4498 = (100u + v4477);
                        bool v4499 = (v4498 < v4477);
                        uint v4500 = (v4499 ? 100u : v4498);
                        uint v4501 = min(v4500, 0x7fffffc0u);
                        ByteAddressBuffer _h210 = ResourceDescriptorHeap[v4467];
                        float4 v4502 = float4(asfloat(_h210.Load(v4501)), 0.0f, 0.0f, 0.0f);
                        float v4503 = v4502.x;
                        v4504 = asuint(v4503);
                        uint v4505 = (104u + v4477);
                        bool v4506 = (v4505 < v4477);
                        uint v4507 = (v4506 ? 104u : v4505);
                        uint v4508 = min(v4507, 0x7fffffc0u);
                        ByteAddressBuffer _h211 = ResourceDescriptorHeap[v4467];
                        float4 v4509 = float4(asfloat(_h211.Load(v4508)), 0.0f, 0.0f, 0.0f);
                        float v4510 = v4509.x;
                        v4511 = asuint(v4510);
                        uint v4512 = (108u + v4477);
                        bool v4513 = (v4512 < v4477);
                        uint v4514 = (v4513 ? 108u : v4512);
                        uint v4515 = min(v4514, 0x7fffffc0u);
                        ByteAddressBuffer _h212 = ResourceDescriptorHeap[v4467];
                        float4 v4516 = float4(asfloat(_h212.Load(v4515)), 0.0f, 0.0f, 0.0f);
                        float v4517 = v4516.x;
                        v4518 = asuint(v4517);
                        v4520 = v4497;
                        v4521 = v4504;
                        v4522 = v4511;
                        v4523 = v4518;
                    } else {
                        v4520 = 0u;
                        v4521 = 0u;
                        v4522 = 0u;
                        v4523 = 0u;
                    }
                    // blk 4519 @304
                    v4524 = (v4474 == 0u);
                    if (v4524) {
                        // blk 4525 @305
                        ConstantBuffer<CB64K> _h213 = ResourceDescriptorHeap[v4467];
                        uint4 v4527 = _h213.v[6u];
                        v4528 = v4527.x;
                        v4529 = v4527.y;
                        v4530 = v4527.z;
                        v4531 = v4527.w;
                        v4533 = v4528;
                        v4534 = v4529;
                        v4535 = v4530;
                        v4536 = v4531;
                    } else {
                        v4533 = v4520;
                        v4534 = v4521;
                        v4535 = v4522;
                        v4536 = v4523;
                    }
                    // blk 4532 @306
                    if (v4489) {
                        // blk 4537 @307
                        uint v4538 = (112u + v4477);
                        bool v4539 = (v4538 < v4477);
                        uint v4540 = (v4539 ? 112u : v4538);
                        uint v4541 = min(v4540, 0x7fffffc0u);
                        ByteAddressBuffer _h214 = ResourceDescriptorHeap[v4467];
                        float4 v4542 = float4(asfloat(_h214.Load(v4541)), 0.0f, 0.0f, 0.0f);
                        float v4543 = v4542.x;
                        v4544 = asuint(v4543);
                        uint v4545 = (116u + v4477);
                        bool v4546 = (v4545 < v4477);
                        uint v4547 = (v4546 ? 116u : v4545);
                        uint v4548 = min(v4547, 0x7fffffc0u);
                        ByteAddressBuffer _h215 = ResourceDescriptorHeap[v4467];
                        float4 v4549 = float4(asfloat(_h215.Load(v4548)), 0.0f, 0.0f, 0.0f);
                        float v4550 = v4549.x;
                        v4551 = asuint(v4550);
                        uint v4552 = (120u + v4477);
                        bool v4553 = (v4552 < v4477);
                        uint v4554 = (v4553 ? 120u : v4552);
                        uint v4555 = min(v4554, 0x7fffffc0u);
                        ByteAddressBuffer _h216 = ResourceDescriptorHeap[v4467];
                        float4 v4556 = float4(asfloat(_h216.Load(v4555)), 0.0f, 0.0f, 0.0f);
                        float v4557 = v4556.x;
                        v4558 = asuint(v4557);
                        v4560 = v4544;
                        v4561 = v4551;
                        v4562 = v4558;
                    } else {
                        v4560 = 0u;
                        v4561 = 0u;
                        v4562 = 0u;
                    }
                    // blk 4559 @308
                    if (v4524) {
                        // blk 4563 @309
                        ConstantBuffer<CB64K> _h217 = ResourceDescriptorHeap[v4467];
                        uint4 v4565 = _h217.v[7u];
                        v4566 = v4565.x;
                        v4567 = v4565.y;
                        v4568 = v4565.z;
                        v4570 = v4566;
                        v4571 = v4567;
                        v4572 = v4568;
                    } else {
                        v4570 = v4560;
                        v4571 = v4561;
                        v4572 = v4562;
                    }
                    do { // tgt @314
                        // blk 4569 @310
                        bool v4573 = (v4536 == 0u);
                        uint v4574 = (v4488 << 8u);
                        uint v4575 = (v4486 >> 8u);
                        uint v4576 = (v4486 & 255u);
                        uint v4577 = (v4574 & 0x00ffff00u);
                        uint v4578 = (v4576 | v4577);
                        float v4579 = (float)(v4575);
                        uint v4580 = (v4488 >> 16u);
                        float v4581 = (float)(v4580);
                        float v4582 = (float)(v4578);
                        float v4583 = asfloat(v4570);
                        float v4584 = asfloat(v4533);
                        float v4585 = mad(v4579, v4583, v4584);
                        v4586 = asuint(v4585);
                        float v4587 = asfloat(v4571);
                        float v4588 = asfloat(v4534);
                        float v4589 = mad(v4582, v4587, v4588);
                        v4590 = asuint(v4589);
                        float v4591 = asfloat(v4572);
                        float v4592 = asfloat(v4535);
                        float v4593 = mad(v4581, v4591, v4592);
                        v4594 = asuint(v4593);
                        if (!(v4573)) {
                            // blk 4595 @311
                            bool v4596 = (v4536 == 1u);
                            v4597 = (v4596 ? v4590 : v4586);
                            v4598 = (v4596 ? v4594 : v4590);
                            v4599 = (v4596 ? v4586 : v4594);
                            v4623 = v4597;
                            v4624 = v4598;
                            v4625 = v4599;
                            break;
                        }
                        // blk 4600 @312
                        v4623 = v4594;
                        v4624 = v4590;
                        v4625 = v4586;
                    } while (false); // end do @314
                } else {
                    // blk 4601 @313
                    uint v4602 = (v4014 >> 5u);
                    uint v4603 = min(v4602, HEAP_VIEW_SLOT);
                    uint v4604 = (v4603 << 2u);
                    uint v4605 = min(v4604, 0x7fffffc0u);
                    float4 v4606 = float4(asfloat(__res_253.Load(v4605)), 0.0f, 0.0f, 0.0f);
                    float v4607 = v4606.x;
                    uint v4608 = asuint(v4607);
                    uint v4609 = (v4464 + v4608);
                    bool v4610 = (v4609 < v4608);
                    uint v4611 = (v4610 ? v4464 : v4609);
                    uint v4614 = min(v4611, 0x7fffffc0u);
                    ByteAddressBuffer _h218 = ResourceDescriptorHeap[v4602];
                    float4 v4615 = float4(asfloat(_h218.Load3(v4614)), 0.0f);
                    float v4616 = v4615.x;
                    v4617 = asuint(v4616);
                    float v4618 = v4615.y;
                    v4619 = asuint(v4618);
                    float v4620 = v4615.z;
                    v4621 = asuint(v4620);
                    v4623 = v4617;
                    v4624 = v4619;
                    v4625 = v4621;
                }
                // blk 4622 @314
                if (!(v4177)) {
                    // blk 4626 @315
                    v4664 = 0u;
                    v4665 = 0u;
                    v4666 = 0u;
                } else {
                    // blk 4627 @316
                    v4628 = (v3834 >> 5u);
                    uint v4629 = min(v4628, HEAP_VIEW_SLOT);
                    uint v4630 = (v4629 << 2u);
                    v4631 = min(v4630, 0x7fffffc0u);
                    float4 v4632 = float4(asfloat(__res_255.Load(v4631)), 0.0f, 0.0f, 0.0f);
                    float v4633 = v4632.x;
                    uint v4634 = asuint(v4633);
                    v4635 = (v4634 & 0x3fffffffu);
                    bool v4636 = (v4635 != 0u);
                    if (v4636) {
                        // blk 4637 @317
                        float4 v4640 = float4(asfloat(__res_253.Load(v4631)), 0.0f, 0.0f, 0.0f);
                        float v4641 = v4640.x;
                        uint v4642 = asuint(v4641);
                        uint v4643 = min(v4642, 0x7fffffc0u);
                        ByteAddressBuffer _h219 = ResourceDescriptorHeap[v4628];
                        float4 v4644 = float4(asfloat(_h219.Load(v4643)), 0.0f, 0.0f, 0.0f);
                        float v4645 = v4644.x;
                        v4646 = asuint(v4645);
                        v4648 = v4646;
                    } else {
                        v4648 = 0u;
                    }
                    // blk 4647 @318
                    bool v4649 = (v4635 == 0u);
                    if (v4649) {
                        // blk 4650 @319
                        ConstantBuffer<CB64K> _h220 = ResourceDescriptorHeap[v4628];
                        uint4 v4653 = _h220.v[0u];
                        v4654 = v4653.x;
                        v4656 = v4654;
                    } else {
                        v4656 = v4648;
                    }
                    // blk 4655 @320
                    uint v4657 = (v4656 >> 30u);
                    v4658 = (v4657 & 1u);
                    uint v4659 = (v4656 >> 29u);
                    v4660 = (v4659 & 1u);
                    uint v4661 = (v4656 >> 17u);
                    v4662 = (v4661 & 4095u);
                    v4664 = v4658;
                    v4665 = v4660;
                    v4666 = v4662;
                }
                do { // tgt @344
                    do { // tgt @343
                        do { // tgt @342
                            do { // tgt @340
                                do { // tgt @323
                                    // blk 4663 @321
                                    v4667 = WaveReadLaneFirst(v4664);
                                    v4668 = WaveReadLaneFirst(v4665);
                                    v4669 = WaveReadLaneFirst(v4666);
                                    if (v4220) {
                                        break;
                                    }
                                    // blk 4670 @322
                                    v4775 = 0u;
                                    _tgt = 340u; break;
                                } while (false); // end do @323
                                if (_tgt == 323u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 4671 @323
                                bool v4672 = (v4667 == 0u);
                                if (!(v4672)) {
                                    // blk 4673 @324
                                    bool v4674 = (v4668 != 0u);
                                    if (!(v4674)) {
                                        // blk 4675 @325
                                        uint v4676 = (v4669 & 31u);
                                        bool v4677 = (v4669 != 0u);
                                        uint v4678 = (v4010 << v4676);
                                        uint v4679 = (v3764 + v4678);
                                        uint v4680 = (0xfffffffcu & v4679);
                                        uint v4681 = (v4679 << 3u);
                                        uint v4682 = (24u & v4681);
                                        uint v4683 = (v4014 >> 5u);
                                        uint v4684 = min(v4683, HEAP_VIEW_SLOT);
                                        uint v4685 = (v4684 << 2u);
                                        uint v4686 = min(v4685, 0x7fffffc0u);
                                        float4 v4687 = float4(asfloat(__res_253.Load(v4686)), 0.0f, 0.0f, 0.0f);
                                        float v4688 = v4687.x;
                                        uint v4689 = asuint(v4688);
                                        uint v4690 = (v4680 + v4689);
                                        bool v4691 = (v4690 < v4689);
                                        uint v4692 = (v4691 ? v4680 : v4690);
                                        uint v4695 = min(v4692, 0x7fffffc0u);
                                        ByteAddressBuffer _h221 = ResourceDescriptorHeap[v4683];
                                        float4 v4696 = float4(asfloat(_h221.Load(v4695)), 0.0f, 0.0f, 0.0f);
                                        float v4697 = v4696.x;
                                        uint v4698 = asuint(v4697);
                                        uint v4699 = (v4677 ? 65535u : 255u);
                                        uint v4700 = (v4698 >> v4682);
                                        v4701 = (v4699 & v4700);
                                        v4704 = v4701;
                                    } else {
                                        // blk 4702 @326
                                        v4704 = v4669;
                                    }
                                    // blk 4703 @327
                                    v4707 = v4704;
                                    v4708 = 0xffffffffu;
                                } else {
                                    // blk 4705 @328
                                    v4707 = 0u;
                                    v4708 = 0u;
                                }
                                do { // tgt @339
                                    // blk 4706 @329
                                    bool v4709 = (0xffffffffu == v4708);
                                    if (v4709) {
                                        break;
                                    }
                                    do { // tgt @332
                                        // blk 4710 @330
                                        uint v4711 = (v4010 * v3766);
                                        bool v4712 = (v3766 != 4u);
                                        v4713 = (v3764 + v4711);
                                        if (v4712) {
                                            break;
                                        }
                                        // blk 4714 @331
                                        uint v4715 = (v4014 >> 5u);
                                        uint v4716 = min(v4715, HEAP_VIEW_SLOT);
                                        uint v4717 = (v4716 << 2u);
                                        uint v4718 = min(v4717, 0x7fffffc0u);
                                        float4 v4719 = float4(asfloat(__res_253.Load(v4718)), 0.0f, 0.0f, 0.0f);
                                        float v4720 = v4719.x;
                                        uint v4721 = asuint(v4720);
                                        uint v4722 = (v4713 + v4721);
                                        bool v4723 = (v4722 < v4721);
                                        uint v4724 = (v4723 ? v4713 : v4722);
                                        uint v4727 = min(v4724, 0x7fffffc0u);
                                        ByteAddressBuffer _h222 = ResourceDescriptorHeap[v4715];
                                        float4 v4728 = float4(asfloat(_h222.Load(v4727)), 0.0f, 0.0f, 0.0f);
                                        float v4729 = v4728.x;
                                        uint v4730 = asuint(v4729);
                                        v4731 = (v4730 & 255u);
                                        v4775 = v4731;
                                        _tgt = 340u; break;
                                    } while (false); // end do @332
                                    if (_tgt == 332u) _tgt = 0u; else if (_tgt != 0u) break;
                                    do { // tgt @336
                                        // blk 4732 @332
                                        bool v4733 = (v3766 != 8u);
                                        if (v4733) {
                                            break;
                                        }
                                        do { // tgt @335
                                            // blk 4734 @333
                                            uint v4735 = (v4014 >> 5u);
                                            uint v4736 = min(v4735, HEAP_VIEW_SLOT);
                                            uint v4737 = (v4736 << 2u);
                                            uint v4738 = min(v4737, 0x7fffffc0u);
                                            float4 v4739 = float4(asfloat(__res_253.Load(v4738)), 0.0f, 0.0f, 0.0f);
                                            float v4740 = v4739.x;
                                            uint v4741 = asuint(v4740);
                                            uint v4742 = (v4713 + v4741);
                                            bool v4743 = (v4742 < v4741);
                                            uint v4744 = (v4743 ? v4713 : v4742);
                                            uint v4747 = min(v4744, 0x7fffffc0u);
                                            ByteAddressBuffer _h223 = ResourceDescriptorHeap[v4735];
                                            float4 v4748 = float4(asfloat(_h223.Load(v4747)), 0.0f, 0.0f, 0.0f);
                                            float v4749 = v4748.x;
                                            uint v4750 = asuint(v4749);
                                            v4751 = (65535u & v4750);
                                            if (v4324) {
                                                break;
                                            }
                                            // blk 4752 @334
                                            v4778 = v4751;
                                            _tgt = 342u; break;
                                        } while (false); // end do @335
                                        if (_tgt == 335u) _tgt = 0u; else if (_tgt != 0u) break;
                                        // blk 4753 @335
                                        v4827 = v4751;
                                        _tgt = 344u; break;
                                    } while (false); // end do @336
                                    if (_tgt == 336u) _tgt = 0u; else if (_tgt != 0u) break;
                                    do { // tgt @338
                                        // blk 4754 @336
                                        uint v4755 = (v4014 >> 5u);
                                        uint v4756 = min(v4755, HEAP_VIEW_SLOT);
                                        uint v4757 = (v4756 << 2u);
                                        uint v4758 = min(v4757, 0x7fffffc0u);
                                        float4 v4759 = float4(asfloat(__res_253.Load(v4758)), 0.0f, 0.0f, 0.0f);
                                        float v4760 = v4759.x;
                                        uint v4761 = asuint(v4760);
                                        uint v4762 = (v4713 + v4761);
                                        bool v4763 = (v4762 < v4761);
                                        uint v4764 = (v4763 ? v4713 : v4762);
                                        uint v4767 = min(v4764, 0x7fffffc0u);
                                        ByteAddressBuffer _h224 = ResourceDescriptorHeap[v4755];
                                        float4 v4768 = float4(asfloat(_h224.Load(v4767)), 0.0f, 0.0f, 0.0f);
                                        float v4769 = v4768.x;
                                        v4770 = asuint(v4769);
                                        if (v4324) {
                                            break;
                                        }
                                        // blk 4771 @337
                                        v4778 = v4770;
                                        _tgt = 342u; break;
                                    } while (false); // end do @338
                                    if (_tgt == 338u) _tgt = 0u; else if (_tgt != 0u) break;
                                    // blk 4772 @338
                                    v4827 = v4770;
                                    _tgt = 344u; break;
                                } while (false); // end do @339
                                if (_tgt == 339u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 4773 @339
                                v4775 = v4707;
                            } while (false); // end do @340
                            if (_tgt == 340u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 4774 @340
                            if (v4324) {
                                _tgt = 343u; break;
                            }
                            // blk 4776 @341
                            v4778 = v4775;
                        } while (false); // end do @342
                        if (_tgt == 342u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 4777 @342
                        uint v4779 = (v3751 + v4778);
                        uint v4780 = (v4779 >> 2u);
                        uint v4781 = (15u & v4779);
                        uint v4782 = (0xfffff000u & v4779);
                        uint v4783 = (1020u & v4780);
                        uint v4784 = (1u << v4781);
                        uint v4785 = (v3763 + v4783);
                        uint v4786 = (v95 + 2752u);
                        uint v4787 = (v4786 >> 5u);
                        uint v4788 = (v4787 << 2u);
                        uint v4789 = min(v4788, 0x7fffffc0u);
                        float4 v4790 = float4(asfloat(__res_252.Load(v4789)), 0.0f, 0.0f, 0.0f);
                        float v4791 = v4790.x;
                        uint v4792 = asuint(v4791);
                        uint v4793 = (v4792 >> 31u);
                        bool v4794 = (v4793 != 0u);
                        uint v4795 = (v4794 ? 1u : v4792);
                        uint v4796 = (v4792 << 4u);
                        uint v4797 = min(v4792, HEAP_VIEW_SLOT);
                        uint v4798 = (v4797 << 2u);
                        uint v4799 = min(v4798, 0x7fffffc0u);
                        float4 v4800 = float4(asfloat(__res_253.Load(v4799)), 0.0f, 0.0f, 0.0f);
                        float v4801 = v4800.x;
                        uint v4802 = asuint(v4801);
                        uint v4803 = (v4794 ? v4796 : v4802);
                        uint v4804 = (v4785 + v4803);
                        bool v4805 = (v4804 < v4803);
                        uint v4806 = (v4805 ? v4785 : v4804);
                        uint v4809 = min(v4806, 0x7fffffc0u);
                        ByteAddressBuffer _h225 = ResourceDescriptorHeap[v4795];
                        float4 v4810 = float4(asfloat(_h225.Load(v4809)), 0.0f, 0.0f, 0.0f);
                        float v4811 = v4810.x;
                        uint v4812 = asuint(v4811);
                        uint v4813 = (v4812 << 16u);
                        uint v4814 = (v4813 >> 16u);
                        uint v4815 = (v4814 & v4784);
                        bool v4816 = (0u != v4815);
                        uint v4817 = (0xffffffffu + v4784);
                        uint v4818 = (v4814 & v4817);
                        uint v4819 = (v4812 >> 16u);
                        uint v4820 = countbits(v4818);
                        uint v4821 = (v4819 + v4820);
                        uint v4822 = (v4821 + 1u);
                        uint v4823 = (v4822 | v4782);
                        v4824 = (v4816 ? v4823 : v4782);
                        v4827 = v4824;
                        _tgt = 344u; break;
                    } while (false); // end do @343
                    if (_tgt == 343u) _tgt = 0u; else if (_tgt != 0u) break;
                    // blk 4825 @343
                    v4827 = v4775;
                } while (false); // end do @344
                if (_tgt != 0u) { if (_tgt == 100002u) { _tgt = 0u; continue; } if (_tgt == 344u) _tgt = 0u; else break; }
                // blk 4826 @344
                uint v4828 = (4095u & v4827);
                uint v4829 = (v4008 * v3759);
                uint v4830 = (v3750 + v4828);
                v4831 = (v3755 + v4829);
                uint v4832 = (v4830 * 48u);
                uint v4833 = (v4832 + v4395);
                bool v4834 = (v4833 < v4395);
                uint v4835 = (v4834 ? v4832 : v4833);
                uint v4836 = min(v4835, 0x7fffffc0u);
                ByteAddressBuffer _h226 = ResourceDescriptorHeap[v4387];
                float4 v4837 = asfloat(_h226.Load4(v4836));
                float v4838 = v4837.x;
                float v4839 = v4837.y;
                float v4840 = v4837.z;
                float v4841 = v4837.w;
                uint v4842 = (v4832 + 16u);
                uint v4843 = (v4842 + v4395);
                bool v4844 = (v4843 < v4395);
                uint v4845 = (v4844 ? v4842 : v4843);
                uint v4846 = min(v4845, 0x7fffffc0u);
                ByteAddressBuffer _h227 = ResourceDescriptorHeap[v4387];
                float4 v4847 = asfloat(_h227.Load4(v4846));
                float v4848 = v4847.x;
                float v4849 = v4847.y;
                float v4850 = v4847.z;
                float v4851 = v4847.w;
                uint v4852 = (v4832 + 32u);
                uint v4853 = (v4852 + v4395);
                bool v4854 = (v4853 < v4395);
                uint v4855 = (v4854 ? v4852 : v4853);
                uint v4856 = min(v4855, 0x7fffffc0u);
                ByteAddressBuffer _h228 = ResourceDescriptorHeap[v4387];
                float4 v4857 = asfloat(_h228.Load4(v4856));
                float v4858 = v4857.x;
                float v4859 = v4857.y;
                float v4860 = v4857.z;
                float v4861 = v4857.w;
                v4862 = asfloat(v4623);
                float v4863 = (v4838 * v4862);
                bool v4864 = (v4838 == 0.0f);
                bool v4865 = (v4862 == 0.0f);
                uint v4866 = (v4864 || v4865);
                float v4867 = (v4866 ? 0.0f : v4863);
                bool v4868 = (0.0f < v4838);
                bool v4869 = (0.0f > v4838);
                v4870 = (v4868 || v4869);
                bool v4871 = (0.0f < v4839);
                bool v4872 = (0.0f > v4839);
                v4873 = (v4871 || v4872);
                bool v4874 = (0.0f < v4840);
                bool v4875 = (0.0f > v4840);
                v4876 = (v4874 || v4875);
                bool v4877 = (0.0f < v4841);
                bool v4878 = (0.0f > v4841);
                v4879 = (v4877 || v4878);
                v4880 = asfloat(v4624);
                float v4881 = mad(v4839, v4880, v4867);
                v4882 = asfloat(v4625);
                float v4883 = mad(v4840, v4882, v4881);
                v4884 = (v4883 + v4841);
                float v4885 = (v4848 * v4862);
                bool v4886 = (v4848 == 0.0f);
                uint v4887 = (v4886 || v4865);
                float v4888 = (v4887 ? 0.0f : v4885);
                float v4889 = mad(v4849, v4880, v4888);
                float v4890 = mad(v4850, v4882, v4889);
                v4891 = (v4890 + v4851);
                float v4892 = (v4858 * v4862);
                bool v4893 = (v4858 == 0.0f);
                uint v4894 = (v4893 || v4865);
                float v4895 = (v4894 ? 0.0f : v4892);
                float v4896 = mad(v4859, v4880, v4895);
                float v4897 = mad(v4860, v4882, v4896);
                v4898 = (v4897 + v4861);
                if (!(v4013)) {
                    // blk 4899 @345
                    v4900 = (v4014 >> 5u);
                    uint v4901 = min(v4900, HEAP_VIEW_SLOT);
                    uint v4902 = (v4901 << 2u);
                    uint v4903 = min(v4902, 0x7fffffc0u);
                    float4 v4904 = float4(asfloat(__res_255.Load(v4903)), 0.0f, 0.0f, 0.0f);
                    float v4905 = v4904.x;
                    uint v4906 = asuint(v4905);
                    v4907 = (v4906 & 0x3fffffffu);
                    float4 v4908 = float4(asfloat(__res_253.Load(v4903)), 0.0f, 0.0f, 0.0f);
                    float v4909 = v4908.x;
                    v4910 = asuint(v4909);
                    uint v4911 = (v4831 + v4910);
                    bool v4912 = (v4911 < v4910);
                    uint v4913 = (v4912 ? v4831 : v4911);
                    uint v4916 = min(v4913, 0x7fffffc0u);
                    ByteAddressBuffer _h229 = ResourceDescriptorHeap[v4900];
                    float4 v4917 = float4(asfloat(_h229.Load2(v4916)), 0.0f, 0.0f);
                    float v4918 = v4917.x;
                    v4919 = asuint(v4918);
                    float v4920 = v4917.y;
                    v4921 = asuint(v4920);
                    v4922 = (v4907 != 0u);
                    if (v4922) {
                        // blk 4923 @346
                        uint v4924 = (96u + v4910);
                        bool v4925 = (v4924 < v4910);
                        uint v4926 = (v4925 ? 96u : v4924);
                        uint v4927 = min(v4926, 0x7fffffc0u);
                        ByteAddressBuffer _h230 = ResourceDescriptorHeap[v4900];
                        float4 v4928 = float4(asfloat(_h230.Load(v4927)), 0.0f, 0.0f, 0.0f);
                        float v4929 = v4928.x;
                        v4930 = asuint(v4929);
                        uint v4931 = (100u + v4910);
                        bool v4932 = (v4931 < v4910);
                        uint v4933 = (v4932 ? 100u : v4931);
                        uint v4934 = min(v4933, 0x7fffffc0u);
                        ByteAddressBuffer _h231 = ResourceDescriptorHeap[v4900];
                        float4 v4935 = float4(asfloat(_h231.Load(v4934)), 0.0f, 0.0f, 0.0f);
                        float v4936 = v4935.x;
                        v4937 = asuint(v4936);
                        uint v4938 = (104u + v4910);
                        bool v4939 = (v4938 < v4910);
                        uint v4940 = (v4939 ? 104u : v4938);
                        uint v4941 = min(v4940, 0x7fffffc0u);
                        ByteAddressBuffer _h232 = ResourceDescriptorHeap[v4900];
                        float4 v4942 = float4(asfloat(_h232.Load(v4941)), 0.0f, 0.0f, 0.0f);
                        float v4943 = v4942.x;
                        v4944 = asuint(v4943);
                        uint v4945 = (108u + v4910);
                        bool v4946 = (v4945 < v4910);
                        uint v4947 = (v4946 ? 108u : v4945);
                        uint v4948 = min(v4947, 0x7fffffc0u);
                        ByteAddressBuffer _h233 = ResourceDescriptorHeap[v4900];
                        float4 v4949 = float4(asfloat(_h233.Load(v4948)), 0.0f, 0.0f, 0.0f);
                        float v4950 = v4949.x;
                        v4951 = asuint(v4950);
                        v4953 = v4930;
                        v4954 = v4937;
                        v4955 = v4944;
                        v4956 = v4951;
                    } else {
                        v4953 = 0u;
                        v4954 = 0u;
                        v4955 = 0u;
                        v4956 = 0u;
                    }
                    // blk 4952 @347
                    v4957 = (v4907 == 0u);
                    if (v4957) {
                        // blk 4958 @348
                        ConstantBuffer<CB64K> _h234 = ResourceDescriptorHeap[v4900];
                        uint4 v4960 = _h234.v[6u];
                        v4961 = v4960.x;
                        v4962 = v4960.y;
                        v4963 = v4960.z;
                        v4964 = v4960.w;
                        v4966 = v4961;
                        v4967 = v4962;
                        v4968 = v4963;
                        v4969 = v4964;
                    } else {
                        v4966 = v4953;
                        v4967 = v4954;
                        v4968 = v4955;
                        v4969 = v4956;
                    }
                    // blk 4965 @349
                    if (v4922) {
                        // blk 4970 @350
                        uint v4971 = (112u + v4910);
                        bool v4972 = (v4971 < v4910);
                        uint v4973 = (v4972 ? 112u : v4971);
                        uint v4974 = min(v4973, 0x7fffffc0u);
                        ByteAddressBuffer _h235 = ResourceDescriptorHeap[v4900];
                        float4 v4975 = float4(asfloat(_h235.Load(v4974)), 0.0f, 0.0f, 0.0f);
                        float v4976 = v4975.x;
                        v4977 = asuint(v4976);
                        uint v4978 = (116u + v4910);
                        bool v4979 = (v4978 < v4910);
                        uint v4980 = (v4979 ? 116u : v4978);
                        uint v4981 = min(v4980, 0x7fffffc0u);
                        ByteAddressBuffer _h236 = ResourceDescriptorHeap[v4900];
                        float4 v4982 = float4(asfloat(_h236.Load(v4981)), 0.0f, 0.0f, 0.0f);
                        float v4983 = v4982.x;
                        v4984 = asuint(v4983);
                        uint v4985 = (120u + v4910);
                        bool v4986 = (v4985 < v4910);
                        uint v4987 = (v4986 ? 120u : v4985);
                        uint v4988 = min(v4987, 0x7fffffc0u);
                        ByteAddressBuffer _h237 = ResourceDescriptorHeap[v4900];
                        float4 v4989 = float4(asfloat(_h237.Load(v4988)), 0.0f, 0.0f, 0.0f);
                        float v4990 = v4989.x;
                        v4991 = asuint(v4990);
                        v4993 = v4977;
                        v4994 = v4984;
                        v4995 = v4991;
                    } else {
                        v4993 = 0u;
                        v4994 = 0u;
                        v4995 = 0u;
                    }
                    // blk 4992 @351
                    if (v4957) {
                        // blk 4996 @352
                        ConstantBuffer<CB64K> _h238 = ResourceDescriptorHeap[v4900];
                        uint4 v4998 = _h238.v[7u];
                        v4999 = v4998.x;
                        v5000 = v4998.y;
                        v5001 = v4998.z;
                        v5003 = v4999;
                        v5004 = v5000;
                        v5005 = v5001;
                    } else {
                        v5003 = v4993;
                        v5004 = v4994;
                        v5005 = v4995;
                    }
                    do { // tgt @357
                        // blk 5002 @353
                        bool v5006 = (v4969 == 0u);
                        uint v5007 = (v4921 << 8u);
                        uint v5008 = (v4919 >> 8u);
                        uint v5009 = (v4919 & 255u);
                        uint v5010 = (v5007 & 0x00ffff00u);
                        uint v5011 = (v5009 | v5010);
                        float v5012 = (float)(v5008);
                        uint v5013 = (v4921 >> 16u);
                        float v5014 = (float)(v5013);
                        float v5015 = (float)(v5011);
                        float v5016 = asfloat(v5003);
                        float v5017 = asfloat(v4966);
                        float v5018 = mad(v5012, v5016, v5017);
                        v5019 = asuint(v5018);
                        float v5020 = asfloat(v5005);
                        float v5021 = asfloat(v4968);
                        float v5022 = mad(v5014, v5020, v5021);
                        v5023 = asuint(v5022);
                        float v5024 = asfloat(v5004);
                        float v5025 = asfloat(v4967);
                        float v5026 = mad(v5015, v5024, v5025);
                        v5027 = asuint(v5026);
                        if (!(v5006)) {
                            // blk 5028 @354
                            bool v5029 = (v4969 == 1u);
                            v5030 = (v5029 ? v5027 : v5019);
                            v5031 = (v5029 ? v5023 : v5027);
                            v5032 = (v5029 ? v5019 : v5023);
                            v5056 = v5030;
                            v5057 = v5031;
                            v5058 = v5032;
                            break;
                        }
                        // blk 5033 @355
                        v5056 = v5023;
                        v5057 = v5027;
                        v5058 = v5019;
                    } while (false); // end do @357
                } else {
                    // blk 5034 @356
                    uint v5035 = (v4014 >> 5u);
                    uint v5036 = min(v5035, HEAP_VIEW_SLOT);
                    uint v5037 = (v5036 << 2u);
                    uint v5038 = min(v5037, 0x7fffffc0u);
                    float4 v5039 = float4(asfloat(__res_253.Load(v5038)), 0.0f, 0.0f, 0.0f);
                    float v5040 = v5039.x;
                    uint v5041 = asuint(v5040);
                    uint v5042 = (v4831 + v5041);
                    bool v5043 = (v5042 < v5041);
                    uint v5044 = (v5043 ? v4831 : v5042);
                    uint v5047 = min(v5044, 0x7fffffc0u);
                    ByteAddressBuffer _h239 = ResourceDescriptorHeap[v5035];
                    float4 v5048 = float4(asfloat(_h239.Load3(v5047)), 0.0f);
                    float v5049 = v5048.x;
                    v5050 = asuint(v5049);
                    float v5051 = v5048.y;
                    v5052 = asuint(v5051);
                    float v5053 = v5048.z;
                    v5054 = asuint(v5053);
                    v5056 = v5050;
                    v5057 = v5052;
                    v5058 = v5054;
                }
                // blk 5055 @357
                if (!(v4177)) {
                    // blk 5059 @358
                    v5097 = 0u;
                    v5098 = 0u;
                    v5099 = 0u;
                } else {
                    // blk 5060 @359
                    v5061 = (v3834 >> 5u);
                    uint v5062 = min(v5061, HEAP_VIEW_SLOT);
                    uint v5063 = (v5062 << 2u);
                    v5064 = min(v5063, 0x7fffffc0u);
                    float4 v5065 = float4(asfloat(__res_255.Load(v5064)), 0.0f, 0.0f, 0.0f);
                    float v5066 = v5065.x;
                    uint v5067 = asuint(v5066);
                    v5068 = (v5067 & 0x3fffffffu);
                    bool v5069 = (v5068 != 0u);
                    if (v5069) {
                        // blk 5070 @360
                        float4 v5073 = float4(asfloat(__res_253.Load(v5064)), 0.0f, 0.0f, 0.0f);
                        float v5074 = v5073.x;
                        uint v5075 = asuint(v5074);
                        uint v5076 = min(v5075, 0x7fffffc0u);
                        ByteAddressBuffer _h240 = ResourceDescriptorHeap[v5061];
                        float4 v5077 = float4(asfloat(_h240.Load(v5076)), 0.0f, 0.0f, 0.0f);
                        float v5078 = v5077.x;
                        v5079 = asuint(v5078);
                        v5081 = v5079;
                    } else {
                        v5081 = 0u;
                    }
                    // blk 5080 @361
                    bool v5082 = (v5068 == 0u);
                    if (v5082) {
                        // blk 5083 @362
                        ConstantBuffer<CB64K> _h241 = ResourceDescriptorHeap[v5061];
                        uint4 v5086 = _h241.v[0u];
                        v5087 = v5086.x;
                        v5089 = v5087;
                    } else {
                        v5089 = v5081;
                    }
                    // blk 5088 @363
                    uint v5090 = (v5089 >> 30u);
                    v5091 = (v5090 & 1u);
                    uint v5092 = (v5089 >> 29u);
                    v5093 = (v5092 & 1u);
                    uint v5094 = (v5089 >> 17u);
                    v5095 = (v5094 & 4095u);
                    v5097 = v5091;
                    v5098 = v5093;
                    v5099 = v5095;
                }
                do { // tgt @387
                    do { // tgt @386
                        do { // tgt @385
                            do { // tgt @383
                                do { // tgt @366
                                    // blk 5096 @364
                                    v5100 = WaveReadLaneFirst(v5099);
                                    v5101 = WaveReadLaneFirst(v5097);
                                    v5102 = WaveReadLaneFirst(v5098);
                                    if (v4220) {
                                        break;
                                    }
                                    // blk 5103 @365
                                    v5208 = 0u;
                                    _tgt = 383u; break;
                                } while (false); // end do @366
                                if (_tgt == 366u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 5104 @366
                                bool v5105 = (v5101 == 0u);
                                if (!(v5105)) {
                                    // blk 5106 @367
                                    bool v5107 = (v5102 != 0u);
                                    if (!(v5107)) {
                                        // blk 5108 @368
                                        uint v5109 = (v5100 & 31u);
                                        bool v5110 = (v5100 != 0u);
                                        uint v5111 = (v4008 << v5109);
                                        uint v5112 = (v3764 + v5111);
                                        uint v5113 = (0xfffffffcu & v5112);
                                        uint v5114 = (v5112 << 3u);
                                        uint v5115 = (24u & v5114);
                                        uint v5116 = (v4014 >> 5u);
                                        uint v5117 = min(v5116, HEAP_VIEW_SLOT);
                                        uint v5118 = (v5117 << 2u);
                                        uint v5119 = min(v5118, 0x7fffffc0u);
                                        float4 v5120 = float4(asfloat(__res_253.Load(v5119)), 0.0f, 0.0f, 0.0f);
                                        float v5121 = v5120.x;
                                        uint v5122 = asuint(v5121);
                                        uint v5123 = (v5113 + v5122);
                                        bool v5124 = (v5123 < v5122);
                                        uint v5125 = (v5124 ? v5113 : v5123);
                                        uint v5128 = min(v5125, 0x7fffffc0u);
                                        ByteAddressBuffer _h242 = ResourceDescriptorHeap[v5116];
                                        float4 v5129 = float4(asfloat(_h242.Load(v5128)), 0.0f, 0.0f, 0.0f);
                                        float v5130 = v5129.x;
                                        uint v5131 = asuint(v5130);
                                        uint v5132 = (v5110 ? 65535u : 255u);
                                        uint v5133 = (v5131 >> v5115);
                                        v5134 = (v5132 & v5133);
                                        v5137 = v5134;
                                    } else {
                                        // blk 5135 @369
                                        v5137 = v5100;
                                    }
                                    // blk 5136 @370
                                    v5140 = 0xffffffffu;
                                    v5141 = v5137;
                                } else {
                                    // blk 5138 @371
                                    v5140 = 0u;
                                    v5141 = 0u;
                                }
                                do { // tgt @382
                                    // blk 5139 @372
                                    bool v5142 = (0xffffffffu == v5140);
                                    if (v5142) {
                                        break;
                                    }
                                    do { // tgt @375
                                        // blk 5143 @373
                                        uint v5144 = (v4008 * v3766);
                                        bool v5145 = (v3766 != 4u);
                                        v5146 = (v3764 + v5144);
                                        if (v5145) {
                                            break;
                                        }
                                        // blk 5147 @374
                                        uint v5148 = (v4014 >> 5u);
                                        uint v5149 = min(v5148, HEAP_VIEW_SLOT);
                                        uint v5150 = (v5149 << 2u);
                                        uint v5151 = min(v5150, 0x7fffffc0u);
                                        float4 v5152 = float4(asfloat(__res_253.Load(v5151)), 0.0f, 0.0f, 0.0f);
                                        float v5153 = v5152.x;
                                        uint v5154 = asuint(v5153);
                                        uint v5155 = (v5146 + v5154);
                                        bool v5156 = (v5155 < v5154);
                                        uint v5157 = (v5156 ? v5146 : v5155);
                                        uint v5160 = min(v5157, 0x7fffffc0u);
                                        ByteAddressBuffer _h243 = ResourceDescriptorHeap[v5148];
                                        float4 v5161 = float4(asfloat(_h243.Load(v5160)), 0.0f, 0.0f, 0.0f);
                                        float v5162 = v5161.x;
                                        uint v5163 = asuint(v5162);
                                        v5164 = (v5163 & 255u);
                                        v5208 = v5164;
                                        _tgt = 383u; break;
                                    } while (false); // end do @375
                                    if (_tgt == 375u) _tgt = 0u; else if (_tgt != 0u) break;
                                    do { // tgt @379
                                        // blk 5165 @375
                                        bool v5166 = (v3766 != 8u);
                                        if (v5166) {
                                            break;
                                        }
                                        do { // tgt @378
                                            // blk 5167 @376
                                            uint v5168 = (v4014 >> 5u);
                                            uint v5169 = min(v5168, HEAP_VIEW_SLOT);
                                            uint v5170 = (v5169 << 2u);
                                            uint v5171 = min(v5170, 0x7fffffc0u);
                                            float4 v5172 = float4(asfloat(__res_253.Load(v5171)), 0.0f, 0.0f, 0.0f);
                                            float v5173 = v5172.x;
                                            uint v5174 = asuint(v5173);
                                            uint v5175 = (v5146 + v5174);
                                            bool v5176 = (v5175 < v5174);
                                            uint v5177 = (v5176 ? v5146 : v5175);
                                            uint v5180 = min(v5177, 0x7fffffc0u);
                                            ByteAddressBuffer _h244 = ResourceDescriptorHeap[v5168];
                                            float4 v5181 = float4(asfloat(_h244.Load(v5180)), 0.0f, 0.0f, 0.0f);
                                            float v5182 = v5181.x;
                                            uint v5183 = asuint(v5182);
                                            v5184 = (65535u & v5183);
                                            if (v4324) {
                                                break;
                                            }
                                            // blk 5185 @377
                                            v5211 = v5184;
                                            _tgt = 385u; break;
                                        } while (false); // end do @378
                                        if (_tgt == 378u) _tgt = 0u; else if (_tgt != 0u) break;
                                        // blk 5186 @378
                                        v5260 = v5184;
                                        _tgt = 387u; break;
                                    } while (false); // end do @379
                                    if (_tgt == 379u) _tgt = 0u; else if (_tgt != 0u) break;
                                    do { // tgt @381
                                        // blk 5187 @379
                                        uint v5188 = (v4014 >> 5u);
                                        uint v5189 = min(v5188, HEAP_VIEW_SLOT);
                                        uint v5190 = (v5189 << 2u);
                                        uint v5191 = min(v5190, 0x7fffffc0u);
                                        float4 v5192 = float4(asfloat(__res_253.Load(v5191)), 0.0f, 0.0f, 0.0f);
                                        float v5193 = v5192.x;
                                        uint v5194 = asuint(v5193);
                                        uint v5195 = (v5146 + v5194);
                                        bool v5196 = (v5195 < v5194);
                                        uint v5197 = (v5196 ? v5146 : v5195);
                                        uint v5200 = min(v5197, 0x7fffffc0u);
                                        ByteAddressBuffer _h245 = ResourceDescriptorHeap[v5188];
                                        float4 v5201 = float4(asfloat(_h245.Load(v5200)), 0.0f, 0.0f, 0.0f);
                                        float v5202 = v5201.x;
                                        v5203 = asuint(v5202);
                                        if (v4324) {
                                            break;
                                        }
                                        // blk 5204 @380
                                        v5211 = v5203;
                                        _tgt = 385u; break;
                                    } while (false); // end do @381
                                    if (_tgt == 381u) _tgt = 0u; else if (_tgt != 0u) break;
                                    // blk 5205 @381
                                    v5260 = v5203;
                                    _tgt = 387u; break;
                                } while (false); // end do @382
                                if (_tgt == 382u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 5206 @382
                                v5208 = v5141;
                            } while (false); // end do @383
                            if (_tgt == 383u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 5207 @383
                            if (v4324) {
                                _tgt = 386u; break;
                            }
                            // blk 5209 @384
                            v5211 = v5208;
                        } while (false); // end do @385
                        if (_tgt == 385u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 5210 @385
                        uint v5212 = (v3751 + v5211);
                        uint v5213 = (v5212 >> 2u);
                        uint v5214 = (15u & v5212);
                        uint v5215 = (0xfffff000u & v5212);
                        uint v5216 = (1020u & v5213);
                        uint v5217 = (1u << v5214);
                        uint v5218 = (v3763 + v5216);
                        uint v5219 = (v95 + 2752u);
                        uint v5220 = (v5219 >> 5u);
                        uint v5221 = (v5220 << 2u);
                        uint v5222 = min(v5221, 0x7fffffc0u);
                        float4 v5223 = float4(asfloat(__res_252.Load(v5222)), 0.0f, 0.0f, 0.0f);
                        float v5224 = v5223.x;
                        uint v5225 = asuint(v5224);
                        uint v5226 = (v5225 >> 31u);
                        bool v5227 = (v5226 != 0u);
                        uint v5228 = (v5227 ? 1u : v5225);
                        uint v5229 = (v5225 << 4u);
                        uint v5230 = min(v5225, HEAP_VIEW_SLOT);
                        uint v5231 = (v5230 << 2u);
                        uint v5232 = min(v5231, 0x7fffffc0u);
                        float4 v5233 = float4(asfloat(__res_253.Load(v5232)), 0.0f, 0.0f, 0.0f);
                        float v5234 = v5233.x;
                        uint v5235 = asuint(v5234);
                        uint v5236 = (v5227 ? v5229 : v5235);
                        uint v5237 = (v5218 + v5236);
                        bool v5238 = (v5237 < v5236);
                        uint v5239 = (v5238 ? v5218 : v5237);
                        uint v5242 = min(v5239, 0x7fffffc0u);
                        ByteAddressBuffer _h246 = ResourceDescriptorHeap[v5228];
                        float4 v5243 = float4(asfloat(_h246.Load(v5242)), 0.0f, 0.0f, 0.0f);
                        float v5244 = v5243.x;
                        uint v5245 = asuint(v5244);
                        uint v5246 = (v5245 << 16u);
                        uint v5247 = (v5246 >> 16u);
                        uint v5248 = (v5247 & v5217);
                        bool v5249 = (0u != v5248);
                        uint v5250 = (0xffffffffu + v5217);
                        uint v5251 = (v5247 & v5250);
                        uint v5252 = (v5245 >> 16u);
                        uint v5253 = countbits(v5251);
                        uint v5254 = (v5252 + v5253);
                        uint v5255 = (v5254 + 1u);
                        uint v5256 = (v5255 | v5215);
                        v5257 = (v5249 ? v5256 : v5215);
                        v5260 = v5257;
                        _tgt = 387u; break;
                    } while (false); // end do @386
                    if (_tgt == 386u) _tgt = 0u; else if (_tgt != 0u) break;
                    // blk 5258 @386
                    v5260 = v5208;
                } while (false); // end do @387
                if (_tgt != 0u) { if (_tgt == 100002u) { _tgt = 0u; continue; } if (_tgt == 387u) _tgt = 0u; else break; }
                // blk 5259 @387
                uint v5261 = (4095u & v5260);
                float v5262 = asfloat(v3832);
                float v5263 = (v4456 * v5262);
                bool v5264 = (v4456 == 0.0f);
                bool v5265 = (v5262 == 0.0f);
                uint v5266 = (v5264 || v5265);
                float v5267 = (v5266 ? 0.0f : v5263);
                float v5268 = (v4427 * v5262);
                uint v5269 = (v4430 || v5265);
                float v5270 = (v5269 ? 0.0f : v5268);
                float v5271 = (v4446 * v5262);
                bool v5272 = (v4446 == 0.0f);
                uint v5273 = (v5272 || v5265);
                float v5274 = (v5273 ? 0.0f : v5271);
                float v5275 = (v4461 * v5262);
                bool v5276 = (v4461 == 0.0f);
                uint v5277 = (v5276 || v5265);
                float v5278 = (v5277 ? 0.0f : v5275);
                uint v5279 = (v3750 + v5261);
                float v5280 = (v4462 * v5262);
                bool v5281 = (v4462 == 0.0f);
                uint v5282 = (v5281 || v5265);
                float v5283 = (v5282 ? 0.0f : v5280);
                float v5284 = (v4465 * v5262);
                bool v5285 = (v4465 == 0.0f);
                uint v5286 = (v5285 || v5265);
                float v5287 = (v5286 ? 0.0f : v5284);
                float v5288 = asfloat(v3833);
                float v5289 = mad(v4862, v5288, v5270);
                float v5290 = mad(v4880, v5288, v5274);
                float v5291 = mad(v4882, v5288, v5267);
                float v5292 = mad(v4884, v5288, v5278);
                float v5293 = mad(v4891, v5288, v5283);
                float v5294 = mad(v4898, v5288, v5287);
                float v5295 = (v4884 - v4461);
                float v5296 = (v4898 - v4465);
                float v5297 = (v4891 - v4462);
                uint v5298 = (v5279 * 48u);
                uint v5299 = (v5298 + 32u);
                uint v5300 = (v5299 + v4395);
                bool v5301 = (v5300 < v4395);
                uint v5302 = (v5301 ? v5299 : v5300);
                uint v5303 = min(v5302, 0x7fffffc0u);
                ByteAddressBuffer _h247 = ResourceDescriptorHeap[v4387];
                float4 v5304 = asfloat(_h247.Load4(v5303));
                float v5305 = v5304.x;
                float v5306 = v5304.y;
                float v5307 = v5304.z;
                float v5308 = v5304.w;
                uint v5309 = (v5298 + v4395);
                bool v5310 = (v5309 < v4395);
                uint v5311 = (v5310 ? v5298 : v5309);
                uint v5312 = min(v5311, 0x7fffffc0u);
                ByteAddressBuffer _h248 = ResourceDescriptorHeap[v4387];
                float4 v5313 = asfloat(_h248.Load4(v5312));
                float v5314 = v5313.x;
                float v5315 = v5313.y;
                float v5316 = v5313.z;
                float v5317 = v5313.w;
                uint v5318 = (v5298 + 16u);
                uint v5319 = (v5318 + v4395);
                bool v5320 = (v5319 < v4395);
                uint v5321 = (v5320 ? v5318 : v5319);
                uint v5322 = min(v5321, 0x7fffffc0u);
                ByteAddressBuffer _h249 = ResourceDescriptorHeap[v4387];
                float4 v5323 = asfloat(_h249.Load4(v5322));
                float v5324 = v5323.x;
                float v5325 = v5323.y;
                float v5326 = v5323.z;
                float v5327 = v5323.w;
                uint v5328 = (v3808 >> 4u);
                float v5329 = asfloat(v5056);
                float v5330 = asfloat(v3836);
                float v5331 = mad(v5329, v5330, v5289);
                uint v5332 = asuint(v5331);
                uint v5333 = (1u & v5328);
                float v5334 = asfloat(v5057);
                float v5335 = mad(v5334, v5330, v5290);
                uint v5336 = asuint(v5335);
                float v5337 = asfloat(v5058);
                float v5338 = mad(v5337, v5330, v5291);
                uint v5339 = asuint(v5338);
                float v5340 = (v5305 * v5329);
                bool v5341 = (v5305 == 0.0f);
                bool v5342 = (v5329 == 0.0f);
                uint v5343 = (v5341 || v5342);
                float v5344 = (v5343 ? 0.0f : v5340);
                float v5345 = (v5314 * v5329);
                bool v5346 = (v5314 == 0.0f);
                uint v5347 = (v5346 || v5342);
                float v5348 = (v5347 ? 0.0f : v5345);
                float v5349 = (v5324 * v5329);
                bool v5350 = (v5324 == 0.0f);
                uint v5351 = (v5350 || v5342);
                float v5352 = (v5351 ? 0.0f : v5349);
                bool v5353 = (0.0f < v5314);
                bool v5354 = (0.0f > v5314);
                v5355 = (v5353 || v5354);
                bool v5356 = (0.0f < v5315);
                bool v5357 = (0.0f > v5315);
                v5358 = (v5356 || v5357);
                float v5359 = mad(v5306, v5334, v5344);
                float v5360 = mad(v5315, v5334, v5348);
                float v5361 = mad(v5325, v5334, v5352);
                bool v5362 = (0.0f < v5316);
                bool v5363 = (0.0f > v5316);
                v5364 = (v5362 || v5363);
                float v5365 = mad(v5307, v5337, v5359);
                float v5366 = mad(v5316, v5337, v5360);
                float v5367 = mad(v5326, v5337, v5361);
                bool v5368 = (0.0f < v5317);
                bool v5369 = (0.0f > v5317);
                v5370 = (v5368 || v5369);
                float v5371 = (v5365 + v5308);
                float v5372 = (v5366 + v5317);
                float v5373 = (v5367 + v5327);
                float v5374 = (v5371 - v4465);
                float v5375 = (v5372 - v4461);
                float v5376 = (v5373 - v4462);
                bool v5377 = (v5333 == 1u);
                float v5378 = (v5374 * v5295);
                bool v5379 = (v5374 == 0.0f);
                bool v5380 = (v5295 == 0.0f);
                uint v5381 = (v5379 || v5380);
                float v5382 = (v5381 ? 0.0f : v5378);
                float v5383 = (v5375 * v5297);
                bool v5384 = (v5375 == 0.0f);
                bool v5385 = (v5297 == 0.0f);
                uint v5386 = (v5384 || v5385);
                float v5387 = (v5386 ? 0.0f : v5383);
                float v5388 = (v5376 * v5296);
                bool v5389 = (v5376 == 0.0f);
                bool v5390 = (v5296 == 0.0f);
                uint v5391 = (v5389 || v5390);
                float v5392 = (v5391 ? 0.0f : v5388);
                bool v5393 = (v3648 == 0xffffffffu);
                float v5394 = (-v5382);
                float v5395 = mad(v5375, v5296, v5394);
                v5396 = mad(v5372, v5330, v5292);
                uint v5397 = asuint(v5396);
                float v5398 = (-v5392);
                float v5399 = mad(v5374, v5297, v5398);
                float v5400 = (-v5387);
                float v5401 = mad(v5376, v5295, v5400);
                v5402 = mad(v5373, v5330, v5293);
                uint v5403 = asuint(v5402);
                float v5404 = (v5395 * v5395);
                v5405 = mad(v5371, v5330, v5294);
                uint v5406 = asuint(v5405);
                float v5407 = mad(v5399, v5399, v5404);
                uint v5408 = (v4442 || v4439);
                uint v5409 = (v4445 || v5408);
                uint v5410 = (v4455 || v5409);
                uint v5411 = (v4870 && v5410);
                bool v5412 = (v4873 ? v5410 : v5411);
                bool v5413 = (v4876 ? v5410 : v5412);
                bool v5414 = (v4879 ? v5410 : v5413);
                uint v5415 = (v5355 && v5414);
                bool v5416 = (v5358 ? v5414 : v5415);
                bool v5417 = (v5364 ? v5414 : v5416);
                v5418 = (v5370 ? v5414 : v5417);
                v5419 = (v5418 ? 1u : 0u);
                uint v5420 = (v5393 || v5377);
                v5421 = (v5420 ? v5332 : v5397);
                v5422 = (v5420 ? v5336 : v5403);
                v5423 = (v5420 ? v5339 : v5406);
                float v5424 = mad(v5401, v5401, v5407);
                float v5425 = rsqrt(v5424);
                float v5426 = (v5399 * v5425);
                bool v5427 = (v5399 == 0.0f);
                bool v5428 = (v5425 == 0.0f);
                uint v5429 = (v5427 || v5428);
                v5430 = (v5429 ? 0.0f : v5426);
                float v5431 = (v5395 * v5425);
                bool v5432 = (v5395 == 0.0f);
                uint v5433 = (v5432 || v5428);
                v5434 = (v5433 ? 0.0f : v5431);
                float v5435 = (v5401 * v5425);
                bool v5436 = (v5401 == 0.0f);
                uint v5437 = (v5436 || v5428);
                v5438 = (v5437 ? 0.0f : v5435);
                if (!(v90)) {
                    // blk 5439 @388
                    v5558 = 0u;
                    v5559 = 0u;
                    v5560 = 0u;
                    v5561 = 0u;
                    v5562 = 0u;
                    v5563 = 0x3f800000u;
                    v5564 = 0x3f800000u;
                    v5565 = 0x3f800000u;
                    v5566 = 0u;
                    v5567 = 0u;
                    v5568 = 0u;
                    v5569 = 0u;
                } else {
                    // blk 5440 @389
                    uint v5441 = (v3344 + 100u);
                    uint v5442 = (v3344 + 68u);
                    uint v5443 = (v7 + 96u);
                    uint v5444 = (v5443 >> 5u);
                    uint v5445 = (v5444 << 2u);
                    uint v5446 = min(v5445, 0x7fffffc0u);
                    float4 v5447 = float4(asfloat(__res_252.Load(v5446)), 0.0f, 0.0f, 0.0f);
                    float v5448 = v5447.x;
                    uint v5449 = asuint(v5448);
                    uint v5450 = (v5449 >> 31u);
                    bool v5451 = (v5450 != 0u);
                    uint v5452 = (v5451 ? 1u : v5449);
                    uint v5453 = (v5449 << 4u);
                    uint v5456 = min(v5449, HEAP_VIEW_SLOT);
                    uint v5457 = (v5456 << 2u);
                    uint v5458 = min(v5457, 0x7fffffc0u);
                    float4 v5459 = float4(asfloat(__res_253.Load(v5458)), 0.0f, 0.0f, 0.0f);
                    float v5460 = v5459.x;
                    uint v5461 = asuint(v5460);
                    uint v5462 = (v5451 ? v5453 : v5461);
                    uint v5463 = (v5441 + v5462);
                    bool v5464 = (v5463 < v5462);
                    uint v5465 = (v5464 ? v5441 : v5463);
                    uint v5466 = min(v5465, 0x7fffffc0u);
                    ByteAddressBuffer _h250 = ResourceDescriptorHeap[v5452];
                    float4 v5467 = float4(asfloat(_h250.Load(v5466)), 0.0f, 0.0f, 0.0f);
                    float v5468 = v5467.x;
                    v5469 = asuint(v5468);
                    uint v5470 = (v5441 + 4u);
                    uint v5471 = (v5470 + v5462);
                    bool v5472 = (v5471 < v5462);
                    uint v5473 = (v5472 ? v5470 : v5471);
                    uint v5474 = min(v5473, 0x7fffffc0u);
                    ByteAddressBuffer _h251 = ResourceDescriptorHeap[v5452];
                    float4 v5475 = float4(asfloat(_h251.Load(v5474)), 0.0f, 0.0f, 0.0f);
                    float v5476 = v5475.x;
                    v5477 = asuint(v5476);
                    uint v5478 = (v5441 + 8u);
                    uint v5479 = (v5478 + v5462);
                    bool v5480 = (v5479 < v5462);
                    uint v5481 = (v5480 ? v5478 : v5479);
                    uint v5482 = min(v5481, 0x7fffffc0u);
                    ByteAddressBuffer _h252 = ResourceDescriptorHeap[v5452];
                    float4 v5483 = float4(asfloat(_h252.Load(v5482)), 0.0f, 0.0f, 0.0f);
                    float v5484 = v5483.x;
                    v5485 = asuint(v5484);
                    uint v5486 = (v5441 + 12u);
                    uint v5487 = (v5486 + v5462);
                    bool v5488 = (v5487 < v5462);
                    uint v5489 = (v5488 ? v5486 : v5487);
                    uint v5490 = min(v5489, 0x7fffffc0u);
                    ByteAddressBuffer _h253 = ResourceDescriptorHeap[v5452];
                    float4 v5491 = float4(asfloat(_h253.Load(v5490)), 0.0f, 0.0f, 0.0f);
                    float v5492 = v5491.x;
                    v5493 = asuint(v5492);
                    uint v5494 = (v5442 + v5462);
                    bool v5495 = (v5494 < v5462);
                    uint v5496 = (v5495 ? v5442 : v5494);
                    uint v5497 = min(v5496, 0x7fffffc0u);
                    ByteAddressBuffer _h254 = ResourceDescriptorHeap[v5452];
                    float4 v5498 = float4(asfloat(_h254.Load(v5497)), 0.0f, 0.0f, 0.0f);
                    float v5499 = v5498.x;
                    v5500 = asuint(v5499);
                    uint v5501 = (v5442 + 4u);
                    uint v5502 = (v5501 + v5462);
                    bool v5503 = (v5502 < v5462);
                    uint v5504 = (v5503 ? v5501 : v5502);
                    uint v5505 = min(v5504, 0x7fffffc0u);
                    ByteAddressBuffer _h255 = ResourceDescriptorHeap[v5452];
                    float4 v5506 = float4(asfloat(_h255.Load(v5505)), 0.0f, 0.0f, 0.0f);
                    float v5507 = v5506.x;
                    v5508 = asuint(v5507);
                    uint v5509 = (v5442 + 8u);
                    uint v5510 = (v5509 + v5462);
                    bool v5511 = (v5510 < v5462);
                    uint v5512 = (v5511 ? v5509 : v5510);
                    uint v5513 = min(v5512, 0x7fffffc0u);
                    ByteAddressBuffer _h256 = ResourceDescriptorHeap[v5452];
                    float4 v5514 = float4(asfloat(_h256.Load(v5513)), 0.0f, 0.0f, 0.0f);
                    float v5515 = v5514.x;
                    v5516 = asuint(v5515);
                    uint v5517 = (v5442 + 12u);
                    uint v5518 = (v5517 + v5462);
                    bool v5519 = (v5518 < v5462);
                    uint v5520 = (v5519 ? v5517 : v5518);
                    uint v5521 = min(v5520, 0x7fffffc0u);
                    ByteAddressBuffer _h257 = ResourceDescriptorHeap[v5452];
                    float4 v5522 = float4(asfloat(_h257.Load(v5521)), 0.0f, 0.0f, 0.0f);
                    float v5523 = v5522.x;
                    v5524 = asuint(v5523);
                    uint v5525 = (v5442 + 16u);
                    uint v5526 = (v5525 + v5462);
                    bool v5527 = (v5526 < v5462);
                    uint v5528 = (v5527 ? v5525 : v5526);
                    uint v5529 = min(v5528, 0x7fffffc0u);
                    ByteAddressBuffer _h258 = ResourceDescriptorHeap[v5452];
                    float4 v5530 = float4(asfloat(_h258.Load(v5529)), 0.0f, 0.0f, 0.0f);
                    float v5531 = v5530.x;
                    v5532 = asuint(v5531);
                    uint v5533 = (v5442 + 20u);
                    uint v5534 = (v5533 + v5462);
                    bool v5535 = (v5534 < v5462);
                    uint v5536 = (v5535 ? v5533 : v5534);
                    uint v5537 = min(v5536, 0x7fffffc0u);
                    ByteAddressBuffer _h259 = ResourceDescriptorHeap[v5452];
                    float4 v5538 = float4(asfloat(_h259.Load(v5537)), 0.0f, 0.0f, 0.0f);
                    float v5539 = v5538.x;
                    v5540 = asuint(v5539);
                    uint v5541 = (v5442 + 24u);
                    uint v5542 = (v5541 + v5462);
                    bool v5543 = (v5542 < v5462);
                    uint v5544 = (v5543 ? v5541 : v5542);
                    uint v5545 = min(v5544, 0x7fffffc0u);
                    ByteAddressBuffer _h260 = ResourceDescriptorHeap[v5452];
                    float4 v5546 = float4(asfloat(_h260.Load(v5545)), 0.0f, 0.0f, 0.0f);
                    float v5547 = v5546.x;
                    v5548 = asuint(v5547);
                    uint v5549 = (v5442 + 28u);
                    uint v5550 = (v5549 + v5462);
                    bool v5551 = (v5550 < v5462);
                    uint v5552 = (v5551 ? v5549 : v5550);
                    uint v5553 = min(v5552, 0x7fffffc0u);
                    ByteAddressBuffer _h261 = ResourceDescriptorHeap[v5452];
                    float4 v5554 = float4(asfloat(_h261.Load(v5553)), 0.0f, 0.0f, 0.0f);
                    float v5555 = v5554.x;
                    v5556 = asuint(v5555);
                    v5558 = v5508;
                    v5559 = v5516;
                    v5560 = v5469;
                    v5561 = v5548;
                    v5562 = v5477;
                    v5563 = v5500;
                    v5564 = v5540;
                    v5565 = v5485;
                    v5566 = v5532;
                    v5567 = v5493;
                    v5568 = v5556;
                    v5569 = v5524;
                }
                // blk 5557 @390
                uint v5570 = (v3468 << 8u);
                uint v5571 = (v5570 >> 8u);
                uint v5572 = (0x00c083c5u * v5571);
                v5573 = (v5572 + 0x3c6ef35fu);
                float v5574 = asfloat(v5559);
                float v5575 = asfloat(v5569);
                float v5576 = mad(v5405, v5574, v5575);
                float v5577 = asfloat(v5565);
                float v5578 = asfloat(v5567);
                float v5579 = mad(v5405, v5577, v5578);
                uint v5580 = (0xf60b0912u + v5573);
                float v5581 = asfloat(v5561);
                float v5582 = asfloat(v5568);
                float v5583 = mad(v5405, v5581, v5582);
                float v5584 = asfloat(v5558);
                float v5585 = (v5434 * v5584);
                bool v5586 = (v5434 == 0.0f);
                bool v5587 = (v5584 == 0.0f);
                uint v5588 = (v5586 || v5587);
                float v5589 = (v5588 ? 0.0f : v5585);
                float v5590 = asfloat(v5564);
                float v5591 = (v5434 * v5590);
                bool v5592 = (v5590 == 0.0f);
                uint v5593 = (v5586 || v5592);
                float v5594 = (v5593 ? 0.0f : v5591);
                float v5595 = asfloat(v5562);
                float v5596 = (v5434 * v5595);
                bool v5597 = (v5595 == 0.0f);
                uint v5598 = (v5586 || v5597);
                float v5599 = (v5598 ? 0.0f : v5596);
                uint v5600 = (v5580 << 8u);
                uint v5601 = (v5600 >> 8u);
                uint v5602 = (0x00c083c5u * v5601);
                uint v5603 = (v5602 + 0x47b6abeau);
                uint v5604 = (v5580 >> 12u);
                float v5605 = mad(v5402, v5584, v5576);
                float v5606 = mad(v5402, v5595, v5579);
                float v5607 = mad(v5402, v5590, v5583);
                uint v5608 = (v5603 >> 12u);
                uint v5609 = (v3459 + v41);
                bool v5610 = (v5609 < v41);
                uint v5611 = (v5610 ? v3459 : v5609);
                uint v5612 = min(v5611, 0x7fffffc0u);
                ByteAddressBuffer _h262 = ResourceDescriptorHeap[v29];
                float4 v5613 = float4(asfloat(_h262.Load(v5612)), 0.0f, 0.0f, 0.0f);
                float v5614 = v5613.x;
                uint v5615 = (v3459 + 4u);
                uint v5616 = (v5615 + v41);
                bool v5617 = (v5616 < v41);
                uint v5618 = (v5617 ? v5615 : v5616);
                uint v5619 = min(v5618, 0x7fffffc0u);
                ByteAddressBuffer _h263 = ResourceDescriptorHeap[v29];
                float4 v5620 = float4(asfloat(_h263.Load(v5619)), 0.0f, 0.0f, 0.0f);
                float v5621 = v5620.x;
                uint v5622 = (v5604 ^ v5580);
                float v5623 = asfloat(v5563);
                float v5624 = mad(v5430, v5623, v5589);
                float v5625 = asfloat(v5566);
                float v5626 = mad(v5430, v5625, v5594);
                uint v5627 = (v5608 ^ v5603);
                float v5628 = asfloat(v5560);
                float v5629 = mad(v5430, v5628, v5599);
                float v5630 = mad(v5396, v5623, v5605);
                float v5631 = mad(v5396, v5625, v5607);
                float v5632 = mad(v5396, v5628, v5606);
                uint v5633 = (v5627 << 8u);
                uint v5634 = (v5633 >> 8u);
                uint v5635 = (0x00c083c5u * v5634);
                uint v5636 = (v5635 + v5622);
                float v5637 = mad(v5438, v5574, v5624);
                v5638 = asuint(v5637);
                float v5639 = mad(v5438, v5581, v5626);
                v5640 = asuint(v5639);
                float v5641 = mad(v5438, v5577, v5629);
                v5642 = asuint(v5641);
                uint v5643 = (v5636 >> 12u);
                uint v5644 = (0x00ffffffu & v5636);
                float v5645 = (v5621 - v5614);
                uint v5646 = (v5644 ^ v5643);
                float v5647 = (asfloat(0x33800000u) * v5645);
                float v5648 = (float)(v5646);
                float v5649 = mad(v5647, v5648, v5614);
                v5650 = mad(v5649, v5637, v5630);
                v5651 = asuint(v5650);
                v5652 = mad(v5649, v5639, v5631);
                v5653 = asuint(v5652);
                v5654 = mad(v5649, v5641, v5632);
                v5655 = asuint(v5654);
                uint v5656 = (v4439 != true);
                bool v5657 = (v4442 ? false : v5656);
                bool v5658 = (v4445 ? false : v5657);
                bool v5659 = (v4455 ? false : v5658);
                bool v5660 = (v4870 ? v5659 : true);
                bool v5661 = (v4873 ? v5659 : v5660);
                bool v5662 = (v4876 ? v5659 : v5661);
                bool v5663 = (v4879 ? v5659 : v5662);
                bool v5664 = (v5355 ? v5663 : true);
                bool v5665 = (v5358 ? v5663 : v5664);
                bool v5666 = (v5364 ? v5663 : v5665);
                bool v5667 = (v5370 ? v5663 : v5666);
                if (!(v5667)) {
                    do { // tgt @397
                        // blk 5668 @391
                        ByteAddressBuffer _h264 = ResourceDescriptorHeap[v29];
                        float4 v5669 = float4(asfloat(_h264.Load(v84)), 0.0f, 0.0f, 0.0f);
                        float v5670 = v5669.x;
                        v5671 = asuint(v5670);
                        bool v5672 = (v5671 == 0u);
                        if (!(v5672)) {
                            // blk 5673 @392
                            v5675 = 0u;
                            v5676 = 0u;
                            v5677 = 0u;
                            while (true) { // loop L5674
                                uint v5702 = 0u;
                                uint v5778 = 0u;
                                // blk 5674 @393
                                uint v5678 = (v5676 * 12u);
                                uint v5679 = (v5676 << 2u);
                                uint v5680 = (v5678 + 1244u);
                                uint v5681 = (932u + v5678);
                                uint v5682 = (v5678 + 732u);
                                uint v5683 = (v5682 >> 2u);
                                uint v5684 = v5683;
                                uint v5685 = g_lds[v5684];
                                uint v5686 = (v5678 + 736u);
                                uint v5687 = (v5686 >> 2u);
                                uint v5688 = v5687;
                                uint v5689 = g_lds[v5688];
                                uint v5690 = (v5678 + 740u);
                                uint v5691 = (v5690 >> 2u);
                                uint v5692 = v5691;
                                uint v5693 = g_lds[v5692];
                                uint v5694 = (v5678 + 924u);
                                uint v5695 = (v5694 >> 2u);
                                uint v5696 = v5695;
                                uint v5697 = g_lds[v5696];
                                uint v5698 = (v5678 + 928u);
                                uint v5699 = (v5698 >> 2u);
                                uint v5700 = v5699;
                                uint v5701 = g_lds[v5700];
                                v5702 = (v5676 + 1u);
                                uint v5703 = (v5680 >> 2u);
                                uint v5704 = v5703;
                                uint v5705 = g_lds[v5704];
                                uint v5706 = (v5680 + 4u);
                                uint v5707 = (v5706 >> 2u);
                                uint v5708 = v5707;
                                uint v5709 = g_lds[v5708];
                                uint v5710 = (v5679 + 1116u);
                                uint v5711 = (v5710 >> 2u);
                                uint v5712 = v5711;
                                uint v5713 = g_lds[v5712];
                                bool v5714 = (v5702 == v5671);
                                float v5715 = asfloat(v5685);
                                float v5716 = asfloat(v5697);
                                float v5717 = (v5715 - v5716);
                                float v5718 = asfloat(v5689);
                                float v5719 = asfloat(v5701);
                                float v5720 = (v5718 - v5719);
                                float v5721 = asfloat(v5421);
                                float v5722 = asfloat(v5705);
                                float v5723 = (v5721 - v5722);
                                float v5724 = asfloat(v5422);
                                float v5725 = asfloat(v5709);
                                float v5726 = (v5724 - v5725);
                                bool v5727 = (0.0f > v5723);
                                uint v5728 = (v5727 && v5418);
                                uint v5729 = (v5728 ? 0x3f800000u : 0u);
                                bool v5730 = (0.0f > v5726);
                                float v5731 = asfloat(v5729);
                                float v5732 = mad(v5717, v5731, v5716);
                                float v5733 = (v5732 * v5723);
                                bool v5734 = (v5732 == 0.0f);
                                bool v5735 = (v5723 == 0.0f);
                                uint v5736 = (v5734 || v5735);
                                float v5737 = (v5736 ? 0.0f : v5733);
                                uint v5738 = (v5730 && v5418);
                                uint v5739 = (v5738 ? 0x3f800000u : 0u);
                                float v5740 = asfloat(v5739);
                                float v5741 = mad(v5720, v5740, v5719);
                                float v5742 = (v5741 * v5726);
                                bool v5743 = (v5741 == 0.0f);
                                bool v5744 = (v5726 == 0.0f);
                                uint v5745 = (v5743 || v5744);
                                float v5746 = (v5745 ? 0.0f : v5742);
                                float v5747 = (v5746 * v5746);
                                float v5748 = mad(v5737, v5737, v5747);
                                uint v5749 = (v5681 >> 2u);
                                uint v5750 = v5749;
                                uint v5751 = g_lds[v5750];
                                uint v5752 = (v5681 + 320u);
                                uint v5753 = (v5752 >> 2u);
                                uint v5754 = v5753;
                                uint v5755 = g_lds[v5754];
                                float v5756 = asfloat(v5423);
                                float v5757 = asfloat(v5755);
                                float v5758 = (v5756 - v5757);
                                float v5759 = asfloat(v5693);
                                float v5760 = asfloat(v5751);
                                float v5761 = (v5759 - v5760);
                                bool v5762 = (0.0f > v5758);
                                uint v5763 = (v5762 && v5418);
                                uint v5764 = (v5763 ? 0x3f800000u : 0u);
                                float v5765 = asfloat(v5764);
                                float v5766 = mad(v5761, v5765, v5760);
                                float v5767 = (v5766 * v5758);
                                bool v5768 = (v5766 == 0.0f);
                                bool v5769 = (v5758 == 0.0f);
                                uint v5770 = (v5768 || v5769);
                                float v5771 = (v5770 ? 0.0f : v5767);
                                float v5772 = mad(v5771, v5771, v5748);
                                float v5773 = asfloat(v5713);
                                bool v5774 = (v5772 < v5773);
                                uint v5775 = (v5774 && v5418);
                                uint v5776 = (v5775 ? 1u : 0u);
                                v5777 = (v5677 + v5776);
                                v5778 = (v5675 + 1u);
                                bool v5779 = (v5778 >= 4096u);
                                uint v5780 = (v5714 || v5779);
                                if (v5780) {
                                    break;
                                } else {
                                    v5675 = v5778;
                                    v5676 = v5702;
                                    v5677 = v5777;
                                    continue;
                                }
                            } // end while L5674
                            // blk 5781 @394
                            v5785 = v5777;
                            break;
                        }
                        // blk 5782 @395
                        v5785 = 0u;
                    } while (false); // end do @397
                } else {
                    // blk 5783 @396
                    v5785 = v5419;
                }
                // blk 5784 @397
                uint v5786 = (v7 + 224u);
                uint v5787 = (v5786 >> 5u);
                uint v5788 = (v5787 << 2u);
                uint v5789 = min(v5788, 0x7fffffc0u);
                float4 v5790 = float4(asfloat(__res_252.Load(v5789)), 0.0f, 0.0f, 0.0f);
                float v5791 = v5790.x;
                uint v5792 = asuint(v5791);
                uint v5793 = (v5792 >> 31u);
                bool v5794 = (v5793 != 0u);
                uint v5795 = (v5794 ? 1u : v5792);
                uint v5796 = (v5792 << 4u);
                uint v5799 = min(v5792, HEAP_VIEW_SLOT);
                uint v5800 = (v5799 << 2u);
                uint v5801 = min(v5800, 0x7fffffc0u);
                float4 v5802 = float4(asfloat(__res_253.Load(v5801)), 0.0f, 0.0f, 0.0f);
                float v5803 = v5802.x;
                uint v5804 = asuint(v5803);
                uint v5805 = (v5794 ? v5796 : v5804);
                uint v5806 = (4u + v5805);
                bool v5807 = (v5806 < v5805);
                uint v5808 = (v5807 ? 4u : v5806);
                uint v5809 = min(v5808, 0x7fffffc0u);
                ByteAddressBuffer _h265 = ResourceDescriptorHeap[v5795];
                float4 v5810 = float4(asfloat(_h265.Load(v5809)), 0.0f, 0.0f, 0.0f);
                float v5811 = v5810.x;
                v5812 = asuint(v5811);
                bool v5813 = (v5812 == 0xffffffffu);
                if (!(v5813)) {
                    // blk 5814 @398
                    uint v5815 = (v5812 << 2u);
                    uint v5816 = (v95 + 1504u);
                    uint v5817 = (v5816 >> 5u);
                    uint v5818 = (v5817 << 2u);
                    uint v5819 = min(v5818, 0x7fffffc0u);
                    float4 v5820 = float4(asfloat(__res_252.Load(v5819)), 0.0f, 0.0f, 0.0f);
                    float v5821 = v5820.x;
                    uint v5822 = asuint(v5821);
                    uint v5823 = (v5822 >> 31u);
                    bool v5824 = (v5823 != 0u);
                    uint v5825 = (v5824 ? 1u : v5822);
                    uint v5826 = (v5822 << 4u);
                    uint v5829 = min(v5822, HEAP_VIEW_SLOT);
                    uint v5830 = (v5829 << 2u);
                    uint v5831 = min(v5830, 0x7fffffc0u);
                    float4 v5832 = float4(asfloat(__res_253.Load(v5831)), 0.0f, 0.0f, 0.0f);
                    float v5833 = v5832.x;
                    uint v5834 = asuint(v5833);
                    uint v5835 = (v5824 ? v5826 : v5834);
                    uint v5836 = (v5815 + v5835);
                    bool v5837 = (v5836 < v5835);
                    uint v5838 = (v5837 ? v5815 : v5836);
                    uint v5839 = min(v5838, 0x7fffffc0u);
                    ByteAddressBuffer _h266 = ResourceDescriptorHeap[v5825];
                    float4 v5840 = float4(asfloat(_h266.Load(v5839)), 0.0f, 0.0f, 0.0f);
                    float v5841 = v5840.x;
                    uint v5842 = asuint(v5841);
                    uint v5843 = (v5812 & 65535u);
                    uint v5844 = (v5842 & 0xffff0000u);
                    uint v5845 = (v5844 | v5843);
                    bool v5846 = (v5842 < 0x01000000u);
                    v5847 = (v5846 ? v5845 : v5842);
                    v5850 = v5847;
                } else {
                    // blk 5848 @399
                    v5850 = 0x00ffffffu;
                }
                // blk 5849 @400
                uint v5851 = (0x9412d284u + v3768);
                uint v5852 = (v9 + 4u);
                uint v5853 = (v5851 * 0x915f77f5u);
                uint v5854 = (v5851 >> 16u);
                uint v5855 = (0xf9bd69f4u + v5853);
                uint v5856 = (v5855 >> 16u);
                uint v5857 = (v5856 ^ v5855);
                uint v5858 = (v5852 + v41);
                bool v5859 = (v5858 < v41);
                uint v5860 = (v5859 ? v5852 : v5858);
                uint v5861 = min(v5860, 0x7fffffc0u);
                ByteAddressBuffer _h267 = ResourceDescriptorHeap[v29];
                float4 v5862 = float4(asfloat(_h267.Load(v5861)), 0.0f, 0.0f, 0.0f);
                float v5863 = v5862.x;
                v5864 = asuint(v5863);
                uint v5865 = (v5857 * 0x915f77f5u);
                uint v5866 = (v5854 ^ v5851);
                uint v5867 = (v5866 + v5865);
                uint v5868 = (v5867 >> 16u);
                v5869 = (v5868 ^ v5867);
                uint v5870 = (v5869 << 8u);
                uint v5871 = (v5870 >> 8u);
                v5872 = (0x00c083c5u * v5871);
                v5873 = (v5872 + 0x3c6ef35fu);
                bool v5874 = (v5864 != 0u);
                if (!(v5874)) {
                    do { // tgt @475
                        // blk 5875 @401
                        uint v5876 = (v3394 + v41);
                        bool v5877 = (v5876 < v41);
                        uint v5878 = (v5877 ? v3394 : v5876);
                        uint v5879 = min(v5878, 0x7fffffc0u);
                        ByteAddressBuffer _h268 = ResourceDescriptorHeap[v29];
                        float4 v5880 = float4(asfloat(_h268.Load(v5879)), 0.0f, 0.0f, 0.0f);
                        float v5881 = v5880.x;
                        v5882 = asuint(v5881);
                        bool v5883 = (v5882 == 0u);
                        if (!(v5883)) {
                            // blk 5884 @402
                            float v5885 = (float)(v5882);
                            uint v5886 = (0u - v5882);
                            float v5887 = (1.0f / v5885);
                            float v5888 = (asfloat(0x4f7ffffeu) * v5887);
                            uint v5889 = (uint)(v5888);
                            uint v5890 = (v3458 + v41);
                            bool v5891 = (v5890 < v41);
                            uint v5892 = (v5891 ? v3458 : v5890);
                            uint v5893 = min(v5892, 0x7fffffc0u);
                            ByteAddressBuffer _h269 = ResourceDescriptorHeap[v29];
                            float4 v5894 = float4(asfloat(_h269.Load(v5893)), 0.0f, 0.0f, 0.0f);
                            float v5895 = v5894.x;
                            uint v5896 = (v3458 + 4u);
                            uint v5897 = (v5896 + v41);
                            bool v5898 = (v5897 < v41);
                            uint v5899 = (v5898 ? v5896 : v5897);
                            uint v5900 = min(v5899, 0x7fffffc0u);
                            ByteAddressBuffer _h270 = ResourceDescriptorHeap[v29];
                            float4 v5901 = float4(asfloat(_h270.Load(v5900)), 0.0f, 0.0f, 0.0f);
                            float v5902 = v5901.x;
                            uint v5903 = (v3458 + 8u);
                            uint v5904 = (v5903 + v41);
                            bool v5905 = (v5904 < v41);
                            uint v5906 = (v5905 ? v5903 : v5904);
                            uint v5907 = min(v5906, 0x7fffffc0u);
                            ByteAddressBuffer _h271 = ResourceDescriptorHeap[v29];
                            float4 v5908 = float4(asfloat(_h271.Load(v5907)), 0.0f, 0.0f, 0.0f);
                            float v5909 = v5908.x;
                            uint v5910 = WaveReadLaneFirst(v5889);
                            uint v5911 = (v5886 * v5910);
                            uint64_t v5912 = (uint64_t)(v5910);
                            uint64_t v5913 = (uint64_t)(v5911);
                            uint64_t v5914 = (v5912 * v5913);
                            uint64_t v5915 = (v5914 >> 32ULL);
                            uint v5916 = (uint)(v5915);
                            uint v5917 = (v5910 + v5916);
                            uint64_t v5918 = (uint64_t)(v5869);
                            uint64_t v5919 = (uint64_t)(v5917);
                            uint64_t v5920 = (v5918 * v5919);
                            uint64_t v5921 = (v5920 >> 32ULL);
                            uint v5922 = (uint)(v5921);
                            uint v5923 = (v3454 + v41);
                            bool v5924 = (v5923 < v41);
                            uint v5925 = (v5924 ? v3454 : v5923);
                            uint v5926 = min(v5925, 0x7fffffc0u);
                            ByteAddressBuffer _h272 = ResourceDescriptorHeap[v29];
                            float4 v5927 = float4(asfloat(_h272.Load(v5926)), 0.0f, 0.0f, 0.0f);
                            float v5928 = v5927.x;
                            uint v5929 = (v3454 + 4u);
                            uint v5930 = (v5929 + v41);
                            bool v5931 = (v5930 < v41);
                            uint v5932 = (v5931 ? v5929 : v5930);
                            uint v5933 = min(v5932, 0x7fffffc0u);
                            ByteAddressBuffer _h273 = ResourceDescriptorHeap[v29];
                            float4 v5934 = float4(asfloat(_h273.Load(v5933)), 0.0f, 0.0f, 0.0f);
                            float v5935 = v5934.x;
                            uint v5936 = (v3454 + 8u);
                            uint v5937 = (v5936 + v41);
                            bool v5938 = (v5937 < v41);
                            uint v5939 = (v5938 ? v5936 : v5937);
                            uint v5940 = min(v5939, 0x7fffffc0u);
                            ByteAddressBuffer _h274 = ResourceDescriptorHeap[v29];
                            float4 v5941 = float4(asfloat(_h274.Load(v5940)), 0.0f, 0.0f, 0.0f);
                            float v5942 = v5941.x;
                            uint v5943 = (v5922 * v5882);
                            uint v5944 = (v5869 - v5943);
                            uint v5945 = (v5944 - v5882);
                            bool v5946 = (v5882 <= v5944);
                            uint v5947 = (v5946 ? v5945 : v5944);
                            uint v5948 = (v5947 - v5882);
                            bool v5949 = (v5882 <= v5947);
                            uint v5950 = (v5872 + 0x4cdf5a75u);
                            uint v5951 = (v5949 ? v5948 : v5947);
                            uint v5952 = (v5950 << 8u);
                            uint v5953 = (v5952 >> 8u);
                            uint v5954 = (0x00c083c5u * v5953);
                            uint v5955 = (v5954 + 0x3c6ef35fu);
                            uint v5956 = (v5951 << 4u);
                            uint v5957 = (v5955 << 8u);
                            uint v5958 = (v5957 >> 8u);
                            uint v5959 = (0x00f83739u * v5958);
                            uint v5960 = (v5959 + v5873);
                            uint v5961 = (216u + v5956);
                            uint v5962 = (v9 + v5961);
                            uint v5963 = (v5962 + v41);
                            bool v5964 = (v5963 < v41);
                            uint v5965 = (v5964 ? v5962 : v5963);
                            uint v5966 = min(v5965, 0x7fffffc0u);
                            ByteAddressBuffer _h275 = ResourceDescriptorHeap[v29];
                            float4 v5967 = float4(asfloat(_h275.Load3(v5966)), 0.0f);
                            float v5968 = v5967.x;
                            float v5969 = v5967.y;
                            float v5970 = v5967.z;
                            uint v5971 = (v5960 << 8u);
                            uint v5972 = (v5971 >> 8u);
                            uint v5973 = (v5972 * v5958);
                            uint v5974 = (v5973 + 0x49f83739u);
                            uint v5975 = (v5960 >> 12u);
                            uint v5976 = (v5974 << 8u);
                            uint v5977 = (v5976 >> 8u);
                            uint v5978 = (v5972 * v5977);
                            uint v5979 = (v5978 + v5955);
                            uint v5980 = (v5974 >> 12u);
                            uint v5981 = (v5975 ^ v5960);
                            uint v5982 = (0x00b8bafeu * v5958);
                            uint v5983 = (v5982 + v5873);
                            uint v5984 = (v5979 >> 12u);
                            uint v5985 = (v5980 ^ v5974);
                            uint v5986 = (v5983 << 8u);
                            uint v5987 = (v5986 >> 8u);
                            uint v5988 = (v5987 * v5958);
                            uint v5989 = (v5988 + 0x4ab8bafeu);
                            uint v5990 = (v5984 ^ v5979);
                            uint v5991 = (v5989 << 8u);
                            uint v5992 = (v5991 >> 8u);
                            uint v5993 = (v5987 * v5992);
                            uint v5994 = (v5993 + v5955);
                            uint v5995 = (v5989 >> 12u);
                            uint v5996 = (v5985 << 8u);
                            uint v5997 = (v5996 >> 8u);
                            uint v5998 = (v5990 << 8u);
                            uint v5999 = (v5998 >> 8u);
                            uint v6000 = (v5997 * v5999);
                            uint v6001 = (v6000 + v5981);
                            uint v6002 = (v5995 ^ v5989);
                            uint v6003 = (v6001 << 8u);
                            uint v6004 = (v6003 >> 8u);
                            uint v6005 = (v6004 * v5999);
                            uint v6006 = (v6005 + v5985);
                            uint v6007 = (0x00ffffffu & v6001);
                            uint v6008 = (v6006 << 8u);
                            uint v6009 = (v6008 >> 8u);
                            uint v6010 = (v6004 * v6009);
                            uint v6011 = (v6010 + v5990);
                            float v6012 = (float)(v6007);
                            uint v6013 = (0x00ffffffu & v6006);
                            uint v6014 = (v5983 >> 12u);
                            uint v6015 = (0x00ffffffu & v6011);
                            float v6016 = (asfloat(0x33800000u) * v6012);
                            uint v6017 = asuint(v6016);
                            float v6018 = (float)(v6013);
                            uint v6019 = (v6014 ^ v5983);
                            uint v6020 = (v5994 >> 12u);
                            float v6021 = (float)(v6015);
                            uint v6022 = (v6017 ^ v5869);
                            float v6023 = (asfloat(0x33800000u) * v6018);
                            uint v6024 = asuint(v6023);
                            uint v6025 = (v6020 ^ v5994);
                            float v6026 = (asfloat(0x33800000u) * v6021);
                            uint v6027 = asuint(v6026);
                            uint v6028 = (v6022 >> 16u);
                            uint v6029 = (v6022 ^ v6028);
                            uint v6030 = (v6024 ^ v5869);
                            uint v6031 = (v6002 << 8u);
                            uint v6032 = (v6031 >> 8u);
                            uint v6033 = (v6025 << 8u);
                            uint v6034 = (v6033 >> 8u);
                            uint v6035 = (v6032 * v6034);
                            uint v6036 = (v6035 + v6019);
                            uint v6037 = (v6027 ^ v5869);
                            uint v6038 = (61u ^ v6029);
                            uint v6039 = (v6030 >> 16u);
                            uint v6040 = (v6030 ^ v6039);
                            uint v6041 = (v6036 << 8u);
                            uint v6042 = (v6041 >> 8u);
                            uint v6043 = (v6042 * v6034);
                            uint v6044 = (v6043 + v6002);
                            uint v6045 = (v6037 >> 16u);
                            uint v6046 = (v6037 ^ v6045);
                            uint v6047 = (v6038 << 3u);
                            uint v6048 = (v6047 + v6038);
                            uint v6049 = (61u ^ v6040);
                            uint v6050 = (61u ^ v6046);
                            uint v6051 = (v6048 >> 4u);
                            uint v6052 = (v6049 << 3u);
                            uint v6053 = (v6052 + v6049);
                            uint v6054 = (v6050 << 3u);
                            uint v6055 = (v6054 + v6050);
                            uint v6056 = (v6051 ^ v6048);
                            uint v6057 = (v6053 >> 4u);
                            uint v6058 = (v6055 >> 4u);
                            uint v6059 = (v6056 * 0x27d4eb2du);
                            uint v6060 = (v6057 ^ v6053);
                            uint v6061 = (0x00ffffffu & v6036);
                            uint v6062 = (v6044 << 8u);
                            uint v6063 = (v6062 >> 8u);
                            uint v6064 = (v6042 * v6063);
                            uint v6065 = (v6064 + v6025);
                            uint v6066 = (v6058 ^ v6055);
                            uint v6067 = (0x00ffffffu & v6044);
                            uint v6068 = (v6060 * 0x27d4eb2du);
                            float v6069 = (float)(v6061);
                            uint v6070 = (v6059 >> 15u);
                            uint v6071 = (v6066 * 0x27d4eb2du);
                            uint v6072 = (0x00ffffffu & v6065);
                            float v6073 = (float)(v6067);
                            float v6074 = (asfloat(0x33800000u) * v6069);
                            uint v6075 = (v6070 ^ v6059);
                            uint v6076 = (v6068 >> 15u);
                            float v6077 = (float)(v6072);
                            float v6078 = (asfloat(0x33800000u) * v6073);
                            uint v6079 = (v6071 >> 15u);
                            uint v6080 = (1u & v6075);
                            uint v6081 = (v6076 ^ v6068);
                            float v6082 = (asfloat(0x33800000u) * v6077);
                            uint v6083 = (v6079 ^ v6071);
                            float v6084 = (float)(v6080);
                            uint v6085 = (1u & v6081);
                            uint v6086 = (1u & v6083);
                            float v6087 = mad(v6084, 2.0f, -1.0f);
                            float v6088 = (float)(v6085);
                            float v6089 = (float)(v6086);
                            float v6090 = mad(v6088, 2.0f, -1.0f);
                            float v6091 = mad(v6089, 2.0f, -1.0f);
                            float v6092 = (v5902 * v5969);
                            bool v6093 = (v5902 == 0.0f);
                            bool v6094 = (v5969 == 0.0f);
                            uint v6095 = (v6093 || v6094);
                            float v6096 = (v6095 ? 0.0f : v6092);
                            float v6097 = (v5909 * v5970);
                            bool v6098 = (v5909 == 0.0f);
                            bool v6099 = (v5970 == 0.0f);
                            uint v6100 = (v6098 || v6099);
                            float v6101 = (v6100 ? 0.0f : v6097);
                            float v6102 = (-v5969);
                            float v6103 = mad(v6102, v5902, v5935);
                            float v6104 = (-v5970);
                            float v6105 = mad(v6104, v5909, v5942);
                            float v6106 = (v5895 * v5968);
                            bool v6107 = (v5895 == 0.0f);
                            bool v6108 = (v5968 == 0.0f);
                            uint v6109 = (v6107 || v6108);
                            float v6110 = (v6109 ? 0.0f : v6106);
                            float v6111 = (-v5968);
                            float v6112 = mad(v6111, v5895, v5928);
                            float v6113 = mad(v6078, v6103, v6096);
                            float v6114 = mad(v6082, v6105, v6101);
                            float v6115 = mad(v6074, v6112, v6110);
                            float v6116 = (v6113 * v6090);
                            bool v6117 = (v6113 == 0.0f);
                            bool v6118 = (v6090 == 0.0f);
                            uint v6119 = (v6117 || v6118);
                            float v6120 = (v6119 ? 0.0f : v6116);
                            v6121 = asuint(v6120);
                            float v6122 = (v6114 * v6091);
                            bool v6123 = (v6114 == 0.0f);
                            bool v6124 = (v6091 == 0.0f);
                            uint v6125 = (v6123 || v6124);
                            float v6126 = (v6125 ? 0.0f : v6122);
                            v6127 = asuint(v6126);
                            float v6128 = (v6115 * v6087);
                            bool v6129 = (v6115 == 0.0f);
                            bool v6130 = (v6087 == 0.0f);
                            uint v6131 = (v6129 || v6130);
                            float v6132 = (v6131 ? 0.0f : v6128);
                            v6133 = asuint(v6132);
                            v7523 = v6121;
                            v7524 = v6133;
                            v7525 = v6127;
                            break;
                        }
                        // blk 6134 @403
                        v7523 = 0u;
                        v7524 = 0u;
                        v7525 = 0u;
                    } while (false); // end do @475
                } else {
                    do { // tgt @475
                        // blk 6135 @404
                        bool v6136 = (v5864 != 2u);
                        if (!(v6136)) {
                            // blk 6137 @405
                            uint v6138 = (v5872 + 0x4cdf5a75u);
                            uint v6139 = (v6138 << 8u);
                            uint v6140 = (v6139 >> 8u);
                            uint v6141 = (0x00c083c5u * v6140);
                            uint v6142 = (v6141 + 0x3c6ef35fu);
                            uint v6143 = (v6142 << 8u);
                            uint v6144 = (v6143 >> 8u);
                            uint v6145 = (0x00772fafu * v6144);
                            uint v6146 = (v6145 + v5873);
                            uint v6147 = (v6146 << 8u);
                            uint v6148 = (v6147 >> 8u);
                            uint v6149 = (v6148 * v6144);
                            uint v6150 = (v6149 + 0x48772fafu);
                            uint v6151 = (v6146 >> 12u);
                            uint v6152 = (v3454 + v41);
                            bool v6153 = (v6152 < v41);
                            uint v6154 = (v6153 ? v3454 : v6152);
                            uint v6155 = min(v6154, 0x7fffffc0u);
                            ByteAddressBuffer _h276 = ResourceDescriptorHeap[v29];
                            float4 v6156 = float4(asfloat(_h276.Load(v6155)), 0.0f, 0.0f, 0.0f);
                            float v6157 = v6156.x;
                            uint v6158 = (v3454 + 4u);
                            uint v6159 = (v6158 + v41);
                            bool v6160 = (v6159 < v41);
                            uint v6161 = (v6160 ? v6158 : v6159);
                            uint v6162 = min(v6161, 0x7fffffc0u);
                            ByteAddressBuffer _h277 = ResourceDescriptorHeap[v29];
                            float4 v6163 = float4(asfloat(_h277.Load(v6162)), 0.0f, 0.0f, 0.0f);
                            v6164 = v6163.x;
                            uint v6165 = (v3454 + 8u);
                            uint v6166 = (v6165 + v41);
                            bool v6167 = (v6166 < v41);
                            uint v6168 = (v6167 ? v6165 : v6166);
                            uint v6169 = min(v6168, 0x7fffffc0u);
                            ByteAddressBuffer _h278 = ResourceDescriptorHeap[v29];
                            float4 v6170 = float4(asfloat(_h278.Load(v6169)), 0.0f, 0.0f, 0.0f);
                            float v6171 = v6170.x;
                            uint v6172 = (v6150 << 8u);
                            uint v6173 = (v6172 >> 8u);
                            uint v6174 = (v6148 * v6173);
                            uint v6175 = (v6174 + v6142);
                            uint v6176 = (v6150 >> 12u);
                            uint v6177 = (v6151 ^ v6146);
                            uint v6178 = (v3458 + v41);
                            bool v6179 = (v6178 < v41);
                            uint v6180 = (v6179 ? v3458 : v6178);
                            uint v6181 = min(v6180, 0x7fffffc0u);
                            ByteAddressBuffer _h279 = ResourceDescriptorHeap[v29];
                            float4 v6182 = float4(asfloat(_h279.Load(v6181)), 0.0f, 0.0f, 0.0f);
                            float v6183 = v6182.x;
                            uint v6184 = (v3458 + 4u);
                            uint v6185 = (v6184 + v41);
                            bool v6186 = (v6185 < v41);
                            uint v6187 = (v6186 ? v6184 : v6185);
                            uint v6188 = min(v6187, 0x7fffffc0u);
                            ByteAddressBuffer _h280 = ResourceDescriptorHeap[v29];
                            float4 v6189 = float4(asfloat(_h280.Load(v6188)), 0.0f, 0.0f, 0.0f);
                            v6190 = v6189.x;
                            uint v6191 = (v3458 + 8u);
                            uint v6192 = (v6191 + v41);
                            bool v6193 = (v6192 < v41);
                            uint v6194 = (v6193 ? v6191 : v6192);
                            uint v6195 = min(v6194, 0x7fffffc0u);
                            ByteAddressBuffer _h281 = ResourceDescriptorHeap[v29];
                            float4 v6196 = float4(asfloat(_h281.Load(v6195)), 0.0f, 0.0f, 0.0f);
                            float v6197 = v6196.x;
                            uint v6198 = (v6175 >> 12u);
                            uint v6199 = (v6176 ^ v6150);
                            uint v6200 = (v6198 ^ v6175);
                            uint v6201 = (v6199 << 8u);
                            uint v6202 = (v6201 >> 8u);
                            uint v6203 = (v6200 << 8u);
                            uint v6204 = (v6203 >> 8u);
                            uint v6205 = (v6202 * v6204);
                            uint v6206 = (v6205 + v6177);
                            uint v6207 = (v6206 << 8u);
                            uint v6208 = (v6207 >> 8u);
                            uint v6209 = (v6208 * v6204);
                            uint v6210 = (v6209 + v6199);
                            uint v6211 = (v6210 << 8u);
                            uint v6212 = (v6211 >> 8u);
                            uint v6213 = (v6208 * v6212);
                            uint v6214 = (v6213 + v6200);
                            uint v6215 = (0x00ffffffu & v6206);
                            uint v6216 = (0x00ffffffu & v6210);
                            uint v6217 = (0x00ffffffu & v6214);
                            float v6218 = (float)(v6215);
                            float v6219 = (float)(v6216);
                            float v6220 = (float)(v6217);
                            float v6221 = (asfloat(0x33800000u) * v6218);
                            v6222 = (asfloat(0x33800000u) * v6219);
                            float v6223 = (v6164 + v6164);
                            v6224 = (asfloat(0x33800000u) * v6220);
                            float v6225 = trunc(v6221);
                            float v6226 = (-v6164);
                            float v6227 = mad(v6223, v6222, v6226);
                            v6228 = asuint(v6227);
                            float v6229 = (-v6225);
                            float v6230 = mad(asfloat(0x33800000u), v6218, v6229);
                            float v6231 = abs(v6227);
                            bool v6232 = (v6231 <= v6190);
                            float v6233 = round(v6230);
                            float v6234 = (v6230 - v6233);
                            bool v6235 = (v6230 == 0.0f);
                            float v6236 = (v6235 ? v6230 : v6234);
                            float v6237 = (v6236 * asfloat(0x40c90fdbu));
                            float v6238 = cos(v6237);
                            float v6239 = abs(v6236);
                            bool v6240 = (v6239 == 0.25f);
                            float v6241 = (v6240 ? 0.0f : v6238);
                            uint v6242 = (v6232 ? 0x3f800000u : 0u);
                            bool v6243 = (v6183 < v6157);
                            float v6244 = sin(v6237);
                            bool v6245 = (v6239 == 0.5f);
                            float v6246 = (v6245 ? 0.0f : v6244);
                            float v6247 = (v6157 * v6241);
                            bool v6248 = (v6157 == 0.0f);
                            bool v6249 = (v6241 == 0.0f);
                            uint v6250 = (v6248 || v6249);
                            v6251 = (v6250 ? 0.0f : v6247);
                            float v6252 = (v6183 * v6241);
                            bool v6253 = (v6183 == 0.0f);
                            uint v6254 = (v6253 || v6249);
                            float v6255 = (v6254 ? 0.0f : v6252);
                            float v6256 = (v6171 * v6246);
                            bool v6257 = (v6171 == 0.0f);
                            bool v6258 = (v6246 == 0.0f);
                            uint v6259 = (v6257 || v6258);
                            v6260 = (v6259 ? 0.0f : v6256);
                            float v6261 = (v6197 * v6246);
                            bool v6262 = (v6197 == 0.0f);
                            uint v6263 = (v6262 || v6258);
                            float v6264 = (v6263 ? 0.0f : v6261);
                            float v6265 = (v6255 * v6255);
                            float v6266 = (v6251 * v6251);
                            bool v6267 = (v6197 < v6171);
                            float v6268 = mad(v6264, v6264, v6265);
                            v6269 = mad(v6260, v6260, v6266);
                            float v6270 = sqrt(v6268);
                            v6271 = sqrt(v6269);
                            float v6272 = asfloat(v6242);
                            float v6273 = (v6272 * v6270);
                            bool v6274 = (v6272 == 0.0f);
                            bool v6275 = (v6270 == 0.0f);
                            uint v6276 = (v6274 || v6275);
                            float v6277 = (v6276 ? 0.0f : v6273);
                            v6278 = asuint(v6277);
                            uint v6279 = (v6267 || v6243);
                            if (!(v6279)) {
                                // blk 6280 @406
                                uint v6281 = (0x42b17444u + v5873);
                                uint v6282 = (v6281 << 8u);
                                uint v6283 = (v6282 >> 8u);
                                uint v6284 = (0x00c083c5u * v6283);
                                uint v6285 = (v6284 + 0x4937b374u);
                                uint v6286 = (v6281 >> 12u);
                                uint v6287 = (v6285 >> 12u);
                                uint v6288 = (v6286 ^ v6281);
                                uint v6289 = (v6287 ^ v6285);
                                uint v6290 = (v6289 << 8u);
                                uint v6291 = (v6290 >> 8u);
                                uint v6292 = (0x00c083c5u * v6291);
                                uint v6293 = (v6292 + v6288);
                                float v6294 = (v6164 - v6190);
                                uint v6295 = (v6293 >> 12u);
                                uint v6296 = (0x00ffffffu & v6293);
                                float v6297 = mad(v6222, v6294, v6190);
                                uint v6298 = (v6296 ^ v6295);
                                float v6299 = (float)(v6298);
                                float v6300 = (asfloat(0x33800000u) * v6299);
                                bool v6301 = (0.5f > v6300);
                                float v6302 = (-v6297);
                                float v6303 = (v6301 ? v6297 : v6302);
                                v6304 = asuint(v6303);
                                v6307 = v6304;
                                v6308 = 0u;
                            } else {
                                // blk 6305 @407
                                v6307 = v6228;
                                v6308 = v6278;
                            }
                            // blk 6306 @408
                            float v6309 = rsqrt(v6269);
                            float v6310 = asfloat(v6308);
                            float v6311 = (v6271 - v6310);
                            bool v6312 = (asfloat(0x38d1b717u) < v6269);
                            float v6313 = sqrt(v6224);
                            float v6314 = (v6309 * v6251);
                            bool v6315 = (v6309 == 0.0f);
                            bool v6316 = (v6251 == 0.0f);
                            uint v6317 = (v6315 || v6316);
                            float v6318 = (v6317 ? 0.0f : v6314);
                            uint v6319 = asuint(v6318);
                            float v6320 = (v6309 * v6260);
                            bool v6321 = (v6260 == 0.0f);
                            uint v6322 = (v6315 || v6321);
                            float v6323 = (v6322 ? 0.0f : v6320);
                            uint v6324 = asuint(v6323);
                            float v6325 = mad(v6313, v6311, v6310);
                            v6326 = asuint(v6325);
                            uint v6327 = (v6312 ? v6319 : 0u);
                            v6328 = (v6312 ? v6324 : 0u);
                            float v6329 = asfloat(v6327);
                            float v6330 = (v6329 * v6325);
                            bool v6331 = (v6329 == 0.0f);
                            bool v6332 = (v6325 == 0.0f);
                            uint v6333 = (v6331 || v6332);
                            float v6334 = (v6333 ? 0.0f : v6330);
                            v6335 = asuint(v6334);
                            v7510 = v6328;
                            v7511 = v6307;
                            v7512 = v6335;
                            v7513 = v6326;
                        } else {
                            // blk 6336 @409
                            bool v6337 = (v5864 != 1u);
                            if (!(v6337)) {
                                // blk 6338 @410
                                uint v6339 = (v5872 + 0x4cdf5a75u);
                                uint v6340 = (v6339 << 8u);
                                uint v6341 = (v6340 >> 8u);
                                uint v6342 = (0x00c083c5u * v6341);
                                uint v6343 = (v6342 + 0x3c6ef35fu);
                                uint v6344 = (v6343 << 8u);
                                uint v6345 = (v6344 >> 8u);
                                uint v6346 = (0x00793ec3u * v6345);
                                uint v6347 = (v6346 + v5873);
                                uint v6348 = (v6347 << 8u);
                                uint v6349 = (v6348 >> 8u);
                                uint v6350 = (v6349 * v6345);
                                uint v6351 = (v6350 + 0x4b793ec3u);
                                uint v6352 = (v6347 >> 12u);
                                uint v6353 = (v3458 + v41);
                                bool v6354 = (v6353 < v41);
                                uint v6355 = (v6354 ? v3458 : v6353);
                                uint v6356 = min(v6355, 0x7fffffc0u);
                                ByteAddressBuffer _h282 = ResourceDescriptorHeap[v29];
                                float4 v6357 = float4(asfloat(_h282.Load(v6356)), 0.0f, 0.0f, 0.0f);
                                float v6358 = v6357.x;
                                uint v6359 = (v6351 << 8u);
                                uint v6360 = (v6359 >> 8u);
                                uint v6361 = (v6349 * v6360);
                                uint v6362 = (v6361 + v6343);
                                uint v6363 = (v6351 >> 12u);
                                uint v6364 = (v6352 ^ v6347);
                                uint v6365 = (v6362 >> 12u);
                                uint v6366 = (v6363 ^ v6351);
                                uint v6367 = (v6365 ^ v6362);
                                uint v6368 = (v6366 << 8u);
                                uint v6369 = (v6368 >> 8u);
                                uint v6370 = (v6367 << 8u);
                                uint v6371 = (v6370 >> 8u);
                                uint v6372 = (v6369 * v6371);
                                uint v6373 = (v6372 + v6364);
                                uint v6374 = (v6373 << 8u);
                                uint v6375 = (v6374 >> 8u);
                                uint v6376 = (v6375 * v6371);
                                uint v6377 = (v6376 + v6366);
                                uint v6378 = (0x00ffffffu & v6373);
                                uint v6379 = (0x00ffffffu & v6377);
                                uint v6380 = (v6377 << 8u);
                                uint v6381 = (v6380 >> 8u);
                                uint v6382 = (v6375 * v6381);
                                uint v6383 = (v6382 + v6367);
                                float v6384 = (float)(v6379);
                                uint v6385 = (0x00ffffffu & v6383);
                                float v6386 = mad(asfloat(0x34000000u), v6384, -1.0f);
                                float v6387 = (float)(v6385);
                                float v6388 = abs(v6386);
                                float v6389 = mad(v6388, asfloat(0xbc996e30u), asfloat(0x3d981627u));
                                float v6390 = (1.0f - v6388);
                                bool v6391 = !(0.0f <= v6386);
                                float v6392 = (asfloat(0x33800000u) * v6387);
                                uint v6393 = (v3454 + v41);
                                bool v6394 = (v6393 < v41);
                                uint v6395 = (v6394 ? v3454 : v6393);
                                uint v6396 = min(v6395, 0x7fffffc0u);
                                ByteAddressBuffer _h283 = ResourceDescriptorHeap[v29];
                                float4 v6397 = float4(asfloat(_h283.Load(v6396)), 0.0f, 0.0f, 0.0f);
                                float v6398 = v6397.x;
                                float v6399 = mad(v6388, v6389, asfloat(0xbe593484u));
                                float v6400 = sqrt(v6390);
                                float v6401 = mad(v6388, v6399, asfloat(0x3fc90da4u));
                                float v6402 = log2(v6392);
                                float v6403 = (v6400 * v6401);
                                uint v6404 = asuint(v6403);
                                float v6405 = (-v6400);
                                float v6406 = mad(v6405, v6401, asfloat(0x40490fdbu));
                                uint v6407 = asuint(v6406);
                                float v6408 = (float)(v6378);
                                float v6409 = (asfloat(0x3eaaaaabu) * v6402);
                                uint v6410 = (v6391 ? v6407 : v6404);
                                float v6411 = (asfloat(0x33800000u) * v6408);
                                float v6412 = exp2(v6409);
                                float v6413 = asfloat(v6410);
                                float v6414 = (asfloat(0x3e22f983u) * v6413);
                                float v6415 = trunc(v6411);
                                float v6416 = trunc(v6414);
                                float v6417 = (-v6415);
                                float v6418 = mad(asfloat(0x33800000u), v6408, v6417);
                                float v6419 = (v6398 - v6358);
                                float v6420 = (-v6416);
                                float v6421 = mad(v6413, asfloat(0x3e22f983u), v6420);
                                float v6422 = round(v6418);
                                float v6423 = (v6418 - v6422);
                                bool v6424 = (v6418 == 0.0f);
                                float v6425 = (v6424 ? v6418 : v6423);
                                float v6426 = (v6425 * asfloat(0x40c90fdbu));
                                float v6427 = sin(v6426);
                                float v6428 = abs(v6425);
                                bool v6429 = (v6428 == 0.5f);
                                float v6430 = (v6429 ? 0.0f : v6427);
                                float v6431 = mad(v6412, v6419, v6358);
                                float v6432 = round(v6421);
                                float v6433 = (v6421 - v6432);
                                bool v6434 = (v6421 == 0.0f);
                                float v6435 = (v6434 ? v6421 : v6433);
                                float v6436 = (v6435 * asfloat(0x40c90fdbu));
                                float v6437 = sin(v6436);
                                float v6438 = abs(v6435);
                                bool v6439 = (v6438 == 0.5f);
                                float v6440 = (v6439 ? 0.0f : v6437);
                                float v6441 = cos(v6426);
                                bool v6442 = (v6428 == 0.25f);
                                float v6443 = (v6442 ? 0.0f : v6441);
                                float v6444 = (v6440 * v6430);
                                bool v6445 = (v6440 == 0.0f);
                                bool v6446 = (v6430 == 0.0f);
                                uint v6447 = (v6445 || v6446);
                                float v6448 = (v6447 ? 0.0f : v6444);
                                float v6449 = cos(v6436);
                                bool v6450 = (v6438 == 0.25f);
                                float v6451 = (v6450 ? 0.0f : v6449);
                                float v6452 = (v6440 * v6443);
                                bool v6453 = (v6443 == 0.0f);
                                uint v6454 = (v6445 || v6453);
                                float v6455 = (v6454 ? 0.0f : v6452);
                                float v6456 = (v6448 * v6448);
                                float v6457 = mad(v6455, v6455, v6456);
                                float v6458 = mad(v6451, v6451, v6457);
                                float v6459 = rsqrt(v6458);
                                float v6460 = (v6459 * v6455);
                                bool v6461 = (v6459 == 0.0f);
                                bool v6462 = (v6455 == 0.0f);
                                uint v6463 = (v6461 || v6462);
                                float v6464 = (v6463 ? 0.0f : v6460);
                                float v6465 = (v6459 * v6448);
                                bool v6466 = (v6448 == 0.0f);
                                uint v6467 = (v6461 || v6466);
                                float v6468 = (v6467 ? 0.0f : v6465);
                                float v6469 = (v6459 * v6451);
                                bool v6470 = (v6451 == 0.0f);
                                uint v6471 = (v6461 || v6470);
                                float v6472 = (v6471 ? 0.0f : v6469);
                                float v6473 = (v6464 * v6431);
                                bool v6474 = (v6464 == 0.0f);
                                bool v6475 = (v6431 == 0.0f);
                                uint v6476 = (v6474 || v6475);
                                float v6477 = (v6476 ? 0.0f : v6473);
                                v6478 = asuint(v6477);
                                float v6479 = (v6468 * v6431);
                                bool v6480 = (v6468 == 0.0f);
                                uint v6481 = (v6480 || v6475);
                                float v6482 = (v6481 ? 0.0f : v6479);
                                v6483 = asuint(v6482);
                                float v6484 = (v6472 * v6431);
                                bool v6485 = (v6472 == 0.0f);
                                uint v6486 = (v6485 || v6475);
                                float v6487 = (v6486 ? 0.0f : v6484);
                                v6488 = asuint(v6487);
                                v7523 = v6483;
                                v7524 = v6478;
                                v7525 = v6488;
                                break;
                            }
                            // blk 6489 @411
                            uint v6490 = (0xa0fe4aa8u + v5873);
                            uint v6491 = (v3808 & 2u);
                            bool v6492 = (v6491 == 0u);
                            uint v6493 = (v6490 << 8u);
                            uint v6494 = (v6493 >> 8u);
                            uint v6495 = (0x00c083c5u * v6494);
                            uint v6496 = (v6495 + 0x4c39c288u);
                            uint v6497 = (v6490 >> 12u);
                            uint v6498 = (v6496 >> 12u);
                            uint v6499 = (v6497 ^ v6490);
                            uint v6500 = (v6498 ^ v6496);
                            uint v6501 = (v7 + 96u);
                            uint v6502 = (v6501 >> 5u);
                            uint v6503 = (v6502 << 2u);
                            uint v6504 = min(v6503, 0x7fffffc0u);
                            float4 v6505 = float4(asfloat(__res_252.Load(v6504)), 0.0f, 0.0f, 0.0f);
                            float v6506 = v6505.x;
                            uint v6507 = asuint(v6506);
                            uint v6508 = (v6507 >> 31u);
                            bool v6509 = (v6508 != 0u);
                            v6510 = (v6509 ? 1u : v6507);
                            uint v6511 = (v6507 << 4u);
                            uint v6514 = min(v6507, HEAP_VIEW_SLOT);
                            uint v6515 = (v6514 << 2u);
                            uint v6516 = min(v6515, 0x7fffffc0u);
                            float4 v6517 = float4(asfloat(__res_253.Load(v6516)), 0.0f, 0.0f, 0.0f);
                            float v6518 = v6517.x;
                            uint v6519 = asuint(v6518);
                            v6520 = (v6509 ? v6511 : v6519);
                            uint v6521 = min(v6520, 0x7fffffc0u);
                            ByteAddressBuffer _h284 = ResourceDescriptorHeap[v6510];
                            float4 v6522 = float4(asfloat(_h284.Load(v6521)), 0.0f, 0.0f, 0.0f);
                            float v6523 = v6522.x;
                            v6524 = asuint(v6523);
                            uint v6525 = (4u + v6520);
                            bool v6526 = (v6525 < v6520);
                            uint v6527 = (v6526 ? 4u : v6525);
                            uint v6528 = min(v6527, 0x7fffffc0u);
                            ByteAddressBuffer _h285 = ResourceDescriptorHeap[v6510];
                            float4 v6529 = float4(asfloat(_h285.Load(v6528)), 0.0f, 0.0f, 0.0f);
                            float v6530 = v6529.x;
                            v6531 = asuint(v6530);
                            uint v6532 = (8u + v6520);
                            bool v6533 = (v6532 < v6520);
                            uint v6534 = (v6533 ? 8u : v6532);
                            uint v6535 = min(v6534, 0x7fffffc0u);
                            ByteAddressBuffer _h286 = ResourceDescriptorHeap[v6510];
                            float4 v6536 = float4(asfloat(_h286.Load(v6535)), 0.0f, 0.0f, 0.0f);
                            float v6537 = v6536.x;
                            v6538 = asuint(v6537);
                            uint v6539 = (12u + v6520);
                            bool v6540 = (v6539 < v6520);
                            uint v6541 = (v6540 ? 12u : v6539);
                            uint v6542 = min(v6541, 0x7fffffc0u);
                            ByteAddressBuffer _h287 = ResourceDescriptorHeap[v6510];
                            float4 v6543 = float4(asfloat(_h287.Load(v6542)), 0.0f, 0.0f, 0.0f);
                            float v6544 = v6543.x;
                            v6545 = asuint(v6544);
                            uint v6546 = (64u + v6520);
                            bool v6547 = (v6546 < v6520);
                            uint v6548 = (v6547 ? 64u : v6546);
                            uint v6549 = min(v6548, 0x7fffffc0u);
                            ByteAddressBuffer _h288 = ResourceDescriptorHeap[v6510];
                            float4 v6550 = float4(asfloat(_h288.Load(v6549)), 0.0f, 0.0f, 0.0f);
                            float v6551 = v6550.x;
                            v6552 = asuint(v6551);
                            uint v6553 = (v3458 + v41);
                            bool v6554 = (v6553 < v41);
                            uint v6555 = (v6554 ? v3458 : v6553);
                            uint v6556 = min(v6555, 0x7fffffc0u);
                            ByteAddressBuffer _h289 = ResourceDescriptorHeap[v29];
                            float4 v6557 = float4(asfloat(_h289.Load(v6556)), 0.0f, 0.0f, 0.0f);
                            v6558 = v6557.x;
                            uint v6559 = (v3458 + 4u);
                            uint v6560 = (v6559 + v41);
                            bool v6561 = (v6560 < v41);
                            uint v6562 = (v6561 ? v6559 : v6560);
                            uint v6563 = min(v6562, 0x7fffffc0u);
                            ByteAddressBuffer _h290 = ResourceDescriptorHeap[v29];
                            float4 v6564 = float4(asfloat(_h290.Load(v6563)), 0.0f, 0.0f, 0.0f);
                            v6565 = v6564.x;
                            uint v6566 = (v3458 + 8u);
                            uint v6567 = (v6566 + v41);
                            bool v6568 = (v6567 < v41);
                            uint v6569 = (v6568 ? v6566 : v6567);
                            uint v6570 = min(v6569, 0x7fffffc0u);
                            ByteAddressBuffer _h291 = ResourceDescriptorHeap[v29];
                            float4 v6571 = float4(asfloat(_h291.Load(v6570)), 0.0f, 0.0f, 0.0f);
                            v6572 = v6571.x;
                            uint v6573 = (v6500 << 8u);
                            uint v6574 = (v6573 >> 8u);
                            uint v6575 = (0x00c083c5u * v6574);
                            v6576 = (v6575 + v6499);
                            uint v6577 = (v3454 + v41);
                            bool v6578 = (v6577 < v41);
                            uint v6579 = (v6578 ? v3454 : v6577);
                            uint v6580 = min(v6579, 0x7fffffc0u);
                            ByteAddressBuffer _h292 = ResourceDescriptorHeap[v29];
                            float4 v6581 = float4(asfloat(_h292.Load(v6580)), 0.0f, 0.0f, 0.0f);
                            v6582 = v6581.x;
                            uint v6583 = (v3454 + 4u);
                            uint v6584 = (v6583 + v41);
                            bool v6585 = (v6584 < v41);
                            uint v6586 = (v6585 ? v6583 : v6584);
                            uint v6587 = min(v6586, 0x7fffffc0u);
                            ByteAddressBuffer _h293 = ResourceDescriptorHeap[v29];
                            float4 v6588 = float4(asfloat(_h293.Load(v6587)), 0.0f, 0.0f, 0.0f);
                            v6589 = v6588.x;
                            uint v6590 = (v3454 + 8u);
                            uint v6591 = (v6590 + v41);
                            bool v6592 = (v6591 < v41);
                            uint v6593 = (v6592 ? v6590 : v6591);
                            uint v6594 = min(v6593, 0x7fffffc0u);
                            ByteAddressBuffer _h294 = ResourceDescriptorHeap[v29];
                            float4 v6595 = float4(asfloat(_h294.Load(v6594)), 0.0f, 0.0f, 0.0f);
                            v6596 = v6595.x;
                            uint v6597 = (v6576 << 8u);
                            uint v6598 = (v6597 >> 8u);
                            uint v6599 = (0x00c083c5u * v6598);
                            uint v6600 = (v6599 + v6500);
                            uint v6601 = (v6600 >> 12u);
                            uint v6602 = (0x00ffffffu & v6600);
                            uint v6603 = (v6602 ^ v6601);
                            float v6604 = (float)(v6603);
                            v6605 = (asfloat(0x33800000u) * v6604);
                            if (!(v6492)) {
                                // blk 6606 @412
                                uint v6607 = (48u + v6520);
                                bool v6608 = (v6607 < v6520);
                                uint v6609 = (v6608 ? 48u : v6607);
                                uint v6610 = min(v6609, 0x7fffffc0u);
                                ByteAddressBuffer _h295 = ResourceDescriptorHeap[v6510];
                                float4 v6611 = float4(asfloat(_h295.Load(v6610)), 0.0f, 0.0f, 0.0f);
                                float v6612 = v6611.x;
                                uint v6613 = asuint(v6612);
                                float v6614 = (float)(v6613);
                                uint v6615 = (0u - v6613);
                                float v6616 = (1.0f / v6614);
                                float v6617 = (asfloat(0x4f7ffffeu) * v6616);
                                uint v6618 = (uint)(v6617);
                                uint v6619 = WaveReadLaneFirst(v6618);
                                uint v6620 = (v6615 * v6619);
                                uint64_t v6621 = (uint64_t)(v6619);
                                uint64_t v6622 = (uint64_t)(v6620);
                                uint64_t v6623 = (v6621 * v6622);
                                uint64_t v6624 = (v6623 >> 32ULL);
                                uint v6625 = (uint)(v6624);
                                uint v6626 = (v6619 + v6625);
                                uint64_t v6627 = (uint64_t)(v91);
                                uint64_t v6628 = (uint64_t)(v6626);
                                uint64_t v6629 = (v6627 * v6628);
                                uint64_t v6630 = (v6629 >> 32ULL);
                                uint v6631 = (uint)(v6630);
                                uint v6632 = (v6631 * v6613);
                                uint v6633 = (v91 - v6632);
                                uint v6634 = (v6633 - v6613);
                                bool v6635 = (v6613 <= v6633);
                                uint v6636 = (v6635 ? v6634 : v6633);
                                uint v6637 = (v6636 - v6613);
                                bool v6638 = (v6613 <= v6636);
                                v6639 = (v6638 ? v6637 : v6636);
                                v6732 = v6639;
                            } else {
                                // blk 6640 @413
                                uint v6641 = (v6576 >> 12u);
                                uint v6642 = (0x00ffffffu & v6576);
                                uint v6643 = (v6642 ^ v6641);
                                float v6644 = (float)(v6643);
                                v6645 = (asfloat(0x33800000u) * v6644);
                                uint v6646 = (v3356 + v41);
                                bool v6647 = (v6646 < v41);
                                uint v6648 = (v6647 ? v3356 : v6646);
                                uint v6649 = min(v6648, 0x7fffffc0u);
                                ByteAddressBuffer _h296 = ResourceDescriptorHeap[v29];
                                float4 v6650 = float4(asfloat(_h296.Load(v6649)), 0.0f, 0.0f, 0.0f);
                                float v6651 = v6650.x;
                                uint v6652 = asuint(v6651);
                                float v6653 = (float)(v6652);
                                float v6654 = (v6653 * v6645);
                                bool v6655 = (v6653 == 0.0f);
                                bool v6656 = (v6645 == 0.0f);
                                uint v6657 = (v6655 || v6656);
                                float v6658 = (v6657 ? 0.0f : v6654);
                                uint v6659 = asuint((int)(v6658));
                                uint v6660 = (v7 + 128u);
                                uint v6661 = (v6660 >> 5u);
                                uint v6662 = (v6661 << 2u);
                                uint v6663 = min(v6662, 0x7fffffc0u);
                                float4 v6664 = float4(asfloat(__res_252.Load(v6663)), 0.0f, 0.0f, 0.0f);
                                float v6665 = v6664.x;
                                uint v6666 = asuint(v6665);
                                uint v6669 = min(v6659, 0x07ffffffu);
                                Buffer<float4> _h297 = ResourceDescriptorHeap[v6666];
                                float4 v6670 = _h297.Load(v6669);
                                float v6671 = v6670.x;
                                v6672 = asuint(v6671);
                                v6674 = 0u;
                                v6675 = 0u;
                                v6676 = v6672;
                                while (true) { // loop L6673
                                    uint v6702 = 0u;
                                    uint v6704 = 0u;
                                    uint v10461 = 0u;
                                    uint v10462 = 0u;
                                    uint v10463 = 0u;
                                    // blk 6673 @414
                                    uint v6677 = (v7 + 160u);
                                    uint v6678 = (v6677 >> 5u);
                                    uint v6679 = (v6678 << 2u);
                                    uint v6680 = min(v6679, 0x7fffffc0u);
                                    float4 v6681 = float4(asfloat(__res_252.Load(v6680)), 0.0f, 0.0f, 0.0f);
                                    float v6682 = v6681.x;
                                    uint v6683 = asuint(v6682);
                                    uint v6686 = min(v6676, 0x07ffffffu);
                                    Buffer<float4> _h298 = ResourceDescriptorHeap[v6683];
                                    float4 v6687 = _h298.Load(v6686);
                                    float v6688 = v6687.x;
                                    bool v6689 = (v6688 < v6645);
                                    if (!(v6689)) {
                                        // blk 6690 @415
                                        v6704 = 0u;
                                    } else {
                                        // blk 6691 @416
                                        bool v6692 = (asint(v6675) < asint(20u));
                                        uint v6693 = (v3355 + v41);
                                        bool v6694 = (v6693 < v41);
                                        uint v6695 = (v6694 ? v3355 : v6693);
                                        uint v6696 = min(v6695, 0x7fffffc0u);
                                        ByteAddressBuffer _h299 = ResourceDescriptorHeap[v29];
                                        float4 v6697 = float4(asfloat(_h299.Load(v6696)), 0.0f, 0.0f, 0.0f);
                                        float v6698 = v6697.x;
                                        uint v6699 = asuint(v6698);
                                        bool v6700 = (v6699 > v6676);
                                        uint v6701 = (v6700 && v6692);
                                        v6702 = (v6701 ? 0xffffffffu : 0u);
                                        v6704 = v6702;
                                    }
                                    // blk 6703 @417
                                    bool v6705 = (0xffffffffu == v6704);
                                    if (!(v6705)) {
                                        break;
                                    }
                                    // blk 10460 @418
                                    v10461 = (1u + v6676);
                                    v10462 = (v6675 + 1u);
                                    v10463 = (v6674 + 1u);
                                    bool v10464 = (v10463 < 4096u);
                                    if (v10464) {
                                        v6674 = v10463;
                                        v6675 = v10462;
                                        v6676 = v10461;
                                        continue;
                                    } else {
                                        return;
                                    }
                                } // end while L6673
                                // blk 6706 @419
                                v6707 = (0xffffffffu + v6676);
                                uint v6708 = (v3355 + v41);
                                bool v6709 = (v6708 < v41);
                                uint v6710 = (v6709 ? v3355 : v6708);
                                uint v6711 = min(v6710, 0x7fffffc0u);
                                ByteAddressBuffer _h300 = ResourceDescriptorHeap[v29];
                                float4 v6712 = float4(asfloat(_h300.Load(v6711)), 0.0f, 0.0f, 0.0f);
                                float v6713 = v6712.x;
                                uint v6714 = asuint(v6713);
                                v6715 = (v6714 > v6707);
                                if (!(v6715)) {
                                    // blk 6716 @420
                                    v6728 = v6707;
                                } else {
                                    // blk 6717 @421
                                    uint v6718 = (v3354 + v41);
                                    bool v6719 = (v6718 < v41);
                                    uint v6720 = (v6719 ? v3354 : v6718);
                                    uint v6721 = min(v6720, 0x7fffffc0u);
                                    ByteAddressBuffer _h301 = ResourceDescriptorHeap[v29];
                                    float4 v6722 = float4(asfloat(_h301.Load(v6721)), 0.0f, 0.0f, 0.0f);
                                    float v6723 = v6722.x;
                                    uint v6724 = asuint(v6723);
                                    bool v6725 = (v6724 <= v6707);
                                    v6726 = (v6725 ? 0u : v6707);
                                    v6728 = v6726;
                                }
                                // blk 6727 @422
                                uint v6729 = (v6715 != true);
                                v6730 = (v6729 ? 0u : v6728);
                                v6732 = v6730;
                            }
                            // blk 6731 @423
                            uint v6733 = (v6552 & 8u);
                            v6734 = (v6524 << 5u);
                            bool v6735 = (v6733 == 0u);
                            uint v6736 = (v5869 * 0x915f77f5u);
                            uint v6737 = (0x220130b0u + v6736);
                            uint v6738 = (v6737 * 0x915f77f5u);
                            uint v6739 = (v6737 >> 16u);
                            uint v6740 = (0xbaa3426du + v6738);
                            uint v6741 = (v6740 >> 16u);
                            uint v6742 = (v6741 ^ v6740);
                            uint v6743 = (v6742 * 0x915f77f5u);
                            uint v6744 = (v6739 ^ v6737);
                            uint v6745 = (v6744 + v6743);
                            uint v6746 = (v6745 >> 16u);
                            uint v6747 = (v6746 ^ v6745);
                            uint v6748 = (v6747 * 0x915f77f5u);
                            uint v6749 = (0xde475386u + v6748);
                            uint v6750 = (v6749 * 0x915f77f5u);
                            uint v6751 = (v6749 >> 16u);
                            uint v6752 = (0x22e0122bu + v6750);
                            uint v6753 = (v6752 >> 16u);
                            uint v6754 = (v6753 ^ v6752);
                            uint v6755 = (v6754 * 0x915f77f5u);
                            uint v6756 = (v6751 ^ v6749);
                            uint v6757 = (v6756 + v6755);
                            uint v6758 = (61u ^ v6757);
                            uint v6759 = (v6758 << 3u);
                            uint v6760 = (v6759 + v6758);
                            uint v6761 = (v6760 >> 4u);
                            uint v6762 = (v6761 ^ v6760);
                            uint v6763 = (v6762 * 0x27d4eb2du);
                            uint v6764 = (v6763 >> 15u);
                            uint v6765 = (v6764 ^ v6763);
                            uint v6766 = (v6765 << 16u);
                            uint v6767 = (v6766 >> 16u);
                            float v6768 = (float)(v6767);
                            uint v6769 = (v6765 >> 16u);
                            float v6770 = (float)(v6769);
                            float v6771 = (asfloat(0x37800080u) * v6768);
                            uint v6772 = asuint(v6771);
                            float v6773 = (v6768 + v6770);
                            float v6774 = mad(asfloat(0xb7800080u), v6768, 1.0f);
                            uint v6775 = asuint(v6774);
                            float v6776 = mad(asfloat(0xb7800080u), v6770, 1.0f);
                            uint v6777 = asuint(v6776);
                            float v6778 = (asfloat(0x37800080u) * v6773);
                            bool v6779 = (1.0f < v6778);
                            float v6780 = (asfloat(0x37800080u) * v6770);
                            uint v6781 = asuint(v6780);
                            uint v6782 = (v6779 ? v6775 : v6772);
                            uint v6783 = (v6779 ? v6777 : v6781);
                            float v6784 = asfloat(v6782);
                            float v6785 = (1.0f - v6784);
                            v6786 = (v3826 ? 0x3eaaaaabu : v6782);
                            float v6787 = asfloat(v6783);
                            float v6788 = (v6785 - v6787);
                            uint v6789 = asuint(v6788);
                            v6790 = (v3826 ? 0x3eaaaaabu : v6783);
                            v6791 = (v3826 ? 0x3eaaaaabu : v6789);
                            if (!(v6735)) {
                                // blk 6792 @424
                                v6793 = (v6734 >> 5u);
                                uint v6794 = min(v6793, HEAP_VIEW_SLOT);
                                uint v6795 = (v6794 << 2u);
                                v6796 = min(v6795, 0x7fffffc0u);
                                float4 v6797 = float4(asfloat(__res_255.Load(v6796)), 0.0f, 0.0f, 0.0f);
                                float v6798 = v6797.x;
                                uint v6799 = asuint(v6798);
                                v6800 = (v6799 & 0x3fffffffu);
                                v6801 = (v6800 != 0u);
                                if (v6801) {
                                    // blk 6802 @425
                                    float4 v6805 = float4(asfloat(__res_253.Load(v6796)), 0.0f, 0.0f, 0.0f);
                                    float v6806 = v6805.x;
                                    uint v6807 = asuint(v6806);
                                    uint v6808 = min(v6807, 0x7fffffc0u);
                                    ByteAddressBuffer _h302 = ResourceDescriptorHeap[v6793];
                                    float4 v6809 = float4(asfloat(_h302.Load(v6808)), 0.0f, 0.0f, 0.0f);
                                    float v6810 = v6809.x;
                                    v6811 = asuint(v6810);
                                    uint v6812 = (4u + v6807);
                                    bool v6813 = (v6812 < v6807);
                                    uint v6814 = (v6813 ? 4u : v6812);
                                    uint v6815 = min(v6814, 0x7fffffc0u);
                                    ByteAddressBuffer _h303 = ResourceDescriptorHeap[v6793];
                                    float4 v6816 = float4(asfloat(_h303.Load(v6815)), 0.0f, 0.0f, 0.0f);
                                    float v6817 = v6816.x;
                                    v6818 = asuint(v6817);
                                    v6820 = v6811;
                                    v6821 = v6818;
                                } else {
                                    v6820 = 0u;
                                    v6821 = 0u;
                                }
                                // blk 6819 @426
                                v6822 = (v6800 == 0u);
                                if (v6822) {
                                    // blk 6823 @427
                                    ConstantBuffer<CB64K> _h304 = ResourceDescriptorHeap[v6793];
                                    uint4 v6826 = _h304.v[0u];
                                    v6827 = v6826.x;
                                    v6828 = v6826.y;
                                    v6830 = v6827;
                                    v6831 = v6828;
                                } else {
                                    v6830 = v6820;
                                    v6831 = v6821;
                                }
                                // blk 6829 @428
                                uint v6832 = (v6830 << 4u);
                                uint v6833 = (v6831 << 2u);
                                uint v6834 = (v6832 & 0x001ffff0u);
                                uint v6835 = (v6834 | 12u);
                                v6836 = (v6835 + v6833);
                                if (v6801) {
                                    // blk 6837 @429
                                    float4 v6840 = float4(asfloat(__res_253.Load(v6796)), 0.0f, 0.0f, 0.0f);
                                    float v6841 = v6840.x;
                                    uint v6842 = asuint(v6841);
                                    uint v6843 = min(v6842, 0x7fffffc0u);
                                    ByteAddressBuffer _h305 = ResourceDescriptorHeap[v6793];
                                    float4 v6844 = float4(asfloat(_h305.Load(v6843)), 0.0f, 0.0f, 0.0f);
                                    float v6845 = v6844.x;
                                    v6846 = asuint(v6845);
                                    v6848 = v6846;
                                } else {
                                    v6848 = 0u;
                                }
                                // blk 6847 @430
                                if (v6822) {
                                    // blk 6849 @431
                                    ConstantBuffer<CB64K> _h306 = ResourceDescriptorHeap[v6793];
                                    uint4 v6852 = _h306.v[0u];
                                    v6853 = v6852.x;
                                    v6855 = v6853;
                                } else {
                                    v6855 = v6848;
                                }
                                // blk 6854 @432
                                uint v6856 = (v6855 << 4u);
                                uint v6857 = (v6856 & 0x001ffff0u);
                                uint v6858 = (v6857 | 12u);
                                uint v6859 = (v6732 << 2u);
                                uint v6860 = (v6859 + v6858);
                                float4 v6861 = float4(asfloat(__res_253.Load(v6796)), 0.0f, 0.0f, 0.0f);
                                float v6862 = v6861.x;
                                uint v6863 = asuint(v6862);
                                uint v6864 = (v6860 + v6863);
                                bool v6865 = (v6864 < v6863);
                                uint v6866 = (v6865 ? v6860 : v6864);
                                uint v6869 = min(v6866, 0x7fffffc0u);
                                ByteAddressBuffer _h307 = ResourceDescriptorHeap[v6793];
                                float4 v6870 = float4(asfloat(_h307.Load(v6869)), 0.0f, 0.0f, 0.0f);
                                float v6871 = v6870.x;
                                uint v6872 = asuint(v6871);
                                uint v6873 = (v6872 >> 17u);
                                uint v6874 = (v6872 << 1u);
                                uint v6875 = (v6872 >> 6u);
                                uint v6876 = (v6872 >> 13u);
                                uint v6877 = (32752u & v6873);
                                uint v6878 = (254u & v6874);
                                uint v6879 = (254u & v6875);
                                uint v6880 = (254u & v6876);
                                uint v6881 = (12u + v6877);
                                uint v6882 = (v6881 + v6863);
                                bool v6883 = (v6882 < v6863);
                                uint v6884 = (v6883 ? v6881 : v6882);
                                uint v6885 = min(v6884, 0x7fffffc0u);
                                ByteAddressBuffer _h308 = ResourceDescriptorHeap[v6793];
                                float4 v6886 = float4(asfloat(_h308.Load2(v6885)), 0.0f, 0.0f);
                                float v6887 = v6886.x;
                                uint v6888 = asuint(v6887);
                                float v6889 = v6886.y;
                                uint v6890 = asuint(v6889);
                                uint v6891 = (65535u & v6890);
                                uint v6892 = (v6888 << 2u);
                                uint v6893 = (v6892 & 65536u);
                                uint v6894 = (v6893 | v6891);
                                uint v6895 = (v6894 << 1u);
                                uint v6896 = (v6895 + v6836);
                                uint v6897 = (v6896 + v6878);
                                uint v6898 = (v6896 + v6879);
                                uint v6899 = (v6896 + v6880);
                                uint v6900 = (0x7ffffffcu & v6897);
                                uint v6901 = (0x7ffffffcu & v6898);
                                uint v6902 = (0x7ffffffcu & v6899);
                                uint v6903 = (v6897 >> 1u);
                                uint v6904 = (v6899 >> 1u);
                                uint v6905 = (v6900 + v6863);
                                bool v6906 = (v6905 < v6863);
                                uint v6907 = (v6906 ? v6900 : v6905);
                                uint v6908 = min(v6907, 0x7fffffc0u);
                                ByteAddressBuffer _h309 = ResourceDescriptorHeap[v6793];
                                float4 v6909 = float4(asfloat(_h309.Load(v6908)), 0.0f, 0.0f, 0.0f);
                                float v6910 = v6909.x;
                                uint v6911 = asuint(v6910);
                                uint v6912 = (v6901 + v6863);
                                bool v6913 = (v6912 < v6863);
                                uint v6914 = (v6913 ? v6901 : v6912);
                                uint v6915 = min(v6914, 0x7fffffc0u);
                                ByteAddressBuffer _h310 = ResourceDescriptorHeap[v6793];
                                float4 v6916 = float4(asfloat(_h310.Load(v6915)), 0.0f, 0.0f, 0.0f);
                                float v6917 = v6916.x;
                                uint v6918 = asuint(v6917);
                                uint v6919 = (v6902 + v6863);
                                bool v6920 = (v6919 < v6863);
                                uint v6921 = (v6920 ? v6902 : v6919);
                                uint v6922 = min(v6921, 0x7fffffc0u);
                                ByteAddressBuffer _h311 = ResourceDescriptorHeap[v6793];
                                float4 v6923 = float4(asfloat(_h311.Load(v6922)), 0.0f, 0.0f, 0.0f);
                                float v6924 = v6923.x;
                                uint v6925 = asuint(v6924);
                                uint v6926 = (1u & v6903);
                                uint v6927 = (1u & v6904);
                                bool v6928 = (1u == v6926);
                                uint v6929 = (v6911 >> 16u);
                                uint v6930 = (65535u & v6911);
                                uint v6931 = (v6918 >> 16u);
                                v6932 = (v6928 ? v6929 : v6930);
                                uint v6933 = (v6898 >> 1u);
                                uint v6934 = (65535u & v6918);
                                uint v6935 = (1u & v6933);
                                bool v6936 = (1u == v6935);
                                uint v6937 = (65535u & v6925);
                                v6938 = (v6936 ? v6931 : v6934);
                                uint v6939 = (v6925 >> 16u);
                                bool v6940 = (1u == v6927);
                                v6941 = (v6940 ? v6939 : v6937);
                                v6963 = v6932;
                                v6964 = v6941;
                                v6965 = v6938;
                            } else {
                                // blk 6942 @433
                                uint v6943 = (v6732 << 1u);
                                uint v6944 = (v6943 + v6732);
                                uint v6945 = (1u + v6944);
                                uint v6946 = (2u + v6944);
                                uint v6947 = (v6734 >> 5u);
                                uint v6950 = min(v6945, 0x07ffffffu);
                                Buffer<float4> _h312 = ResourceDescriptorHeap[v6947];
                                float4 v6951 = _h312.Load(v6950);
                                float v6952 = v6951.x;
                                v6953 = asuint(v6952);
                                uint v6954 = min(v6946, 0x07ffffffu);
                                Buffer<float4> _h313 = ResourceDescriptorHeap[v6947];
                                float4 v6955 = _h313.Load(v6954);
                                float v6956 = v6955.x;
                                v6957 = asuint(v6956);
                                uint v6958 = min(v6944, 0x07ffffffu);
                                Buffer<float4> _h314 = ResourceDescriptorHeap[v6947];
                                float4 v6959 = _h314.Load(v6958);
                                float v6960 = v6959.x;
                                v6961 = asuint(v6960);
                                v6963 = v6961;
                                v6964 = v6957;
                                v6965 = v6953;
                            }
                            // blk 6962 @434
                            uint v6966 = (v6963 * v6538);
                            float v6967 = (v6582 - v6558);
                            float v6968 = (v6596 - v6572);
                            float v6969 = (v6589 - v6565);
                            uint v6970 = (v6552 & 2u);
                            v6971 = (v6970 == 0u);
                            float v6972 = mad(v6967, v6605, v6558);
                            v6973 = (v6972 * 2.0f);
                            float v6974 = mad(v6969, v6605, v6565);
                            v6975 = (v6974 * 2.0f);
                            float v6976 = mad(v6968, v6605, v6572);
                            float v6977 = (v6976 * 2.0f);
                            v6978 = asuint(v6977);
                            v6979 = (v6545 + v6966);
                            v6980 = (v6531 << 5u);
                            if (!(v6971)) {
                                // blk 6981 @435
                                v6982 = (v6980 >> 5u);
                                uint v6983 = min(v6982, HEAP_VIEW_SLOT);
                                uint v6984 = (v6983 << 2u);
                                uint v6985 = min(v6984, 0x7fffffc0u);
                                float4 v6986 = float4(asfloat(__res_255.Load(v6985)), 0.0f, 0.0f, 0.0f);
                                float v6987 = v6986.x;
                                uint v6988 = asuint(v6987);
                                v6989 = (v6988 & 0x3fffffffu);
                                float4 v6990 = float4(asfloat(__res_253.Load(v6985)), 0.0f, 0.0f, 0.0f);
                                float v6991 = v6990.x;
                                v6992 = asuint(v6991);
                                uint v6993 = (v6979 + v6992);
                                bool v6994 = (v6993 < v6992);
                                uint v6995 = (v6994 ? v6979 : v6993);
                                uint v6998 = min(v6995, 0x7fffffc0u);
                                ByteAddressBuffer _h315 = ResourceDescriptorHeap[v6982];
                                float4 v6999 = float4(asfloat(_h315.Load2(v6998)), 0.0f, 0.0f);
                                float v7000 = v6999.x;
                                v7001 = asuint(v7000);
                                float v7002 = v6999.y;
                                v7003 = asuint(v7002);
                                v7004 = (v6989 != 0u);
                                if (v7004) {
                                    // blk 7005 @436
                                    uint v7006 = (96u + v6992);
                                    bool v7007 = (v7006 < v6992);
                                    uint v7008 = (v7007 ? 96u : v7006);
                                    uint v7009 = min(v7008, 0x7fffffc0u);
                                    ByteAddressBuffer _h316 = ResourceDescriptorHeap[v6982];
                                    float4 v7010 = float4(asfloat(_h316.Load(v7009)), 0.0f, 0.0f, 0.0f);
                                    float v7011 = v7010.x;
                                    v7012 = asuint(v7011);
                                    uint v7013 = (100u + v6992);
                                    bool v7014 = (v7013 < v6992);
                                    uint v7015 = (v7014 ? 100u : v7013);
                                    uint v7016 = min(v7015, 0x7fffffc0u);
                                    ByteAddressBuffer _h317 = ResourceDescriptorHeap[v6982];
                                    float4 v7017 = float4(asfloat(_h317.Load(v7016)), 0.0f, 0.0f, 0.0f);
                                    float v7018 = v7017.x;
                                    v7019 = asuint(v7018);
                                    uint v7020 = (104u + v6992);
                                    bool v7021 = (v7020 < v6992);
                                    uint v7022 = (v7021 ? 104u : v7020);
                                    uint v7023 = min(v7022, 0x7fffffc0u);
                                    ByteAddressBuffer _h318 = ResourceDescriptorHeap[v6982];
                                    float4 v7024 = float4(asfloat(_h318.Load(v7023)), 0.0f, 0.0f, 0.0f);
                                    float v7025 = v7024.x;
                                    v7026 = asuint(v7025);
                                    uint v7027 = (108u + v6992);
                                    bool v7028 = (v7027 < v6992);
                                    uint v7029 = (v7028 ? 108u : v7027);
                                    uint v7030 = min(v7029, 0x7fffffc0u);
                                    ByteAddressBuffer _h319 = ResourceDescriptorHeap[v6982];
                                    float4 v7031 = float4(asfloat(_h319.Load(v7030)), 0.0f, 0.0f, 0.0f);
                                    float v7032 = v7031.x;
                                    v7033 = asuint(v7032);
                                    v7035 = v7012;
                                    v7036 = v7019;
                                    v7037 = v7026;
                                    v7038 = v7033;
                                } else {
                                    v7035 = 0u;
                                    v7036 = 0u;
                                    v7037 = 0u;
                                    v7038 = 0u;
                                }
                                // blk 7034 @437
                                v7039 = (v6989 == 0u);
                                if (v7039) {
                                    // blk 7040 @438
                                    ConstantBuffer<CB64K> _h320 = ResourceDescriptorHeap[v6982];
                                    uint4 v7042 = _h320.v[6u];
                                    v7043 = v7042.x;
                                    v7044 = v7042.y;
                                    v7045 = v7042.z;
                                    v7046 = v7042.w;
                                    v7048 = v7043;
                                    v7049 = v7044;
                                    v7050 = v7045;
                                    v7051 = v7046;
                                } else {
                                    v7048 = v7035;
                                    v7049 = v7036;
                                    v7050 = v7037;
                                    v7051 = v7038;
                                }
                                // blk 7047 @439
                                if (v7004) {
                                    // blk 7052 @440
                                    uint v7053 = (112u + v6992);
                                    bool v7054 = (v7053 < v6992);
                                    uint v7055 = (v7054 ? 112u : v7053);
                                    uint v7056 = min(v7055, 0x7fffffc0u);
                                    ByteAddressBuffer _h321 = ResourceDescriptorHeap[v6982];
                                    float4 v7057 = float4(asfloat(_h321.Load(v7056)), 0.0f, 0.0f, 0.0f);
                                    float v7058 = v7057.x;
                                    v7059 = asuint(v7058);
                                    uint v7060 = (116u + v6992);
                                    bool v7061 = (v7060 < v6992);
                                    uint v7062 = (v7061 ? 116u : v7060);
                                    uint v7063 = min(v7062, 0x7fffffc0u);
                                    ByteAddressBuffer _h322 = ResourceDescriptorHeap[v6982];
                                    float4 v7064 = float4(asfloat(_h322.Load(v7063)), 0.0f, 0.0f, 0.0f);
                                    float v7065 = v7064.x;
                                    v7066 = asuint(v7065);
                                    uint v7067 = (120u + v6992);
                                    bool v7068 = (v7067 < v6992);
                                    uint v7069 = (v7068 ? 120u : v7067);
                                    uint v7070 = min(v7069, 0x7fffffc0u);
                                    ByteAddressBuffer _h323 = ResourceDescriptorHeap[v6982];
                                    float4 v7071 = float4(asfloat(_h323.Load(v7070)), 0.0f, 0.0f, 0.0f);
                                    float v7072 = v7071.x;
                                    v7073 = asuint(v7072);
                                    v7075 = v7059;
                                    v7076 = v7066;
                                    v7077 = v7073;
                                } else {
                                    v7075 = 0u;
                                    v7076 = 0u;
                                    v7077 = 0u;
                                }
                                // blk 7074 @441
                                if (v7039) {
                                    // blk 7078 @442
                                    ConstantBuffer<CB64K> _h324 = ResourceDescriptorHeap[v6982];
                                    uint4 v7080 = _h324.v[7u];
                                    v7081 = v7080.x;
                                    v7082 = v7080.y;
                                    v7083 = v7080.z;
                                    v7085 = v7081;
                                    v7086 = v7082;
                                    v7087 = v7083;
                                } else {
                                    v7085 = v7075;
                                    v7086 = v7076;
                                    v7087 = v7077;
                                }
                                do { // tgt @447
                                    // blk 7084 @443
                                    bool v7088 = (v7051 == 0u);
                                    uint v7089 = (v7003 << 8u);
                                    uint v7090 = (v7001 >> 8u);
                                    uint v7091 = (v7001 & 255u);
                                    uint v7092 = (v7089 & 0x00ffff00u);
                                    uint v7093 = (v7091 | v7092);
                                    float v7094 = (float)(v7090);
                                    uint v7095 = (v7003 >> 16u);
                                    float v7096 = (float)(v7095);
                                    float v7097 = (float)(v7093);
                                    float v7098 = asfloat(v7085);
                                    float v7099 = asfloat(v7048);
                                    float v7100 = mad(v7094, v7098, v7099);
                                    v7101 = asuint(v7100);
                                    float v7102 = asfloat(v7086);
                                    float v7103 = asfloat(v7049);
                                    float v7104 = mad(v7097, v7102, v7103);
                                    v7105 = asuint(v7104);
                                    float v7106 = asfloat(v7087);
                                    float v7107 = asfloat(v7050);
                                    float v7108 = mad(v7096, v7106, v7107);
                                    v7109 = asuint(v7108);
                                    if (!(v7088)) {
                                        // blk 7110 @444
                                        bool v7111 = (v7051 == 1u);
                                        v7112 = (v7111 ? v7105 : v7101);
                                        v7113 = (v7111 ? v7109 : v7105);
                                        v7114 = (v7111 ? v7101 : v7109);
                                        v7138 = v7112;
                                        v7139 = v7113;
                                        v7140 = v7114;
                                        break;
                                    }
                                    // blk 7115 @445
                                    v7138 = v7109;
                                    v7139 = v7105;
                                    v7140 = v7101;
                                } while (false); // end do @447
                            } else {
                                // blk 7116 @446
                                uint v7117 = (v6980 >> 5u);
                                uint v7118 = min(v7117, HEAP_VIEW_SLOT);
                                uint v7119 = (v7118 << 2u);
                                uint v7120 = min(v7119, 0x7fffffc0u);
                                float4 v7121 = float4(asfloat(__res_253.Load(v7120)), 0.0f, 0.0f, 0.0f);
                                float v7122 = v7121.x;
                                uint v7123 = asuint(v7122);
                                uint v7124 = (v6979 + v7123);
                                bool v7125 = (v7124 < v7123);
                                uint v7126 = (v7125 ? v6979 : v7124);
                                uint v7129 = min(v7126, 0x7fffffc0u);
                                ByteAddressBuffer _h325 = ResourceDescriptorHeap[v7117];
                                float4 v7130 = float4(asfloat(_h325.Load3(v7129)), 0.0f);
                                float v7131 = v7130.x;
                                v7132 = asuint(v7131);
                                float v7133 = v7130.y;
                                v7134 = asuint(v7133);
                                float v7135 = v7130.z;
                                v7136 = asuint(v7135);
                                v7138 = v7132;
                                v7139 = v7134;
                                v7140 = v7136;
                            }
                            // blk 7137 @447
                            uint v7141 = (v6965 * v6538);
                            v7142 = (v6545 + v7141);
                            if (!(v6971)) {
                                // blk 7143 @448
                                v7144 = (v6980 >> 5u);
                                uint v7145 = min(v7144, HEAP_VIEW_SLOT);
                                uint v7146 = (v7145 << 2u);
                                uint v7147 = min(v7146, 0x7fffffc0u);
                                float4 v7148 = float4(asfloat(__res_255.Load(v7147)), 0.0f, 0.0f, 0.0f);
                                float v7149 = v7148.x;
                                uint v7150 = asuint(v7149);
                                v7151 = (v7150 & 0x3fffffffu);
                                float4 v7152 = float4(asfloat(__res_253.Load(v7147)), 0.0f, 0.0f, 0.0f);
                                float v7153 = v7152.x;
                                v7154 = asuint(v7153);
                                uint v7155 = (v7142 + v7154);
                                bool v7156 = (v7155 < v7154);
                                uint v7157 = (v7156 ? v7142 : v7155);
                                uint v7160 = min(v7157, 0x7fffffc0u);
                                ByteAddressBuffer _h326 = ResourceDescriptorHeap[v7144];
                                float4 v7161 = float4(asfloat(_h326.Load2(v7160)), 0.0f, 0.0f);
                                float v7162 = v7161.x;
                                v7163 = asuint(v7162);
                                float v7164 = v7161.y;
                                v7165 = asuint(v7164);
                                v7166 = (v7151 != 0u);
                                if (v7166) {
                                    // blk 7167 @449
                                    uint v7168 = (96u + v7154);
                                    bool v7169 = (v7168 < v7154);
                                    uint v7170 = (v7169 ? 96u : v7168);
                                    uint v7171 = min(v7170, 0x7fffffc0u);
                                    ByteAddressBuffer _h327 = ResourceDescriptorHeap[v7144];
                                    float4 v7172 = float4(asfloat(_h327.Load(v7171)), 0.0f, 0.0f, 0.0f);
                                    float v7173 = v7172.x;
                                    v7174 = asuint(v7173);
                                    uint v7175 = (100u + v7154);
                                    bool v7176 = (v7175 < v7154);
                                    uint v7177 = (v7176 ? 100u : v7175);
                                    uint v7178 = min(v7177, 0x7fffffc0u);
                                    ByteAddressBuffer _h328 = ResourceDescriptorHeap[v7144];
                                    float4 v7179 = float4(asfloat(_h328.Load(v7178)), 0.0f, 0.0f, 0.0f);
                                    float v7180 = v7179.x;
                                    v7181 = asuint(v7180);
                                    uint v7182 = (104u + v7154);
                                    bool v7183 = (v7182 < v7154);
                                    uint v7184 = (v7183 ? 104u : v7182);
                                    uint v7185 = min(v7184, 0x7fffffc0u);
                                    ByteAddressBuffer _h329 = ResourceDescriptorHeap[v7144];
                                    float4 v7186 = float4(asfloat(_h329.Load(v7185)), 0.0f, 0.0f, 0.0f);
                                    float v7187 = v7186.x;
                                    v7188 = asuint(v7187);
                                    uint v7189 = (108u + v7154);
                                    bool v7190 = (v7189 < v7154);
                                    uint v7191 = (v7190 ? 108u : v7189);
                                    uint v7192 = min(v7191, 0x7fffffc0u);
                                    ByteAddressBuffer _h330 = ResourceDescriptorHeap[v7144];
                                    float4 v7193 = float4(asfloat(_h330.Load(v7192)), 0.0f, 0.0f, 0.0f);
                                    float v7194 = v7193.x;
                                    v7195 = asuint(v7194);
                                    v7197 = v7174;
                                    v7198 = v7181;
                                    v7199 = v7188;
                                    v7200 = v7195;
                                } else {
                                    v7197 = 0u;
                                    v7198 = 0u;
                                    v7199 = 0u;
                                    v7200 = 0u;
                                }
                                // blk 7196 @450
                                v7201 = (v7151 == 0u);
                                if (v7201) {
                                    // blk 7202 @451
                                    ConstantBuffer<CB64K> _h331 = ResourceDescriptorHeap[v7144];
                                    uint4 v7204 = _h331.v[6u];
                                    v7205 = v7204.x;
                                    v7206 = v7204.y;
                                    v7207 = v7204.z;
                                    v7208 = v7204.w;
                                    v7210 = v7205;
                                    v7211 = v7206;
                                    v7212 = v7207;
                                    v7213 = v7208;
                                } else {
                                    v7210 = v7197;
                                    v7211 = v7198;
                                    v7212 = v7199;
                                    v7213 = v7200;
                                }
                                // blk 7209 @452
                                if (v7166) {
                                    // blk 7214 @453
                                    uint v7215 = (112u + v7154);
                                    bool v7216 = (v7215 < v7154);
                                    uint v7217 = (v7216 ? 112u : v7215);
                                    uint v7218 = min(v7217, 0x7fffffc0u);
                                    ByteAddressBuffer _h332 = ResourceDescriptorHeap[v7144];
                                    float4 v7219 = float4(asfloat(_h332.Load(v7218)), 0.0f, 0.0f, 0.0f);
                                    float v7220 = v7219.x;
                                    v7221 = asuint(v7220);
                                    uint v7222 = (116u + v7154);
                                    bool v7223 = (v7222 < v7154);
                                    uint v7224 = (v7223 ? 116u : v7222);
                                    uint v7225 = min(v7224, 0x7fffffc0u);
                                    ByteAddressBuffer _h333 = ResourceDescriptorHeap[v7144];
                                    float4 v7226 = float4(asfloat(_h333.Load(v7225)), 0.0f, 0.0f, 0.0f);
                                    float v7227 = v7226.x;
                                    v7228 = asuint(v7227);
                                    uint v7229 = (120u + v7154);
                                    bool v7230 = (v7229 < v7154);
                                    uint v7231 = (v7230 ? 120u : v7229);
                                    uint v7232 = min(v7231, 0x7fffffc0u);
                                    ByteAddressBuffer _h334 = ResourceDescriptorHeap[v7144];
                                    float4 v7233 = float4(asfloat(_h334.Load(v7232)), 0.0f, 0.0f, 0.0f);
                                    float v7234 = v7233.x;
                                    v7235 = asuint(v7234);
                                    v7237 = v7221;
                                    v7238 = v7228;
                                    v7239 = v7235;
                                } else {
                                    v7237 = 0u;
                                    v7238 = 0u;
                                    v7239 = 0u;
                                }
                                // blk 7236 @454
                                if (v7201) {
                                    // blk 7240 @455
                                    ConstantBuffer<CB64K> _h335 = ResourceDescriptorHeap[v7144];
                                    uint4 v7242 = _h335.v[7u];
                                    v7243 = v7242.x;
                                    v7244 = v7242.y;
                                    v7245 = v7242.z;
                                    v7247 = v7243;
                                    v7248 = v7244;
                                    v7249 = v7245;
                                } else {
                                    v7247 = v7237;
                                    v7248 = v7238;
                                    v7249 = v7239;
                                }
                                do { // tgt @460
                                    // blk 7246 @456
                                    bool v7250 = (v7213 == 0u);
                                    uint v7251 = (v7165 << 8u);
                                    uint v7252 = (v7163 >> 8u);
                                    uint v7253 = (v7163 & 255u);
                                    uint v7254 = (v7251 & 0x00ffff00u);
                                    uint v7255 = (v7253 | v7254);
                                    float v7256 = (float)(v7252);
                                    uint v7257 = (v7165 >> 16u);
                                    float v7258 = (float)(v7257);
                                    float v7259 = (float)(v7255);
                                    float v7260 = asfloat(v7247);
                                    float v7261 = asfloat(v7210);
                                    float v7262 = mad(v7256, v7260, v7261);
                                    v7263 = asuint(v7262);
                                    float v7264 = asfloat(v7249);
                                    float v7265 = asfloat(v7212);
                                    float v7266 = mad(v7258, v7264, v7265);
                                    v7267 = asuint(v7266);
                                    float v7268 = asfloat(v7248);
                                    float v7269 = asfloat(v7211);
                                    float v7270 = mad(v7259, v7268, v7269);
                                    v7271 = asuint(v7270);
                                    if (!(v7250)) {
                                        // blk 7272 @457
                                        bool v7273 = (v7213 == 1u);
                                        v7274 = (v7273 ? v7271 : v7263);
                                        v7275 = (v7273 ? v7267 : v7271);
                                        v7276 = (v7273 ? v7263 : v7267);
                                        v7300 = v7274;
                                        v7301 = v7275;
                                        v7302 = v7276;
                                        break;
                                    }
                                    // blk 7277 @458
                                    v7300 = v7267;
                                    v7301 = v7271;
                                    v7302 = v7263;
                                } while (false); // end do @460
                            } else {
                                // blk 7278 @459
                                uint v7279 = (v6980 >> 5u);
                                uint v7280 = min(v7279, HEAP_VIEW_SLOT);
                                uint v7281 = (v7280 << 2u);
                                uint v7282 = min(v7281, 0x7fffffc0u);
                                float4 v7283 = float4(asfloat(__res_253.Load(v7282)), 0.0f, 0.0f, 0.0f);
                                float v7284 = v7283.x;
                                uint v7285 = asuint(v7284);
                                uint v7286 = (v7142 + v7285);
                                bool v7287 = (v7286 < v7285);
                                uint v7288 = (v7287 ? v7142 : v7286);
                                uint v7291 = min(v7288, 0x7fffffc0u);
                                ByteAddressBuffer _h336 = ResourceDescriptorHeap[v7279];
                                float4 v7292 = float4(asfloat(_h336.Load3(v7291)), 0.0f);
                                float v7293 = v7292.x;
                                v7294 = asuint(v7293);
                                float v7295 = v7292.y;
                                v7296 = asuint(v7295);
                                float v7297 = v7292.z;
                                v7298 = asuint(v7297);
                                v7300 = v7294;
                                v7301 = v7296;
                                v7302 = v7298;
                            }
                            // blk 7299 @460
                            uint v7303 = (v6964 * v6538);
                            v7304 = (v6545 + v7303);
                            if (!(v6971)) {
                                // blk 7305 @461
                                v7306 = (v6980 >> 5u);
                                uint v7307 = min(v7306, HEAP_VIEW_SLOT);
                                uint v7308 = (v7307 << 2u);
                                uint v7309 = min(v7308, 0x7fffffc0u);
                                float4 v7310 = float4(asfloat(__res_255.Load(v7309)), 0.0f, 0.0f, 0.0f);
                                float v7311 = v7310.x;
                                uint v7312 = asuint(v7311);
                                v7313 = (v7312 & 0x3fffffffu);
                                float4 v7314 = float4(asfloat(__res_253.Load(v7309)), 0.0f, 0.0f, 0.0f);
                                float v7315 = v7314.x;
                                v7316 = asuint(v7315);
                                uint v7317 = (v7304 + v7316);
                                bool v7318 = (v7317 < v7316);
                                uint v7319 = (v7318 ? v7304 : v7317);
                                uint v7322 = min(v7319, 0x7fffffc0u);
                                ByteAddressBuffer _h337 = ResourceDescriptorHeap[v7306];
                                float4 v7323 = float4(asfloat(_h337.Load2(v7322)), 0.0f, 0.0f);
                                float v7324 = v7323.x;
                                v7325 = asuint(v7324);
                                float v7326 = v7323.y;
                                v7327 = asuint(v7326);
                                v7328 = (v7313 != 0u);
                                if (v7328) {
                                    // blk 7329 @462
                                    uint v7330 = (96u + v7316);
                                    bool v7331 = (v7330 < v7316);
                                    uint v7332 = (v7331 ? 96u : v7330);
                                    uint v7333 = min(v7332, 0x7fffffc0u);
                                    ByteAddressBuffer _h338 = ResourceDescriptorHeap[v7306];
                                    float4 v7334 = float4(asfloat(_h338.Load(v7333)), 0.0f, 0.0f, 0.0f);
                                    float v7335 = v7334.x;
                                    v7336 = asuint(v7335);
                                    uint v7337 = (100u + v7316);
                                    bool v7338 = (v7337 < v7316);
                                    uint v7339 = (v7338 ? 100u : v7337);
                                    uint v7340 = min(v7339, 0x7fffffc0u);
                                    ByteAddressBuffer _h339 = ResourceDescriptorHeap[v7306];
                                    float4 v7341 = float4(asfloat(_h339.Load(v7340)), 0.0f, 0.0f, 0.0f);
                                    float v7342 = v7341.x;
                                    v7343 = asuint(v7342);
                                    uint v7344 = (104u + v7316);
                                    bool v7345 = (v7344 < v7316);
                                    uint v7346 = (v7345 ? 104u : v7344);
                                    uint v7347 = min(v7346, 0x7fffffc0u);
                                    ByteAddressBuffer _h340 = ResourceDescriptorHeap[v7306];
                                    float4 v7348 = float4(asfloat(_h340.Load(v7347)), 0.0f, 0.0f, 0.0f);
                                    float v7349 = v7348.x;
                                    v7350 = asuint(v7349);
                                    uint v7351 = (108u + v7316);
                                    bool v7352 = (v7351 < v7316);
                                    uint v7353 = (v7352 ? 108u : v7351);
                                    uint v7354 = min(v7353, 0x7fffffc0u);
                                    ByteAddressBuffer _h341 = ResourceDescriptorHeap[v7306];
                                    float4 v7355 = float4(asfloat(_h341.Load(v7354)), 0.0f, 0.0f, 0.0f);
                                    float v7356 = v7355.x;
                                    v7357 = asuint(v7356);
                                    v7359 = v7336;
                                    v7360 = v7343;
                                    v7361 = v7350;
                                    v7362 = v7357;
                                } else {
                                    v7359 = 0u;
                                    v7360 = 0u;
                                    v7361 = 0u;
                                    v7362 = 0u;
                                }
                                // blk 7358 @463
                                v7363 = (v7313 == 0u);
                                if (v7363) {
                                    // blk 7364 @464
                                    ConstantBuffer<CB64K> _h342 = ResourceDescriptorHeap[v7306];
                                    uint4 v7366 = _h342.v[6u];
                                    v7367 = v7366.x;
                                    v7368 = v7366.y;
                                    v7369 = v7366.z;
                                    v7370 = v7366.w;
                                    v7372 = v7367;
                                    v7373 = v7368;
                                    v7374 = v7369;
                                    v7375 = v7370;
                                } else {
                                    v7372 = v7359;
                                    v7373 = v7360;
                                    v7374 = v7361;
                                    v7375 = v7362;
                                }
                                // blk 7371 @465
                                if (v7328) {
                                    // blk 7376 @466
                                    uint v7377 = (112u + v7316);
                                    bool v7378 = (v7377 < v7316);
                                    uint v7379 = (v7378 ? 112u : v7377);
                                    uint v7380 = min(v7379, 0x7fffffc0u);
                                    ByteAddressBuffer _h343 = ResourceDescriptorHeap[v7306];
                                    float4 v7381 = float4(asfloat(_h343.Load(v7380)), 0.0f, 0.0f, 0.0f);
                                    float v7382 = v7381.x;
                                    v7383 = asuint(v7382);
                                    uint v7384 = (116u + v7316);
                                    bool v7385 = (v7384 < v7316);
                                    uint v7386 = (v7385 ? 116u : v7384);
                                    uint v7387 = min(v7386, 0x7fffffc0u);
                                    ByteAddressBuffer _h344 = ResourceDescriptorHeap[v7306];
                                    float4 v7388 = float4(asfloat(_h344.Load(v7387)), 0.0f, 0.0f, 0.0f);
                                    float v7389 = v7388.x;
                                    v7390 = asuint(v7389);
                                    uint v7391 = (120u + v7316);
                                    bool v7392 = (v7391 < v7316);
                                    uint v7393 = (v7392 ? 120u : v7391);
                                    uint v7394 = min(v7393, 0x7fffffc0u);
                                    ByteAddressBuffer _h345 = ResourceDescriptorHeap[v7306];
                                    float4 v7395 = float4(asfloat(_h345.Load(v7394)), 0.0f, 0.0f, 0.0f);
                                    float v7396 = v7395.x;
                                    v7397 = asuint(v7396);
                                    v7399 = v7383;
                                    v7400 = v7390;
                                    v7401 = v7397;
                                } else {
                                    v7399 = 0u;
                                    v7400 = 0u;
                                    v7401 = 0u;
                                }
                                // blk 7398 @467
                                if (v7363) {
                                    // blk 7402 @468
                                    ConstantBuffer<CB64K> _h346 = ResourceDescriptorHeap[v7306];
                                    uint4 v7404 = _h346.v[7u];
                                    v7405 = v7404.x;
                                    v7406 = v7404.y;
                                    v7407 = v7404.z;
                                    v7409 = v7405;
                                    v7410 = v7406;
                                    v7411 = v7407;
                                } else {
                                    v7409 = v7399;
                                    v7410 = v7400;
                                    v7411 = v7401;
                                }
                                do { // tgt @473
                                    // blk 7408 @469
                                    bool v7412 = (v7375 == 0u);
                                    uint v7413 = (v7327 << 8u);
                                    uint v7414 = (v7325 >> 8u);
                                    uint v7415 = (v7327 >> 16u);
                                    float v7416 = (float)(v7415);
                                    uint v7417 = (v7325 & 255u);
                                    uint v7418 = (v7413 & 0x00ffff00u);
                                    uint v7419 = (v7417 | v7418);
                                    float v7420 = (float)(v7414);
                                    float v7421 = (float)(v7419);
                                    float v7422 = asfloat(v7409);
                                    float v7423 = asfloat(v7372);
                                    float v7424 = mad(v7420, v7422, v7423);
                                    v7425 = asuint(v7424);
                                    float v7426 = asfloat(v7411);
                                    float v7427 = asfloat(v7374);
                                    float v7428 = mad(v7416, v7426, v7427);
                                    v7429 = asuint(v7428);
                                    float v7430 = asfloat(v7410);
                                    float v7431 = asfloat(v7373);
                                    float v7432 = mad(v7421, v7430, v7431);
                                    v7433 = asuint(v7432);
                                    if (!(v7412)) {
                                        // blk 7434 @470
                                        bool v7435 = (v7375 == 1u);
                                        v7436 = (v7435 ? v7433 : v7425);
                                        v7437 = (v7435 ? v7429 : v7433);
                                        v7438 = (v7435 ? v7425 : v7429);
                                        v7462 = v7436;
                                        v7463 = v7437;
                                        v7464 = v7438;
                                        break;
                                    }
                                    // blk 7439 @471
                                    v7462 = v7429;
                                    v7463 = v7433;
                                    v7464 = v7425;
                                } while (false); // end do @473
                            } else {
                                // blk 7440 @472
                                uint v7441 = (v6980 >> 5u);
                                uint v7442 = min(v7441, HEAP_VIEW_SLOT);
                                uint v7443 = (v7442 << 2u);
                                uint v7444 = min(v7443, 0x7fffffc0u);
                                float4 v7445 = float4(asfloat(__res_253.Load(v7444)), 0.0f, 0.0f, 0.0f);
                                float v7446 = v7445.x;
                                uint v7447 = asuint(v7446);
                                uint v7448 = (v7304 + v7447);
                                bool v7449 = (v7448 < v7447);
                                uint v7450 = (v7449 ? v7304 : v7448);
                                uint v7453 = min(v7450, 0x7fffffc0u);
                                ByteAddressBuffer _h347 = ResourceDescriptorHeap[v7441];
                                float4 v7454 = float4(asfloat(_h347.Load3(v7453)), 0.0f);
                                float v7455 = v7454.x;
                                v7456 = asuint(v7455);
                                float v7457 = v7454.y;
                                v7458 = asuint(v7457);
                                float v7459 = v7454.z;
                                v7460 = asuint(v7459);
                                v7462 = v7456;
                                v7463 = v7458;
                                v7464 = v7460;
                            }
                            // blk 7461 @473
                            float v7465 = asfloat(v7138);
                            float v7466 = asfloat(v6786);
                            float v7467 = (v7465 * v7466);
                            bool v7468 = (v7465 == 0.0f);
                            bool v7469 = (v7466 == 0.0f);
                            uint v7470 = (v7468 || v7469);
                            float v7471 = (v7470 ? 0.0f : v7467);
                            float v7472 = asfloat(v7139);
                            float v7473 = (v7472 * v7466);
                            bool v7474 = (v7472 == 0.0f);
                            uint v7475 = (v7474 || v7469);
                            float v7476 = (v7475 ? 0.0f : v7473);
                            float v7477 = asfloat(v7140);
                            float v7478 = (v7477 * v7466);
                            bool v7479 = (v7477 == 0.0f);
                            uint v7480 = (v7479 || v7469);
                            float v7481 = (v7480 ? 0.0f : v7478);
                            float v7482 = asfloat(v7300);
                            float v7483 = asfloat(v6790);
                            float v7484 = mad(v7482, v7483, v7471);
                            float v7485 = asfloat(v7301);
                            float v7486 = mad(v7485, v7483, v7476);
                            float v7487 = asfloat(v7302);
                            float v7488 = mad(v7487, v7483, v7481);
                            float v7489 = asfloat(v7462);
                            float v7490 = asfloat(v6791);
                            float v7491 = mad(v7489, v7490, v7484);
                            float v7492 = asfloat(v7463);
                            float v7493 = mad(v7492, v7490, v7486);
                            float v7494 = asfloat(v7464);
                            float v7495 = mad(v7494, v7490, v7488);
                            v7496 = asuint(v7495);
                            float v7497 = (v6973 * v7491);
                            bool v7498 = (v6973 == 0.0f);
                            bool v7499 = (v7491 == 0.0f);
                            uint v7500 = (v7498 || v7499);
                            float v7501 = (v7500 ? 0.0f : v7497);
                            v7502 = asuint(v7501);
                            float v7503 = (v6975 * v7493);
                            bool v7504 = (v6975 == 0.0f);
                            bool v7505 = (v7493 == 0.0f);
                            uint v7506 = (v7504 || v7505);
                            float v7507 = (v7506 ? 0.0f : v7503);
                            v7508 = asuint(v7507);
                            v7510 = v6978;
                            v7511 = v7508;
                            v7512 = v7502;
                            v7513 = v7496;
                        }
                        // blk 7509 @474
                        float v7514 = asfloat(v7510);
                        float v7515 = asfloat(v7513);
                        float v7516 = (v7514 * v7515);
                        bool v7517 = (v7514 == 0.0f);
                        bool v7518 = (v7515 == 0.0f);
                        uint v7519 = (v7517 || v7518);
                        float v7520 = (v7519 ? 0.0f : v7516);
                        v7521 = asuint(v7520);
                        v7523 = v7511;
                        v7524 = v7512;
                        v7525 = v7521;
                    } while (false); // end do @475
                }
                // blk 7522 @475
                uint v7526 = (v3453 + v41);
                bool v7527 = (v7526 < v41);
                uint v7528 = (v7527 ? v3453 : v7526);
                uint v7529 = min(v7528, 0x7fffffc0u);
                ByteAddressBuffer _h348 = ResourceDescriptorHeap[v29];
                float4 v7530 = float4(asfloat(_h348.Load(v7529)), 0.0f, 0.0f, 0.0f);
                float v7531 = v7530.x;
                uint v7532 = (v3453 + 4u);
                uint v7533 = (v7532 + v41);
                bool v7534 = (v7533 < v41);
                uint v7535 = (v7534 ? v7532 : v7533);
                uint v7536 = min(v7535, 0x7fffffc0u);
                ByteAddressBuffer _h349 = ResourceDescriptorHeap[v29];
                float4 v7537 = float4(asfloat(_h349.Load(v7536)), 0.0f, 0.0f, 0.0f);
                float v7538 = v7537.x;
                uint v7539 = (v3453 + 8u);
                uint v7540 = (v7539 + v41);
                bool v7541 = (v7540 < v41);
                uint v7542 = (v7541 ? v7539 : v7540);
                uint v7543 = min(v7542, 0x7fffffc0u);
                ByteAddressBuffer _h350 = ResourceDescriptorHeap[v29];
                float4 v7544 = float4(asfloat(_h350.Load(v7543)), 0.0f, 0.0f, 0.0f);
                float v7545 = v7544.x;
                uint v7546 = (v3453 + 12u);
                uint v7547 = (v7546 + v41);
                bool v7548 = (v7547 < v41);
                uint v7549 = (v7548 ? v7546 : v7547);
                uint v7550 = min(v7549, 0x7fffffc0u);
                ByteAddressBuffer _h351 = ResourceDescriptorHeap[v29];
                float4 v7551 = float4(asfloat(_h351.Load(v7550)), 0.0f, 0.0f, 0.0f);
                float v7552 = v7551.x;
                uint v7553 = (v3452 + v41);
                bool v7554 = (v7553 < v41);
                uint v7555 = (v7554 ? v3452 : v7553);
                uint v7556 = min(v7555, 0x7fffffc0u);
                ByteAddressBuffer _h352 = ResourceDescriptorHeap[v29];
                float4 v7557 = float4(asfloat(_h352.Load(v7556)), 0.0f, 0.0f, 0.0f);
                float v7558 = v7557.x;
                uint v7559 = (v3452 + 4u);
                uint v7560 = (v7559 + v41);
                bool v7561 = (v7560 < v41);
                uint v7562 = (v7561 ? v7559 : v7560);
                uint v7563 = min(v7562, 0x7fffffc0u);
                ByteAddressBuffer _h353 = ResourceDescriptorHeap[v29];
                float4 v7564 = float4(asfloat(_h353.Load(v7563)), 0.0f, 0.0f, 0.0f);
                float v7565 = v7564.x;
                uint v7566 = (v3452 + 8u);
                uint v7567 = (v7566 + v41);
                bool v7568 = (v7567 < v41);
                uint v7569 = (v7568 ? v7566 : v7567);
                uint v7570 = min(v7569, 0x7fffffc0u);
                ByteAddressBuffer _h354 = ResourceDescriptorHeap[v29];
                float4 v7571 = float4(asfloat(_h354.Load(v7570)), 0.0f, 0.0f, 0.0f);
                float v7572 = v7571.x;
                uint v7573 = (v3452 + 12u);
                uint v7574 = (v7573 + v41);
                bool v7575 = (v7574 < v41);
                uint v7576 = (v7575 ? v7573 : v7574);
                uint v7577 = min(v7576, 0x7fffffc0u);
                ByteAddressBuffer _h355 = ResourceDescriptorHeap[v29];
                float4 v7578 = float4(asfloat(_h355.Load(v7577)), 0.0f, 0.0f, 0.0f);
                float v7579 = v7578.x;
                uint v7580 = (v3448 + v41);
                bool v7581 = (v7580 < v41);
                uint v7582 = (v7581 ? v3448 : v7580);
                uint v7583 = min(v7582, 0x7fffffc0u);
                ByteAddressBuffer _h356 = ResourceDescriptorHeap[v29];
                float4 v7584 = float4(asfloat(_h356.Load(v7583)), 0.0f, 0.0f, 0.0f);
                float v7585 = v7584.x;
                uint v7586 = (v3448 + 4u);
                uint v7587 = (v7586 + v41);
                bool v7588 = (v7587 < v41);
                uint v7589 = (v7588 ? v7586 : v7587);
                uint v7590 = min(v7589, 0x7fffffc0u);
                ByteAddressBuffer _h357 = ResourceDescriptorHeap[v29];
                float4 v7591 = float4(asfloat(_h357.Load(v7590)), 0.0f, 0.0f, 0.0f);
                float v7592 = v7591.x;
                uint v7593 = (v3448 + 8u);
                uint v7594 = (v7593 + v41);
                bool v7595 = (v7594 < v41);
                uint v7596 = (v7595 ? v7593 : v7594);
                uint v7597 = min(v7596, 0x7fffffc0u);
                ByteAddressBuffer _h358 = ResourceDescriptorHeap[v29];
                float4 v7598 = float4(asfloat(_h358.Load(v7597)), 0.0f, 0.0f, 0.0f);
                float v7599 = v7598.x;
                uint v7600 = (v3448 + 12u);
                uint v7601 = (v7600 + v41);
                bool v7602 = (v7601 < v41);
                uint v7603 = (v7602 ? v7600 : v7601);
                uint v7604 = min(v7603, 0x7fffffc0u);
                ByteAddressBuffer _h359 = ResourceDescriptorHeap[v29];
                float4 v7605 = float4(asfloat(_h359.Load(v7604)), 0.0f, 0.0f, 0.0f);
                float v7606 = v7605.x;
                float v7607 = asfloat(v7525);
                float v7608 = mad(v7545, v7607, v7552);
                float v7609 = mad(v7572, v7607, v7579);
                float v7610 = mad(v7599, v7607, v7606);
                float v7611 = asfloat(v7523);
                float v7612 = mad(v7538, v7611, v7608);
                float v7613 = mad(v7565, v7611, v7609);
                float v7614 = mad(v7592, v7611, v7610);
                float v7615 = asfloat(v7524);
                v7616 = mad(v7531, v7615, v7612);
                v7617 = asuint(v7616);
                v7618 = mad(v7558, v7615, v7613);
                v7619 = asuint(v7618);
                v7620 = mad(v7585, v7615, v7614);
                v7621 = asuint(v7620);
                uint v7622 = (v3808 & 1u);
                bool v7623 = (v7622 == 0u);
                if (!(v7623)) {
                    // blk 7624 @476
                    float v7625 = (v5650 - v3614);
                    float v7626 = (v5654 - v3616);
                    float v7627 = (v5652 - v3615);
                    float v7628 = (v7625 + v7616);
                    float v7629 = (v7626 + v7620);
                    float v7630 = (v7627 + v7618);
                    uint v7631 = (v3447 + v41);
                    bool v7632 = (v7631 < v41);
                    uint v7633 = (v7632 ? v3447 : v7631);
                    uint v7634 = min(v7633, 0x7fffffc0u);
                    ByteAddressBuffer _h360 = ResourceDescriptorHeap[v29];
                    float4 v7635 = float4(asfloat(_h360.Load(v7634)), 0.0f, 0.0f, 0.0f);
                    float v7636 = v7635.x;
                    uint v7637 = (v3446 + v41);
                    bool v7638 = (v7637 < v41);
                    uint v7639 = (v7638 ? v3446 : v7637);
                    uint v7640 = min(v7639, 0x7fffffc0u);
                    ByteAddressBuffer _h361 = ResourceDescriptorHeap[v29];
                    float4 v7641 = float4(asfloat(_h361.Load(v7640)), 0.0f, 0.0f, 0.0f);
                    float v7642 = v7641.x;
                    uint v7643 = (v3443 + v41);
                    bool v7644 = (v7643 < v41);
                    uint v7645 = (v7644 ? v3443 : v7643);
                    uint v7646 = min(v7645, 0x7fffffc0u);
                    ByteAddressBuffer _h362 = ResourceDescriptorHeap[v29];
                    float4 v7647 = float4(asfloat(_h362.Load(v7646)), 0.0f, 0.0f, 0.0f);
                    float v7648 = v7647.x;
                    float v7649 = (v7628 - v7636);
                    v7650 = asuint(v7649);
                    float v7651 = (v7630 - v7642);
                    v7652 = asuint(v7651);
                    float v7653 = (v7629 - v7648);
                    v7654 = asuint(v7653);
                    v7657 = v7652;
                    v7658 = v7650;
                    v7659 = v7654;
                } else {
                    // blk 7655 @477
                    v7657 = v7619;
                    v7658 = v7617;
                    v7659 = v7621;
                }
                // blk 7656 @478
                float v7660 = (v3615 - v5652);
                float v7661 = (v3614 - v5650);
                float v7662 = (v3616 - v5654);
                float v7663 = asfloat(v7657);
                float v7664 = (v7660 + v7663);
                float v7665 = asfloat(v7658);
                float v7666 = (v7661 + v7665);
                float v7667 = asfloat(v7659);
                float v7668 = (v7662 + v7667);
                float v7669 = (v7664 * v7664);
                float v7670 = mad(v7666, v7666, v7669);
                float v7671 = mad(v7668, v7668, v7670);
                bool v7672 = (asfloat(0x38d1b717u) <= v7671);
                float v7673 = rsqrt(v7671);
                float v7674 = sqrt(v7671);
                float v7675 = (v7672 ? v7674 : 0.0f);
                float v7676 = (v7666 * v7673);
                bool v7677 = (v7666 == 0.0f);
                bool v7678 = (v7673 == 0.0f);
                uint v7679 = (v7677 || v7678);
                float v7680 = (v7679 ? 0.0f : v7676);
                float v7681 = (v7672 ? v7680 : 0.0f);
                float v7682 = (v7664 * v7673);
                bool v7683 = (v7664 == 0.0f);
                uint v7684 = (v7683 || v7678);
                float v7685 = (v7684 ? 0.0f : v7682);
                float v7686 = (v7672 ? v7685 : 0.0f);
                float v7687 = (v7668 * v7673);
                bool v7688 = (v7668 == 0.0f);
                uint v7689 = (v7688 || v7678);
                float v7690 = (v7689 ? 0.0f : v7687);
                float v7691 = (v7672 ? v7690 : 1.0f);
                uint v7692 = (0xb2a4b5dau + v5573);
                uint v7693 = (v7692 << 8u);
                uint v7694 = (v7693 >> 8u);
                uint v7695 = (0x00c083c5u * v7694);
                uint v7696 = (v7695 + 0x4dbaca12u);
                uint v7697 = (v7692 >> 12u);
                uint v7698 = (v7696 >> 12u);
                uint v7699 = (v7697 ^ v7692);
                uint v7700 = (v7698 ^ v7696);
                uint v7701 = (v3442 + v41);
                bool v7702 = (v7701 < v41);
                uint v7703 = (v7702 ? v3442 : v7701);
                uint v7704 = min(v7703, 0x7fffffc0u);
                ByteAddressBuffer _h363 = ResourceDescriptorHeap[v29];
                float4 v7705 = float4(asfloat(_h363.Load(v7704)), 0.0f, 0.0f, 0.0f);
                float v7706 = v7705.x;
                uint v7707 = (v3442 + 4u);
                uint v7708 = (v7707 + v41);
                bool v7709 = (v7708 < v41);
                uint v7710 = (v7709 ? v7707 : v7708);
                uint v7711 = min(v7710, 0x7fffffc0u);
                ByteAddressBuffer _h364 = ResourceDescriptorHeap[v29];
                float4 v7712 = float4(asfloat(_h364.Load(v7711)), 0.0f, 0.0f, 0.0f);
                float v7713 = v7712.x;
                uint v7714 = (v7700 << 8u);
                uint v7715 = (v7714 >> 8u);
                uint v7716 = (0x00c083c5u * v7715);
                uint v7717 = (v7716 + v7699);
                uint v7718 = (v3441 + v41);
                bool v7719 = (v7718 < v41);
                uint v7720 = (v7719 ? v3441 : v7718);
                uint v7721 = min(v7720, 0x7fffffc0u);
                ByteAddressBuffer _h365 = ResourceDescriptorHeap[v29];
                float4 v7722 = float4(asfloat(_h365.Load(v7721)), 0.0f, 0.0f, 0.0f);
                float v7723 = v7722.x;
                uint v7724 = (v3441 + 4u);
                uint v7725 = (v7724 + v41);
                bool v7726 = (v7725 < v41);
                uint v7727 = (v7726 ? v7724 : v7725);
                uint v7728 = min(v7727, 0x7fffffc0u);
                ByteAddressBuffer _h366 = ResourceDescriptorHeap[v29];
                float4 v7729 = float4(asfloat(_h366.Load(v7728)), 0.0f, 0.0f, 0.0f);
                float v7730 = v7729.x;
                uint v7731 = (v3440 + v41);
                bool v7732 = (v7731 < v41);
                uint v7733 = (v7732 ? v3440 : v7731);
                uint v7734 = min(v7733, 0x7fffffc0u);
                ByteAddressBuffer _h367 = ResourceDescriptorHeap[v29];
                float4 v7735 = float4(asfloat(_h367.Load(v7734)), 0.0f, 0.0f, 0.0f);
                float v7736 = v7735.x;
                uint v7737 = (v3440 + 4u);
                uint v7738 = (v7737 + v41);
                bool v7739 = (v7738 < v41);
                uint v7740 = (v7739 ? v7737 : v7738);
                uint v7741 = min(v7740, 0x7fffffc0u);
                ByteAddressBuffer _h368 = ResourceDescriptorHeap[v29];
                float4 v7742 = float4(asfloat(_h368.Load(v7741)), 0.0f, 0.0f, 0.0f);
                float v7743 = v7742.x;
                uint v7744 = (v3440 + 8u);
                uint v7745 = (v7744 + v41);
                bool v7746 = (v7745 < v41);
                uint v7747 = (v7746 ? v7744 : v7745);
                uint v7748 = min(v7747, 0x7fffffc0u);
                ByteAddressBuffer _h369 = ResourceDescriptorHeap[v29];
                float4 v7749 = float4(asfloat(_h369.Load(v7748)), 0.0f, 0.0f, 0.0f);
                float v7750 = v7749.x;
                uint v7751 = (v7717 >> 12u);
                uint v7752 = (0x00ffffffu & v7717);
                uint v7753 = (v7752 ^ v7751);
                float v7754 = (float)(v7753);
                float v7755 = (v7713 - v7706);
                float v7756 = (asfloat(0x33800000u) * v7754);
                float v7757 = (v7730 - v7723);
                float v7758 = mad(v7756, v7755, v7706);
                float v7759 = mad(v7757, v7756, v7723);
                float v7760 = (v7758 * v7675);
                bool v7761 = (v7758 == 0.0f);
                bool v7762 = (v7675 == 0.0f);
                uint v7763 = (v7761 || v7762);
                float v7764 = (v7763 ? 0.0f : v7760);
                float v7765 = (v7764 * v7686);
                bool v7766 = (v7764 == 0.0f);
                bool v7767 = (v7686 == 0.0f);
                uint v7768 = (v7766 || v7767);
                float v7769 = (v7768 ? 0.0f : v7765);
                float v7770 = (v7764 * v7681);
                bool v7771 = (v7681 == 0.0f);
                uint v7772 = (v7766 || v7771);
                float v7773 = (v7772 ? 0.0f : v7770);
                float v7774 = (v7764 * v7691);
                bool v7775 = (v7691 == 0.0f);
                uint v7776 = (v7766 || v7775);
                float v7777 = (v7776 ? 0.0f : v7774);
                float v7778 = mad(v7743, v7759, v7769);
                float v7779 = mad(v7736, v7759, v7773);
                float v7780 = mad(v7750, v7759, v7777);
                float v7781 = (v7778 * v7778);
                float v7782 = mad(v7779, v7779, v7781);
                float v7783 = mad(v7780, v7780, v7782);
                bool v7784 = (asfloat(0x38d1b717u) <= v7783);
                float v7785 = rsqrt(v7783);
                float v7786 = sqrt(v7783);
                float v7787 = (v7784 ? v7786 : 0.0f);
                float v7788 = (v7779 * v7785);
                bool v7789 = (v7779 == 0.0f);
                bool v7790 = (v7785 == 0.0f);
                uint v7791 = (v7789 || v7790);
                float v7792 = (v7791 ? 0.0f : v7788);
                v7793 = (v7784 ? v7792 : v7681);
                float v7794 = (v7778 * v7785);
                bool v7795 = (v7778 == 0.0f);
                uint v7796 = (v7795 || v7790);
                float v7797 = (v7796 ? 0.0f : v7794);
                v7798 = (v7784 ? v7797 : v7686);
                float v7799 = (v7780 * v7785);
                bool v7800 = (v7780 == 0.0f);
                uint v7801 = (v7800 || v7790);
                float v7802 = (v7801 ? 0.0f : v7799);
                v7803 = (v7784 ? v7802 : v7691);
                float v7804 = (v7787 * v7793);
                bool v7805 = (v7787 == 0.0f);
                bool v7806 = (v7793 == 0.0f);
                uint v7807 = (v7805 || v7806);
                v7808 = (v7807 ? 0.0f : v7804);
                uint v7809 = asuint(v7808);
                float v7810 = (v7787 * v7798);
                bool v7811 = (v7798 == 0.0f);
                uint v7812 = (v7805 || v7811);
                v7813 = (v7812 ? 0.0f : v7810);
                uint v7814 = asuint(v7813);
                float v7815 = (v7787 * v7803);
                bool v7816 = (v7803 == 0.0f);
                uint v7817 = (v7805 || v7816);
                v7818 = (v7817 ? 0.0f : v7815);
                uint v7819 = asuint(v7818);
                float v7820 = (v3601 * v3602);
                v7821 = (v3601 == 0.0f);
                bool v7822 = (v3602 == 0.0f);
                uint v7823 = (v7821 || v7822);
                float v7824 = (v7823 ? 0.0f : v7820);
                v7825 = asuint(v7824);
                uint v7826 = (v3439 + v41);
                bool v7827 = (v7826 < v41);
                uint v7828 = (v7827 ? v3439 : v7826);
                uint v7829 = min(v7828, 0x7fffffc0u);
                ByteAddressBuffer _h370 = ResourceDescriptorHeap[v29];
                float4 v7830 = float4(asfloat(_h370.Load(v7829)), 0.0f, 0.0f, 0.0f);
                float v7831 = v7830.x;
                v7832 = asuint(v7831);
                uint v7833 = (v3438 + v41);
                bool v7834 = (v7833 < v41);
                uint v7835 = (v7834 ? v3438 : v7833);
                uint v7836 = min(v7835, 0x7fffffc0u);
                ByteAddressBuffer _h371 = ResourceDescriptorHeap[v29];
                float4 v7837 = float4(asfloat(_h371.Load(v7836)), 0.0f, 0.0f, 0.0f);
                v7838 = v7837.x;
                v7839 = asuint(v7838);
                uint v7840 = (v7832 & 16384u);
                bool v7841 = (v7840 == 0u);
                v7842 = (v7841 ? v5638 : v7809);
                uint v7843 = (0xd8f7eb73u + v5573);
                v7844 = (v7841 ? v5640 : v7814);
                v7845 = (v7841 ? v5642 : v7819);
                uint v7846 = (v7832 & 512u);
                uint v7847 = (v7843 << 8u);
                uint v7848 = (v7847 >> 8u);
                uint v7849 = (0x00c083c5u * v7848);
                uint v7850 = (v7849 + 0x4e7b4dd7u);
                uint v7851 = (v7843 >> 12u);
                uint v7852 = (v3437 + v41);
                bool v7853 = (v7852 < v41);
                uint v7854 = (v7853 ? v3437 : v7852);
                uint v7855 = min(v7854, 0x7fffffc0u);
                ByteAddressBuffer _h372 = ResourceDescriptorHeap[v29];
                float4 v7856 = float4(asfloat(_h372.Load(v7855)), 0.0f, 0.0f, 0.0f);
                float v7857 = v7856.x;
                uint v7858 = (v3437 + 4u);
                uint v7859 = (v7858 + v41);
                bool v7860 = (v7859 < v41);
                uint v7861 = (v7860 ? v7858 : v7859);
                uint v7862 = min(v7861, 0x7fffffc0u);
                ByteAddressBuffer _h373 = ResourceDescriptorHeap[v29];
                float4 v7863 = float4(asfloat(_h373.Load(v7862)), 0.0f, 0.0f, 0.0f);
                float v7864 = v7863.x;
                bool v7865 = (v7846 == 0u);
                uint v7866 = (v7850 >> 12u);
                uint v7867 = (v7851 ^ v7843);
                uint v7868 = (v7866 ^ v7850);
                uint v7869 = (v7868 << 8u);
                uint v7870 = (v7869 >> 8u);
                uint v7871 = (0x00c083c5u * v7870);
                uint v7872 = (v7871 + v7867);
                uint v7873 = (v7872 >> 12u);
                uint v7874 = (0x00ffffffu & v7872);
                uint v7875 = (v7874 ^ v7873);
                float v7876 = (v7864 - v7857);
                float v7877 = (float)(v7875);
                float v7878 = (asfloat(0x33800000u) * v7877);
                v7879 = mad(v7878, v7876, v7857);
                v7880 = asuint(v7879);
                if (!(v7865)) {
                    // blk 7881 @479
                    uint v7882 = (0xff4b210cu + v5573);
                    uint v7883 = (v7882 << 8u);
                    uint v7884 = (v7883 >> 8u);
                    uint v7885 = (0x00c083c5u * v7884);
                    uint v7886 = (v7885 + 0x4f3bd19cu);
                    uint v7887 = (v7882 >> 12u);
                    uint v7888 = (v7886 >> 12u);
                    uint v7889 = (v7887 ^ v7882);
                    uint v7890 = (v7888 ^ v7886);
                    uint v7891 = (v7890 << 8u);
                    uint v7892 = (v7891 >> 8u);
                    uint v7893 = (0x00c083c5u * v7892);
                    uint v7894 = (v7893 + v7889);
                    uint v7895 = (v7894 >> 12u);
                    uint v7896 = (0x00ffffffu & v7894);
                    uint v7897 = (v7896 ^ v7895);
                    float v7898 = (asfloat(0x33800000u) * v7879);
                    float v7899 = (float)(v7897);
                    float v7900 = (v7898 * v7899);
                    bool v7901 = (v7898 == 0.0f);
                    bool v7902 = (v7899 == 0.0f);
                    uint v7903 = (v7901 || v7902);
                    float v7904 = (v7903 ? 0.0f : v7900);
                    v7905 = asuint(v7904);
                    v7908 = v7905;
                } else {
                    // blk 7906 @480
                    v7908 = v7825;
                }
                // blk 7907 @481
                uint v7909 = (0xea9e56a5u + v5573);
                uint v7910 = (v7909 >> 12u);
                uint v7911 = (v7 + 352u);
                uint v7912 = (v7911 >> 5u);
                uint v7913 = (v7912 << 2u);
                uint v7914 = min(v7913, 0x7fffffc0u);
                float4 v7915 = float4(asfloat(__res_252.Load(v7914)), 0.0f, 0.0f, 0.0f);
                float v7916 = v7915.x;
                v7917 = asuint(v7916);
                Texture2D<float4> _h374 = ResourceDescriptorHeap[v7917];
                float4 v7920 = _h374.Load(int3(asint(v3476), asint(v3477), 0u));
                float v7921 = v7920.x;
                v7922 = asuint(v7921);
                float v7923 = v7920.y;
                v7924 = asuint(v7923);
                v7925 = v7920.z;
                v7926 = asuint(v7925);
                v7927 = v7920.w;
                uint v7928 = (v7909 << 8u);
                uint v7929 = (v7928 >> 8u);
                uint v7930 = (0x00c083c5u * v7929);
                uint v7931 = (v7930 + 0x4ffc5561u);
                uint v7932 = (v7910 ^ v7909);
                uint v7933 = (v7931 >> 12u);
                uint v7934 = (v3435 + v41);
                bool v7935 = (v7934 < v41);
                uint v7936 = (v7935 ? v3435 : v7934);
                uint v7937 = min(v7936, 0x7fffffc0u);
                ByteAddressBuffer _h375 = ResourceDescriptorHeap[v29];
                float4 v7938 = float4(asfloat(_h375.Load(v7937)), 0.0f, 0.0f, 0.0f);
                float v7939 = v7938.x;
                uint v7940 = (v3435 + 4u);
                uint v7941 = (v7940 + v41);
                bool v7942 = (v7941 < v41);
                uint v7943 = (v7942 ? v7940 : v7941);
                uint v7944 = min(v7943, 0x7fffffc0u);
                ByteAddressBuffer _h376 = ResourceDescriptorHeap[v29];
                float4 v7945 = float4(asfloat(_h376.Load(v7944)), 0.0f, 0.0f, 0.0f);
                float v7946 = v7945.x;
                uint v7947 = (v3351 + v41);
                bool v7948 = (v7947 < v41);
                uint v7949 = (v7948 ? v3351 : v7947);
                uint v7950 = min(v7949, 0x7fffffc0u);
                ByteAddressBuffer _h377 = ResourceDescriptorHeap[v29];
                float4 v7951 = float4(asfloat(_h377.Load(v7950)), 0.0f, 0.0f, 0.0f);
                float v7952 = v7951.x;
                v7953 = asuint(v7952);
                uint v7954 = (v3351 + 4u);
                uint v7955 = (v7954 + v41);
                bool v7956 = (v7955 < v41);
                uint v7957 = (v7956 ? v7954 : v7955);
                uint v7958 = min(v7957, 0x7fffffc0u);
                ByteAddressBuffer _h378 = ResourceDescriptorHeap[v29];
                float4 v7959 = float4(asfloat(_h378.Load(v7958)), 0.0f, 0.0f, 0.0f);
                float v7960 = v7959.x;
                v7961 = asuint(v7960);
                uint v7962 = (v3351 + 8u);
                uint v7963 = (v7962 + v41);
                bool v7964 = (v7963 < v41);
                uint v7965 = (v7964 ? v7962 : v7963);
                uint v7966 = min(v7965, 0x7fffffc0u);
                ByteAddressBuffer _h379 = ResourceDescriptorHeap[v29];
                float4 v7967 = float4(asfloat(_h379.Load(v7966)), 0.0f, 0.0f, 0.0f);
                float v7968 = v7967.x;
                v7969 = asuint(v7968);
                uint v7970 = (v7933 ^ v7931);
                uint v7971 = (0xa32ae51bu + v5573);
                uint v7972 = (v7970 << 8u);
                uint v7973 = (v7972 >> 8u);
                uint v7974 = (0x00c083c5u * v7973);
                uint v7975 = (v7974 + v7932);
                uint v7976 = (v7971 << 8u);
                uint v7977 = (v7976 >> 8u);
                uint v7978 = (0x00c083c5u * v7977);
                uint v7979 = (v7978 + 0x3c6ef35fu);
                uint v7980 = (v7971 >> 12u);
                uint v7981 = (0x00ffffffu & v7975);
                uint v7982 = (v7975 >> 12u);
                uint v7983 = (v7979 >> 12u);
                uint v7984 = (v7980 ^ v7971);
                uint v7985 = (v7981 ^ v7982);
                uint v7986 = (v7983 ^ v7979);
                float v7987 = (v7939 + 0.5f);
                float v7988 = (float)(v7985);
                uint v7989 = (v7986 << 8u);
                uint v7990 = (v7989 >> 8u);
                uint v7991 = (0x00c083c5u * v7990);
                uint v7992 = (v7991 + v7984);
                float v7993 = (v7946 - v7939);
                float v7994 = (asfloat(0x33800000u) * v7988);
                uint v7995 = (0x00ffffffu & v7992);
                uint v7996 = (v7992 >> 12u);
                float v7997 = mad(v7994, v7993, v7987);
                v7998 = (1.0f - v3602);
                uint v7999 = (v7995 ^ v7996);
                float v8000 = floor(v7997);
                float v8001 = (v3601 * v7998);
                v8002 = (v7998 == 0.0f);
                uint v8003 = (v7821 || v8002);
                v8004 = (v8003 ? 0.0f : v8001);
                float v8005 = (float)(v7999);
                uint v8006 = (uint)(v8000);
                float v8007 = (v7838 * v8004);
                bool v8008 = (v7838 == 0.0f);
                bool v8009 = (v8004 == 0.0f);
                uint v8010 = (v8008 || v8009);
                v8011 = (v8010 ? 0.0f : v8007);
                v8012 = (asfloat(0x33800000u) * v8005);
                uint v8013 = (v8006 << 8u);
                v8014 = (v8013 | v8006);
                uint v8015 = (v7922 >> 23u);
                uint v8016 = (v8015 & 255u);
                uint v8017 = (v7922 & 0x007fffffu);
                uint v8018 = (v7922 >> 31u);
                bool v8019 = (v8016 == 0u);
                bool v8020 = (v8016 == 255u);
                bool v8021 = (v8017 == 0u);
                uint v8022 = (v7922 & 0x00400000u);
                bool v8023 = (v8022 != 0u);
                uint v8024 = (v8021 ? 6u : 7u);
                uint v8025 = (v8019 ? v8024 : 8u);
                uint v8026 = (v8020 ? 9u : v8025);
                uint v8027 = (11u - v8026);
                bool v8028 = (v8018 != 0u);
                uint v8029 = (v8028 ? v8027 : v8026);
                uint v8030 = (v8023 ? 1u : 0u);
                uint v8031 = (v8021 != true);
                uint v8032 = (v8031 && v8020);
                uint v8033 = (v8032 ? v8030 : v8029);
                uint v8034 = (3u >> v8033);
                uint v8035 = (v8034 & 1u);
                bool v8036 = (v8035 != 0u);
                if (!(v8036)) {
                    // blk 8037 @482
                    v8074 = v7922;
                    v8075 = v7924;
                    v8076 = v7926;
                } else {
                    // blk 8038 @483
                    float v8039 = (asfloat(0x3a83126fu) * v7925);
                    uint v8040 = asuint(v8039);
                    uint v8041 = (v7926 >> 23u);
                    uint v8042 = (v8041 & 255u);
                    uint v8043 = (v7926 & 0x007fffffu);
                    uint v8044 = (v7926 >> 31u);
                    bool v8045 = (v8042 == 0u);
                    bool v8046 = (v8042 == 255u);
                    bool v8047 = (v8043 == 0u);
                    uint v8048 = (v7926 & 0x00400000u);
                    bool v8049 = (v8048 != 0u);
                    uint v8050 = (v8047 ? 6u : 7u);
                    uint v8051 = (v8045 ? v8050 : 8u);
                    uint v8052 = (v8046 ? 9u : v8051);
                    uint v8053 = (11u - v8052);
                    bool v8054 = (v8044 != 0u);
                    uint v8055 = (v8054 ? v8053 : v8052);
                    uint v8056 = (v8049 ? 1u : 0u);
                    uint v8057 = (v8047 != true);
                    uint v8058 = (v8057 && v8046);
                    uint v8059 = (v8058 ? v8056 : v8055);
                    uint v8060 = (3u >> v8059);
                    uint v8061 = (v8060 & 1u);
                    bool v8062 = (v8061 != 0u);
                    uint v8063 = (v8062 ? 0u : v8040);
                    float v8064 = asfloat(v8063);
                    float v8065 = (v8064 + v7927);
                    Texture2D<float4> _h380 = ResourceDescriptorHeap[v7917];
                    float4 v8066 = _h380.SampleLevel(__smp_0, float2(v8004, v8065), 0.0f);
                    float v8067 = v8066.x;
                    v8068 = asuint(v8067);
                    float v8069 = v8066.y;
                    v8070 = asuint(v8069);
                    float v8071 = v8066.z;
                    v8072 = asuint(v8071);
                    v8074 = v8068;
                    v8075 = v8070;
                    v8076 = v8072;
                }
                // blk 8073 @484
                uint v8077 = (v3434 + v41);
                bool v8078 = (v8077 < v41);
                uint v8079 = (v8078 ? v3434 : v8077);
                uint v8080 = min(v8079, 0x7fffffc0u);
                ByteAddressBuffer _h381 = ResourceDescriptorHeap[v29];
                float4 v8081 = float4(asfloat(_h381.Load(v8080)), 0.0f, 0.0f, 0.0f);
                float v8082 = v8081.x;
                v8083 = asuint(v8082);
                v8084 = (v8083 == 0u);
                bool v8085 = (v8083 != 0u);
                if (!(v8085)) {
                    // blk 8086 @485
                    v8255 = 0x3f800000u;
                    v8256 = 0x3f800000u;
                    v8257 = 0x3f800000u;
                    v8258 = v8074;
                    v8259 = v8075;
                    v8260 = v8076;
                } else {
                    // blk 8087 @486
                    uint v8088 = (v3433 + v41);
                    bool v8089 = (v8088 < v41);
                    uint v8090 = (v8089 ? v3433 : v8088);
                    uint v8091 = min(v8090, 0x7fffffc0u);
                    ByteAddressBuffer _h382 = ResourceDescriptorHeap[v29];
                    float4 v8092 = float4(asfloat(_h382.Load(v8091)), 0.0f, 0.0f, 0.0f);
                    float v8093 = v8092.x;
                    v8094 = asuint(v8093);
                    v8096 = 0u;
                    v8097 = 0u;
                    v8098 = 0x3f800000u;
                    v8099 = 0x3f800000u;
                    v8100 = 0x3f800000u;
                    v8101 = v8076;
                    v8102 = v8075;
                    v8103 = v8074;
                    while (true) { // loop L8095
                        uint v8104 = 0u;
                        uint v8105 = 0u;
                        uint v8106 = 0u;
                        uint v8107 = 0u;
                        uint v8132 = 0u;
                        float v8149 = 0.0f;
                        uint v8211 = 0u;
                        uint v8214 = 0u;
                        uint v8221 = 0u;
                        uint v8228 = 0u;
                        uint v8231 = 0u;
                        uint v8238 = 0u;
                        uint v8248 = 0u;
                        uint v8250 = 0u;
                        // blk 8095 @487
                        v8104 = (v8097 >> 2u);
                        v8105 = (v8097 & 3u);
                        v8106 = (v8104 << 4u);
                        v8107 = (v8105 << 2u);
                        uint v8108 = (v8106 + 16u);
                        uint v8109 = (v8108 | v8107);
                        uint v8110 = (v8109 + 1240u);
                        uint v8111 = (v9 + v8110);
                        uint v8112 = (v8111 + v41);
                        bool v8113 = (v8112 < v41);
                        uint v8114 = (v8113 ? v8111 : v8112);
                        uint v8115 = min(v8114, 0x7fffffc0u);
                        ByteAddressBuffer _h383 = ResourceDescriptorHeap[v29];
                        float4 v8116 = float4(asfloat(_h383.Load(v8115)), 0.0f, 0.0f, 0.0f);
                        float v8117 = v8116.x;
                        uint v8118 = asuint(v8117);
                        uint v8119 = (v8118 & v3483);
                        bool v8120 = (v8119 == 0u);
                        bool v8121 = (v8094 == v8097);
                        uint v8122 = (v8121 || v8120);
                        if (!(v8122)) {
                            do { // tgt @492
                                // blk 8123 @488
                                uint v8124 = (v8104 + v3482);
                                bool v8125 = (v8105 == 1u);
                                uint v8126 = (v7 + 320u);
                                uint v8127 = (v8126 >> 5u);
                                uint v8128 = (v8127 << 2u);
                                uint v8129 = min(v8128, 0x7fffffc0u);
                                float4 v8130 = float4(asfloat(__res_252.Load(v8129)), 0.0f, 0.0f, 0.0f);
                                float v8131 = v8130.x;
                                v8132 = asuint(v8131);
                                Texture2D<float4> _h384 = ResourceDescriptorHeap[v8132];
                                float4 v8135 = _h384.Load(int3(asint(v8124), asint(v3475), 0u));
                                float v8136 = v8135.x;
                                uint v8137 = asuint(v8136);
                                float v8138 = v8135.y;
                                uint v8139 = asuint(v8138);
                                float v8140 = v8135.z;
                                uint v8141 = asuint(v8140);
                                float v8142 = v8135.w;
                                uint v8143 = asuint(v8142);
                                uint v8144 = (v8125 ? v8139 : v8137);
                                bool v8145 = (v8105 == 2u);
                                uint v8146 = (v8145 ? v8141 : v8144);
                                bool v8147 = (v8105 == 3u);
                                uint v8148 = (v8147 ? v8143 : v8146);
                                v8149 = asfloat(v8148);
                                bool v8150 = (0.0f == v8149);
                                if (!(v8150)) {
                                    // blk 8151 @489
                                    uint v8152 = (v8106 + 112u);
                                    uint v8153 = (v8152 | v8107);
                                    uint v8154 = (v8153 + 1240u);
                                    uint v8155 = (v8097 + 1u);
                                    uint v8156 = (v9 + v8154);
                                    uint v8157 = (v8156 + v41);
                                    bool v8158 = (v8157 < v41);
                                    uint v8159 = (v8158 ? v8156 : v8157);
                                    uint v8160 = min(v8159, 0x7fffffc0u);
                                    ByteAddressBuffer _h385 = ResourceDescriptorHeap[v29];
                                    float4 v8161 = float4(asfloat(_h385.Load(v8160)), 0.0f, 0.0f, 0.0f);
                                    float v8162 = v8161.x;
                                    uint v8163 = asuint(v8162);
                                    Texture2D<float4> _h386 = ResourceDescriptorHeap[v8132];
                                    float4 v8164 = _h386.SampleLevel(__smp_0, float2(v8004, v8149), 0.0f);
                                    float v8165 = v8164.x;
                                    float v8166 = v8164.y;
                                    float v8167 = v8164.z;
                                    uint v8168 = (v8155 << 3u);
                                    uint v8169 = (v8155 >> 2u);
                                    uint v8170 = (v8168 & 24u);
                                    uint v8171 = (v8163 & v3483);
                                    bool v8172 = (v8171 != 0u);
                                    bool v8173 = (v8169 == 1u);
                                    uint v8174 = (v8173 ? v7961 : v7953);
                                    bool v8175 = (v8169 == 2u);
                                    uint v8176 = (v8175 ? v7969 : v8174);
                                    uint v8177 = (v8170 | 0x00080000u);
                                    uint v8178 = (v8177 >> 16u);
                                    uint v8179 = (v8178 & 127u);
                                    uint v8180 = (v8177 & 31u);
                                    uint v8181 = (v8176 >> v8180);
                                    bool v8182 = (v8179 >= 32u);
                                    uint v8183 = (v8178 & 31u);
                                    uint v8184 = (1u << v8183);
                                    uint v8185 = (v8184 - 1u);
                                    uint v8186 = (v8182 ? 0xffffffffu : v8185);
                                    uint v8187 = (v8181 & v8186);
                                    uint v8188 = (v8187 & 255u);
                                    float v8189 = (float)(v8188);
                                    float v8190 = (asfloat(0x3b808081u) * v8189);
                                    float v8191 = saturate(v8190);
                                    uint v8192 = asuint(v8191);
                                    uint v8193 = (v8172 ? v8192 : 0u);
                                    uint v8194 = (v8172 ? 0u : v8192);
                                    float v8195 = (-1.0f + v8166);
                                    float v8196 = (-1.0f + v8165);
                                    float v8197 = (-1.0f + v8167);
                                    float v8198 = asfloat(v8074);
                                    float v8199 = (v8165 - v8198);
                                    float v8200 = asfloat(v8075);
                                    float v8201 = (v8166 - v8200);
                                    float v8202 = asfloat(v8193);
                                    float v8203 = mad(v8195, v8202, 1.0f);
                                    float v8204 = mad(v8196, v8202, 1.0f);
                                    float v8205 = mad(v8197, v8202, 1.0f);
                                    float v8206 = asfloat(v8076);
                                    float v8207 = (v8167 - v8206);
                                    float v8208 = asfloat(v8194);
                                    float v8209 = asfloat(v8102);
                                    float v8210 = mad(v8201, v8208, v8209);
                                    v8211 = asuint(v8210);
                                    float v8212 = asfloat(v8103);
                                    float v8213 = mad(v8199, v8208, v8212);
                                    v8214 = asuint(v8213);
                                    float v8215 = asfloat(v8100);
                                    float v8216 = (v8203 * v8215);
                                    bool v8217 = (v8203 == 0.0f);
                                    bool v8218 = (v8215 == 0.0f);
                                    uint v8219 = (v8217 || v8218);
                                    float v8220 = (v8219 ? 0.0f : v8216);
                                    v8221 = asuint(v8220);
                                    float v8222 = asfloat(v8099);
                                    float v8223 = (v8205 * v8222);
                                    bool v8224 = (v8205 == 0.0f);
                                    bool v8225 = (v8222 == 0.0f);
                                    uint v8226 = (v8224 || v8225);
                                    float v8227 = (v8226 ? 0.0f : v8223);
                                    v8228 = asuint(v8227);
                                    float v8229 = asfloat(v8101);
                                    float v8230 = mad(v8207, v8208, v8229);
                                    v8231 = asuint(v8230);
                                    float v8232 = asfloat(v8098);
                                    float v8233 = (v8204 * v8232);
                                    bool v8234 = (v8204 == 0.0f);
                                    bool v8235 = (v8232 == 0.0f);
                                    uint v8236 = (v8234 || v8235);
                                    float v8237 = (v8236 ? 0.0f : v8233);
                                    v8238 = asuint(v8237);
                                    v8242 = v8238;
                                    v8243 = v8228;
                                    v8244 = v8221;
                                    v8245 = v8231;
                                    v8246 = v8211;
                                    v8247 = v8214;
                                    break;
                                }
                                // blk 8239 @490
                                v8242 = v8098;
                                v8243 = v8099;
                                v8244 = v8100;
                                v8245 = v8101;
                                v8246 = v8102;
                                v8247 = v8103;
                            } while (false); // end do @492
                        } else {
                            // blk 8240 @491
                            v8242 = v8098;
                            v8243 = v8099;
                            v8244 = v8100;
                            v8245 = v8101;
                            v8246 = v8102;
                            v8247 = v8103;
                        }
                        // blk 8241 @492
                        v8248 = (v8097 + 1u);
                        bool v8249 = (v8248 >= v8083);
                        v8250 = (v8096 + 1u);
                        bool v8251 = (v8250 >= 4096u);
                        uint v8252 = (v8249 || v8251);
                        if (v8252) {
                            break;
                        } else {
                            v8096 = v8250;
                            v8097 = v8248;
                            v8098 = v8242;
                            v8099 = v8243;
                            v8100 = v8244;
                            v8101 = v8245;
                            v8102 = v8246;
                            v8103 = v8247;
                            continue;
                        }
                    } // end while L8095
                    // blk 8253 @493
                    v8255 = v8242;
                    v8256 = v8243;
                    v8257 = v8244;
                    v8258 = v8247;
                    v8259 = v8246;
                    v8260 = v8245;
                }
                // blk 8254 @494
                uint v8261 = (v3433 + v41);
                bool v8262 = (v8261 < v41);
                uint v8263 = (v8262 ? v3433 : v8261);
                uint v8264 = min(v8263, 0x7fffffc0u);
                ByteAddressBuffer _h387 = ResourceDescriptorHeap[v29];
                float4 v8265 = float4(asfloat(_h387.Load(v8264)), 0.0f, 0.0f, 0.0f);
                float v8266 = v8265.x;
                v8267 = asuint(v8266);
                v8268 = (v8083 > v8267);
                bool v8269 = (v8267 >= v8083);
                if (!(v8269)) {
                    do { // tgt @501
                        // blk 8270 @495
                        v8271 = (v8267 >> 2u);
                        v8272 = (v8267 & 3u);
                        v8273 = (v8271 << 4u);
                        v8274 = (v8272 << 2u);
                        uint v8275 = (v8273 + 16u);
                        uint v8276 = (v8275 | v8274);
                        uint v8277 = (v8276 + 1240u);
                        uint v8278 = (v9 + v8277);
                        uint v8279 = (v8278 + v41);
                        bool v8280 = (v8279 < v41);
                        uint v8281 = (v8280 ? v8278 : v8279);
                        uint v8282 = min(v8281, 0x7fffffc0u);
                        ByteAddressBuffer _h388 = ResourceDescriptorHeap[v29];
                        float4 v8283 = float4(asfloat(_h388.Load(v8282)), 0.0f, 0.0f, 0.0f);
                        float v8284 = v8283.x;
                        uint v8285 = asuint(v8284);
                        uint v8286 = (v8285 & v3483);
                        bool v8287 = (v8286 == 0u);
                        if (!(v8287)) {
                            // blk 8288 @496
                            uint v8289 = (v8271 + v3482);
                            bool v8290 = (v8272 == 1u);
                            uint v8291 = (v7 + 320u);
                            uint v8292 = (v8291 >> 5u);
                            uint v8293 = (v8292 << 2u);
                            uint v8294 = min(v8293, 0x7fffffc0u);
                            float4 v8295 = float4(asfloat(__res_252.Load(v8294)), 0.0f, 0.0f, 0.0f);
                            float v8296 = v8295.x;
                            v8297 = asuint(v8296);
                            Texture2D<float4> _h389 = ResourceDescriptorHeap[v8297];
                            float4 v8300 = _h389.Load(int3(asint(v8289), asint(v3475), 0u));
                            float v8301 = v8300.x;
                            uint v8302 = asuint(v8301);
                            float v8303 = v8300.y;
                            uint v8304 = asuint(v8303);
                            float v8305 = v8300.z;
                            uint v8306 = asuint(v8305);
                            float v8307 = v8300.w;
                            uint v8308 = asuint(v8307);
                            uint v8309 = (v8290 ? v8304 : v8302);
                            bool v8310 = (v8272 == 2u);
                            uint v8311 = (v8310 ? v8306 : v8309);
                            bool v8312 = (v8272 == 3u);
                            uint v8313 = (v8312 ? v8308 : v8311);
                            v8314 = asfloat(v8313);
                            bool v8315 = (0.0f == v8314);
                            if (!(v8315)) {
                                // blk 8316 @497
                                Texture2D<float4> _h390 = ResourceDescriptorHeap[v8297];
                                float4 v8317 = _h390.SampleLevel(__smp_0, float2(v8004, v8314), 0.0f);
                                float v8318 = v8317.x;
                                float v8319 = v8317.y;
                                float v8320 = v8317.z;
                                uint v8321 = (v8273 + 112u);
                                uint v8322 = (v8321 | v8274);
                                uint v8323 = (v8322 + 1240u);
                                uint v8324 = (v8267 + 1u);
                                uint v8325 = (v9 + v8323);
                                uint v8326 = (v8324 << 3u);
                                uint v8327 = (v8325 + v41);
                                bool v8328 = (v8327 < v41);
                                uint v8329 = (v8328 ? v8325 : v8327);
                                uint v8330 = min(v8329, 0x7fffffc0u);
                                ByteAddressBuffer _h391 = ResourceDescriptorHeap[v29];
                                float4 v8331 = float4(asfloat(_h391.Load(v8330)), 0.0f, 0.0f, 0.0f);
                                float v8332 = v8331.x;
                                uint v8333 = asuint(v8332);
                                uint v8334 = (v8324 >> 2u);
                                uint v8335 = (v8326 & 24u);
                                uint v8336 = (v8333 & v3483);
                                bool v8337 = (v8336 != 0u);
                                bool v8338 = (v8334 == 1u);
                                uint v8339 = (v8338 ? v7961 : v7953);
                                bool v8340 = (v8334 == 2u);
                                uint v8341 = (v8340 ? v7969 : v8339);
                                uint v8342 = (v8335 | 0x00080000u);
                                uint v8343 = (v8342 >> 16u);
                                uint v8344 = (v8343 & 127u);
                                uint v8345 = (v8342 & 31u);
                                uint v8346 = (v8341 >> v8345);
                                bool v8347 = (v8344 >= 32u);
                                uint v8348 = (v8343 & 31u);
                                uint v8349 = (1u << v8348);
                                uint v8350 = (v8349 - 1u);
                                uint v8351 = (v8347 ? 0xffffffffu : v8350);
                                uint v8352 = (v8346 & v8351);
                                uint v8353 = (v8352 & 255u);
                                float v8354 = (float)(v8353);
                                float v8355 = (asfloat(0x3b808081u) * v8354);
                                float v8356 = saturate(v8355);
                                uint v8357 = asuint(v8356);
                                uint v8358 = (v8337 ? v8357 : 0u);
                                uint v8359 = (v8337 ? 0u : v8357);
                                float v8360 = (-1.0f + v8319);
                                float v8361 = (-1.0f + v8318);
                                float v8362 = (-1.0f + v8320);
                                float v8363 = asfloat(v8258);
                                float v8364 = (v8318 - v8363);
                                float v8365 = asfloat(v8259);
                                float v8366 = (v8319 - v8365);
                                float v8367 = asfloat(v8260);
                                float v8368 = (v8320 - v8367);
                                float v8369 = asfloat(v8358);
                                float v8370 = mad(v8361, v8369, 1.0f);
                                float v8371 = mad(v8360, v8369, 1.0f);
                                float v8372 = mad(v8362, v8369, 1.0f);
                                float v8373 = asfloat(v8359);
                                float v8374 = mad(v8366, v8373, v8365);
                                v8375 = asuint(v8374);
                                float v8376 = mad(v8368, v8373, v8367);
                                v8377 = asuint(v8376);
                                float v8378 = mad(v8364, v8373, v8363);
                                v8379 = asuint(v8378);
                                float v8380 = asfloat(v8257);
                                float v8381 = (v8371 * v8380);
                                bool v8382 = (v8371 == 0.0f);
                                bool v8383 = (v8380 == 0.0f);
                                uint v8384 = (v8382 || v8383);
                                float v8385 = (v8384 ? 0.0f : v8381);
                                v8386 = asuint(v8385);
                                float v8387 = asfloat(v8256);
                                float v8388 = (v8372 * v8387);
                                bool v8389 = (v8372 == 0.0f);
                                bool v8390 = (v8387 == 0.0f);
                                uint v8391 = (v8389 || v8390);
                                float v8392 = (v8391 ? 0.0f : v8388);
                                v8393 = asuint(v8392);
                                float v8394 = asfloat(v8255);
                                float v8395 = (v8370 * v8394);
                                bool v8396 = (v8370 == 0.0f);
                                bool v8397 = (v8394 == 0.0f);
                                uint v8398 = (v8396 || v8397);
                                float v8399 = (v8398 ? 0.0f : v8395);
                                v8400 = asuint(v8399);
                                v8405 = v8400;
                                v8406 = v8393;
                                v8407 = v8386;
                                v8408 = v8379;
                                v8409 = v8375;
                                v8410 = v8377;
                                break;
                            }
                            // blk 8401 @498
                            v8405 = v8255;
                            v8406 = v8256;
                            v8407 = v8257;
                            v8408 = v8258;
                            v8409 = v8259;
                            v8410 = v8260;
                            break;
                        }
                        // blk 8402 @499
                        v8405 = v8255;
                        v8406 = v8256;
                        v8407 = v8257;
                        v8408 = v8258;
                        v8409 = v8259;
                        v8410 = v8260;
                    } while (false); // end do @501
                } else {
                    // blk 8403 @500
                    v8405 = v8255;
                    v8406 = v8256;
                    v8407 = v8257;
                    v8408 = v8258;
                    v8409 = v8259;
                    v8410 = v8260;
                }
                // blk 8404 @501
                float v8411 = asfloat(v8405);
                float v8412 = asfloat(v8408);
                float v8413 = (v8411 * v8412);
                bool v8414 = (v8411 == 0.0f);
                bool v8415 = (v8412 == 0.0f);
                uint v8416 = (v8414 || v8415);
                v8417 = (v8416 ? 0.0f : v8413);
                float v8418 = asfloat(v8407);
                float v8419 = asfloat(v8409);
                float v8420 = (v8418 * v8419);
                bool v8421 = (v8418 == 0.0f);
                bool v8422 = (v8419 == 0.0f);
                uint v8423 = (v8421 || v8422);
                v8424 = (v8423 ? 0.0f : v8420);
                float v8425 = asfloat(v8406);
                float v8426 = asfloat(v8410);
                float v8427 = (v8425 * v8426);
                bool v8428 = (v8425 == 0.0f);
                bool v8429 = (v8426 == 0.0f);
                uint v8430 = (v8428 || v8429);
                v8431 = (v8430 ? 0.0f : v8427);
                Texture2D<float4> _h392 = ResourceDescriptorHeap[v7917];
                float4 v8432 = _h392.Load(int3(asint(v3473), asint(v3474), 0u));
                float v8433 = v8432.x;
                v8434 = asuint(v8433);
                float v8435 = v8432.y;
                v8436 = asuint(v8435);
                v8437 = v8432.z;
                v8438 = asuint(v8437);
                v8439 = v8432.w;
                uint v8440 = (v8434 >> 23u);
                uint v8441 = (v8440 & 255u);
                uint v8442 = (v8434 & 0x007fffffu);
                uint v8443 = (v8434 >> 31u);
                bool v8444 = (v8441 == 0u);
                bool v8445 = (v8441 == 255u);
                bool v8446 = (v8442 == 0u);
                uint v8447 = (v8434 & 0x00400000u);
                bool v8448 = (v8447 != 0u);
                uint v8449 = (v8446 ? 6u : 7u);
                uint v8450 = (v8444 ? v8449 : 8u);
                uint v8451 = (v8445 ? 9u : v8450);
                uint v8452 = (11u - v8451);
                bool v8453 = (v8443 != 0u);
                uint v8454 = (v8453 ? v8452 : v8451);
                uint v8455 = (v8448 ? 1u : 0u);
                uint v8456 = (v8446 != true);
                uint v8457 = (v8456 && v8445);
                uint v8458 = (v8457 ? v8455 : v8454);
                uint v8459 = (3u >> v8458);
                uint v8460 = (v8459 & 1u);
                bool v8461 = (v8460 != 0u);
                if (!(v8461)) {
                    // blk 8462 @502
                    v8499 = v8434;
                    v8500 = v8436;
                    v8501 = v8438;
                } else {
                    // blk 8463 @503
                    float v8464 = (asfloat(0x3a83126fu) * v8437);
                    uint v8465 = asuint(v8464);
                    uint v8466 = (v8438 >> 23u);
                    uint v8467 = (v8466 & 255u);
                    uint v8468 = (v8438 & 0x007fffffu);
                    uint v8469 = (v8438 >> 31u);
                    bool v8470 = (v8467 == 0u);
                    bool v8471 = (v8467 == 255u);
                    bool v8472 = (v8468 == 0u);
                    uint v8473 = (v8438 & 0x00400000u);
                    bool v8474 = (v8473 != 0u);
                    uint v8475 = (v8472 ? 6u : 7u);
                    uint v8476 = (v8470 ? v8475 : 8u);
                    uint v8477 = (v8471 ? 9u : v8476);
                    uint v8478 = (11u - v8477);
                    bool v8479 = (v8469 != 0u);
                    uint v8480 = (v8479 ? v8478 : v8477);
                    uint v8481 = (v8474 ? 1u : 0u);
                    uint v8482 = (v8472 != true);
                    uint v8483 = (v8482 && v8471);
                    uint v8484 = (v8483 ? v8481 : v8480);
                    uint v8485 = (3u >> v8484);
                    uint v8486 = (v8485 & 1u);
                    bool v8487 = (v8486 != 0u);
                    uint v8488 = (v8487 ? 0u : v8465);
                    float v8489 = asfloat(v8488);
                    float v8490 = (v8489 + v8439);
                    Texture2D<float4> _h393 = ResourceDescriptorHeap[v7917];
                    float4 v8491 = _h393.SampleLevel(__smp_0, float2(v8004, v8490), 0.0f);
                    float v8492 = v8491.x;
                    v8493 = asuint(v8492);
                    float v8494 = v8491.y;
                    v8495 = asuint(v8494);
                    float v8496 = v8491.z;
                    v8497 = asuint(v8496);
                    v8499 = v8493;
                    v8500 = v8495;
                    v8501 = v8497;
                }
                do { // tgt @523
                    do { // tgt @518
                        do { // tgt @515
                            // blk 8498 @504
                            if (v8084) {
                                break;
                            }
                            // blk 8502 @505
                            v8504 = 0u;
                            v8505 = 0u;
                            v8506 = 0x3f800000u;
                            v8507 = 0x3f800000u;
                            v8508 = 0x3f800000u;
                            v8509 = v8501;
                            v8510 = v8500;
                            v8511 = v8499;
                            while (true) { // loop L8503
                                uint v8512 = 0u;
                                uint v8513 = 0u;
                                uint v8514 = 0u;
                                uint v8515 = 0u;
                                uint v8540 = 0u;
                                float v8557 = 0.0f;
                                uint v8619 = 0u;
                                uint v8622 = 0u;
                                uint v8629 = 0u;
                                uint v8636 = 0u;
                                uint v8639 = 0u;
                                uint v8646 = 0u;
                                uint v8656 = 0u;
                                uint v8658 = 0u;
                                // blk 8503 @506
                                v8512 = (v8505 >> 2u);
                                v8513 = (v8505 & 3u);
                                v8514 = (v8512 << 4u);
                                v8515 = (v8513 << 2u);
                                uint v8516 = (v8514 + 16u);
                                uint v8517 = (v8516 | v8515);
                                uint v8518 = (v8517 + 1240u);
                                uint v8519 = (v9 + v8518);
                                uint v8520 = (v8519 + v41);
                                bool v8521 = (v8520 < v41);
                                uint v8522 = (v8521 ? v8519 : v8520);
                                uint v8523 = min(v8522, 0x7fffffc0u);
                                ByteAddressBuffer _h394 = ResourceDescriptorHeap[v29];
                                float4 v8524 = float4(asfloat(_h394.Load(v8523)), 0.0f, 0.0f, 0.0f);
                                float v8525 = v8524.x;
                                uint v8526 = asuint(v8525);
                                uint v8527 = (v8526 & v3481);
                                bool v8528 = (v8527 == 0u);
                                bool v8529 = (v8267 == v8505);
                                uint v8530 = (v8529 || v8528);
                                if (!(v8530)) {
                                    do { // tgt @511
                                        // blk 8531 @507
                                        uint v8532 = (v8512 + v3480);
                                        bool v8533 = (v8513 == 1u);
                                        uint v8534 = (v7 + 320u);
                                        uint v8535 = (v8534 >> 5u);
                                        uint v8536 = (v8535 << 2u);
                                        uint v8537 = min(v8536, 0x7fffffc0u);
                                        float4 v8538 = float4(asfloat(__res_252.Load(v8537)), 0.0f, 0.0f, 0.0f);
                                        float v8539 = v8538.x;
                                        v8540 = asuint(v8539);
                                        Texture2D<float4> _h395 = ResourceDescriptorHeap[v8540];
                                        float4 v8543 = _h395.Load(int3(asint(v8532), asint(v3472), 0u));
                                        float v8544 = v8543.x;
                                        uint v8545 = asuint(v8544);
                                        float v8546 = v8543.y;
                                        uint v8547 = asuint(v8546);
                                        float v8548 = v8543.z;
                                        uint v8549 = asuint(v8548);
                                        float v8550 = v8543.w;
                                        uint v8551 = asuint(v8550);
                                        uint v8552 = (v8533 ? v8547 : v8545);
                                        bool v8553 = (v8513 == 2u);
                                        uint v8554 = (v8553 ? v8549 : v8552);
                                        bool v8555 = (v8513 == 3u);
                                        uint v8556 = (v8555 ? v8551 : v8554);
                                        v8557 = asfloat(v8556);
                                        bool v8558 = (0.0f == v8557);
                                        if (!(v8558)) {
                                            // blk 8559 @508
                                            Texture2D<float4> _h396 = ResourceDescriptorHeap[v8540];
                                            float4 v8560 = _h396.SampleLevel(__smp_0, float2(v8004, v8557), 0.0f);
                                            float v8561 = v8560.x;
                                            float v8562 = v8560.y;
                                            float v8563 = v8560.z;
                                            uint v8564 = (v8514 + 112u);
                                            uint v8565 = (v8564 | v8515);
                                            uint v8566 = (v8565 + 1240u);
                                            uint v8567 = (v8505 + 1u);
                                            uint v8568 = (v9 + v8566);
                                            uint v8569 = (v8567 << 3u);
                                            uint v8570 = (v8568 + v41);
                                            bool v8571 = (v8570 < v41);
                                            uint v8572 = (v8571 ? v8568 : v8570);
                                            uint v8573 = min(v8572, 0x7fffffc0u);
                                            ByteAddressBuffer _h397 = ResourceDescriptorHeap[v29];
                                            float4 v8574 = float4(asfloat(_h397.Load(v8573)), 0.0f, 0.0f, 0.0f);
                                            float v8575 = v8574.x;
                                            uint v8576 = asuint(v8575);
                                            uint v8577 = (v8567 >> 2u);
                                            uint v8578 = (v8569 & 24u);
                                            uint v8579 = (v8576 & v3481);
                                            bool v8580 = (v8579 != 0u);
                                            bool v8581 = (v8577 == 1u);
                                            uint v8582 = (v8581 ? v7961 : v7953);
                                            bool v8583 = (v8577 == 2u);
                                            uint v8584 = (v8583 ? v7969 : v8582);
                                            uint v8585 = (v8578 | 0x00080000u);
                                            uint v8586 = (v8585 >> 16u);
                                            uint v8587 = (v8586 & 127u);
                                            uint v8588 = (v8585 & 31u);
                                            uint v8589 = (v8584 >> v8588);
                                            bool v8590 = (v8587 >= 32u);
                                            uint v8591 = (v8586 & 31u);
                                            uint v8592 = (1u << v8591);
                                            uint v8593 = (v8592 - 1u);
                                            uint v8594 = (v8590 ? 0xffffffffu : v8593);
                                            uint v8595 = (v8589 & v8594);
                                            uint v8596 = (v8595 & 255u);
                                            float v8597 = (float)(v8596);
                                            float v8598 = (asfloat(0x3b808081u) * v8597);
                                            float v8599 = saturate(v8598);
                                            uint v8600 = asuint(v8599);
                                            uint v8601 = (v8580 ? v8600 : 0u);
                                            uint v8602 = (v8580 ? 0u : v8600);
                                            float v8603 = (-1.0f + v8562);
                                            float v8604 = (-1.0f + v8561);
                                            float v8605 = (-1.0f + v8563);
                                            float v8606 = asfloat(v8499);
                                            float v8607 = (v8561 - v8606);
                                            float v8608 = asfloat(v8500);
                                            float v8609 = (v8562 - v8608);
                                            float v8610 = asfloat(v8601);
                                            float v8611 = mad(v8603, v8610, 1.0f);
                                            float v8612 = mad(v8604, v8610, 1.0f);
                                            float v8613 = mad(v8605, v8610, 1.0f);
                                            float v8614 = asfloat(v8501);
                                            float v8615 = (v8563 - v8614);
                                            float v8616 = asfloat(v8602);
                                            float v8617 = asfloat(v8510);
                                            float v8618 = mad(v8609, v8616, v8617);
                                            v8619 = asuint(v8618);
                                            float v8620 = asfloat(v8511);
                                            float v8621 = mad(v8607, v8616, v8620);
                                            v8622 = asuint(v8621);
                                            float v8623 = asfloat(v8508);
                                            float v8624 = (v8611 * v8623);
                                            bool v8625 = (v8611 == 0.0f);
                                            bool v8626 = (v8623 == 0.0f);
                                            uint v8627 = (v8625 || v8626);
                                            float v8628 = (v8627 ? 0.0f : v8624);
                                            v8629 = asuint(v8628);
                                            float v8630 = asfloat(v8507);
                                            float v8631 = (v8613 * v8630);
                                            bool v8632 = (v8613 == 0.0f);
                                            bool v8633 = (v8630 == 0.0f);
                                            uint v8634 = (v8632 || v8633);
                                            float v8635 = (v8634 ? 0.0f : v8631);
                                            v8636 = asuint(v8635);
                                            float v8637 = asfloat(v8509);
                                            float v8638 = mad(v8615, v8616, v8637);
                                            v8639 = asuint(v8638);
                                            float v8640 = asfloat(v8506);
                                            float v8641 = (v8612 * v8640);
                                            bool v8642 = (v8612 == 0.0f);
                                            bool v8643 = (v8640 == 0.0f);
                                            uint v8644 = (v8642 || v8643);
                                            float v8645 = (v8644 ? 0.0f : v8641);
                                            v8646 = asuint(v8645);
                                            v8650 = v8646;
                                            v8651 = v8636;
                                            v8652 = v8629;
                                            v8653 = v8639;
                                            v8654 = v8619;
                                            v8655 = v8622;
                                            break;
                                        }
                                        // blk 8647 @509
                                        v8650 = v8506;
                                        v8651 = v8507;
                                        v8652 = v8508;
                                        v8653 = v8509;
                                        v8654 = v8510;
                                        v8655 = v8511;
                                    } while (false); // end do @511
                                } else {
                                    // blk 8648 @510
                                    v8650 = v8506;
                                    v8651 = v8507;
                                    v8652 = v8508;
                                    v8653 = v8509;
                                    v8654 = v8510;
                                    v8655 = v8511;
                                }
                                // blk 8649 @511
                                v8656 = (v8505 + 1u);
                                bool v8657 = (v8656 >= v8083);
                                v8658 = (v8504 + 1u);
                                bool v8659 = (v8658 >= 4096u);
                                uint v8660 = (v8657 || v8659);
                                if (v8660) {
                                    break;
                                } else {
                                    v8504 = v8658;
                                    v8505 = v8656;
                                    v8506 = v8650;
                                    v8507 = v8651;
                                    v8508 = v8652;
                                    v8509 = v8653;
                                    v8510 = v8654;
                                    v8511 = v8655;
                                    continue;
                                }
                            } // end while L8503
                            do { // tgt @514
                                // blk 8661 @512
                                if (v8268) {
                                    break;
                                }
                                // blk 8662 @513
                                v8807 = v8650;
                                v8808 = v8651;
                                v8809 = v8652;
                                v8810 = v8655;
                                v8811 = v8654;
                                v8812 = v8653;
                                _tgt = 523u; break;
                            } while (false); // end do @514
                            if (_tgt == 514u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 8663 @514
                            v8668 = v8650;
                            v8669 = v8651;
                            v8670 = v8652;
                            v8671 = v8655;
                            v8672 = v8654;
                            v8673 = v8653;
                            _tgt = 518u; break;
                        } while (false); // end do @515
                        if (_tgt == 515u) _tgt = 0u; else if (_tgt != 0u) break;
                        do { // tgt @517
                            // blk 8664 @515
                            if (v8268) {
                                break;
                            }
                            // blk 8665 @516
                            v8807 = 0x3f800000u;
                            v8808 = 0x3f800000u;
                            v8809 = 0x3f800000u;
                            v8810 = v8499;
                            v8811 = v8500;
                            v8812 = v8501;
                            _tgt = 523u; break;
                        } while (false); // end do @517
                        if (_tgt == 517u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 8666 @517
                        v8668 = 0x3f800000u;
                        v8669 = 0x3f800000u;
                        v8670 = 0x3f800000u;
                        v8671 = v8499;
                        v8672 = v8500;
                        v8673 = v8501;
                    } while (false); // end do @518
                    if (_tgt == 518u) _tgt = 0u; else if (_tgt != 0u) break;
                    // blk 8667 @518
                    v8674 = (v8267 >> 2u);
                    v8675 = (v8267 & 3u);
                    v8676 = (v8674 << 4u);
                    v8677 = (v8675 << 2u);
                    uint v8678 = (v8676 + 16u);
                    uint v8679 = (v8678 | v8677);
                    uint v8680 = (v8679 + 1240u);
                    uint v8681 = (v9 + v8680);
                    uint v8682 = (v8681 + v41);
                    bool v8683 = (v8682 < v41);
                    uint v8684 = (v8683 ? v8681 : v8682);
                    uint v8685 = min(v8684, 0x7fffffc0u);
                    ByteAddressBuffer _h398 = ResourceDescriptorHeap[v29];
                    float4 v8686 = float4(asfloat(_h398.Load(v8685)), 0.0f, 0.0f, 0.0f);
                    float v8687 = v8686.x;
                    uint v8688 = asuint(v8687);
                    uint v8689 = (v8688 & v3481);
                    bool v8690 = (v8689 == 0u);
                    if (!(v8690)) {
                        do { // tgt @523
                            // blk 8691 @519
                            uint v8692 = (v8674 + v3480);
                            bool v8693 = (v8675 == 1u);
                            uint v8694 = (v7 + 320u);
                            uint v8695 = (v8694 >> 5u);
                            uint v8696 = (v8695 << 2u);
                            uint v8697 = min(v8696, 0x7fffffc0u);
                            float4 v8698 = float4(asfloat(__res_252.Load(v8697)), 0.0f, 0.0f, 0.0f);
                            float v8699 = v8698.x;
                            v8700 = asuint(v8699);
                            Texture2D<float4> _h399 = ResourceDescriptorHeap[v8700];
                            float4 v8703 = _h399.Load(int3(asint(v8692), asint(v3472), 0u));
                            float v8704 = v8703.x;
                            uint v8705 = asuint(v8704);
                            float v8706 = v8703.y;
                            uint v8707 = asuint(v8706);
                            float v8708 = v8703.z;
                            uint v8709 = asuint(v8708);
                            float v8710 = v8703.w;
                            uint v8711 = asuint(v8710);
                            uint v8712 = (v8693 ? v8707 : v8705);
                            bool v8713 = (v8675 == 2u);
                            uint v8714 = (v8713 ? v8709 : v8712);
                            bool v8715 = (v8675 == 3u);
                            uint v8716 = (v8715 ? v8711 : v8714);
                            v8717 = asfloat(v8716);
                            bool v8718 = (0.0f == v8717);
                            if (!(v8718)) {
                                // blk 8719 @520
                                Texture2D<float4> _h400 = ResourceDescriptorHeap[v8700];
                                float4 v8720 = _h400.SampleLevel(__smp_0, float2(v8004, v8717), 0.0f);
                                float v8721 = v8720.x;
                                float v8722 = v8720.y;
                                float v8723 = v8720.z;
                                uint v8724 = (v8676 + 112u);
                                uint v8725 = (v8724 | v8677);
                                uint v8726 = (v8725 + 1240u);
                                uint v8727 = (v8267 + 1u);
                                uint v8728 = (v9 + v8726);
                                uint v8729 = (v8727 << 3u);
                                uint v8730 = (v8728 + v41);
                                bool v8731 = (v8730 < v41);
                                uint v8732 = (v8731 ? v8728 : v8730);
                                uint v8733 = min(v8732, 0x7fffffc0u);
                                ByteAddressBuffer _h401 = ResourceDescriptorHeap[v29];
                                float4 v8734 = float4(asfloat(_h401.Load(v8733)), 0.0f, 0.0f, 0.0f);
                                float v8735 = v8734.x;
                                uint v8736 = asuint(v8735);
                                uint v8737 = (v8727 >> 2u);
                                uint v8738 = (v8729 & 24u);
                                uint v8739 = (v8736 & v3481);
                                bool v8740 = (v8739 != 0u);
                                bool v8741 = (v8737 == 1u);
                                uint v8742 = (v8741 ? v7961 : v7953);
                                bool v8743 = (v8737 == 2u);
                                uint v8744 = (v8743 ? v7969 : v8742);
                                uint v8745 = (v8738 | 0x00080000u);
                                uint v8746 = (v8745 >> 16u);
                                uint v8747 = (v8746 & 127u);
                                uint v8748 = (v8745 & 31u);
                                uint v8749 = (v8744 >> v8748);
                                bool v8750 = (v8747 >= 32u);
                                uint v8751 = (v8746 & 31u);
                                uint v8752 = (1u << v8751);
                                uint v8753 = (v8752 - 1u);
                                uint v8754 = (v8750 ? 0xffffffffu : v8753);
                                uint v8755 = (v8749 & v8754);
                                uint v8756 = (v8755 & 255u);
                                float v8757 = (float)(v8756);
                                float v8758 = (asfloat(0x3b808081u) * v8757);
                                float v8759 = saturate(v8758);
                                uint v8760 = asuint(v8759);
                                uint v8761 = (v8740 ? v8760 : 0u);
                                uint v8762 = (v8740 ? 0u : v8760);
                                float v8763 = (-1.0f + v8722);
                                float v8764 = (-1.0f + v8721);
                                float v8765 = (-1.0f + v8723);
                                float v8766 = asfloat(v8671);
                                float v8767 = (v8721 - v8766);
                                float v8768 = asfloat(v8672);
                                float v8769 = (v8722 - v8768);
                                float v8770 = asfloat(v8673);
                                float v8771 = (v8723 - v8770);
                                float v8772 = asfloat(v8761);
                                float v8773 = mad(v8764, v8772, 1.0f);
                                float v8774 = mad(v8763, v8772, 1.0f);
                                float v8775 = mad(v8765, v8772, 1.0f);
                                float v8776 = asfloat(v8762);
                                float v8777 = mad(v8769, v8776, v8768);
                                v8778 = asuint(v8777);
                                float v8779 = mad(v8771, v8776, v8770);
                                v8780 = asuint(v8779);
                                float v8781 = mad(v8767, v8776, v8766);
                                v8782 = asuint(v8781);
                                float v8783 = asfloat(v8670);
                                float v8784 = (v8774 * v8783);
                                bool v8785 = (v8774 == 0.0f);
                                bool v8786 = (v8783 == 0.0f);
                                uint v8787 = (v8785 || v8786);
                                float v8788 = (v8787 ? 0.0f : v8784);
                                v8789 = asuint(v8788);
                                float v8790 = asfloat(v8669);
                                float v8791 = (v8775 * v8790);
                                bool v8792 = (v8775 == 0.0f);
                                bool v8793 = (v8790 == 0.0f);
                                uint v8794 = (v8792 || v8793);
                                float v8795 = (v8794 ? 0.0f : v8791);
                                v8796 = asuint(v8795);
                                float v8797 = asfloat(v8668);
                                float v8798 = (v8773 * v8797);
                                bool v8799 = (v8773 == 0.0f);
                                bool v8800 = (v8797 == 0.0f);
                                uint v8801 = (v8799 || v8800);
                                float v8802 = (v8801 ? 0.0f : v8798);
                                v8803 = asuint(v8802);
                                v8807 = v8803;
                                v8808 = v8796;
                                v8809 = v8789;
                                v8810 = v8782;
                                v8811 = v8778;
                                v8812 = v8780;
                                break;
                            }
                            // blk 8804 @521
                            v8807 = v8668;
                            v8808 = v8669;
                            v8809 = v8670;
                            v8810 = v8671;
                            v8811 = v8672;
                            v8812 = v8673;
                        } while (false); // end do @523
                    } else {
                        // blk 8805 @522
                        v8807 = v8668;
                        v8808 = v8669;
                        v8809 = v8670;
                        v8810 = v8671;
                        v8811 = v8672;
                        v8812 = v8673;
                    }
                } while (false); // end do @523
                if (_tgt != 0u) { if (_tgt == 100002u) { _tgt = 0u; continue; } if (_tgt == 523u) _tgt = 0u; else break; }
                // blk 8806 @523
                float v8813 = asfloat(v8807);
                float v8814 = asfloat(v8810);
                float v8815 = (-v8417);
                float v8816 = mad(v8813, v8814, v8815);
                float v8817 = asfloat(v8809);
                float v8818 = asfloat(v8811);
                float v8819 = (-v8424);
                float v8820 = mad(v8817, v8818, v8819);
                float v8821 = asfloat(v8808);
                float v8822 = asfloat(v8812);
                float v8823 = (-v8431);
                float v8824 = mad(v8821, v8822, v8823);
                v8825 = mad(v8816, v8012, v8417);
                v8826 = asuint(v8825);
                v8827 = mad(v8820, v8012, v8424);
                v8828 = asuint(v8827);
                v8829 = mad(v8824, v8012, v8431);
                v8830 = asuint(v8829);
                uint v8831 = (v3432 + v41);
                bool v8832 = (v8831 < v41);
                uint v8833 = (v8832 ? v3432 : v8831);
                uint v8834 = min(v8833, 0x7fffffc0u);
                ByteAddressBuffer _h402 = ResourceDescriptorHeap[v29];
                float4 v8835 = float4(asfloat(_h402.Load(v8834)), 0.0f, 0.0f, 0.0f);
                float v8836 = v8835.x;
                v8837 = asuint(v8836);
                bool v8838 = (v8837 != 1u);
                if (!(v8838)) {
                    // blk 8839 @524
                    uint v8840 = (v3431 + v41);
                    bool v8841 = (v8840 < v41);
                    uint v8842 = (v8841 ? v3431 : v8840);
                    uint v8843 = min(v8842, 0x7fffffc0u);
                    ByteAddressBuffer _h403 = ResourceDescriptorHeap[v29];
                    float4 v8844 = float4(asfloat(_h403.Load(v8843)), 0.0f, 0.0f, 0.0f);
                    float v8845 = v8844.x;
                    uint v8846 = (v3431 + 4u);
                    uint v8847 = (v8846 + v41);
                    bool v8848 = (v8847 < v41);
                    uint v8849 = (v8848 ? v8846 : v8847);
                    uint v8850 = min(v8849, 0x7fffffc0u);
                    ByteAddressBuffer _h404 = ResourceDescriptorHeap[v29];
                    float4 v8851 = float4(asfloat(_h404.Load(v8850)), 0.0f, 0.0f, 0.0f);
                    float v8852 = v8851.x;
                    uint v8853 = (v3431 + 8u);
                    uint v8854 = (v8853 + v41);
                    bool v8855 = (v8854 < v41);
                    uint v8856 = (v8855 ? v8853 : v8854);
                    uint v8857 = min(v8856, 0x7fffffc0u);
                    ByteAddressBuffer _h405 = ResourceDescriptorHeap[v29];
                    float4 v8858 = float4(asfloat(_h405.Load(v8857)), 0.0f, 0.0f, 0.0f);
                    float v8859 = v8858.x;
                    uint v8860 = (v3430 + v41);
                    bool v8861 = (v8860 < v41);
                    uint v8862 = (v8861 ? v3430 : v8860);
                    uint v8863 = min(v8862, 0x7fffffc0u);
                    ByteAddressBuffer _h406 = ResourceDescriptorHeap[v29];
                    float4 v8864 = float4(asfloat(_h406.Load(v8863)), 0.0f, 0.0f, 0.0f);
                    float v8865 = v8864.x;
                    uint v8866 = (v3430 + 4u);
                    uint v8867 = (v8866 + v41);
                    bool v8868 = (v8867 < v41);
                    uint v8869 = (v8868 ? v8866 : v8867);
                    uint v8870 = min(v8869, 0x7fffffc0u);
                    ByteAddressBuffer _h407 = ResourceDescriptorHeap[v29];
                    float4 v8871 = float4(asfloat(_h407.Load(v8870)), 0.0f, 0.0f, 0.0f);
                    float v8872 = v8871.x;
                    uint v8873 = (v3430 + 8u);
                    uint v8874 = (v8873 + v41);
                    bool v8875 = (v8874 < v41);
                    uint v8876 = (v8875 ? v8873 : v8874);
                    uint v8877 = min(v8876, 0x7fffffc0u);
                    ByteAddressBuffer _h408 = ResourceDescriptorHeap[v29];
                    float4 v8878 = float4(asfloat(_h408.Load(v8877)), 0.0f, 0.0f, 0.0f);
                    float v8879 = v8878.x;
                    uint v8880 = (v3429 + v41);
                    bool v8881 = (v8880 < v41);
                    uint v8882 = (v8881 ? v3429 : v8880);
                    uint v8883 = min(v8882, 0x7fffffc0u);
                    ByteAddressBuffer _h409 = ResourceDescriptorHeap[v29];
                    float4 v8884 = float4(asfloat(_h409.Load(v8883)), 0.0f, 0.0f, 0.0f);
                    float v8885 = v8884.x;
                    uint v8886 = (v3429 + 4u);
                    uint v8887 = (v8886 + v41);
                    bool v8888 = (v8887 < v41);
                    uint v8889 = (v8888 ? v8886 : v8887);
                    uint v8890 = min(v8889, 0x7fffffc0u);
                    ByteAddressBuffer _h410 = ResourceDescriptorHeap[v29];
                    float4 v8891 = float4(asfloat(_h410.Load(v8890)), 0.0f, 0.0f, 0.0f);
                    float v8892 = v8891.x;
                    uint v8893 = (v3429 + 8u);
                    uint v8894 = (v8893 + v41);
                    bool v8895 = (v8894 < v41);
                    uint v8896 = (v8895 ? v8893 : v8894);
                    uint v8897 = min(v8896, 0x7fffffc0u);
                    ByteAddressBuffer _h411 = ResourceDescriptorHeap[v29];
                    float4 v8898 = float4(asfloat(_h411.Load(v8897)), 0.0f, 0.0f, 0.0f);
                    float v8899 = v8898.x;
                    float v8900 = (v8845 * v8825);
                    bool v8901 = (v8845 == 0.0f);
                    bool v8902 = (v8825 == 0.0f);
                    uint v8903 = (v8901 || v8902);
                    float v8904 = (v8903 ? 0.0f : v8900);
                    float v8905 = (v8865 * v8825);
                    bool v8906 = (v8865 == 0.0f);
                    uint v8907 = (v8906 || v8902);
                    float v8908 = (v8907 ? 0.0f : v8905);
                    float v8909 = (v8885 * v8825);
                    bool v8910 = (v8885 == 0.0f);
                    uint v8911 = (v8910 || v8902);
                    float v8912 = (v8911 ? 0.0f : v8909);
                    float v8913 = mad(v8852, v8827, v8904);
                    float v8914 = mad(v8872, v8827, v8908);
                    float v8915 = mad(v8892, v8827, v8912);
                    float v8916 = mad(v8859, v8829, v8913);
                    v8917 = asuint(v8916);
                    float v8918 = mad(v8879, v8829, v8914);
                    v8919 = asuint(v8918);
                    float v8920 = mad(v8899, v8829, v8915);
                    v8921 = asuint(v8920);
                    v9010 = v8921;
                    v9011 = v8919;
                    v9012 = v8917;
                } else {
                    do { // tgt @528
                        // blk 8922 @525
                        bool v8923 = (v8837 != 2u);
                        if (!(v8923)) {
                            // blk 8924 @526
                            uint v8925 = (v9 + 16u);
                            uint v8926 = (v3387 + v41);
                            bool v8927 = (v8926 < v41);
                            uint v8928 = (v8927 ? v3387 : v8926);
                            uint v8929 = min(v8928, 0x7fffffc0u);
                            ByteAddressBuffer _h412 = ResourceDescriptorHeap[v29];
                            float4 v8930 = float4(asfloat(_h412.Load(v8929)), 0.0f, 0.0f, 0.0f);
                            float v8931 = v8930.x;
                            uint v8932 = (v3387 + 4u);
                            uint v8933 = (v8932 + v41);
                            bool v8934 = (v8933 < v41);
                            uint v8935 = (v8934 ? v8932 : v8933);
                            uint v8936 = min(v8935, 0x7fffffc0u);
                            ByteAddressBuffer _h413 = ResourceDescriptorHeap[v29];
                            float4 v8937 = float4(asfloat(_h413.Load(v8936)), 0.0f, 0.0f, 0.0f);
                            float v8938 = v8937.x;
                            uint v8939 = (v3387 + 8u);
                            uint v8940 = (v8939 + v41);
                            bool v8941 = (v8940 < v41);
                            uint v8942 = (v8941 ? v8939 : v8940);
                            uint v8943 = min(v8942, 0x7fffffc0u);
                            ByteAddressBuffer _h414 = ResourceDescriptorHeap[v29];
                            float4 v8944 = float4(asfloat(_h414.Load(v8943)), 0.0f, 0.0f, 0.0f);
                            float v8945 = v8944.x;
                            uint v8946 = (v3388 + v41);
                            bool v8947 = (v8946 < v41);
                            uint v8948 = (v8947 ? v3388 : v8946);
                            uint v8949 = min(v8948, 0x7fffffc0u);
                            ByteAddressBuffer _h415 = ResourceDescriptorHeap[v29];
                            float4 v8950 = float4(asfloat(_h415.Load(v8949)), 0.0f, 0.0f, 0.0f);
                            float v8951 = v8950.x;
                            uint v8952 = (v3388 + 4u);
                            uint v8953 = (v8952 + v41);
                            bool v8954 = (v8953 < v41);
                            uint v8955 = (v8954 ? v8952 : v8953);
                            uint v8956 = min(v8955, 0x7fffffc0u);
                            ByteAddressBuffer _h416 = ResourceDescriptorHeap[v29];
                            float4 v8957 = float4(asfloat(_h416.Load(v8956)), 0.0f, 0.0f, 0.0f);
                            float v8958 = v8957.x;
                            uint v8959 = (v3388 + 8u);
                            uint v8960 = (v8959 + v41);
                            bool v8961 = (v8960 < v41);
                            uint v8962 = (v8961 ? v8959 : v8960);
                            uint v8963 = min(v8962, 0x7fffffc0u);
                            ByteAddressBuffer _h417 = ResourceDescriptorHeap[v29];
                            float4 v8964 = float4(asfloat(_h417.Load(v8963)), 0.0f, 0.0f, 0.0f);
                            float v8965 = v8964.x;
                            uint v8966 = (v8925 + v41);
                            bool v8967 = (v8966 < v41);
                            uint v8968 = (v8967 ? v8925 : v8966);
                            uint v8969 = min(v8968, 0x7fffffc0u);
                            ByteAddressBuffer _h418 = ResourceDescriptorHeap[v29];
                            float4 v8970 = float4(asfloat(_h418.Load(v8969)), 0.0f, 0.0f, 0.0f);
                            float v8971 = v8970.x;
                            uint v8972 = (v8925 + 4u);
                            uint v8973 = (v8972 + v41);
                            bool v8974 = (v8973 < v41);
                            uint v8975 = (v8974 ? v8972 : v8973);
                            uint v8976 = min(v8975, 0x7fffffc0u);
                            ByteAddressBuffer _h419 = ResourceDescriptorHeap[v29];
                            float4 v8977 = float4(asfloat(_h419.Load(v8976)), 0.0f, 0.0f, 0.0f);
                            float v8978 = v8977.x;
                            uint v8979 = (v8925 + 8u);
                            uint v8980 = (v8979 + v41);
                            bool v8981 = (v8980 < v41);
                            uint v8982 = (v8981 ? v8979 : v8980);
                            uint v8983 = min(v8982, 0x7fffffc0u);
                            ByteAddressBuffer _h420 = ResourceDescriptorHeap[v29];
                            float4 v8984 = float4(asfloat(_h420.Load(v8983)), 0.0f, 0.0f, 0.0f);
                            float v8985 = v8984.x;
                            float v8986 = (v8931 * v8825);
                            bool v8987 = (v8931 == 0.0f);
                            bool v8988 = (v8825 == 0.0f);
                            uint v8989 = (v8987 || v8988);
                            float v8990 = (v8989 ? 0.0f : v8986);
                            float v8991 = (v8951 * v8825);
                            bool v8992 = (v8951 == 0.0f);
                            uint v8993 = (v8992 || v8988);
                            float v8994 = (v8993 ? 0.0f : v8991);
                            float v8995 = (v8971 * v8825);
                            bool v8996 = (v8971 == 0.0f);
                            uint v8997 = (v8996 || v8988);
                            float v8998 = (v8997 ? 0.0f : v8995);
                            float v8999 = mad(v8938, v8827, v8990);
                            float v9000 = mad(v8958, v8827, v8994);
                            float v9001 = mad(v8978, v8827, v8998);
                            float v9002 = mad(v8945, v8829, v8999);
                            v9003 = asuint(v9002);
                            float v9004 = mad(v8965, v8829, v9000);
                            v9005 = asuint(v9004);
                            float v9006 = mad(v8985, v8829, v9001);
                            v9007 = asuint(v9006);
                            v9010 = v9003;
                            v9011 = v9005;
                            v9012 = v9007;
                            break;
                        }
                        // blk 9008 @527
                        v9010 = v8830;
                        v9011 = v8828;
                        v9012 = v8826;
                    } while (false); // end do @528
                }
                // blk 9009 @528
                uint v9013 = (v3423 + v41);
                bool v9014 = (v9013 < v41);
                uint v9015 = (v9014 ? v3423 : v9013);
                uint v9016 = min(v9015, 0x7fffffc0u);
                ByteAddressBuffer _h421 = ResourceDescriptorHeap[v29];
                float4 v9017 = float4(asfloat(_h421.Load(v9016)), 0.0f, 0.0f, 0.0f);
                float v9018 = v9017.x;
                uint v9019 = (v3423 + 4u);
                uint v9020 = (v9019 + v41);
                bool v9021 = (v9020 < v41);
                uint v9022 = (v9021 ? v9019 : v9020);
                uint v9023 = min(v9022, 0x7fffffc0u);
                ByteAddressBuffer _h422 = ResourceDescriptorHeap[v29];
                float4 v9024 = float4(asfloat(_h422.Load(v9023)), 0.0f, 0.0f, 0.0f);
                float v9025 = v9024.x;
                uint v9026 = (v3423 + 8u);
                uint v9027 = (v9026 + v41);
                bool v9028 = (v9027 < v41);
                uint v9029 = (v9028 ? v9026 : v9027);
                uint v9030 = min(v9029, 0x7fffffc0u);
                ByteAddressBuffer _h423 = ResourceDescriptorHeap[v29];
                float4 v9031 = float4(asfloat(_h423.Load(v9030)), 0.0f, 0.0f, 0.0f);
                float v9032 = v9031.x;
                uint v9033 = (v7832 & 2u);
                bool v9034 = (v9033 == 0u);
                float v9035 = asfloat(v9010);
                float v9036 = (v9032 * v9035);
                bool v9037 = (v9032 == 0.0f);
                bool v9038 = (v9035 == 0.0f);
                uint v9039 = (v9037 || v9038);
                v9040 = (v9039 ? 0.0f : v9036);
                v9041 = asuint(v9040);
                float v9042 = asfloat(v9011);
                float v9043 = (v9025 * v9042);
                bool v9044 = (v9025 == 0.0f);
                bool v9045 = (v9042 == 0.0f);
                uint v9046 = (v9044 || v9045);
                v9047 = (v9046 ? 0.0f : v9043);
                v9048 = asuint(v9047);
                float v9049 = asfloat(v9012);
                float v9050 = (v9018 * v9049);
                bool v9051 = (v9018 == 0.0f);
                bool v9052 = (v9049 == 0.0f);
                uint v9053 = (v9051 || v9052);
                v9054 = (v9053 ? 0.0f : v9050);
                v9055 = asuint(v9054);
                if (!(v9034)) {
                    // blk 9056 @529
                    uint v9057 = (v3422 + v41);
                    bool v9058 = (v9057 < v41);
                    uint v9059 = (v9058 ? v3422 : v9057);
                    uint v9060 = min(v9059, 0x7fffffc0u);
                    ByteAddressBuffer _h424 = ResourceDescriptorHeap[v29];
                    float4 v9061 = float4(asfloat(_h424.Load(v9060)), 0.0f, 0.0f, 0.0f);
                    float v9062 = v9061.x;
                    float v9063 = (v9062 * v9054);
                    bool v9064 = (v9062 == 0.0f);
                    bool v9065 = (v9054 == 0.0f);
                    uint v9066 = (v9064 || v9065);
                    float v9067 = (v9066 ? 0.0f : v9063);
                    v9068 = asuint(v9067);
                    float v9069 = (v9062 * v9047);
                    bool v9070 = (v9047 == 0.0f);
                    uint v9071 = (v9064 || v9070);
                    float v9072 = (v9071 ? 0.0f : v9069);
                    v9073 = asuint(v9072);
                    float v9074 = (v9062 * v9040);
                    bool v9075 = (v9040 == 0.0f);
                    uint v9076 = (v9064 || v9075);
                    float v9077 = (v9076 ? 0.0f : v9074);
                    v9078 = asuint(v9077);
                    v9081 = v9078;
                    v9082 = v9073;
                    v9083 = v9068;
                } else {
                    // blk 9079 @530
                    v9081 = v9041;
                    v9082 = v9048;
                    v9083 = v9055;
                }
                // blk 9080 @531
                uint v9084 = (v7953 >> 2u);
                uint v9085 = (1u & v9084);
                bool v9086 = (v9085 == 1u);
                uint v9087 = (v9086 ? 0u : 0x3f800000u);
                float v9088 = asfloat(v9087);
                float v9089 = (v9088 * v8011);
                bool v9090 = (v9088 == 0.0f);
                bool v9091 = (v8011 == 0.0f);
                uint v9092 = (v9090 || v9091);
                float v9093 = (v9092 ? 0.0f : v9089);
                float v9094 = asfloat(v9082);
                float v9095 = mad(v9093, v9094, v7813);
                float v9096 = asfloat(v9083);
                float v9097 = mad(v9093, v9096, v7808);
                float v9098 = asfloat(v9081);
                float v9099 = mad(v9093, v9098, v7818);
                float v9100 = (v9095 * v9095);
                float v9101 = mad(v9097, v9097, v9100);
                float v9102 = mad(v9099, v9099, v9101);
                bool v9103 = (asfloat(0x38d1b717u) <= v9102);
                float v9104 = rsqrt(v9102);
                float v9105 = sqrt(v9102);
                v9106 = (v9103 ? v9105 : 0.0f);
                v9107 = asuint(v9106);
                float v9108 = (v9097 * v9104);
                bool v9109 = (v9097 == 0.0f);
                bool v9110 = (v9104 == 0.0f);
                uint v9111 = (v9109 || v9110);
                float v9112 = (v9111 ? 0.0f : v9108);
                v9113 = (v9103 ? v9112 : v7793);
                v9114 = asuint(v9113);
                float v9115 = (v9095 * v9104);
                bool v9116 = (v9095 == 0.0f);
                uint v9117 = (v9116 || v9110);
                float v9118 = (v9117 ? 0.0f : v9115);
                v9119 = (v9103 ? v9118 : v7798);
                v9120 = asuint(v9119);
                float v9121 = (v9099 * v9104);
                bool v9122 = (v9099 == 0.0f);
                uint v9123 = (v9122 || v9110);
                float v9124 = (v9123 ? 0.0f : v9121);
                v9125 = (v9103 ? v9124 : v7803);
                v9126 = asuint(v9125);
                float v9127 = (v9113 * v8011);
                v9128 = (v9113 == 0.0f);
                uint v9129 = (v9128 || v9091);
                float v9130 = (v9129 ? 0.0f : v9127);
                float v9131 = (v9119 * v8011);
                v9132 = (v9119 == 0.0f);
                uint v9133 = (v9132 || v9091);
                float v9134 = (v9133 ? 0.0f : v9131);
                float v9135 = (v9125 * v8011);
                v9136 = (v9125 == 0.0f);
                uint v9137 = (v9136 || v9091);
                float v9138 = (v9137 ? 0.0f : v9135);
                float v9139 = asfloat(v7908);
                float v9140 = (v9139 + v8004);
                v9141 = asuint(v9140);
                v9142 = mad(v9130, v9106, v5650);
                v9143 = asuint(v9142);
                v9144 = mad(v9134, v9106, v5652);
                v9145 = asuint(v9144);
                v9146 = mad(v9138, v9106, v5654);
                v9147 = asuint(v9146);
                uint v9148 = (v3421 + v41);
                bool v9149 = (v9148 < v41);
                uint v9150 = (v9149 ? v3421 : v9148);
                uint v9151 = min(v9150, 0x7fffffc0u);
                ByteAddressBuffer _h425 = ResourceDescriptorHeap[v29];
                float4 v9152 = float4(asfloat(_h425.Load(v9151)), 0.0f, 0.0f, 0.0f);
                float v9153 = v9152.x;
                uint v9154 = asuint(v9153);
                uint v9155 = (v7953 & 4u);
                bool v9156 = (v9155 != 0u);
                uint v9157 = (1u & v9154);
                bool v9158 = (v9157 == 1u);
                uint v9159 = (v9156 && v9158);
                if (!(v9159)) {
                    // blk 9160 @532
                    Texture2D<float4> _h426 = ResourceDescriptorHeap[v7917];
                    float4 v9161 = _h426.Load(int3(asint(v3470), asint(v3471), 0u));
                    float v9162 = v9161.x;
                    v9163 = asuint(v9162);
                    float v9164 = v9161.y;
                    v9165 = asuint(v9164);
                    v9166 = v9161.z;
                    v9167 = asuint(v9166);
                    v9168 = v9161.w;
                    v9169 = asuint(v9168);
                    uint v9170 = (0xfd1e8699u + v5573);
                    uint v9171 = (v9170 << 8u);
                    uint v9172 = (v9171 >> 8u);
                    uint v9173 = (0x00c083c5u * v9172);
                    uint v9174 = (v9173 + 0x5f06a0c5u);
                    uint v9175 = (v9170 >> 12u);
                    uint v9176 = (v9174 >> 12u);
                    uint v9177 = (v9175 ^ v9170);
                    uint v9178 = (v9176 ^ v9174);
                    uint v9179 = (v9178 << 8u);
                    uint v9180 = (v9179 >> 8u);
                    uint v9181 = (0x00c083c5u * v9180);
                    uint v9182 = (v9181 + v9177);
                    uint v9183 = (v9182 >> 12u);
                    uint v9184 = (0x00ffffffu & v9182);
                    uint v9185 = (v9184 ^ v9183);
                    float v9186 = (float)(v9185);
                    v9187 = (asfloat(0x33800000u) * v9186);
                    uint v9188 = (v9163 >> 23u);
                    uint v9189 = (v9188 & 255u);
                    uint v9190 = (v9163 & 0x007fffffu);
                    uint v9191 = (v9163 >> 31u);
                    bool v9192 = (v9189 == 0u);
                    bool v9193 = (v9189 == 255u);
                    bool v9194 = (v9190 == 0u);
                    uint v9195 = (v9163 & 0x00400000u);
                    bool v9196 = (v9195 != 0u);
                    uint v9197 = (v9194 ? 6u : 7u);
                    uint v9198 = (v9192 ? v9197 : 8u);
                    uint v9199 = (v9193 ? 9u : v9198);
                    uint v9200 = (11u - v9199);
                    bool v9201 = (v9191 != 0u);
                    uint v9202 = (v9201 ? v9200 : v9199);
                    uint v9203 = (v9196 ? 1u : 0u);
                    uint v9204 = (v9194 != true);
                    uint v9205 = (v9204 && v9193);
                    uint v9206 = (v9205 ? v9203 : v9202);
                    uint v9207 = (3u >> v9206);
                    uint v9208 = (v9207 & 1u);
                    bool v9209 = (v9208 != 0u);
                    if (!(v9209)) {
                        // blk 9210 @533
                        v9249 = v9163;
                        v9250 = v9165;
                        v9251 = v9167;
                        v9252 = v9169;
                    } else {
                        // blk 9211 @534
                        float v9212 = (asfloat(0x3a83126fu) * v9166);
                        uint v9213 = asuint(v9212);
                        uint v9214 = (v9167 >> 23u);
                        uint v9215 = (v9214 & 255u);
                        uint v9216 = (v9167 & 0x007fffffu);
                        uint v9217 = (v9167 >> 31u);
                        bool v9218 = (v9215 == 0u);
                        bool v9219 = (v9215 == 255u);
                        bool v9220 = (v9216 == 0u);
                        uint v9221 = (v9167 & 0x00400000u);
                        bool v9222 = (v9221 != 0u);
                        uint v9223 = (v9220 ? 6u : 7u);
                        uint v9224 = (v9218 ? v9223 : 8u);
                        uint v9225 = (v9219 ? 9u : v9224);
                        uint v9226 = (11u - v9225);
                        bool v9227 = (v9217 != 0u);
                        uint v9228 = (v9227 ? v9226 : v9225);
                        uint v9229 = (v9222 ? 1u : 0u);
                        uint v9230 = (v9220 != true);
                        uint v9231 = (v9230 && v9219);
                        uint v9232 = (v9231 ? v9229 : v9228);
                        uint v9233 = (3u >> v9232);
                        uint v9234 = (v9233 & 1u);
                        bool v9235 = (v9234 != 0u);
                        uint v9236 = (v9235 ? 0u : v9213);
                        float v9237 = asfloat(v9236);
                        float v9238 = (v9237 + v9168);
                        Texture2D<float4> _h427 = ResourceDescriptorHeap[v7917];
                        float4 v9239 = _h427.SampleLevel(__smp_0, float2(v8004, v9238), 0.0f);
                        float v9240 = v9239.x;
                        v9241 = asuint(v9240);
                        float v9242 = v9239.y;
                        v9243 = asuint(v9242);
                        float v9244 = v9239.z;
                        v9245 = asuint(v9244);
                        float v9246 = v9239.w;
                        v9247 = asuint(v9246);
                        v9249 = v9241;
                        v9250 = v9243;
                        v9251 = v9245;
                        v9252 = v9247;
                    }
                    do { // tgt @554
                        do { // tgt @549
                            do { // tgt @546
                                // blk 9248 @535
                                if (v8084) {
                                    break;
                                }
                                // blk 9253 @536
                                v9255 = 0u;
                                v9256 = 0u;
                                v9257 = 0x3f800000u;
                                v9258 = 0x3f800000u;
                                v9259 = 0x3f800000u;
                                v9260 = 0x3f800000u;
                                v9261 = v9251;
                                v9262 = v9250;
                                v9263 = v9249;
                                v9264 = v9252;
                                while (true) { // loop L9254
                                    uint v9265 = 0u;
                                    uint v9266 = 0u;
                                    uint v9267 = 0u;
                                    uint v9268 = 0u;
                                    uint v9293 = 0u;
                                    float v9310 = 0.0f;
                                    uint v9377 = 0u;
                                    uint v9380 = 0u;
                                    uint v9387 = 0u;
                                    uint v9390 = 0u;
                                    uint v9393 = 0u;
                                    uint v9400 = 0u;
                                    uint v9407 = 0u;
                                    uint v9414 = 0u;
                                    uint v9426 = 0u;
                                    uint v9428 = 0u;
                                    // blk 9254 @537
                                    v9265 = (v9256 >> 2u);
                                    v9266 = (v9256 & 3u);
                                    v9267 = (v9265 << 4u);
                                    v9268 = (v9266 << 2u);
                                    uint v9269 = (v9267 + 16u);
                                    uint v9270 = (v9269 | v9268);
                                    uint v9271 = (v9270 + 1240u);
                                    uint v9272 = (v9 + v9271);
                                    uint v9273 = (v9272 + v41);
                                    bool v9274 = (v9273 < v41);
                                    uint v9275 = (v9274 ? v9272 : v9273);
                                    uint v9276 = min(v9275, 0x7fffffc0u);
                                    ByteAddressBuffer _h428 = ResourceDescriptorHeap[v29];
                                    float4 v9277 = float4(asfloat(_h428.Load(v9276)), 0.0f, 0.0f, 0.0f);
                                    float v9278 = v9277.x;
                                    uint v9279 = asuint(v9278);
                                    uint v9280 = (v9279 & v3479);
                                    bool v9281 = (v9280 == 0u);
                                    bool v9282 = (v8267 == v9256);
                                    uint v9283 = (v9282 || v9281);
                                    if (!(v9283)) {
                                        do { // tgt @542
                                            // blk 9284 @538
                                            uint v9285 = (v9265 + v3478);
                                            bool v9286 = (v9266 == 1u);
                                            uint v9287 = (v7 + 320u);
                                            uint v9288 = (v9287 >> 5u);
                                            uint v9289 = (v9288 << 2u);
                                            uint v9290 = min(v9289, 0x7fffffc0u);
                                            float4 v9291 = float4(asfloat(__res_252.Load(v9290)), 0.0f, 0.0f, 0.0f);
                                            float v9292 = v9291.x;
                                            v9293 = asuint(v9292);
                                            Texture2D<float4> _h429 = ResourceDescriptorHeap[v9293];
                                            float4 v9296 = _h429.Load(int3(asint(v9285), asint(v3469), 0u));
                                            float v9297 = v9296.x;
                                            uint v9298 = asuint(v9297);
                                            float v9299 = v9296.y;
                                            uint v9300 = asuint(v9299);
                                            float v9301 = v9296.z;
                                            uint v9302 = asuint(v9301);
                                            float v9303 = v9296.w;
                                            uint v9304 = asuint(v9303);
                                            uint v9305 = (v9286 ? v9300 : v9298);
                                            bool v9306 = (v9266 == 2u);
                                            uint v9307 = (v9306 ? v9302 : v9305);
                                            bool v9308 = (v9266 == 3u);
                                            uint v9309 = (v9308 ? v9304 : v9307);
                                            v9310 = asfloat(v9309);
                                            bool v9311 = (0.0f == v9310);
                                            if (!(v9311)) {
                                                // blk 9312 @539
                                                Texture2D<float4> _h430 = ResourceDescriptorHeap[v9293];
                                                float4 v9313 = _h430.SampleLevel(__smp_0, float2(v8004, v9310), 0.0f);
                                                float v9314 = v9313.x;
                                                float v9315 = v9313.y;
                                                float v9316 = v9313.z;
                                                float v9317 = v9313.w;
                                                uint v9318 = (v9267 + 112u);
                                                uint v9319 = (v9318 | v9268);
                                                uint v9320 = (v9319 + 1240u);
                                                uint v9321 = (v9256 + 1u);
                                                uint v9322 = (v9 + v9320);
                                                uint v9323 = (v9321 << 3u);
                                                uint v9324 = (v9322 + v41);
                                                bool v9325 = (v9324 < v41);
                                                uint v9326 = (v9325 ? v9322 : v9324);
                                                uint v9327 = min(v9326, 0x7fffffc0u);
                                                ByteAddressBuffer _h431 = ResourceDescriptorHeap[v29];
                                                float4 v9328 = float4(asfloat(_h431.Load(v9327)), 0.0f, 0.0f, 0.0f);
                                                float v9329 = v9328.x;
                                                uint v9330 = asuint(v9329);
                                                uint v9331 = (v9321 >> 2u);
                                                uint v9332 = (v9323 & 24u);
                                                uint v9333 = (v9330 & v3479);
                                                bool v9334 = (v9333 != 0u);
                                                bool v9335 = (v9331 == 1u);
                                                uint v9336 = (v9335 ? v7961 : v7953);
                                                bool v9337 = (v9331 == 2u);
                                                uint v9338 = (v9337 ? v7969 : v9336);
                                                uint v9339 = (v9332 | 0x00080000u);
                                                uint v9340 = (v9339 >> 16u);
                                                uint v9341 = (v9340 & 127u);
                                                uint v9342 = (v9339 & 31u);
                                                uint v9343 = (v9338 >> v9342);
                                                bool v9344 = (v9341 >= 32u);
                                                uint v9345 = (v9340 & 31u);
                                                uint v9346 = (1u << v9345);
                                                uint v9347 = (v9346 - 1u);
                                                uint v9348 = (v9344 ? 0xffffffffu : v9347);
                                                uint v9349 = (v9343 & v9348);
                                                uint v9350 = (v9349 & 255u);
                                                float v9351 = (float)(v9350);
                                                float v9352 = (asfloat(0x3b808081u) * v9351);
                                                float v9353 = saturate(v9352);
                                                uint v9354 = asuint(v9353);
                                                uint v9355 = (v9334 ? v9354 : 0u);
                                                uint v9356 = (v9334 ? 0u : v9354);
                                                float v9357 = (-1.0f + v9316);
                                                float v9358 = (-1.0f + v9315);
                                                float v9359 = (-1.0f + v9317);
                                                float v9360 = (-1.0f + v9314);
                                                float v9361 = asfloat(v9250);
                                                float v9362 = (v9315 - v9361);
                                                float v9363 = asfloat(v9355);
                                                float v9364 = mad(v9357, v9363, 1.0f);
                                                float v9365 = mad(v9358, v9363, 1.0f);
                                                float v9366 = asfloat(v9251);
                                                float v9367 = (v9316 - v9366);
                                                float v9368 = mad(v9360, v9363, 1.0f);
                                                float v9369 = mad(v9359, v9363, 1.0f);
                                                float v9370 = asfloat(v9249);
                                                float v9371 = (v9314 - v9370);
                                                float v9372 = asfloat(v9252);
                                                float v9373 = (v9317 - v9372);
                                                float v9374 = asfloat(v9356);
                                                float v9375 = asfloat(v9261);
                                                float v9376 = mad(v9367, v9374, v9375);
                                                v9377 = asuint(v9376);
                                                float v9378 = asfloat(v9262);
                                                float v9379 = mad(v9362, v9374, v9378);
                                                v9380 = asuint(v9379);
                                                float v9381 = asfloat(v9257);
                                                float v9382 = (v9369 * v9381);
                                                bool v9383 = (v9369 == 0.0f);
                                                bool v9384 = (v9381 == 0.0f);
                                                uint v9385 = (v9383 || v9384);
                                                float v9386 = (v9385 ? 0.0f : v9382);
                                                v9387 = asuint(v9386);
                                                float v9388 = asfloat(v9263);
                                                float v9389 = mad(v9371, v9374, v9388);
                                                v9390 = asuint(v9389);
                                                float v9391 = asfloat(v9264);
                                                float v9392 = mad(v9373, v9374, v9391);
                                                v9393 = asuint(v9392);
                                                float v9394 = asfloat(v9258);
                                                float v9395 = (v9364 * v9394);
                                                bool v9396 = (v9364 == 0.0f);
                                                bool v9397 = (v9394 == 0.0f);
                                                uint v9398 = (v9396 || v9397);
                                                float v9399 = (v9398 ? 0.0f : v9395);
                                                v9400 = asuint(v9399);
                                                float v9401 = asfloat(v9259);
                                                float v9402 = (v9365 * v9401);
                                                bool v9403 = (v9365 == 0.0f);
                                                bool v9404 = (v9401 == 0.0f);
                                                uint v9405 = (v9403 || v9404);
                                                float v9406 = (v9405 ? 0.0f : v9402);
                                                v9407 = asuint(v9406);
                                                float v9408 = asfloat(v9260);
                                                float v9409 = (v9368 * v9408);
                                                bool v9410 = (v9368 == 0.0f);
                                                bool v9411 = (v9408 == 0.0f);
                                                uint v9412 = (v9410 || v9411);
                                                float v9413 = (v9412 ? 0.0f : v9409);
                                                v9414 = asuint(v9413);
                                                v9418 = v9387;
                                                v9419 = v9400;
                                                v9420 = v9407;
                                                v9421 = v9414;
                                                v9422 = v9377;
                                                v9423 = v9380;
                                                v9424 = v9390;
                                                v9425 = v9393;
                                                break;
                                            }
                                            // blk 9415 @540
                                            v9418 = v9257;
                                            v9419 = v9258;
                                            v9420 = v9259;
                                            v9421 = v9260;
                                            v9422 = v9261;
                                            v9423 = v9262;
                                            v9424 = v9263;
                                            v9425 = v9264;
                                        } while (false); // end do @542
                                    } else {
                                        // blk 9416 @541
                                        v9418 = v9257;
                                        v9419 = v9258;
                                        v9420 = v9259;
                                        v9421 = v9260;
                                        v9422 = v9261;
                                        v9423 = v9262;
                                        v9424 = v9263;
                                        v9425 = v9264;
                                    }
                                    // blk 9417 @542
                                    v9426 = (v9256 + 1u);
                                    bool v9427 = (v9426 >= v8083);
                                    v9428 = (v9255 + 1u);
                                    bool v9429 = (v9428 >= 4096u);
                                    uint v9430 = (v9427 || v9429);
                                    if (v9430) {
                                        break;
                                    } else {
                                        v9255 = v9428;
                                        v9256 = v9426;
                                        v9257 = v9418;
                                        v9258 = v9419;
                                        v9259 = v9420;
                                        v9260 = v9421;
                                        v9261 = v9422;
                                        v9262 = v9423;
                                        v9263 = v9424;
                                        v9264 = v9425;
                                        continue;
                                    }
                                } // end while L9254
                                do { // tgt @545
                                    // blk 9431 @543
                                    if (v8268) {
                                        break;
                                    }
                                    // blk 9432 @544
                                    v9593 = v9418;
                                    v9594 = v9419;
                                    v9595 = v9420;
                                    v9596 = v9421;
                                    v9597 = v9424;
                                    v9598 = v9423;
                                    v9599 = v9422;
                                    v9600 = v9425;
                                    _tgt = 554u; break;
                                } while (false); // end do @545
                                if (_tgt == 545u) _tgt = 0u; else if (_tgt != 0u) break;
                                // blk 9433 @545
                                v9438 = v9418;
                                v9439 = v9419;
                                v9440 = v9420;
                                v9441 = v9421;
                                v9442 = v9424;
                                v9443 = v9423;
                                v9444 = v9422;
                                v9445 = v9425;
                                _tgt = 549u; break;
                            } while (false); // end do @546
                            if (_tgt == 546u) _tgt = 0u; else if (_tgt != 0u) break;
                            do { // tgt @548
                                // blk 9434 @546
                                if (v8268) {
                                    break;
                                }
                                // blk 9435 @547
                                v9593 = 0x3f800000u;
                                v9594 = 0x3f800000u;
                                v9595 = 0x3f800000u;
                                v9596 = 0x3f800000u;
                                v9597 = v9249;
                                v9598 = v9250;
                                v9599 = v9251;
                                v9600 = v9252;
                                _tgt = 554u; break;
                            } while (false); // end do @548
                            if (_tgt == 548u) _tgt = 0u; else if (_tgt != 0u) break;
                            // blk 9436 @548
                            v9438 = 0x3f800000u;
                            v9439 = 0x3f800000u;
                            v9440 = 0x3f800000u;
                            v9441 = 0x3f800000u;
                            v9442 = v9249;
                            v9443 = v9250;
                            v9444 = v9251;
                            v9445 = v9252;
                        } while (false); // end do @549
                        if (_tgt == 549u) _tgt = 0u; else if (_tgt != 0u) break;
                        // blk 9437 @549
                        v9446 = (v8267 >> 2u);
                        v9447 = (v8267 & 3u);
                        v9448 = (v9446 << 4u);
                        v9449 = (v9447 << 2u);
                        uint v9450 = (v9448 + 16u);
                        uint v9451 = (v9450 | v9449);
                        uint v9452 = (v9451 + 1240u);
                        uint v9453 = (v9 + v9452);
                        uint v9454 = (v9453 + v41);
                        bool v9455 = (v9454 < v41);
                        uint v9456 = (v9455 ? v9453 : v9454);
                        uint v9457 = min(v9456, 0x7fffffc0u);
                        ByteAddressBuffer _h432 = ResourceDescriptorHeap[v29];
                        float4 v9458 = float4(asfloat(_h432.Load(v9457)), 0.0f, 0.0f, 0.0f);
                        float v9459 = v9458.x;
                        uint v9460 = asuint(v9459);
                        uint v9461 = (v9460 & v3479);
                        bool v9462 = (v9461 == 0u);
                        if (!(v9462)) {
                            do { // tgt @554
                                // blk 9463 @550
                                uint v9464 = (v9446 + v3478);
                                bool v9465 = (v9447 == 1u);
                                uint v9466 = (v7 + 320u);
                                uint v9467 = (v9466 >> 5u);
                                uint v9468 = (v9467 << 2u);
                                uint v9469 = min(v9468, 0x7fffffc0u);
                                float4 v9470 = float4(asfloat(__res_252.Load(v9469)), 0.0f, 0.0f, 0.0f);
                                float v9471 = v9470.x;
                                v9472 = asuint(v9471);
                                Texture2D<float4> _h433 = ResourceDescriptorHeap[v9472];
                                float4 v9475 = _h433.Load(int3(asint(v9464), asint(v3469), 0u));
                                float v9476 = v9475.x;
                                uint v9477 = asuint(v9476);
                                float v9478 = v9475.y;
                                uint v9479 = asuint(v9478);
                                float v9480 = v9475.z;
                                uint v9481 = asuint(v9480);
                                float v9482 = v9475.w;
                                uint v9483 = asuint(v9482);
                                uint v9484 = (v9465 ? v9479 : v9477);
                                bool v9485 = (v9447 == 2u);
                                uint v9486 = (v9485 ? v9481 : v9484);
                                bool v9487 = (v9447 == 3u);
                                uint v9488 = (v9487 ? v9483 : v9486);
                                v9489 = asfloat(v9488);
                                bool v9490 = (0.0f == v9489);
                                if (!(v9490)) {
                                    // blk 9491 @551
                                    uint v9492 = (v8267 + 1u);
                                    uint v9493 = (v9448 + 112u);
                                    uint v9494 = (v9492 >> 2u);
                                    uint v9495 = (v9493 | v9449);
                                    uint v9496 = (v9495 + 1240u);
                                    uint v9497 = (v9492 << 3u);
                                    uint v9498 = (v9 + v9496);
                                    uint v9499 = (v9497 & 24u);
                                    uint v9500 = (v9498 + v41);
                                    bool v9501 = (v9500 < v41);
                                    uint v9502 = (v9501 ? v9498 : v9500);
                                    uint v9503 = min(v9502, 0x7fffffc0u);
                                    ByteAddressBuffer _h434 = ResourceDescriptorHeap[v29];
                                    float4 v9504 = float4(asfloat(_h434.Load(v9503)), 0.0f, 0.0f, 0.0f);
                                    float v9505 = v9504.x;
                                    uint v9506 = asuint(v9505);
                                    Texture2D<float4> _h435 = ResourceDescriptorHeap[v9472];
                                    float4 v9507 = _h435.SampleLevel(__smp_0, float2(v8004, v9489), 0.0f);
                                    float v9508 = v9507.x;
                                    float v9509 = v9507.y;
                                    float v9510 = v9507.z;
                                    float v9511 = v9507.w;
                                    uint v9512 = (v9506 & v3479);
                                    bool v9513 = (v9512 != 0u);
                                    bool v9514 = (v9494 == 1u);
                                    uint v9515 = (v9514 ? v7961 : v7953);
                                    bool v9516 = (v9494 == 2u);
                                    uint v9517 = (v9516 ? v7969 : v9515);
                                    uint v9518 = (v9499 | 0x00080000u);
                                    uint v9519 = (v9518 >> 16u);
                                    uint v9520 = (v9519 & 127u);
                                    uint v9521 = (v9518 & 31u);
                                    uint v9522 = (v9517 >> v9521);
                                    bool v9523 = (v9520 >= 32u);
                                    uint v9524 = (v9519 & 31u);
                                    uint v9525 = (1u << v9524);
                                    uint v9526 = (v9525 - 1u);
                                    uint v9527 = (v9523 ? 0xffffffffu : v9526);
                                    uint v9528 = (v9522 & v9527);
                                    uint v9529 = (v9528 & 255u);
                                    float v9530 = (float)(v9529);
                                    float v9531 = (asfloat(0x3b808081u) * v9530);
                                    float v9532 = saturate(v9531);
                                    uint v9533 = asuint(v9532);
                                    uint v9534 = (v9513 ? v9533 : 0u);
                                    uint v9535 = (v9513 ? 0u : v9533);
                                    float v9536 = (-1.0f + v9510);
                                    float v9537 = (-1.0f + v9509);
                                    float v9538 = (-1.0f + v9508);
                                    float v9539 = (-1.0f + v9511);
                                    float v9540 = asfloat(v9442);
                                    float v9541 = (v9508 - v9540);
                                    float v9542 = asfloat(v9443);
                                    float v9543 = (v9509 - v9542);
                                    float v9544 = asfloat(v9444);
                                    float v9545 = (v9510 - v9544);
                                    float v9546 = asfloat(v9445);
                                    float v9547 = (v9511 - v9546);
                                    float v9548 = asfloat(v9534);
                                    float v9549 = mad(v9538, v9548, 1.0f);
                                    float v9550 = mad(v9537, v9548, 1.0f);
                                    float v9551 = mad(v9536, v9548, 1.0f);
                                    float v9552 = mad(v9539, v9548, 1.0f);
                                    float v9553 = asfloat(v9535);
                                    float v9554 = mad(v9547, v9553, v9546);
                                    v9555 = asuint(v9554);
                                    float v9556 = mad(v9545, v9553, v9544);
                                    v9557 = asuint(v9556);
                                    float v9558 = mad(v9543, v9553, v9542);
                                    v9559 = asuint(v9558);
                                    float v9560 = mad(v9541, v9553, v9540);
                                    v9561 = asuint(v9560);
                                    float v9562 = asfloat(v9438);
                                    float v9563 = (v9552 * v9562);
                                    bool v9564 = (v9552 == 0.0f);
                                    bool v9565 = (v9562 == 0.0f);
                                    uint v9566 = (v9564 || v9565);
                                    float v9567 = (v9566 ? 0.0f : v9563);
                                    v9568 = asuint(v9567);
                                    float v9569 = asfloat(v9439);
                                    float v9570 = (v9551 * v9569);
                                    bool v9571 = (v9551 == 0.0f);
                                    bool v9572 = (v9569 == 0.0f);
                                    uint v9573 = (v9571 || v9572);
                                    float v9574 = (v9573 ? 0.0f : v9570);
                                    v9575 = asuint(v9574);
                                    float v9576 = asfloat(v9440);
                                    float v9577 = (v9550 * v9576);
                                    bool v9578 = (v9550 == 0.0f);
                                    bool v9579 = (v9576 == 0.0f);
                                    uint v9580 = (v9578 || v9579);
                                    float v9581 = (v9580 ? 0.0f : v9577);
                                    v9582 = asuint(v9581);
                                    float v9583 = asfloat(v9441);
                                    float v9584 = (v9549 * v9583);
                                    bool v9585 = (v9549 == 0.0f);
                                    bool v9586 = (v9583 == 0.0f);
                                    uint v9587 = (v9585 || v9586);
                                    float v9588 = (v9587 ? 0.0f : v9584);
                                    v9589 = asuint(v9588);
                                    v9593 = v9568;
                                    v9594 = v9575;
                                    v9595 = v9582;
                                    v9596 = v9589;
                                    v9597 = v9561;
                                    v9598 = v9559;
                                    v9599 = v9557;
                                    v9600 = v9555;
                                    break;
                                }
                                // blk 9590 @552
                                v9593 = v9438;
                                v9594 = v9439;
                                v9595 = v9440;
                                v9596 = v9441;
                                v9597 = v9442;
                                v9598 = v9443;
                                v9599 = v9444;
                                v9600 = v9445;
                            } while (false); // end do @554
                        } else {
                            // blk 9591 @553
                            v9593 = v9438;
                            v9594 = v9439;
                            v9595 = v9440;
                            v9596 = v9441;
                            v9597 = v9442;
                            v9598 = v9443;
                            v9599 = v9444;
                            v9600 = v9445;
                        }
                    } while (false); // end do @554
                    if (_tgt != 0u) { if (_tgt == 100002u) { _tgt = 0u; continue; } if (_tgt == 554u) _tgt = 0u; else break; }
                    do { // tgt @563
                        // blk 9592 @554
                        uint v9601 = (v7832 & 0x00200000u);
                        bool v9602 = (v9601 == 0u);
                        if (!(v9602)) {
                            // blk 9603 @555
                            float v9604 = asfloat(v9594);
                            float v9605 = asfloat(v9599);
                            float v9606 = (v9604 * v9605);
                            bool v9607 = (v9604 == 0.0f);
                            bool v9608 = (v9605 == 0.0f);
                            uint v9609 = (v9607 || v9608);
                            float v9610 = (v9609 ? 0.0f : v9606);
                            float v9611 = asfloat(v9596);
                            float v9612 = asfloat(v9597);
                            float v9613 = (v9611 * v9612);
                            bool v9614 = (v9611 == 0.0f);
                            bool v9615 = (v9612 == 0.0f);
                            uint v9616 = (v9614 || v9615);
                            float v9617 = (v9616 ? 0.0f : v9613);
                            float v9618 = asfloat(v9593);
                            float v9619 = asfloat(v9600);
                            float v9620 = (-v9610);
                            float v9621 = mad(v9618, v9619, v9620);
                            float v9622 = asfloat(v9595);
                            float v9623 = asfloat(v9598);
                            float v9624 = (-v9617);
                            float v9625 = mad(v9622, v9623, v9624);
                            float v9626 = mad(v9621, v9187, v9610);
                            float v9627 = mad(v9625, v9187, v9617);
                            uint v9628 = (v3390 + v41);
                            bool v9629 = (v9628 < v41);
                            uint v9630 = (v9629 ? v3390 : v9628);
                            uint v9631 = min(v9630, 0x7fffffc0u);
                            ByteAddressBuffer _h436 = ResourceDescriptorHeap[v29];
                            float4 v9632 = float4(asfloat(_h436.Load(v9631)), 0.0f, 0.0f, 0.0f);
                            float v9633 = v9632.x;
                            uint v9634 = (v3386 + v41);
                            bool v9635 = (v9634 < v41);
                            uint v9636 = (v9635 ? v3386 : v9634);
                            uint v9637 = min(v9636, 0x7fffffc0u);
                            ByteAddressBuffer _h437 = ResourceDescriptorHeap[v29];
                            float4 v9638 = float4(asfloat(_h437.Load(v9637)), 0.0f, 0.0f, 0.0f);
                            float v9639 = v9638.x;
                            uint v9640 = (v3386 + 4u);
                            uint v9641 = (v9640 + v41);
                            bool v9642 = (v9641 < v41);
                            uint v9643 = (v9642 ? v9640 : v9641);
                            uint v9644 = min(v9643, 0x7fffffc0u);
                            ByteAddressBuffer _h438 = ResourceDescriptorHeap[v29];
                            float4 v9645 = float4(asfloat(_h438.Load(v9644)), 0.0f, 0.0f, 0.0f);
                            float v9646 = v9645.x;
                            uint v9647 = (v3386 + 8u);
                            uint v9648 = (v9647 + v41);
                            bool v9649 = (v9648 < v41);
                            uint v9650 = (v9649 ? v9647 : v9648);
                            uint v9651 = min(v9650, 0x7fffffc0u);
                            ByteAddressBuffer _h439 = ResourceDescriptorHeap[v29];
                            float4 v9652 = float4(asfloat(_h439.Load(v9651)), 0.0f, 0.0f, 0.0f);
                            float v9653 = v9652.x;
                            uint v9654 = (v3385 + v41);
                            bool v9655 = (v9654 < v41);
                            uint v9656 = (v9655 ? v3385 : v9654);
                            uint v9657 = min(v9656, 0x7fffffc0u);
                            ByteAddressBuffer _h440 = ResourceDescriptorHeap[v29];
                            float4 v9658 = float4(asfloat(_h440.Load(v9657)), 0.0f, 0.0f, 0.0f);
                            v9659 = v9658.x;
                            v9660 = asuint(v9659);
                            uint v9661 = (v3385 + 4u);
                            uint v9662 = (v9661 + v41);
                            bool v9663 = (v9662 < v41);
                            uint v9664 = (v9663 ? v9661 : v9662);
                            uint v9665 = min(v9664, 0x7fffffc0u);
                            ByteAddressBuffer _h441 = ResourceDescriptorHeap[v29];
                            float4 v9666 = float4(asfloat(_h441.Load(v9665)), 0.0f, 0.0f, 0.0f);
                            v9667 = v9666.x;
                            v9668 = asuint(v9667);
                            uint v9669 = (v3385 + 8u);
                            uint v9670 = (v9669 + v41);
                            bool v9671 = (v9670 < v41);
                            uint v9672 = (v9671 ? v9669 : v9670);
                            uint v9673 = min(v9672, 0x7fffffc0u);
                            ByteAddressBuffer _h442 = ResourceDescriptorHeap[v29];
                            float4 v9674 = float4(asfloat(_h442.Load(v9673)), 0.0f, 0.0f, 0.0f);
                            v9675 = v9674.x;
                            v9676 = asuint(v9675);
                            float v9677 = (v9633 * v9626);
                            bool v9678 = (v9633 == 0.0f);
                            bool v9679 = (v9626 == 0.0f);
                            uint v9680 = (v9678 || v9679);
                            float v9681 = (v9680 ? 0.0f : v9677);
                            float v9682 = (v9633 * v9627);
                            bool v9683 = (v9627 == 0.0f);
                            uint v9684 = (v9678 || v9683);
                            v9685 = (v9684 ? 0.0f : v9682);
                            uint v9686 = (v7832 & 0x02000000u);
                            bool v9687 = (v9686 == 0u);
                            float v9688 = (v9639 * v9681);
                            bool v9689 = (v9639 == 0.0f);
                            bool v9690 = (v9681 == 0.0f);
                            uint v9691 = (v9689 || v9690);
                            v9692 = (v9691 ? 0.0f : v9688);
                            float v9693 = (v9646 * v9681);
                            bool v9694 = (v9646 == 0.0f);
                            uint v9695 = (v9694 || v9690);
                            v9696 = (v9695 ? 0.0f : v9693);
                            float v9697 = (v9653 * v9681);
                            bool v9698 = (v9653 == 0.0f);
                            uint v9699 = (v9698 || v9690);
                            v9700 = (v9699 ? 0.0f : v9697);
                            if (!(v9687)) {
                                // blk 9701 @556
                                float v9702 = (-v9142);
                                float v9703 = (v9702 - v9659);
                                float v9704 = (-v9144);
                                float v9705 = (v9704 - v9667);
                                float v9706 = (-v9146);
                                float v9707 = (v9706 - v9675);
                                uint v9708 = (v3345 + v41);
                                bool v9709 = (v9708 < v41);
                                uint v9710 = (v9709 ? v3345 : v9708);
                                uint v9711 = min(v9710, 0x7fffffc0u);
                                ByteAddressBuffer _h443 = ResourceDescriptorHeap[v29];
                                float4 v9712 = float4(asfloat(_h443.Load(v9711)), 0.0f, 0.0f, 0.0f);
                                float v9713 = v9712.x;
                                uint v9714 = (v3343 + v41);
                                bool v9715 = (v9714 < v41);
                                uint v9716 = (v9715 ? v3343 : v9714);
                                uint v9717 = min(v9716, 0x7fffffc0u);
                                ByteAddressBuffer _h444 = ResourceDescriptorHeap[v29];
                                float4 v9718 = float4(asfloat(_h444.Load(v9717)), 0.0f, 0.0f, 0.0f);
                                float v9719 = v9718.x;
                                uint v9720 = (v3417 + v41);
                                bool v9721 = (v9720 < v41);
                                uint v9722 = (v9721 ? v3417 : v9720);
                                uint v9723 = min(v9722, 0x7fffffc0u);
                                ByteAddressBuffer _h445 = ResourceDescriptorHeap[v29];
                                float4 v9724 = float4(asfloat(_h445.Load(v9723)), 0.0f, 0.0f, 0.0f);
                                float v9725 = v9724.x;
                                uint v9726 = (v3416 + v41);
                                bool v9727 = (v9726 < v41);
                                uint v9728 = (v9727 ? v3416 : v9726);
                                uint v9729 = min(v9728, 0x7fffffc0u);
                                ByteAddressBuffer _h446 = ResourceDescriptorHeap[v29];
                                float4 v9730 = float4(asfloat(_h446.Load(v9729)), 0.0f, 0.0f, 0.0f);
                                float v9731 = v9730.x;
                                uint v9732 = (v3413 + v41);
                                bool v9733 = (v9732 < v41);
                                uint v9734 = (v9733 ? v3413 : v9732);
                                uint v9735 = min(v9734, 0x7fffffc0u);
                                ByteAddressBuffer _h447 = ResourceDescriptorHeap[v29];
                                float4 v9736 = float4(asfloat(_h447.Load(v9735)), 0.0f, 0.0f, 0.0f);
                                float v9737 = v9736.x;
                                float v9738 = mad(v9146, v9713, v9719);
                                uint v9739 = (v3412 + v41);
                                bool v9740 = (v9739 < v41);
                                uint v9741 = (v9740 ? v3412 : v9739);
                                uint v9742 = min(v9741, 0x7fffffc0u);
                                ByteAddressBuffer _h448 = ResourceDescriptorHeap[v29];
                                float4 v9743 = float4(asfloat(_h448.Load(v9742)), 0.0f, 0.0f, 0.0f);
                                float v9744 = v9743.x;
                                uint v9745 = (v3348 + v41);
                                bool v9746 = (v9745 < v41);
                                uint v9747 = (v9746 ? v3348 : v9745);
                                uint v9748 = min(v9747, 0x7fffffc0u);
                                ByteAddressBuffer _h449 = ResourceDescriptorHeap[v29];
                                float4 v9749 = float4(asfloat(_h449.Load(v9748)), 0.0f, 0.0f, 0.0f);
                                float v9750 = v9749.x;
                                float v9751 = mad(v9146, v9725, v9731);
                                uint v9752 = (v3418 + v41);
                                bool v9753 = (v9752 < v41);
                                uint v9754 = (v9753 ? v3418 : v9752);
                                uint v9755 = min(v9754, 0x7fffffc0u);
                                ByteAddressBuffer _h450 = ResourceDescriptorHeap[v29];
                                float4 v9756 = float4(asfloat(_h450.Load(v9755)), 0.0f, 0.0f, 0.0f);
                                float v9757 = v9756.x;
                                uint v9758 = (v3414 + v41);
                                bool v9759 = (v9758 < v41);
                                uint v9760 = (v9759 ? v3414 : v9758);
                                uint v9761 = min(v9760, 0x7fffffc0u);
                                ByteAddressBuffer _h451 = ResourceDescriptorHeap[v29];
                                float4 v9762 = float4(asfloat(_h451.Load(v9761)), 0.0f, 0.0f, 0.0f);
                                float v9763 = v9762.x;
                                float v9764 = mad(v9146, v9737, v9744);
                                uint v9765 = (v3353 + v41);
                                bool v9766 = (v9765 < v41);
                                uint v9767 = (v9766 ? v3353 : v9765);
                                uint v9768 = min(v9767, 0x7fffffc0u);
                                ByteAddressBuffer _h452 = ResourceDescriptorHeap[v29];
                                float4 v9769 = float4(asfloat(_h452.Load(v9768)), 0.0f, 0.0f, 0.0f);
                                float v9770 = v9769.x;
                                float v9771 = asfloat(v7844);
                                float v9772 = (v9750 * v9771);
                                bool v9773 = (v9750 == 0.0f);
                                bool v9774 = (v9771 == 0.0f);
                                uint v9775 = (v9773 || v9774);
                                float v9776 = (v9775 ? 0.0f : v9772);
                                float v9777 = mad(v9750, v9144, v9738);
                                uint v9778 = (v3420 + v41);
                                bool v9779 = (v9778 < v41);
                                uint v9780 = (v9779 ? v3420 : v9778);
                                uint v9781 = min(v9780, 0x7fffffc0u);
                                ByteAddressBuffer _h453 = ResourceDescriptorHeap[v29];
                                float4 v9782 = float4(asfloat(_h453.Load(v9781)), 0.0f, 0.0f, 0.0f);
                                float v9783 = v9782.x;
                                float v9784 = (v9757 * v9771);
                                bool v9785 = (v9757 == 0.0f);
                                uint v9786 = (v9785 || v9774);
                                float v9787 = (v9786 ? 0.0f : v9784);
                                float v9788 = mad(v9757, v9144, v9751);
                                uint v9789 = (v3415 + v41);
                                bool v9790 = (v9789 < v41);
                                uint v9791 = (v9790 ? v3415 : v9789);
                                uint v9792 = min(v9791, 0x7fffffc0u);
                                ByteAddressBuffer _h454 = ResourceDescriptorHeap[v29];
                                float4 v9793 = float4(asfloat(_h454.Load(v9792)), 0.0f, 0.0f, 0.0f);
                                float v9794 = v9793.x;
                                float v9795 = (v9763 * v9771);
                                bool v9796 = (v9763 == 0.0f);
                                uint v9797 = (v9796 || v9774);
                                float v9798 = (v9797 ? 0.0f : v9795);
                                float v9799 = mad(v9763, v9144, v9764);
                                float v9800 = asfloat(v7842);
                                float v9801 = mad(v9770, v9800, v9776);
                                float v9802 = mad(v9770, v9142, v9777);
                                float v9803 = asfloat(v7845);
                                float v9804 = mad(v9713, v9803, v9801);
                                v9805 = asuint(v9804);
                                float v9806 = mad(v9783, v9800, v9787);
                                float v9807 = mad(v9783, v9142, v9788);
                                float v9808 = (v9703 + v9802);
                                v9809 = asuint(v9808);
                                float v9810 = mad(v9725, v9803, v9806);
                                v9811 = asuint(v9810);
                                float v9812 = mad(v9794, v9800, v9798);
                                float v9813 = mad(v9794, v9142, v9799);
                                float v9814 = (v9705 + v9807);
                                v9815 = asuint(v9814);
                                float v9816 = mad(v9737, v9803, v9812);
                                v9817 = asuint(v9816);
                                float v9818 = (v9707 + v9813);
                                v9819 = asuint(v9818);
                                v9822 = v9805;
                                v9823 = v9811;
                                v9824 = v9817;
                                v9825 = v9819;
                                v9826 = v9815;
                                v9827 = v9809;
                            } else {
                                // blk 9820 @557
                                v9822 = v7842;
                                v9823 = v7844;
                                v9824 = v7845;
                                v9825 = v9676;
                                v9826 = v9668;
                                v9827 = v9660;
                            }
                            // blk 9821 @558
                            float v9828 = asfloat(v9827);
                            float v9829 = (v9828 - v9692);
                            float v9830 = asfloat(v9826);
                            float v9831 = (v9830 - v9696);
                            float v9832 = asfloat(v9825);
                            float v9833 = (v9832 - v9700);
                            uint v9834 = (v7832 & 0x04000000u);
                            float v9835 = mad(v9829, v9685, v9692);
                            float v9836 = mad(v9831, v9685, v9696);
                            float v9837 = mad(v9833, v9685, v9700);
                            bool v9838 = (v9834 == 0u);
                            float v9839 = (v9835 * v7998);
                            bool v9840 = (v9835 == 0.0f);
                            uint v9841 = (v9840 || v8002);
                            float v9842 = (v9841 ? 0.0f : v9839);
                            float v9843 = (v9836 * v7998);
                            bool v9844 = (v9836 == 0.0f);
                            uint v9845 = (v9844 || v8002);
                            float v9846 = (v9845 ? 0.0f : v9843);
                            float v9847 = (v9837 * v7998);
                            bool v9848 = (v9837 == 0.0f);
                            uint v9849 = (v9848 || v8002);
                            float v9850 = (v9849 ? 0.0f : v9847);
                            uint v9851 = (v3406 + v41);
                            bool v9852 = (v9851 < v41);
                            uint v9853 = (v9852 ? v3406 : v9851);
                            uint v9854 = min(v9853, 0x7fffffc0u);
                            ByteAddressBuffer _h455 = ResourceDescriptorHeap[v29];
                            float4 v9855 = float4(asfloat(_h455.Load(v9854)), 0.0f, 0.0f, 0.0f);
                            v9856 = v9855.x;
                            uint v9857 = (v3405 + v41);
                            bool v9858 = (v9857 < v41);
                            uint v9859 = (v9858 ? v3405 : v9857);
                            uint v9860 = min(v9859, 0x7fffffc0u);
                            ByteAddressBuffer _h456 = ResourceDescriptorHeap[v29];
                            float4 v9861 = float4(asfloat(_h456.Load(v9860)), 0.0f, 0.0f, 0.0f);
                            v9862 = v9861.x;
                            float v9863 = mad(v9856, v9842, v9142);
                            v9864 = asuint(v9863);
                            float v9865 = mad(v9856, v9846, v9144);
                            v9866 = asuint(v9865);
                            float v9867 = mad(v9856, v9842, v5650);
                            v9868 = asuint(v9867);
                            float v9869 = mad(v9856, v9846, v5652);
                            v9870 = asuint(v9869);
                            float v9871 = mad(v9862, v9850, v9146);
                            v9872 = asuint(v9871);
                            float v9873 = mad(v9862, v9850, v5654);
                            v9874 = asuint(v9873);
                            if (!(v9838)) {
                                // blk 9875 @559
                                float v9876 = (v9106 * v9119);
                                bool v9877 = (v9106 == 0.0f);
                                uint v9878 = (v9877 || v9132);
                                float v9879 = (v9878 ? 0.0f : v9876);
                                float v9880 = (v9106 * v9113);
                                uint v9881 = (v9877 || v9128);
                                float v9882 = (v9881 ? 0.0f : v9880);
                                float v9883 = (v9106 * v9125);
                                uint v9884 = (v9877 || v9136);
                                float v9885 = (v9884 ? 0.0f : v9883);
                                float v9886 = (v9685 * v7998);
                                bool v9887 = (v9685 == 0.0f);
                                uint v9888 = (v9887 || v8002);
                                float v9889 = (v9888 ? 0.0f : v9886);
                                uint v9890 = (v3353 + v41);
                                bool v9891 = (v9890 < v41);
                                uint v9892 = (v9891 ? v3353 : v9890);
                                uint v9893 = min(v9892, 0x7fffffc0u);
                                ByteAddressBuffer _h457 = ResourceDescriptorHeap[v29];
                                float4 v9894 = float4(asfloat(_h457.Load(v9893)), 0.0f, 0.0f, 0.0f);
                                float v9895 = v9894.x;
                                uint v9896 = (v3348 + v41);
                                bool v9897 = (v9896 < v41);
                                uint v9898 = (v9897 ? v3348 : v9896);
                                uint v9899 = min(v9898, 0x7fffffc0u);
                                ByteAddressBuffer _h458 = ResourceDescriptorHeap[v29];
                                float4 v9900 = float4(asfloat(_h458.Load(v9899)), 0.0f, 0.0f, 0.0f);
                                float v9901 = v9900.x;
                                uint v9902 = (v3345 + v41);
                                bool v9903 = (v9902 < v41);
                                uint v9904 = (v9903 ? v3345 : v9902);
                                uint v9905 = min(v9904, 0x7fffffc0u);
                                ByteAddressBuffer _h459 = ResourceDescriptorHeap[v29];
                                float4 v9906 = float4(asfloat(_h459.Load(v9905)), 0.0f, 0.0f, 0.0f);
                                float v9907 = v9906.x;
                                float v9908 = (v9901 * v9879);
                                bool v9909 = (v9901 == 0.0f);
                                bool v9910 = (v9879 == 0.0f);
                                uint v9911 = (v9909 || v9910);
                                float v9912 = (v9911 ? 0.0f : v9908);
                                float v9913 = mad(v9895, v9882, v9912);
                                float v9914 = mad(v9907, v9885, v9913);
                                uint v9915 = (v3420 + v41);
                                bool v9916 = (v9915 < v41);
                                uint v9917 = (v9916 ? v3420 : v9915);
                                uint v9918 = min(v9917, 0x7fffffc0u);
                                ByteAddressBuffer _h460 = ResourceDescriptorHeap[v29];
                                float4 v9919 = float4(asfloat(_h460.Load(v9918)), 0.0f, 0.0f, 0.0f);
                                float v9920 = v9919.x;
                                float v9921 = (-v9106);
                                float v9922 = mad(v9921, v9113, v9914);
                                uint v9923 = (v3418 + v41);
                                bool v9924 = (v9923 < v41);
                                uint v9925 = (v9924 ? v3418 : v9923);
                                uint v9926 = min(v9925, 0x7fffffc0u);
                                ByteAddressBuffer _h461 = ResourceDescriptorHeap[v29];
                                float4 v9927 = float4(asfloat(_h461.Load(v9926)), 0.0f, 0.0f, 0.0f);
                                float v9928 = v9927.x;
                                float v9929 = (v9889 * v9922);
                                bool v9930 = (v9889 == 0.0f);
                                bool v9931 = (v9922 == 0.0f);
                                uint v9932 = (v9930 || v9931);
                                float v9933 = (v9932 ? 0.0f : v9929);
                                uint v9934 = (v3417 + v41);
                                bool v9935 = (v9934 < v41);
                                uint v9936 = (v9935 ? v3417 : v9934);
                                uint v9937 = min(v9936, 0x7fffffc0u);
                                ByteAddressBuffer _h462 = ResourceDescriptorHeap[v29];
                                float4 v9938 = float4(asfloat(_h462.Load(v9937)), 0.0f, 0.0f, 0.0f);
                                float v9939 = v9938.x;
                                float v9940 = (v9928 * v9879);
                                bool v9941 = (v9928 == 0.0f);
                                uint v9942 = (v9941 || v9910);
                                float v9943 = (v9942 ? 0.0f : v9940);
                                float v9944 = mad(v9920, v9882, v9943);
                                float v9945 = mad(v9939, v9885, v9944);
                                uint v9946 = (v3415 + v41);
                                bool v9947 = (v9946 < v41);
                                uint v9948 = (v9947 ? v3415 : v9946);
                                uint v9949 = min(v9948, 0x7fffffc0u);
                                ByteAddressBuffer _h463 = ResourceDescriptorHeap[v29];
                                float4 v9950 = float4(asfloat(_h463.Load(v9949)), 0.0f, 0.0f, 0.0f);
                                float v9951 = v9950.x;
                                float v9952 = mad(v9921, v9119, v9945);
                                uint v9953 = (v3414 + v41);
                                bool v9954 = (v9953 < v41);
                                uint v9955 = (v9954 ? v3414 : v9953);
                                uint v9956 = min(v9955, 0x7fffffc0u);
                                ByteAddressBuffer _h464 = ResourceDescriptorHeap[v29];
                                float4 v9957 = float4(asfloat(_h464.Load(v9956)), 0.0f, 0.0f, 0.0f);
                                float v9958 = v9957.x;
                                uint v9959 = (v3413 + v41);
                                bool v9960 = (v9959 < v41);
                                uint v9961 = (v9960 ? v3413 : v9959);
                                uint v9962 = min(v9961, 0x7fffffc0u);
                                ByteAddressBuffer _h465 = ResourceDescriptorHeap[v29];
                                float4 v9963 = float4(asfloat(_h465.Load(v9962)), 0.0f, 0.0f, 0.0f);
                                float v9964 = v9963.x;
                                float v9965 = (v9958 * v9879);
                                bool v9966 = (v9958 == 0.0f);
                                uint v9967 = (v9966 || v9910);
                                float v9968 = (v9967 ? 0.0f : v9965);
                                float v9969 = mad(v9951, v9882, v9968);
                                float v9970 = mad(v9856, v9933, v9882);
                                float v9971 = mad(v9964, v9885, v9969);
                                float v9972 = mad(v9921, v9125, v9971);
                                float v9973 = (v9889 * v9952);
                                bool v9974 = (v9952 == 0.0f);
                                uint v9975 = (v9930 || v9974);
                                float v9976 = (v9975 ? 0.0f : v9973);
                                float v9977 = (v9889 * v9972);
                                bool v9978 = (v9972 == 0.0f);
                                uint v9979 = (v9930 || v9978);
                                float v9980 = (v9979 ? 0.0f : v9977);
                                float v9981 = mad(v9856, v9976, v9879);
                                float v9982 = mad(v9862, v9980, v9885);
                                float v9983 = (v9981 * v9981);
                                float v9984 = mad(v9970, v9970, v9983);
                                float v9985 = mad(v9982, v9982, v9984);
                                bool v9986 = (asfloat(0x38d1b717u) <= v9985);
                                float v9987 = rsqrt(v9985);
                                float v9988 = sqrt(v9985);
                                float v9989 = (v9986 ? v9988 : 0.0f);
                                v9990 = asuint(v9989);
                                float v9991 = (v9970 * v9987);
                                bool v9992 = (v9970 == 0.0f);
                                bool v9993 = (v9987 == 0.0f);
                                uint v9994 = (v9992 || v9993);
                                float v9995 = (v9994 ? 0.0f : v9991);
                                float v9996 = (v9986 ? v9995 : v9113);
                                v9997 = asuint(v9996);
                                float v9998 = (v9981 * v9987);
                                bool v9999 = (v9981 == 0.0f);
                                uint v10000 = (v9999 || v9993);
                                float v10001 = (v10000 ? 0.0f : v9998);
                                float v10002 = (v9986 ? v10001 : v9119);
                                v10003 = asuint(v10002);
                                float v10004 = (v9982 * v9987);
                                bool v10005 = (v9982 == 0.0f);
                                uint v10006 = (v10005 || v9993);
                                float v10007 = (v10006 ? 0.0f : v10004);
                                float v10008 = (v9986 ? v10007 : v9125);
                                v10009 = asuint(v10008);
                                v10014 = v9997;
                                v10015 = v10003;
                                v10016 = v10009;
                                v10017 = v9822;
                                v10018 = v9823;
                                v10019 = v9824;
                                v10020 = v9990;
                                v10021 = v9874;
                                v10022 = v9870;
                                v10023 = v9864;
                                v10024 = v9866;
                                v10025 = v9872;
                                v10026 = v9868;
                                break;
                            }
                            // blk 10010 @560
                            v10014 = v9114;
                            v10015 = v9120;
                            v10016 = v9126;
                            v10017 = v9822;
                            v10018 = v9823;
                            v10019 = v9824;
                            v10020 = v9107;
                            v10021 = v9874;
                            v10022 = v9870;
                            v10023 = v9864;
                            v10024 = v9866;
                            v10025 = v9872;
                            v10026 = v9868;
                            break;
                        }
                        // blk 10011 @561
                        v10014 = v9114;
                        v10015 = v9120;
                        v10016 = v9126;
                        v10017 = v7842;
                        v10018 = v7844;
                        v10019 = v7845;
                        v10020 = v9107;
                        v10021 = v5655;
                        v10022 = v5653;
                        v10023 = v9143;
                        v10024 = v9145;
                        v10025 = v9147;
                        v10026 = v5651;
                    } while (false); // end do @563
                } else {
                    // blk 10012 @562
                    v10014 = v9114;
                    v10015 = v9120;
                    v10016 = v9126;
                    v10017 = v7842;
                    v10018 = v7844;
                    v10019 = v7845;
                    v10020 = v9107;
                    v10021 = v5655;
                    v10022 = v5653;
                    v10023 = v9143;
                    v10024 = v9145;
                    v10025 = v9147;
                    v10026 = v5651;
                }
                // blk 10013 @563
                uint v10027 = (v7832 & 0x00400000u);
                bool v10028 = (v10027 == 0u);
                if (!(v10028)) {
                    // blk 10029 @564
                    uint v10030 = (v7832 >> 24u);
                    uint v10031 = (1u & v10030);
                    v10032 = (v10031 == 1u);
                    uint v10033 = (0x8617c77cu + v5573);
                    uint v10034 = (v10033 << 8u);
                    uint v10035 = (v10034 >> 8u);
                    uint v10036 = (0x00c083c5u * v10035);
                    uint v10037 = (v10036 + 0x4333954cu);
                    uint v10038 = (v10033 >> 12u);
                    uint v10039 = (v10037 >> 12u);
                    uint v10040 = (v3404 + v41);
                    bool v10041 = (v10040 < v41);
                    uint v10042 = (v10041 ? v3404 : v10040);
                    uint v10043 = min(v10042, 0x7fffffc0u);
                    ByteAddressBuffer _h466 = ResourceDescriptorHeap[v29];
                    float4 v10044 = float4(asfloat(_h466.Load(v10043)), 0.0f, 0.0f, 0.0f);
                    float v10045 = v10044.x;
                    uint v10046 = (v3404 + 4u);
                    uint v10047 = (v10046 + v41);
                    bool v10048 = (v10047 < v41);
                    uint v10049 = (v10048 ? v10046 : v10047);
                    uint v10050 = min(v10049, 0x7fffffc0u);
                    ByteAddressBuffer _h467 = ResourceDescriptorHeap[v29];
                    float4 v10051 = float4(asfloat(_h467.Load(v10050)), 0.0f, 0.0f, 0.0f);
                    float v10052 = v10051.x;
                    uint v10053 = (v10038 ^ v10033);
                    uint v10054 = (v10039 ^ v10037);
                    uint v10055 = (v3396 + v41);
                    bool v10056 = (v10055 < v41);
                    uint v10057 = (v10056 ? v3396 : v10055);
                    uint v10058 = min(v10057, 0x7fffffc0u);
                    ByteAddressBuffer _h468 = ResourceDescriptorHeap[v29];
                    float4 v10059 = float4(asfloat(_h468.Load(v10058)), 0.0f, 0.0f, 0.0f);
                    v10060 = v10059.x;
                    uint v10061 = (v3396 + 4u);
                    uint v10062 = (v10061 + v41);
                    bool v10063 = (v10062 < v41);
                    uint v10064 = (v10063 ? v10061 : v10062);
                    uint v10065 = min(v10064, 0x7fffffc0u);
                    ByteAddressBuffer _h469 = ResourceDescriptorHeap[v29];
                    float4 v10066 = float4(asfloat(_h469.Load(v10065)), 0.0f, 0.0f, 0.0f);
                    v10067 = v10066.x;
                    uint v10068 = (v3396 + 8u);
                    uint v10069 = (v10068 + v41);
                    bool v10070 = (v10069 < v41);
                    uint v10071 = (v10070 ? v10068 : v10069);
                    uint v10072 = min(v10071, 0x7fffffc0u);
                    ByteAddressBuffer _h470 = ResourceDescriptorHeap[v29];
                    float4 v10073 = float4(asfloat(_h470.Load(v10072)), 0.0f, 0.0f, 0.0f);
                    v10074 = v10073.x;
                    uint v10075 = (v10054 << 8u);
                    uint v10076 = (v10075 >> 8u);
                    uint v10077 = (0x00c083c5u * v10076);
                    uint v10078 = (v10077 + v10053);
                    uint v10079 = (0x00ffffffu & v10078);
                    uint v10080 = (v10078 >> 12u);
                    uint v10081 = (v10079 ^ v10080);
                    float v10082 = (v10052 - v10045);
                    float v10083 = (float)(v10081);
                    float v10084 = (asfloat(0x33800000u) * v10082);
                    float v10085 = asfloat(v10014);
                    float v10086 = (v10060 * v10085);
                    v10087 = (v10060 == 0.0f);
                    bool v10088 = (v10085 == 0.0f);
                    uint v10089 = (v10087 || v10088);
                    float v10090 = (v10089 ? 0.0f : v10086);
                    float v10091 = mad(v10084, v10083, v10045);
                    uint v10092 = (v3393 + v41);
                    bool v10093 = (v10092 < v41);
                    uint v10094 = (v10093 ? v3393 : v10092);
                    uint v10095 = min(v10094, 0x7fffffc0u);
                    ByteAddressBuffer _h471 = ResourceDescriptorHeap[v29];
                    float4 v10096 = float4(asfloat(_h471.Load(v10095)), 0.0f, 0.0f, 0.0f);
                    v10097 = v10096.x;
                    uint v10098 = (v3393 + 4u);
                    uint v10099 = (v10098 + v41);
                    bool v10100 = (v10099 < v41);
                    uint v10101 = (v10100 ? v10098 : v10099);
                    uint v10102 = min(v10101, 0x7fffffc0u);
                    ByteAddressBuffer _h472 = ResourceDescriptorHeap[v29];
                    float4 v10103 = float4(asfloat(_h472.Load(v10102)), 0.0f, 0.0f, 0.0f);
                    v10104 = v10103.x;
                    uint v10105 = (v3393 + 8u);
                    uint v10106 = (v10105 + v41);
                    bool v10107 = (v10106 < v41);
                    uint v10108 = (v10107 ? v10105 : v10106);
                    uint v10109 = min(v10108, 0x7fffffc0u);
                    ByteAddressBuffer _h473 = ResourceDescriptorHeap[v29];
                    float4 v10110 = float4(asfloat(_h473.Load(v10109)), 0.0f, 0.0f, 0.0f);
                    v10111 = v10110.x;
                    uint v10112 = (v3397 + v41);
                    bool v10113 = (v10112 < v41);
                    uint v10114 = (v10113 ? v3397 : v10112);
                    uint v10115 = min(v10114, 0x7fffffc0u);
                    ByteAddressBuffer _h474 = ResourceDescriptorHeap[v29];
                    float4 v10116 = float4(asfloat(_h474.Load(v10115)), 0.0f, 0.0f, 0.0f);
                    float v10117 = v10116.x;
                    v10118 = asuint(v10117);
                    float v10119 = (asfloat(0x3b360b60u) * v10091);
                    uint v10120 = (v3392 + v41);
                    bool v10121 = (v10120 < v41);
                    uint v10122 = (v10121 ? v3392 : v10120);
                    uint v10123 = min(v10122, 0x7fffffc0u);
                    ByteAddressBuffer _h475 = ResourceDescriptorHeap[v29];
                    float4 v10124 = float4(asfloat(_h475.Load(v10123)), 0.0f, 0.0f, 0.0f);
                    v10125 = v10124.x;
                    uint v10126 = (v3392 + 4u);
                    uint v10127 = (v10126 + v41);
                    bool v10128 = (v10127 < v41);
                    uint v10129 = (v10128 ? v10126 : v10127);
                    uint v10130 = min(v10129, 0x7fffffc0u);
                    ByteAddressBuffer _h476 = ResourceDescriptorHeap[v29];
                    float4 v10131 = float4(asfloat(_h476.Load(v10130)), 0.0f, 0.0f, 0.0f);
                    v10132 = v10131.x;
                    uint v10133 = (v3392 + 8u);
                    uint v10134 = (v10133 + v41);
                    bool v10135 = (v10134 < v41);
                    uint v10136 = (v10135 ? v10133 : v10134);
                    uint v10137 = min(v10136, 0x7fffffc0u);
                    ByteAddressBuffer _h477 = ResourceDescriptorHeap[v29];
                    float4 v10138 = float4(asfloat(_h477.Load(v10137)), 0.0f, 0.0f, 0.0f);
                    v10139 = v10138.x;
                    float v10140 = trunc(v10119);
                    float v10141 = (-v10140);
                    float v10142 = mad(asfloat(0x3b360b60u), v10091, v10141);
                    float v10143 = (v10074 * v10085);
                    bool v10144 = (v10074 == 0.0f);
                    uint v10145 = (v10144 || v10088);
                    float v10146 = (v10145 ? 0.0f : v10143);
                    float v10147 = (v10067 * v10085);
                    bool v10148 = (v10067 == 0.0f);
                    uint v10149 = (v10148 || v10088);
                    float v10150 = (v10149 ? 0.0f : v10147);
                    float v10151 = round(v10142);
                    float v10152 = (v10142 - v10151);
                    bool v10153 = (v10142 == 0.0f);
                    float v10154 = (v10153 ? v10142 : v10152);
                    float v10155 = (v10154 * asfloat(0x40c90fdbu));
                    float v10156 = sin(v10155);
                    float v10157 = abs(v10154);
                    bool v10158 = (v10157 == 0.5f);
                    float v10159 = (v10158 ? 0.0f : v10156);
                    v10160 = asuint(v10159);
                    float v10161 = asfloat(v10015);
                    float v10162 = mad(v10097, v10161, v10090);
                    float v10163 = mad(v10104, v10161, v10150);
                    float v10164 = mad(v10111, v10161, v10146);
                    float v10165 = cos(v10155);
                    bool v10166 = (v10157 == 0.25f);
                    float v10167 = (v10166 ? 0.0f : v10165);
                    v10168 = asuint(v10167);
                    bool v10169 = (v10118 == 0u);
                    float v10170 = asfloat(v10016);
                    v10171 = mad(v10132, v10170, v10163);
                    v10172 = mad(v10139, v10170, v10164);
                    v10173 = mad(v10125, v10170, v10162);
                    float v10174 = (0.0f - v10159);
                    v10175 = asuint(v10174);
                    if (!(v10169)) {
                        // blk 10176 @565
                        bool v10177 = (v10118 == 1u);
                        v10178 = (v10177 ? 0u : v10175);
                        v10179 = (v10177 ? v10175 : 0u);
                        v10180 = (v10177 ? 0u : v10160);
                        v10181 = (v10177 ? v10160 : 0u);
                        v10182 = (v10177 ? 0x3f800000u : v10168);
                        v10183 = (v10177 ? v10168 : 0x3f800000u);
                        v10186 = v10183;
                        v10187 = v10179;
                        v10188 = v10178;
                        v10189 = 0u;
                        v10190 = v10168;
                        v10191 = 0u;
                        v10192 = v10182;
                        v10193 = v10181;
                        v10194 = v10180;
                    } else {
                        // blk 10184 @566
                        v10186 = v10168;
                        v10187 = 0u;
                        v10188 = 0u;
                        v10189 = v10160;
                        v10190 = 0x3f800000u;
                        v10191 = v10175;
                        v10192 = v10168;
                        v10193 = 0u;
                        v10194 = 0u;
                    }
                    // blk 10185 @567
                    float v10195 = asfloat(v10190);
                    float v10196 = (v10195 * v10173);
                    bool v10197 = (v10195 == 0.0f);
                    bool v10198 = (v10173 == 0.0f);
                    uint v10199 = (v10197 || v10198);
                    float v10200 = (v10199 ? 0.0f : v10196);
                    float v10201 = asfloat(v10194);
                    float v10202 = (v10201 * v10173);
                    bool v10203 = (v10201 == 0.0f);
                    uint v10204 = (v10203 || v10198);
                    float v10205 = (v10204 ? 0.0f : v10202);
                    float v10206 = asfloat(v10193);
                    float v10207 = (v10206 * v10173);
                    bool v10208 = (v10206 == 0.0f);
                    uint v10209 = (v10208 || v10198);
                    float v10210 = (v10209 ? 0.0f : v10207);
                    float v10211 = asfloat(v10188);
                    float v10212 = mad(v10171, v10211, v10200);
                    float v10213 = asfloat(v10192);
                    float v10214 = mad(v10171, v10213, v10205);
                    float v10215 = asfloat(v10189);
                    float v10216 = mad(v10171, v10215, v10210);
                    float v10217 = asfloat(v10187);
                    v10218 = mad(v10172, v10217, v10212);
                    v10219 = asuint(v10218);
                    float v10220 = asfloat(v10191);
                    v10221 = mad(v10172, v10220, v10214);
                    v10222 = asuint(v10221);
                    float v10223 = asfloat(v10186);
                    v10224 = mad(v10172, v10223, v10216);
                    v10225 = asuint(v10224);
                    if (!(v10032)) {
                        // blk 10226 @568
                        v10325 = v10219;
                        v10326 = v10225;
                        v10327 = v10222;
                    } else {
                        // blk 10227 @569
                        float v10228 = (v10218 * v10218);
                        float v10229 = mad(v10221, v10221, v10228);
                        float v10230 = mad(v10224, v10224, v10229);
                        float v10231 = sqrt(v10230);
                        uint v10232 = (v3389 + v41);
                        bool v10233 = (v10232 < v41);
                        uint v10234 = (v10233 ? v3389 : v10232);
                        uint v10235 = min(v10234, 0x7fffffc0u);
                        ByteAddressBuffer _h478 = ResourceDescriptorHeap[v29];
                        float4 v10236 = float4(asfloat(_h478.Load(v10235)), 0.0f, 0.0f, 0.0f);
                        float v10237 = v10236.x;
                        uint v10238 = (v3389 + 4u);
                        uint v10239 = (v10238 + v41);
                        bool v10240 = (v10239 < v41);
                        uint v10241 = (v10240 ? v10238 : v10239);
                        uint v10242 = min(v10241, 0x7fffffc0u);
                        ByteAddressBuffer _h479 = ResourceDescriptorHeap[v29];
                        float4 v10243 = float4(asfloat(_h479.Load(v10242)), 0.0f, 0.0f, 0.0f);
                        float v10244 = v10243.x;
                        uint v10245 = (v3389 + 8u);
                        uint v10246 = (v10245 + v41);
                        bool v10247 = (v10246 < v41);
                        uint v10248 = (v10247 ? v10245 : v10246);
                        uint v10249 = min(v10248, 0x7fffffc0u);
                        ByteAddressBuffer _h480 = ResourceDescriptorHeap[v29];
                        float4 v10250 = float4(asfloat(_h480.Load(v10249)), 0.0f, 0.0f, 0.0f);
                        float v10251 = v10250.x;
                        float v10252 = (v10244 * v10224);
                        bool v10253 = (v10244 == 0.0f);
                        bool v10254 = (v10224 == 0.0f);
                        uint v10255 = (v10253 || v10254);
                        float v10256 = (v10255 ? 0.0f : v10252);
                        float v10257 = (v10237 * v10221);
                        bool v10258 = (v10237 == 0.0f);
                        bool v10259 = (v10221 == 0.0f);
                        uint v10260 = (v10258 || v10259);
                        float v10261 = (v10260 ? 0.0f : v10257);
                        float v10262 = (v10251 * v10218);
                        bool v10263 = (v10251 == 0.0f);
                        bool v10264 = (v10218 == 0.0f);
                        uint v10265 = (v10263 || v10264);
                        float v10266 = (v10265 ? 0.0f : v10262);
                        float v10267 = (-v10256);
                        float v10268 = mad(v10221, v10251, v10267);
                        float v10269 = (-v10261);
                        float v10270 = mad(v10218, v10244, v10269);
                        float v10271 = (-v10266);
                        float v10272 = mad(v10224, v10237, v10271);
                        float v10273 = (v10244 * v10268);
                        bool v10274 = (v10268 == 0.0f);
                        uint v10275 = (v10253 || v10274);
                        float v10276 = (v10275 ? 0.0f : v10273);
                        float v10277 = (v10237 * v10270);
                        bool v10278 = (v10270 == 0.0f);
                        uint v10279 = (v10258 || v10278);
                        float v10280 = (v10279 ? 0.0f : v10277);
                        float v10281 = (-v10276);
                        float v10282 = mad(v10272, v10237, v10281);
                        float v10283 = (-v10280);
                        float v10284 = mad(v10268, v10251, v10283);
                        float v10285 = (v10251 * v10272);
                        bool v10286 = (v10272 == 0.0f);
                        uint v10287 = (v10263 || v10286);
                        float v10288 = (v10287 ? 0.0f : v10285);
                        float v10289 = (v10231 * v10282);
                        bool v10290 = (v10231 == 0.0f);
                        bool v10291 = (v10282 == 0.0f);
                        uint v10292 = (v10290 || v10291);
                        float v10293 = (v10292 ? 0.0f : v10289);
                        float v10294 = (v10231 * v10284);
                        bool v10295 = (v10284 == 0.0f);
                        uint v10296 = (v10290 || v10295);
                        float v10297 = (v10296 ? 0.0f : v10294);
                        float v10298 = (-v10288);
                        float v10299 = mad(v10270, v10244, v10298);
                        float v10300 = (v10284 * v10284);
                        float v10301 = (v10231 * v10299);
                        bool v10302 = (v10299 == 0.0f);
                        uint v10303 = (v10290 || v10302);
                        float v10304 = (v10303 ? 0.0f : v10301);
                        float v10305 = mad(v10299, v10299, v10300);
                        float v10306 = mad(v10282, v10282, v10305);
                        float v10307 = rsqrt(v10306);
                        float v10308 = (v10304 * v10307);
                        bool v10309 = (v10304 == 0.0f);
                        bool v10310 = (v10307 == 0.0f);
                        uint v10311 = (v10309 || v10310);
                        float v10312 = (v10311 ? 0.0f : v10308);
                        v10313 = asuint(v10312);
                        float v10314 = (v10297 * v10307);
                        bool v10315 = (v10297 == 0.0f);
                        uint v10316 = (v10315 || v10310);
                        float v10317 = (v10316 ? 0.0f : v10314);
                        v10318 = asuint(v10317);
                        float v10319 = (v10293 * v10307);
                        bool v10320 = (v10293 == 0.0f);
                        uint v10321 = (v10320 || v10310);
                        float v10322 = (v10321 ? 0.0f : v10319);
                        v10323 = asuint(v10322);
                        v10325 = v10313;
                        v10326 = v10323;
                        v10327 = v10318;
                    }
                    // blk 10324 @570
                    float v10328 = asfloat(v10325);
                    float v10329 = (v10060 * v10328);
                    bool v10330 = (v10328 == 0.0f);
                    uint v10331 = (v10087 || v10330);
                    float v10332 = (v10331 ? 0.0f : v10329);
                    float v10333 = (v10097 * v10328);
                    bool v10334 = (v10097 == 0.0f);
                    uint v10335 = (v10334 || v10330);
                    float v10336 = (v10335 ? 0.0f : v10333);
                    float v10337 = (v10125 * v10328);
                    bool v10338 = (v10125 == 0.0f);
                    uint v10339 = (v10338 || v10330);
                    float v10340 = (v10339 ? 0.0f : v10337);
                    float v10341 = asfloat(v10327);
                    float v10342 = mad(v10067, v10341, v10332);
                    float v10343 = mad(v10104, v10341, v10336);
                    float v10344 = mad(v10132, v10341, v10340);
                    float v10345 = asfloat(v10326);
                    float v10346 = mad(v10074, v10345, v10342);
                    v10347 = asuint(v10346);
                    float v10348 = mad(v10111, v10345, v10343);
                    v10349 = asuint(v10348);
                    float v10350 = mad(v10139, v10345, v10344);
                    v10351 = asuint(v10350);
                    v10354 = v10347;
                    v10355 = v10349;
                    v10356 = v10351;
                } else {
                    // blk 10352 @571
                    v10354 = v10014;
                    v10355 = v10015;
                    v10356 = v10016;
                }
                // blk 10353 @572
                bool v10357 = (0u != v5785);
                uint v10358 = 6u;
                uint v10359 = g_lds[v10358];
                uint v10360 = (v10357 ? 16u : 8u);
                uint v10361 = (v7953 | v10360);
                uint v10362 = (v10359 + v3525);
                uint v10363 = (v10362 * 96u);
                uint v10364 = (v10363 + 76u);
                uint v10365 = (v7 + 416u);
                uint v10366 = (v10365 >> 5u);
                uint v10367 = (v10366 << 2u);
                uint v10368 = min(v10367, 0x7fffffc0u);
                float4 v10369 = float4(asfloat(__res_252.Load(v10368)), 0.0f, 0.0f, 0.0f);
                float v10370 = v10369.x;
                uint v10371 = asuint(v10370);
                uint v10372 = (v10371 >> 31u);
                bool v10373 = (v10372 != 0u);
                uint v10374 = (v10371 << 4u);
                uint v10375 = min(v10371, HEAP_VIEW_SLOT);
                uint v10376 = (v10375 << 2u);
                uint v10377 = min(v10376, 0x7fffffc0u);
                float4 v10378 = float4(asfloat(__res_253.Load(v10377)), 0.0f, 0.0f, 0.0f);
                float v10379 = v10378.x;
                uint v10380 = asuint(v10379);
                uint v10381 = (v10373 ? v10374 : v10380);
                uint v10382 = (v10364 + v10381);
                bool v10383 = (v10382 < v10381);
                uint v10384 = (v10383 ? v10364 : v10382);
                uint v10387 = min(v10384, 0x7fffffc0u);
                RWByteAddressBuffer _h481 = ResourceDescriptorHeap[v10371];
                _h481.Store3(v10387, uint3(v10361, v7961, v7969));
                uint v10388 = (v10363 + 12u);
                uint v10389 = (v10388 + v10381);
                bool v10390 = (v10389 < v10381);
                uint v10391 = (v10390 ? v10388 : v10389);
                uint v10392 = min(v10391, 0x7fffffc0u);
                RWByteAddressBuffer _h482 = ResourceDescriptorHeap[v10371];
                _h482.Store3(v10392, uint3(v10026, v10022, v10021));
                uint v10393 = (v10363 + 88u);
                uint v10394 = (v10393 + v10381);
                bool v10395 = (v10394 < v10381);
                uint v10396 = (v10395 ? v10393 : v10394);
                uint v10397 = min(v10396, 0x7fffffc0u);
                RWByteAddressBuffer _h483 = ResourceDescriptorHeap[v10371];
                _h483.Store(v10397, v5850);
                uint v10398 = (v10363 + 60u);
                uint v10399 = (v10398 + v10381);
                bool v10400 = (v10399 < v10381);
                uint v10401 = (v10400 ? v10398 : v10399);
                uint v10402 = min(v10401, 0x7fffffc0u);
                RWByteAddressBuffer _h484 = ResourceDescriptorHeap[v10371];
                _h484.Store(v10402, 0u);
                uint v10403 = (v10363 + 36u);
                uint v10404 = (v10403 + v10381);
                bool v10405 = (v10404 < v10381);
                uint v10406 = (v10405 ? v10403 : v10404);
                uint v10407 = min(v10406, 0x7fffffc0u);
                RWByteAddressBuffer _h485 = ResourceDescriptorHeap[v10371];
                _h485.Store4(v10407, uint4(v10354, v10355, v10356, v10020));
                uint v10408 = (v10363 + 92u);
                uint v10409 = (v10408 + v10381);
                bool v10410 = (v10409 < v10381);
                uint v10411 = (v10410 ? v10408 : v10409);
                uint v10412 = min(v10411, 0x7fffffc0u);
                RWByteAddressBuffer _h486 = ResourceDescriptorHeap[v10371];
                _h486.Store(v10412, v7839);
                uint v10413 = (v10363 + 72u);
                uint v10414 = (v10413 + v10381);
                bool v10415 = (v10414 < v10381);
                uint v10416 = (v10415 ? v10413 : v10414);
                uint v10417 = min(v10416, 0x7fffffc0u);
                RWByteAddressBuffer _h487 = ResourceDescriptorHeap[v10371];
                _h487.Store(v10417, v8014);
                uint v10418 = (v10363 + 68u);
                uint v10419 = (v10418 + v10381);
                bool v10420 = (v10419 < v10381);
                uint v10421 = (v10420 ? v10418 : v10419);
                uint v10422 = min(v10421, 0x7fffffc0u);
                RWByteAddressBuffer _h488 = ResourceDescriptorHeap[v10371];
                _h488.Store(v10422, v9141);
                uint v10423 = (v10363 + 64u);
                uint v10424 = (v10423 + v10381);
                bool v10425 = (v10424 < v10381);
                uint v10426 = (v10425 ? v10423 : v10424);
                uint v10427 = min(v10426, 0x7fffffc0u);
                RWByteAddressBuffer _h489 = ResourceDescriptorHeap[v10371];
                _h489.Store(v10427, v7880);
                uint v10428 = (v10363 + 56u);
                uint v10429 = (v10428 + v10381);
                bool v10430 = (v10429 < v10381);
                uint v10431 = (v10430 ? v10428 : v10429);
                uint v10432 = min(v10431, 0x7fffffc0u);
                RWByteAddressBuffer _h490 = ResourceDescriptorHeap[v10371];
                _h490.Store(v10432, v3468);
                uint v10433 = (v10363 + 52u);
                uint v10434 = (v10433 + v10381);
                bool v10435 = (v10434 < v10381);
                uint v10436 = (v10435 ? v10433 : v10434);
                uint v10437 = min(v10436, 0x7fffffc0u);
                RWByteAddressBuffer _h491 = ResourceDescriptorHeap[v10371];
                _h491.Store(v10437, v3607);
                uint v10438 = (v10363 + 24u);
                uint v10439 = (v10438 + v10381);
                bool v10440 = (v10439 < v10381);
                uint v10441 = (v10440 ? v10438 : v10439);
                uint v10442 = min(v10441, 0x7fffffc0u);
                RWByteAddressBuffer _h492 = ResourceDescriptorHeap[v10371];
                _h492.Store3(v10442, uint3(v10017, v10018, v10019));
                uint v10443 = (v10363 + v10381);
                bool v10444 = (v10443 < v10381);
                uint v10445 = (v10444 ? v10363 : v10443);
                uint v10446 = min(v10445, 0x7fffffc0u);
                RWByteAddressBuffer _h493 = ResourceDescriptorHeap[v10371];
                _h493.Store3(v10446, uint3(v10023, v10024, v10025));
            }
            // blk 10447 @573
            v10449 = v3525;
            v10450 = 0u;
        }
        // blk 10448 @574
        bool v10451 = (0u != v10450);
        uint v10452 = g_lds[v3335];
        bool v10453 = (v10449 >= v10452);
        uint v10454 = (v10451 != true);
        bool v10455 = (v10453 ? false : v10454);
        if (!(v10455)) {
            return;
        }
        // blk 10457 @575
        v10458 = (v3487 + 1u);
        bool v10459 = (v10458 < 4096u);
        if (v10459) {
            v3487 = v10458;
            v3488 = v10449;
            v3489 = v3519;
            continue;
        } else {
            return;
        }
    } // end while L3486
}
