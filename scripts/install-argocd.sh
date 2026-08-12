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

# These mirrors can be overridden for an internal registry, or set to the
# original registries in an unrestricted network.
QUAY_MIRROR=${QUAY_MIRROR:-quay.m.daocloud.io}
GHCR_MIRROR=${GHCR_MIRROR:-ghcr.m.daocloud.io}
DOCKER_MIRROR=${DOCKER_MIRROR:-docker.m.daocloud.io}
sed -i.bak \
  -e "s#quay.io/#${QUAY_MIRROR}/#g" \
  -e "s#ghcr.io/#${GHCR_MIRROR}/#g" \
  -e "s#public.ecr.aws/docker/library/#${DOCKER_MIRROR}/library/#g" \
  "$tmp"

kubectl --kubeconfig "$MGMT_KUBECONFIG" create namespace argocd --dry-run=client -o yaml | kubectl --kubeconfig "$MGMT_KUBECONFIG" apply -f -
kubectl --kubeconfig "$MGMT_KUBECONFIG" apply --server-side --force-conflicts -n argocd -f "$tmp"
kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd patch configmap argocd-cm \
  --type merge -p '{"data":{"timeout.reconciliation":"30s"}}'

for deployment in argocd-server argocd-repo-server argocd-applicationset-controller; do
  wait_deployment "$MGMT_KUBECONFIG" argocd "$deployment" 420s
done
kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd rollout status \
  statefulset/argocd-application-controller --timeout=420s
kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd get pods
echo "Argo CD ${ARGOCD_VERSION} installed"
echo "UI: kubectl --kubeconfig \"$MGMT_KUBECONFIG\" -n argocd port-forward svc/argocd-server 8080:443"
