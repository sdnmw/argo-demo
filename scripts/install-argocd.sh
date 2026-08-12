#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need kubectl
need curl
need_env MGMT_KUBECONFIG

ARGOCD_VERSION=${ARGOCD_VERSION:-v3.4.2}
manifest="https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
curl -fsSL "$manifest" > "$tmp"

kubectl --kubeconfig "$MGMT_KUBECONFIG" create namespace argocd --dry-run=client -o yaml | kubectl --kubeconfig "$MGMT_KUBECONFIG" apply -f -
kubectl --kubeconfig "$MGMT_KUBECONFIG" apply --server-side --force-conflicts -n argocd -f "$tmp"
kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd patch configmap argocd-cm --type merge -p '{"data":{"timeout.reconciliation":"30s","resource.customizations.health.argoproj.io_Rollout":"hs = {}; if obj.status ~= nil and obj.status.phase ~= nil then hs.status = obj.status.phase == 'Healthy' and 'Healthy' or 'Progressing'; hs.message = obj.status.message or obj.status.phase; else hs.status = 'Progressing'; hs.message = 'Waiting for Rollout status'; end; return hs"}}'

for deployment in argocd-server argocd-repo-server argocd-applicationset-controller; do
  wait_deployment "$MGMT_KUBECONFIG" argocd "$deployment" 420s
done
kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd get pods
echo "Argo CD ${ARGOCD_VERSION} installed"
echo "UI: kubectl --kubeconfig \"$MGMT_KUBECONFIG\" -n argocd port-forward svc/argocd-server 8080:443"

