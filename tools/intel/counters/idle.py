"""Breaks an oaprobe RenderBasic csv (fine sample) down by how full the shader units are.
usage: python idle.py <counters-*.csv> [...]"""
import csv, sys

def runs(flags, dt):
    out, n = [], 0
    for f in flags:
        if f: n += 1
        elif n: out.append(n * dt); n = 0
    if n: out.append(n * dt)
    return out

for path in sys.argv[1:]:
    rows = list(csv.reader(open(path)))
    head = rows[1]
    data = [dict(zip(head, map(float, r))) for r in rows[2:] if len(r) == len(head)]
    data = [d for d in data if 0 < d['GpuTime'] < 1e6]
    T = sum(d['GpuTime'] for d in data)
    print(f"\n{path.split(chr(92))[-1]}: {len(data)} samples, {T/1e9:.2f} s, mean step {T/len(data)/1000:.0f} us")
    def mean(sel, k):
        t = sum(d['GpuTime'] for d in sel)
        return sum(d[k] * d['GpuTime'] for d in sel) / t if t else 0
    bins = [('gpu idle (busy<50)', lambda d: d['GpuBusy'] < 50),
            ('busy, active+stall <1%', lambda d: d['GpuBusy'] >= 50 and d['XveActive'] + d['XveStall'] < 1),
            ('busy, 1-10%', lambda d: d['GpuBusy'] >= 50 and 1 <= d['XveActive'] + d['XveStall'] < 10),
            ('busy, 10-30%', lambda d: d['GpuBusy'] >= 50 and 10 <= d['XveActive'] + d['XveStall'] < 30),
            ('busy, 30-60%', lambda d: d['GpuBusy'] >= 50 and 30 <= d['XveActive'] + d['XveStall'] < 60),
            ('busy, >=60%', lambda d: d['GpuBusy'] >= 50 and d['XveActive'] + d['XveStall'] >= 60)]
    print(f"{'units in use':26}{'time%':>7}{'act':>6}{'stall':>7}{'occ':>6}{'rd GB/s':>9}{'wr GB/s':>9}{'CS thr/us':>10}{'PS thr/us':>10}{'VS thr/us':>10}{'Mpix/s':>8}")
    for name, f in bins:
        s = [d for d in data if f(d)]
        t = sum(d['GpuTime'] for d in s)
        if not t: print(f"{name:26}{0:7.1f}"); continue
        r = lambda k, u: sum(d[k] for d in s) / t * u
        print(f"{name:26}{100*t/T:7.1f}{mean(s,'XveActive'):6.1f}{mean(s,'XveStall'):7.1f}{mean(s,'XveThreadOccupancy'):6.1f}"
              f"{r('GtiReadThroughput',1):9.1f}{r('GtiWriteThroughput',1):9.1f}{r('CsThreads',1e3):10.1f}{r('PsThreads',1e3):10.1f}{r('VsThreads',1e3):10.1f}{r('RasterizedPixels',1e3):8.0f}")
    thr = lambda d: d['CsThreads'] + d['PsThreads'] + d['VsThreads'] + d['GsThreads'] + d['HsThreads'] + d['DsThreads']
    low = [d for d in data if d['GpuBusy'] >= 50 and d['XveActive'] + d['XveStall'] < 10]
    tl = sum(d['GpuTime'] for d in low) or 1
    kind = {'compute threads only': 0, 'draw threads (VS/PS/mesh)': 0, 'no new threads': 0, 'no new threads, >5 GB/s memory': 0}
    for d in low:
        g = d['PsThreads'] + d['VsThreads'] + d['GsThreads'] + d['HsThreads'] + d['DsThreads']
        if g: k = 'draw threads (VS/PS/mesh)'
        elif d['CsThreads']: k = 'compute threads only'
        elif (d['GtiReadThroughput'] + d['GtiWriteThroughput']) / d['GpuTime'] > 5: k = 'no new threads, >5 GB/s memory'
        else: k = 'no new threads'
        kind[k] += d['GpuTime']
    print('low time (<10%% in use) = %.1f%% of all; by what started in the sample:' % (100 * tl / T))
    for k, v in kind.items(): print(f"   {k:34}{100*v/T:6.1f}% of all time")
    dt = T / len(data) / 1e6
    lr = runs([d['GpuBusy'] >= 50 and d['XveActive'] + d['XveStall'] < 10 for d in data], dt)
    if lr:
        tot = sum(lr)
        print('low stretches: %d (%.0f/s); share of low time in stretches <0.2 ms %.0f%%, 0.2-1 ms %.0f%%, >1 ms %.0f%%' % (
            len(lr), len(lr) / (T / 1e9), 100*sum(x for x in lr if x < .2)/tot, 100*sum(x for x in lr if .2 <= x < 1)/tot, 100*sum(x for x in lr if x >= 1)/tot))
