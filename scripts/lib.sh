#!/usr/bin/env bash
set -euo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null || die "missing command: $1"; }
need_env() { [[ -n "${!1:-}" ]] || die "missing environment variable: $1"; }

wait_deployment() {
  local kubeconfig=$1 namespace=$2 deployment=$3 timeout=${4:-300s}
  kubectl --kubeconfig "$kubeconfig" -n "$namespace" rollout status "deployment/$deployment" --timeout "$timeout"
}

