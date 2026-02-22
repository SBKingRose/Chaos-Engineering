# k6 Load Tests

Used for baseline (pre-chaos) and post-chaos comparison. Run during or after chaos experiments to measure impact on latency and error rate.

## Install k6

- **Windows (scoop):** `scoop install k6`
- **Linux/macOS:** https://k6.io/docs/getting-started/installation/

## Run

```bash
# Default (localhost:8080)
k6 run load-tests/k6/basic-load.js

# Against target URL
BASE_URL=https://your-app.example.com k6 run load-tests/k6/basic-load.js

# Stress + spike
k6 run load-tests/k6/stress-and-spike.js
```

- Run baseline before chaos; run again during/after chaos.
- Compare `http_req_duration` (p95/p99) and `http_req_failed` in results or CI reports.
