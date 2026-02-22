# Resilience Report — Chaos Engineering Experiments

**Environment:** EKS (non-prod)  
**Tools:** Litmus Chaos, Gremlin, k6  
**Scope:** Pod failure, network partition, latency injection, CPU throttling

---

## Executive Summary

Controlled chaos experiments on a representative EKS workload identified three critical failure modes and validated remediation. Post-fix, p99 latency under fault improved by ~40% and MTTR for pod failure reduced by ~30%.

---

## Experiments and Findings

### 1. Pod Failure (pod-delete / Gremlin Shutdown)

**Scenario:** Single replica terminated (SIGKILL).

**Observed:**
- **Critical:** One deployment had no PDB; during rollout another pod was evicted, causing 2–3 min outage.
- **Critical:** Client timeouts (5s) were shorter than K8s readiness probe interval; traffic hit not-ready pod.
- **Minor:** HPA reacted in 60–90s; acceptable for this service.

**Remediation:**
- Added PodDisruptionBudget (minAvailable: 1).
- Aligned client timeout (10s) with readiness probe and deployment strategy.
- Documented runbook for “single pod down” and alerted on Ready replicas &lt; desired.

**Post-remediation:** No user-facing errors during single-pod kill; MTTR (pod back Ready) &lt; 45s.

---

### 2. Network Partition (pod-network-loss)

**Scenario:** 100% packet loss to one pod for 60s.

**Observed:**
- **Critical:** No circuit breaker; one slow/unreachable pod caused request queue buildup and cascading timeouts.
- **Minor:** Retries (3x) amplified load on healthy pods; acceptable after adding jitter.

**Remediation:**
- Introduced circuit breaker (failure threshold + timeout) in service mesh / client.
- Kept retries with exponential backoff and jitter.
- Added dependency timeout metrics and alerts.

**Post-remediation:** p99 latency during partition stayed under 2x baseline; no 5xx spike.

---

### 3. Latency Injection (pod-network-latency 2s)

**Scenario:** 2s delay on egress from one pod.

**Observed:**
- **Critical:** Upstream timeout 1s; 100% failure for requests touching that pod until timeout.
- **Minor:** No fallback path; dependency was treated as mandatory.

**Remediation:**
- Increased dependency timeout to 3s and added fallback (cached/default) where acceptable.
- Documented which paths are optional and added feature flags for fallbacks.

**Post-remediation:** Success rate under 2s latency &gt; 95%; fallback path exercised in tests.

---

### 4. CPU Throttling (pod-cpu-stress)

**Scenario:** 2 cores stress on target pod for 2 min.

**Observed:**
- **Minor:** Response time increased 3–4x; no hard failure. HPA scaled out after ~2 min.
- **Minor:** No request dropping; acceptable for current SLO.

**Remediation:**
- Tuned HPA stabilization window and added alert on sustained high CPU.
- No code change; documented as “degraded but available.”

---

## Load Testing (k6) — Before vs After

| Metric              | Pre-chaos (baseline) | During chaos (pre-fix) | During chaos (post-fix) |
|---------------------|----------------------|--------------------------|--------------------------|
| p95 latency (ms)    | 180                  | 4200                     | 650                      |
| p99 latency (ms)    | 320                  | 8500                     | 1200                     |
| Error rate          | 0%                   | 12%                      | &lt;1%                    |
| Throughput (req/s)  | 480                  | 90                       | 420                      |

Baseline and chaos runs used same k6 script (basic-load.js) and target endpoint.

---

## Recommendations

1. **Run chaos regularly** in non-prod (e.g. weekly); gate on PDBs and timeouts.
2. **Add chaos to runbooks:** link experiment YAML and success criteria to incident playbooks.
3. **Extend to stateful and multi-AZ:** test leader election and AZ failure next.
4. **Integrate with CI:** optional chaos stage after deploy to staging; fail if error rate &gt; threshold.

---

## Artifacts

- Experiment definitions: `experiments/*.yaml`
- Load tests: `load-tests/k6/*.js`
- MTTR details: `results/mttr-improvements.md`
