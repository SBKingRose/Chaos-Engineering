# Chaos engineering - convenience targets
# Requires: kubectl, k6 (for load), Litmus installed

.PHONY: chaos load install-litmus

CHAOS_NS ?= default
BASE_URL ?= http://localhost:8080

chaos:
	CHAOS_NAMESPACE=$(CHAOS_NS) ./scripts/run-chaos-tests.sh

load:
	BASE_URL=$(BASE_URL) ./scripts/run-load-tests.sh

install-litmus:
	kubectl create namespace litmus --dry-run=client -o yaml | kubectl apply -f -
	kubectl apply -f https://litmuschaos.github.io/litmus/2.14.0/litmus-2.14.0.yaml
