#!/usr/bin/env bash
# Run chaos experiments (Litmus) in sequence. Use in non-prod only.
set -euo pipefail

NAMESPACE="${CHAOS_NAMESPACE:-default}"
EXPERIMENTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../experiments" && pwd)"

echo "[chaos] Applying experiments from $EXPERIMENTS_DIR (namespace=$NAMESPACE)"

for f in pod-failure network-partition latency-injection cpu-throttling; do
  fpath="$EXPERIMENTS_DIR/${f}.yaml"
  if [[ ! -f "$fpath" ]]; then
    echo "[chaos] Skip (not found): $fpath"
    continue
  fi
  echo "[chaos] Applying $f ..."
  sed "s/namespace: default/namespace: $NAMESPACE/g" "$fpath" | kubectl apply -f - || true
  echo "[chaos] Waiting 90s before next experiment ..."
  sleep 90
done

echo "[chaos] Check ChaosEngine/ChaosResult: kubectl get chaosengine,chaosresult -n $NAMESPACE"
