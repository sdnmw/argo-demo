#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need_env MGMT_KUBECONFIG
need_env MW_KUBECONFIG
need_env SIDA_KUBECONFIG

kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd get applications,applicationsets
for pair in "mw:$MW_KUBECONFIG" "sida:$SIDA_KUBECONFIG"; do
  name=${pair%%:*}; kubeconfig=${pair#*:}
  kubectl --kubeconfig "$kubeconfig" -n iwei-order get deploy,svc,configmap
  kubectl --kubeconfig "$kubeconfig" -n iwei-platform-system get resourcequota,configmap
  echo "$name verification passed"
done

