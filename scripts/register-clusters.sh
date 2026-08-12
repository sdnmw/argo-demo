#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
need kubectl
need jq
need_env MGMT_KUBECONFIG
need_env MW_KUBECONFIG
need_env SIDA_KUBECONFIG

register_cluster() {
  local name=$1 kubeconfig=$2 environment=$3 region=$4
  kubectl --kubeconfig "$kubeconfig" apply -f bootstrap/cluster-registration/argocd-manager.yaml >/dev/null
  for _ in {1..30}; do
    token=$(kubectl --kubeconfig "$kubeconfig" -n kube-system get secret argocd-manager-token -o jsonpath='{.data.token}' 2>/dev/null | base64 -d || true)
    [[ -n "$token" ]] && break
    sleep 2
  done
  [[ -n "${token:-}" ]] || die "service account token was not issued for $name"
  server=$(kubectl --kubeconfig "$kubeconfig" config view --raw --minify -o jsonpath='{.clusters[0].cluster.server}')
  ca=$(kubectl --kubeconfig "$kubeconfig" config view --raw --minify -o jsonpath='{.clusters[0].cluster.certificate-authority-data}')
  config=$(jq -nc --arg token "$token" --arg ca "$ca" '{bearerToken:$token,tlsClientConfig:{insecure:false,caData:$ca}}')
  kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd create secret generic "cluster-$name" \
    --from-literal=name="$name" --from-literal=server="$server" --from-literal=config="$config" \
    --dry-run=client -o yaml | kubectl --kubeconfig "$MGMT_KUBECONFIG" apply -f - >/dev/null
  kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd label secret "cluster-$name" --overwrite \
    argocd.argoproj.io/secret-type=cluster iwei.io/workload-cluster=true \
    iwei.io/cluster-name="$name" iwei.io/environment="$environment" iwei.io/region="$region" >/dev/null
  echo "registered $name server=$server environment=$environment region=$region"
}

register_cluster mw "$MW_KUBECONFIG" production dc-mw
register_cluster sida "$SIDA_KUBECONFIG" production dc-sida
kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd get secrets -l argocd.argoproj.io/secret-type=cluster -L iwei.io/cluster-name,iwei.io/region

