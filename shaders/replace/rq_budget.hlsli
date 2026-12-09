// rq_budget.hlsli: (larp-on-arc) a bound on the candidates a thread's ray queries visit, for the
// build's battlemage/ folder only.
//
// On the Arc B580 (Xe2) the ray-query replacements' candidate loops (Proceed() over
// FORCE_NON_OPAQUE traces, each candidate running the console's body) run past Windows' 2 s
// timeout: the device is removed as hung, with no page fault (RaytraceVBuffer,
// Primary_GatherVBuffer, GatherAlphaVBuffer). The console's own stops on those loops are 65534
// candidates or none. Alchemist runs the same code within its frame.
//
// With LARP_RQ_BUDGET defined (build.rs, the battlemage/ variants), every Proceed() of the program
// first counts the thread's candidates; past the budget it is not called and the loop ends as if
// the walk had, with the committed hit as it stands. Without it nothing here changes anything.
// The macro's own name in its text is not expanded again, so it still ends at the intrinsic.

#ifndef LARP_RQ_BUDGET_HLSLI
#define LARP_RQ_BUDGET_HLSLI

#ifdef LARP_RQ_BUDGET

static uint larp_rq_candidates = 0u;

bool larp_rq_go()
{
    larp_rq_candidates += 1u;
    return larp_rq_candidates <= LARP_RQ_BUDGET;
}

#define Proceed() Proceed() && larp_rq_go()

#endif

#endif
