SHELL := /bin/bash

.PHONY: preflight install register-clusters bootstrap verify drift-demo rollout-demo verify-all cleanup

preflight:
	./scripts/preflight.sh

install:
	./scripts/install-argocd.sh
	./scripts/install-rollouts.sh

register-clusters:
	./scripts/register-clusters.sh

bootstrap:
	kubectl --kubeconfig "$${MGMT_KUBECONFIG}" apply -f applications/project.yaml
	kubectl --kubeconfig "$${MGMT_KUBECONFIG}" apply -f applicationsets/order-platform.yaml
	kubectl --kubeconfig "$${MGMT_KUBECONFIG}" apply -f app-of-apps/root-application.yaml
	kubectl --kubeconfig "$${MGMT_KUBECONFIG}" apply -f applications/order-worker-sida.yaml

verify:
	./scripts/verify-all.sh

drift-demo:
	./scripts/create-drift.sh
	./scripts/verify-self-heal.sh

rollout-demo:
	./scripts/start-rollout-demo.sh

verify-all:
	./scripts/verify-all.sh
	./scripts/test-canary-traffic.sh

cleanup:
	./scripts/cleanup.sh

