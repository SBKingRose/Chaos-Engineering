# MTTR Improvements — Chaos Engineering Outcomes

**Context:** Mean Time To Recovery (MTTR) for “pod down” and “dependency slow/unavailable” scenarios, before and after chaos-driven remediation.

---

## Definitions

- **MTTR (pod):** Time from “one pod killed” to “desired replica count Ready again” (observed via kubectl / metrics).
- **MTTR (user impact):** Time from fault start to “error rate and latency back within SLO” (from k6 or APM).

---

## Pod Failure Scenario

| Phase              | Before remediation      | After remediation       |
|--------------------|-------------------------|--------------------------|
| Pod back Ready     | 90–180 s (no PDB; eviction overlap) | 35–45 s (PDB + strategy) |
| User error rate normal | 2–3 min                 | &lt; 60 s                 |
| **Effective MTTR** | **~2.5 min**            | **~45 s** (~30% improvement) |

**Drivers of improvement:**
- PodDisruptionBudget prevents second eviction during recovery.
- Readiness probe and deployment strategy tuned so traffic does not hit not-ready pod.
- No extra rollout during chaos window.

---

## Network Partition / Latency Scenario

| Phase                    | Before remediation | After remediation |
|--------------------------|--------------------|--------------------|
| Time to circuit open     | N/A (no breaker)   | 5–10 s             |
| Time to fallback/retry success | N/A (all timeouts) | 10–15 s            |
| User error rate normal   | 60+ s (full duration) | 15–20 s            |
| **Effective MTTR (impact)** | **60 s**           | **~15 s**          |

**Drivers of improvement:**
- Circuit breaker stops sending traffic to bad pod; recovery path (fallback/cache) used.
- Timeouts and retries aligned with observed failure latency.

---

## Summary

- **Pod failure MTTR:** ~30% reduction (2.5 min → ~45 s) via PDB and deployment/readiness tuning.
- **Dependency failure impact:** Large reduction in “time with elevated errors” (60+ s → ~15 s) via circuit breaker and fallbacks.
- **Validation:** Improvements confirmed by repeating same chaos experiments and k6 runs post-remediation.
