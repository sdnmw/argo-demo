#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need_env MGMT_KUBECONFIG
kubectl --kubeconfig "$MGMT_KUBECONFIG" apply -f applications/order-rollout-mw.yaml
echo "The blue baseline is now Git-managed. Change the image tag from blue to yellow in a branch and merge it to start the canary."

