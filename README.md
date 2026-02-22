# Chaos Engineering on EKS

Chaos experiments and load tests for Kubernetes (EKS): pod failure, network partition, latency injection, CPU throttling. Uses **Litmus Chaos**, **Gremlin** runbooks, and **k6** (with JMeter option) for resilience validation and MTTR improvement.

---

## Repo structure

```
├── experiments/           # Chaos experiment definitions
│   ├── pod-failure.yaml
│   ├── network-partition.yaml
│   ├── latency-injection.yaml
│   ├── cpu-throttling.yaml
│   ├── gremlin/           # Gremlin runbooks (pod shutdown, etc.)
│   └── README.md
├── load-tests/
│   ├── k6/                # k6 scripts (basic load, stress+spike)
│   └── jmeter/            # JMeter usage notes
├── results/
│   ├── resilience-report.md
│   └── mttr-improvements.md
├── scripts/
│   ├── run-chaos-tests.sh
│   ├── run-load-tests.sh
│   └── README.md
└── README.md
```

---

## Prerequisites

- **Kubernetes cluster** (EKS or other; use non-prod for chaos).
- **kubectl** configured.
- **Litmus Chaos** operator and experiments (see below).
- **k6** for load tests: [install](https://k6.io/docs/getting-started/installation/).

---

## Setup

### 1. Install Litmus Chaos (EKS/Kubernetes)

```bash
# Litmus operator (adjust version as needed)
kubectl create namespace litmus
kubectl apply -f https://litmuschaos.github.io/litmus/2.14.0/litmus-2.14.0.yaml

# Chaos experiments (pod-delete, network, stress)
kubectl apply -f https://hub.litmuschaos.io/api/chaos/master?file=faults/kubernetes/pod-delete/fault.yaml
kubectl apply -f https://hub.litmuschaos.io/api/chaos/master?file=faults/kubernetes/pod-network-loss/fault.yaml
kubectl apply -f https://hub.litmuschaos.io/api/chaos/master?file=faults/kubernetes/pod-network-latency/fault.yaml
kubectl apply -f https://hub.litmuschaos.io/api/chaos/master?file=faults/kubernetes/pod-cpu-stress/fault.yaml
```

Create chaos ServiceAccounts in the app namespace (see [Litmus RBAC](https://litmuschaos.github.io/litmus/experiments/categories/pods/pod-delete/)); minimal RBAC examples are in Litmus docs.

### 2. Target app

- Deploy a test app (e.g. `nginx` or your service) in a non-prod namespace.
- In `experiments/*.yaml`, set `spec.appinfo`: `appns`, `applabel`, `appkind` to match that deployment.

### 3. Gremlin (optional)

- Sign up at [Gremlin](https://www.gremlin.com/); install Gremlin in cluster or on hosts.
- Use runbooks in `experiments/gremlin/` for equivalent attacks (e.g. pod shutdown, network latency).

---

## Running experiments

**Litmus (in-cluster):**

```bash
# One experiment
kubectl apply -f experiments/pod-failure.yaml

# All experiments in sequence (non-prod only)
CHAOS_NAMESPACE=your-ns ./scripts/run-chaos-tests.sh
```

**Load tests (before/after chaos):**

```bash
# Baseline
BASE_URL=http://your-svc:80 ./scripts/run-load-tests.sh

# Or run k6 directly
k6 run load-tests/k6/basic-load.js
k6 run load-tests/k6/stress-and-spike.js
```

---

## What I demonstrated in this project

- **Design chaos experiments:** pod failure, network partition, latency, CPU stress.
- **Run controlled experiments in non-prod:** Litmus ChaosEngine CRDs; Gremlin runbooks.
- **Document resilience and MTTR:** see `results/resilience-report.md` and `results/mttr-improvements.md`.
- **Load testing:** k6 (and JMeter) for baseline vs chaos comparison.

---


