# Argo CD multi-cluster GitOps lab

This repository contains the complete manifests and procedures used by the
`云原生 IWEI` Argo CD article. A management cluster runs Argo CD and delivers
the same order application to the `mw` and `sida` workload clusters.

Start with [docs/10-complete-reproduction.md](docs/10-complete-reproduction.md).

## Quick start

```bash
export MGMT_KUBECONFIG=/path/to/sks-mgmt-kubeconfig
export MW_KUBECONFIG=/path/to/mw-kubeconfig
export SIDA_KUBECONFIG=/path/to/sida-kubeconfig
export GITHUB_REPOSITORY=sdnmw/argo-demo

make preflight
make install
make register-clusters
make bootstrap
make verify
```

Credentials, kubeconfigs, generated cluster Secrets, and Argo CD passwords are
never stored in this repository.

