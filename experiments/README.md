# Chaos Experiments

Litmus Chaos experiments for EKS/Kubernetes. **Run only in non-production.**

## Prerequisites

- Litmus Chaos Operator installed (e.g. `kubectl apply -f https://litmuschaos.github.io/litmus/2.14.0/litmus-2.14.0.yaml`)
- Chaos experiments installed from [Litmus Chaos Hub](https://hub.litmuschaos.io/)
- RBAC: chaos ServiceAccounts (pod-delete-sa, pod-network-loss-sa, pod-network-latency-sa, stress-chaos-sa) in target namespace

## Experiments

| File | Fault | Purpose |
|------|--------|---------|
| `pod-failure.yaml` | Pod delete (forced/graceful) | Replica availability, HPA, MTTR |
| `network-partition.yaml` | Packet loss (network-loss) | Service discovery, retries, circuit breakers |
| `latency-injection.yaml` | Network latency | Timeouts, fallbacks, SLA under delay |
| `cpu-throttling.yaml` | CPU stress | Resource limits, scaling under load |

## Customization

- **appinfo**: Set `appns`, `applabel`, `appkind` to your target deployment.
- **TOTAL_CHAOS_DURATION**: Length of fault injection (seconds).
- **PODS_AFFECTED_PERC** (pod-failure): 0 = 1 pod; 50 = 50% of replicas.

## Gremlin Equivalents

Same scenarios can be run via Gremlin:

- **Pod failure**: Shutdown attack → Kubernetes → Select namespace/deployment.
- **Network**: Network attack → Packet loss or Latency; scope to target containers.
- **CPU**: Resource attack → CPU; set percentage and duration.

Use Gremlin API/CLI or UI to define and run; store runbooks in `experiments/gremlin/` if desired.
