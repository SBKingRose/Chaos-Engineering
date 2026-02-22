# Gremlin Runbook: Pod Shutdown (Kubernetes)

**Equivalent to:** Litmus `pod-delete`  
**Use case:** Validate MTTR and replica availability when a pod is terminated.

## Steps (Gremlin UI)

1. **Attack** → **State** → **Shutdown**
2. **Target**: Kubernetes → choose Cluster → Namespace → Deployment/Pod
3. **Duration**: 60–120 s
4. **Blast radius**: 1 container (single pod) for first run

## CLI/API (optional)

```bash
# Requires GREMLIN_TEAM_ID, GREMLIN_API_KEY
gremlin attack create --body '{
  "target": { "type": "Random", "containers": { "percent": 1 } },
  "command": { "type": "shutdown", "duration": 60 }
}'
```

## Success criteria

- Remaining replicas serve traffic without 5xx spike.
- New pod is Running within MTTR target (e.g. &lt; 60s).
- No data loss if stateful; leader re-election completes.
