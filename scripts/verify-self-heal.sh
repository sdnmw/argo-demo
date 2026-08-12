#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need_env MW_KUBECONFIG
for _ in {1..30}; do
  replicas=$(kubectl --kubeconfig "$MW_KUBECONFIG" -n iwei-order get deployment order-web -o jsonpath='{.spec.replicas}')
  [[ "$replicas" == "2" ]] && break
  sleep 3
done
[[ "$replicas" == "2" ]] || die "self heal did not restore replicas to 2"
kubectl --kubeconfig "$MW_KUBECONFIG" -n iwei-order get deployment order-web -o custom-columns=NAME:.metadata.name,DESIRED:.spec.replicas,READY:.status.readyReplicas
echo "self heal restored the Git value"

