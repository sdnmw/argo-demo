#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need kubectl
need curl
need_env MW_KUBECONFIG
need_env SIDA_KUBECONFIG

ROLLOUTS_VERSION=${ROLLOUTS_VERSION:-v1.9.1}
install=$(mktemp)
dashboard=$(mktemp)
trap 'rm -f "$install" "$dashboard"' EXIT
curl -fsSL "https://github.com/argoproj/argo-rollouts/releases/download/${ROLLOUTS_VERSION}/install.yaml" > "$install"
curl -fsSL "https://github.com/argoproj/argo-rollouts/releases/download/${ROLLOUTS_VERSION}/dashboard-install.yaml" > "$dashboard"
QUAY_MIRROR=${QUAY_MIRROR:-quay.m.daocloud.io}
sed -i.bak -e "s#quay.io/#${QUAY_MIRROR}/#g" "$install" "$dashboard"

for pair in "mw:$MW_KUBECONFIG" "sida:$SIDA_KUBECONFIG"; do
  name=${pair%%:*}; kubeconfig=${pair#*:}
  kubectl --kubeconfig "$kubeconfig" create namespace argo-rollouts --dry-run=client -o yaml | kubectl --kubeconfig "$kubeconfig" apply -f -
  kubectl --kubeconfig "$kubeconfig" -n argo-rollouts apply -f "$install"
  kubectl --kubeconfig "$kubeconfig" -n argo-rollouts apply -f "$dashboard"
  kubectl --kubeconfig "$kubeconfig" apply -f bootstrap/argo-rollouts/contour-plugin-rbac.yaml
  kubectl --kubeconfig "$kubeconfig" apply -f bootstrap/argo-rollouts/plugin-config.yaml
  kubectl --kubeconfig "$kubeconfig" -n argo-rollouts patch deployment argo-rollouts --patch-file bootstrap/argo-rollouts/plugin-deployment-patch.yaml
  wait_deployment "$kubeconfig" argo-rollouts argo-rollouts 420s
  wait_deployment "$kubeconfig" argo-rollouts argo-rollouts-dashboard 420s
  echo "$name Argo Rollouts installed"
done
