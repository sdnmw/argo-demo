#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need_env MW_KUBECONFIG
echo "Changing live replicas from Git's value 2 to 5"
kubectl --kubeconfig "$MW_KUBECONFIG" -n iwei-order scale deployment/order-web --replicas=5
kubectl --kubeconfig "$MW_KUBECONFIG" -n iwei-order get deployment order-web -o custom-columns=NAME:.metadata.name,DESIRED:.spec.replicas,READY:.status.readyReplicas

