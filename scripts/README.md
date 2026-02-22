# Scripts

- **run-chaos-tests.sh** — Apply Litmus ChaosEngine manifests in order (pod-failure → network-partition → latency → cpu). Set `CHAOS_NAMESPACE` if not `default`. Requires `kubectl` and Litmus installed.
- **run-load-tests.sh** — Run k6 basic + stress/spike tests. Set `BASE_URL` to your app endpoint. Requires [k6](https://k6.io) installed.
