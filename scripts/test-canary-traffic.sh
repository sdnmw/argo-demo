#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need_env MW_KUBECONFIG
need_env SIDA_KUBECONFIG

test_cluster() {
  local name=$1 kubeconfig=$2 host=$3 url=$4 requests=$5
  proxy=$(kubectl --kubeconfig "$kubeconfig" -n iwei-rollout get httpproxy order-rollout -o jsonpath='{range .spec.routes[0].services[*]}{.name}={.weight}{" "}{end}')
  echo "$name HTTPProxy: $proxy"
  result=$(
    for _ in $(seq 1 "$requests"); do
      color=$(curl -fsS --max-time 5 -H "Host: $host" "${url%/}/color" 2>/dev/null | tr -d '"' || true)
      if [[ "$color" =~ ^(blue|yellow|green|orange|purple)$ ]]; then
        echo "$color"
      else
        echo error
      fi
    done | sort | uniq -c
  )
  echo "$name $requests requests:"
  echo "$result"
}

MW_NODE_IP=${MW_NODE_IP:-192.168.118.202}
MW_ENVOY_NODEPORT=${MW_ENVOY_NODEPORT:-32510}
SIDA_ENVOY_IP=${SIDA_ENVOY_IP:-192.168.112.135}
REQUESTS=${1:-${REQUESTS:-100}}
test_cluster mw "$MW_KUBECONFIG" order-mw.iwei.local "http://${MW_NODE_IP}:${MW_ENVOY_NODEPORT}/" "$REQUESTS"
test_cluster sida "$SIDA_KUBECONFIG" order-sida.iwei.local "http://${SIDA_ENVOY_IP}/" "$REQUESTS"
