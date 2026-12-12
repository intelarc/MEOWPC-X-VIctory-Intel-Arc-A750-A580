// oaprobe: reads the Intel card's hardware counters (Metrics Discovery API, igdmd64.dll) card-wide,
// with nothing injected in the game. Interfaces declared after Intel's public
// metrics_discovery_api.h (MIT, github.com/intel/metrics-discovery), versions 1.0-1.6 only.
//
//   oaprobe list                              metric sets
//   oaprobe metrics <Set>                     the set's metrics
//   oaprobe run <Set[,Set..]> <seconds> [period_us=1000] [csv]
//       samples each set in turn; prints mean/p10/p50/p90 of each metric
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <algorithm>
#include <string>
#include <vector>

enum CC : uint32_t { CC_OK = 0, CC_READ_PENDING = 1, CC_WAIT_TIMEOUT = 5 };
struct ByteArray { uint32_t Size; uint8_t* Data; };
struct TypedValue {
    uint32_t Type;  // 0 u32, 1 u64, 2 float, 3 bool
    union { uint32_t u32; uint64_t u64; float f; bool b; char* s; ByteArray* a; };
};
struct ApiVersion { uint32_t Major, Minor, Build; };
struct DeviceParams {
    ApiVersion Version;
    uint32_t ConcurrentGroups, GlobalSymbols, DeltaFunctions, EqElementTypes, EqOperations;
    const char* DeviceName;
};
struct AdapterId { uint32_t Type; union { struct { uint32_t Low; int32_t High; } Luid; struct { int32_t Major, Minor; } MM; }; };
struct AdapterParams {
    const char* ShortName; AdapterId SystemId;
    uint32_t VendorId, SubVendorId, DeviceId, Platform, Bus, Device, Function, Type, Caps;
};
struct AdapterGroupParams { ApiVersion Version; uint32_t AdapterCount; };
struct GroupParams { const char* SymbolName; const char* Description; uint32_t MeasurementMask, Sets, IoInfo, IoCtxInfo; };
struct ApiSpecificId {
    uint32_t a, b, c, d; const char* e; uint32_t f; const char* g; uint32_t h, i, HwConfigId, pad[1];
};
struct SetParams {
    const char* SymbolName; const char* ShortName;
    uint32_t ApiMask, CategoryMask, RawReportSize, QueryReportSize, Metrics, Information, Complementary;
    ApiSpecificId Api; uint32_t PlatformMask;
};
struct DeltaFunction { uint32_t Type; uint32_t Bits; };
struct MetricParams {
    uint32_t IdInSet, GroupId;
    const char *SymbolName, *ShortName, *GroupName, *LongName, *Alias;
    uint32_t UsageFlags, ApiMask, ResultType; const char* Units; uint32_t MetricType;
    uint64_t Low, High; uint32_t HwUnit; void *IoEq, *QueryEq; DeltaFunction Delta; void *NormEq, *MaxEq;
};
struct IInformation { virtual ~IInformation() {} virtual void* GetParams() = 0; };
struct IMetric { virtual ~IMetric() {} virtual MetricParams* GetParams() = 0; };
struct ISet10 {
    virtual ~ISet10() {}
    virtual SetParams* GetParams() = 0;
    virtual IMetric* GetMetric(uint32_t) = 0;
    virtual IInformation* GetInformation(uint32_t) = 0;
    virtual ISet10* GetComplementaryMetricSet(uint32_t) = 0;
    virtual CC Activate() = 0;
    virtual CC Deactivate() = 0;
    virtual void* AddCustomMetric() = 0;  // not called
};
struct ISet : ISet10 {  // 1.1
    virtual CC SetApiFiltering(uint32_t) = 0;
    virtual CC CalculateMetrics(const uint8_t* raw, uint32_t rawSize, TypedValue* out, uint32_t outSize, uint32_t* reports, bool ctxFilter) = 0;
    virtual CC CalculateIoMeasurementInformation(TypedValue* out, uint32_t outSize) = 0;
};
struct IGroup {
    virtual ~IGroup() {}
    virtual GroupParams* GetParams() = 0;
    virtual ISet10* GetMetricSet(uint32_t) = 0;
    virtual CC OpenIoStream(ISet10*, uint32_t pid, uint32_t* nsPeriod, uint32_t* oaBuffer) = 0;
    virtual CC ReadIoStream(uint32_t* reports, char* data, uint32_t flags) = 0;
    virtual CC CloseIoStream() = 0;
    virtual CC WaitForReports(uint32_t ms) = 0;
};
struct IDevice {
    virtual ~IDevice() {}
    virtual DeviceParams* GetParams() = 0;
    virtual IGroup* GetConcurrentGroup(uint32_t) = 0;
};
struct IAdapter {
    virtual ~IAdapter() {}
    virtual const AdapterParams* GetParams() const = 0;
    virtual CC Reset() = 0;
    virtual CC OpenMetricsDevice(IDevice**) = 0;
    virtual CC OpenMetricsDeviceFromFile(const char*, void*, IDevice**) = 0;
    virtual CC CloseMetricsDevice(IDevice*) = 0;
};
struct IAdapterGroup {
    virtual ~IAdapterGroup() {}
    virtual const AdapterGroupParams* GetParams() const = 0;
    virtual IAdapter* GetAdapter(uint32_t) = 0;
    virtual CC Close() = 0;
};
typedef CC(__stdcall* OpenAdapterGroup_fn)(IAdapterGroup**);

static double num(const TypedValue& v) {
    switch (v.Type) { case 0: return v.u32; case 1: return (double)v.u64; case 2: return v.f; case 3: return v.b; }
    return 0;
}
static std::string find_dll() {
    // The copy in the driver that is installed (the DriverStore can hold older ones).
    std::string best; FILETIME bt{};
    const std::string root = "C:\\Windows\\System32\\DriverStore\\FileRepository\\";
    WIN32_FIND_DATAA fd; HANDLE h = FindFirstFileA((root + "iigd_dch*").c_str(), &fd);
    if (h == INVALID_HANDLE_VALUE) return best;
    do {
        std::string p = root + fd.cFileName + "\\igdmd64.dll";
        WIN32_FILE_ATTRIBUTE_DATA a;
        if (GetFileAttributesExA(p.c_str(), GetFileExInfoStandard, &a) && CompareFileTime(&a.ftLastWriteTime, &bt) > 0) { best = p; bt = a.ftLastWriteTime; }
    } while (FindNextFileA(h, &fd));
    FindClose(h);
    return best;
}

static int sample(IGroup* g, ISet* s, double seconds, uint32_t period_us, FILE* csv) {
    SetParams* sp = s->GetParams();
    CC rc = s->SetApiFiltering(0x1);  // API_TYPE_IOSTREAM
    if (rc) printf("SetApiFiltering: %u\n", rc);
    sp = s->GetParams();
    uint32_t period = period_us * 1000, buf = 16u << 20;
    rc = g->OpenIoStream(s, 0, &period, &buf);
    if (rc) { printf("OpenIoStream %s failed: code %u%s\n", sp->SymbolName, rc, rc == 45 ? " (access denied: needs admin)" : ""); return 1; }
    const uint32_t cols = sp->Metrics + sp->Information;
    const uint32_t most = std::max(1u, buf / sp->RawReportSize);
    std::vector<char> raw((size_t)(most + 1) * sp->RawReportSize);
    std::vector<TypedValue> out((size_t)(most + 1) * cols);
    std::vector<std::vector<double>> vals(sp->Metrics);
    uint64_t reads = 0, reports = 0; int errs = 0; CC last = CC_OK;
    const ULONGLONG t0 = GetTickCount64(), end = t0 + (ULONGLONG)(seconds * 1000);
    while (GetTickCount64() < end) {
        CC w = g->WaitForReports(200);
        if (w != CC_OK && w != CC_WAIT_TIMEOUT) { last = w; if (++errs > 20) break; Sleep(20); }
        uint32_t n = most;
        CC r = g->ReadIoStream(&n, raw.data(), 0);
        if (r != CC_OK && r != CC_READ_PENDING) { last = r; if (++errs > 20) break; continue; }
        if (!n) continue;
        reads++; reports += n;
        uint32_t got = 0;
        CC c = s->CalculateMetrics((const uint8_t*)raw.data(), n * sp->RawReportSize, out.data(), (uint32_t)(out.size() * sizeof(TypedValue)), &got, false);
        if (c != CC_OK) { last = c; if (++errs > 20) break; continue; }
        for (uint32_t i = 0; i < got; i++)
            for (uint32_t m = 0; m < sp->Metrics; m++) vals[m].push_back(num(out[(size_t)i * cols + m]));
    }
    g->CloseIoStream();
    const size_t n = vals.empty() ? 0 : vals[0].size();
    printf("\n## %s (%s)  period %.3f ms  reports %llu  calculated %zu  errors %d (last code %u)\n", sp->SymbolName, sp->ShortName, period / 1e6, (unsigned long long)reports, n, errs, last);
    if (!n) return 1;
    // Weight each interval by its length (GpuTime, ns).
    int tm = -1;
    for (uint32_t m = 0; m < sp->Metrics; m++) if (!strcmp(s->GetMetric(m)->GetParams()->SymbolName, "GpuTime")) tm = (int)m;
    double total = 0; if (tm >= 0) for (double v : vals[tm]) total += v;
    printf("gpu time covered %.2f s of %.2f s\n%-34s %14s %14s %14s %14s  %s\n", total / 1e9, (GetTickCount64() - t0) / 1000.0, "metric", "mean", "p10", "p50", "p90", "unit (events/bytes also per second)");
    for (uint32_t m = 0; m < sp->Metrics; m++) {
        MetricParams* p = s->GetMetric(m)->GetParams();
        double sum = 0, plain = 0;
        for (size_t i = 0; i < n; i++) { plain += vals[m][i]; sum += vals[m][i] * (tm >= 0 ? vals[tm][i] : 1); }
        const double mean = tm >= 0 && total > 0 ? sum / total : plain / n;
        std::vector<double> v = vals[m]; std::sort(v.begin(), v.end());
        printf("%-34s %14.3f %14.3f %14.3f %14.3f  %s", p->SymbolName, mean, v[n / 10], v[n / 2], v[n * 9 / 10], p->Units ? p->Units : "");
        const bool pct = p->Units && !strcmp(p->Units, "percent");
        if (!pct && total > 0 && (p->MetricType == 1 || p->MetricType == 2 || p->MetricType == 3)) printf("  [%.4g /s]", plain / (total / 1e9));
        printf("\n");
    }
    if (csv) {
        fprintf(csv, "set,%s\n", sp->SymbolName);
        for (uint32_t m = 0; m < sp->Metrics; m++) fprintf(csv, "%s%s", m ? "," : "", s->GetMetric(m)->GetParams()->SymbolName);
        for (size_t i = 0; i < n; i++) { fprintf(csv, "\n"); for (uint32_t m = 0; m < sp->Metrics; m++) fprintf(csv, "%s%g", m ? "," : "", vals[m][i]); }
        fprintf(csv, "\n");
    }
    fflush(stdout);
    return 0;
}

int main(int argc, char** argv) {
    const std::string cmd = argc > 1 ? argv[1] : "list";
    const std::string dll = find_dll();
    HMODULE h = dll.empty() ? nullptr : LoadLibraryExA(dll.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
    if (!h) { printf("cannot load igdmd64.dll (%s): %lu\n", dll.c_str(), GetLastError()); return 1; }
    auto open = (OpenAdapterGroup_fn)GetProcAddress(h, "OpenAdapterGroup");
    IAdapterGroup* ag = nullptr;
    CC rc = open ? open(&ag) : (CC)999;
    if (rc || !ag) { printf("OpenAdapterGroup: code %u\n", rc); return 1; }
    const AdapterGroupParams* gp = ag->GetParams();
    printf("library %s, api %u.%u.%u, adapters %u\n", dll.c_str(), gp->Version.Major, gp->Version.Minor, gp->Version.Build, gp->AdapterCount);
    IAdapter* ad = nullptr;
    for (uint32_t i = 0; i < gp->AdapterCount; i++) {
        IAdapter* a = ag->GetAdapter(i); const AdapterParams* p = a->GetParams();
        printf("adapter %u: %s  device 0x%04x  type %s\n", i, p->ShortName, p->DeviceId, p->Type == 2 ? "discrete" : "integrated");
        if (!ad || p->Type == 2) ad = a;
    }
    IDevice* dev = nullptr;
    rc = ad ? ad->OpenMetricsDevice(&dev) : (CC)999;
    if ((rc != CC_OK && rc != 2) || !dev) { printf("OpenMetricsDevice: code %u%s\n", rc, rc == 45 ? " (access denied: needs admin)" : ""); ag->Close(); return 1; }
    int bad = 0;
    std::vector<std::string> want;
    if (argc > 2) { std::string s = argv[2]; size_t a = 0, b; while ((b = s.find(',', a)) != std::string::npos) { want.push_back(s.substr(a, b - a)); a = b + 1; } want.push_back(s.substr(a)); }
    DeviceParams* dp = dev->GetParams();
    if (cmd == "list") {
        for (uint32_t i = 0; i < dp->ConcurrentGroups; i++) {
            IGroup* g = dev->GetConcurrentGroup(i); GroupParams* p = g->GetParams();
            printf("group %s (%s) sets %u mask 0x%x\n", p->SymbolName, p->Description, p->Sets, p->MeasurementMask);
            for (uint32_t k = 0; k < p->Sets; k++) { SetParams* s = g->GetMetricSet(k)->GetParams(); printf("  %-34s %-50s metrics %u api 0x%x\n", s->SymbolName, s->ShortName, s->Metrics, s->ApiMask); }
        }
    } else {
        FILE* csv = cmd == "run" && argc > 5 ? fopen(argv[5], "w") : nullptr;
        for (const std::string& w : want) {
            bool found = false;
            for (uint32_t i = 0; i < dp->ConcurrentGroups && !found; i++) {
                IGroup* g = dev->GetConcurrentGroup(i); GroupParams* p = g->GetParams();
                for (uint32_t k = 0; k < p->Sets && !found; k++) {
                    ISet* s = static_cast<ISet*>(g->GetMetricSet(k));
                    SetParams* sp = s->GetParams();
                    if (w != sp->SymbolName || !(sp->ApiMask & 1)) continue;
                    found = true;
                    if (cmd == "metrics") {
                        s->SetApiFiltering(1); sp = s->GetParams();
                        printf("\n## %s\n", sp->SymbolName);
                        for (uint32_t m = 0; m < sp->Metrics; m++) { MetricParams* q = s->GetMetric(m)->GetParams(); printf("%-34s %-9s %s\n", q->SymbolName, q->Units ? q->Units : "", q->LongName ? q->LongName : ""); }
                    } else bad |= sample(g, s, argc > 3 ? atof(argv[3]) : 5, argc > 4 ? (uint32_t)atoi(argv[4]) : 1000, csv);
                }
            }
            if (!found) { printf("no streamable set named %s\n", w.c_str()); bad = 1; }
        }
        if (csv) fclose(csv);
    }
    ad->CloseMetricsDevice(dev);
    ag->Close();
    return bad;
}
