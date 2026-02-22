# Apache JMeter Load Tests

Alternative to k6. Use JMeter GUI or CLI for baseline and chaos comparison.

## Setup

- Install [Apache JMeter](https://jmeter.apache.org/download_jmeter.cgi)
- Add `bin/` to PATH or run `jmeter` / `jmeter.sh` from install dir

## Test plan (create manually or use template)

1. **Thread Group**: 50 users, ramp-up 60s, loop 10
2. **HTTP Request**: GET your app health or main endpoint
3. **Listeners**: View Results Tree, Summary Report, Response Time Graph

## CLI (headless)

```bash
jmeter -n -t your-test-plan.jmx -l results.jtl -e -o report/
```

Save `results.jtl` and `report/` under `results/load/` for before/after chaos comparison.

