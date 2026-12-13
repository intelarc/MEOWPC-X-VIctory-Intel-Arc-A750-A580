"""Lists the long low-use stretches in an oaprobe RenderBasic fine csv. usage: gaps.py <csv> [min_ms=1] [limit=10 (% in use)] [rows=45]"""
import csv,sys
p=sys.argv[1]; mn=float(sys.argv[2]) if len(sys.argv)>2 else 1; lim=float(sys.argv[3]) if len(sys.argv)>3 else 10; n=int(sys.argv[4]) if len(sys.argv)>4 else 45
R=list(csv.reader(open(p))); H=R[1]; D=[dict(zip(H,map(float,r))) for r in R[2:] if len(r)==len(H)]
D=[d for d in D if 0<d['GpuTime']<1e6]
t=0; cur=[]; G=[]
for d in D:
    u=d['XveActive']+d['XveStall']
    if u<lim and d['GpuBusy']>=50: cur.append(d); s0=t if len(cur)==1 else s0
    else:
        if cur: G.append((s0,cur)); cur=[]
    t+=d['GpuTime']
G=[(s,c,sum(d['GpuTime'] for d in c)/1e6) for s,c in G]; L=[g for g in G if g[2]>=mn]
T=t/1e6
print(f"{len(L)} stretches >= {mn} ms: {sum(g[2] for g in L):.0f} ms of {T:.0f} ms ({100*sum(g[2] for g in L)/T:.1f}%)")
print(f"{'at ms':>8}{'len ms':>8}{'use%':>6}{'occ%':>6}{'CSthr':>7}{'PSthr':>7}{'VSthr':>7}{'rd MB':>7}{'wr MB':>7}{'Mpix':>7}{'HiZfail':>8}{'smpW M':>7}{'SLM':>7}{'mem':>8}{'atom':>7}")
for s,c,m in L[:n]:
    f=lambda k:sum(d[k] for d in c)
    print(f"{s/1e6:8.1f}{m:8.2f}{sum((d['XveActive']+d['XveStall'])*d['GpuTime'] for d in c)/m/1e6:6.1f}{sum(d['XveThreadOccupancy']*d['GpuTime'] for d in c)/m/1e6:6.2f}{f('CsThreads'):7.0f}{f('PsThreads'):7.0f}{f('VsThreads'):7.0f}{f('GtiReadThroughput')/1e6:7.1f}{f('GtiWriteThroughput')/1e6:7.1f}{f('RasterizedPixels')/1e6:7.2f}{f('HiDepthTestFails')/1e6:8.2f}{f('SamplesWritten')/1e6:7.2f}{f('SlmReads')+f('SlmWrites'):7.0f}{f('ShaderMemoryAccesses'):8.0f}{f('ShaderAtomics'):7.0f}")
