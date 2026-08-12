#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need_env MGMT_KUBECONFIG
need_env MW_KUBECONFIG
need_env SIDA_KUBECONFIG

echo "This removes every resource created by the lab. It is intentionally not run automatically."
kubectl --kubeconfig "$MGMT_KUBECONFIG" delete applicationset order-platform -n argocd --ignore-not-found
kubectl --kubeconfig "$MGMT_KUBECONFIG" delete application iwei-platform-root order-worker-sida -n argocd --ignore-not-found
for kubeconfig in "$MW_KUBECONFIG" "$SIDA_KUBECONFIG"; do
  kubectl --kubeconfig "$kubeconfig" delete namespace iwei-order iwei-platform-system argo-rollouts --ignore-not-found
  kubectl --kubeconfig "$kubeconfig" delete clusterrolebinding argocd-manager-role-binding --ignore-not-found
  kubectl --kubeconfig "$kubeconfig" delete serviceaccount,secret -n kube-system argocd-manager argocd-manager-token --ignore-not-found
done
kubectl --kubeconfig "$MGMT_KUBECONFIG" delete namespace argocd --ignore-not-found

