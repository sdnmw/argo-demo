# 02 注册 mw 与 sida

## 目标

为每个业务集群创建 `argocd-manager` ServiceAccount，将 API Server、CA 和短期生成的 Token 写成管理集群中的 Argo CD Cluster Secret。

```bash
make register-clusters
```

涉及文件：

- `bootstrap/cluster-registration/argocd-manager.yaml`
- `scripts/register-clusters.sh`

预期回显包含：

```text
registered mw server=https://... environment=production region=dc-mw
registered sida server=https://... environment=production region=dc-sida
```

## UI 中检查什么

进入 `Settings -> Clusters`，应看到 `mw`、`sida`，连接状态为 `Successful`。点开集群可以看到 Server、Kubernetes Version 和 Connection State，但不应展示 Token。

## 权限说明

实验使用 `cluster-admin`，是为了让同一项目创建 Namespace、ResourceQuota、Rollout 等资源。生产应按 AppProject 允许的目标 Namespace 和资源类型创建最小权限 ClusterRole。

若状态为 `Unknown`，依次检查业务集群 API 地址是否能从管理集群访问、CA 是否正确、ServiceAccount Token 是否签发。

