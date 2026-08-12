#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need kubectl
need curl
need git
need jq
need_env MGMT_KUBECONFIG
need_env MW_KUBECONFIG
need_env SIDA_KUBECONFIG

for pair in "mgmt:$MGMT_KUBECONFIG" "mw:$MW_KUBECONFIG" "sida:$SIDA_KUBECONFIG"; do
  name=${pair%%:*}; kubeconfig=${pair#*:}
  [[ -r "$kubeconfig" ]] || die "$name kubeconfig is not readable: $kubeconfig"
  context=$(kubectl --kubeconfig "$kubeconfig" config current-context)
  version=$(kubectl --kubeconfig "$kubeconfig" version -o json | jq -r '.serverVersion.gitVersion')
  echo "$name context=$context server=$version"
done

clusters=$(kubectl --kubeconfig "$MGMT_KUBECONFIG" get clusters.cluster.x-k8s.io -A -o json)
for name in mw sida; do
  jq -e --arg name "$name" '.items[] | select(.metadata.name == $name)' <<<"$clusters" >/dev/null \
    || die "Cluster API object not found: $name"
done
kubectl --kubeconfig "$MGMT_KUBECONFIG" get clusters.cluster.x-k8s.io -A | awk 'NR == 1 || $2 == "mw" || $2 == "sida"'
echo "preflight passed"
