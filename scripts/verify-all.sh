#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need_env MGMT_KUBECONFIG
need_env MW_KUBECONFIG
need_env SIDA_KUBECONFIG

kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd get applications,applicationsets
generated=$(kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd get applications \
  -l iwei.io/cluster -o name | wc -l | tr -d ' ')
[[ "$generated" == "2" ]] || die "ApplicationSet should generate 2 applications, got $generated"
for pair in "mw:$MW_KUBECONFIG" "sida:$SIDA_KUBECONFIG"; do
  name=${pair%%:*}; kubeconfig=${pair#*:}
  kubectl --kubeconfig "$kubeconfig" -n iwei-order get deploy,svc,configmap
  kubectl --kubeconfig "$kubeconfig" -n iwei-platform-system get resourcequota,configmap
  if kubectl --kubeconfig "$kubeconfig" -n iwei-rollout get rollout order-rollout >/dev/null 2>&1; then
    kubectl --kubeconfig "$kubeconfig" -n iwei-rollout get rollout,httpproxy
  fi
  echo "$name verification passed"
done
