# 00 环境与前置条件

## 实验目标

在一个管理集群部署 Argo CD，统一向 `mw`、`sida` 两个业务集群交付应用。业务集群由 Cluster API 创建，但 Argo CD 仍需单独注册访问凭据。

## 版本与工具

- Kubernetes: v1.27.x
- Argo CD: v3.4.2；若与旧 Kubernetes 明确不兼容，使用最新 v2.13.x
- Argo Rollouts: v1.9.1
- Contour: 两个业务集群已经安装并支持 `HTTPProxy`
- 本地工具: `kubectl`、`curl`、`git`、`jq`。建议 kubectl 与 Server Version 的 minor 版本偏差不超过 1。

设置环境变量：

```bash
export MGMT_KUBECONFIG=/path/to/sks-mgmt-kubeconfig
export MW_KUBECONFIG=/path/to/mw-kubeconfig
export SIDA_KUBECONFIG=/path/to/sida-kubeconfig
export GITHUB_REPOSITORY=sdnmw/argo-demo
```

执行：

```bash
make preflight
```

预期看到三个 context 和 Server Version，并能在管理集群查询到 `mw`、`sida` 两个 Cluster API `Cluster`。

## 成功标准与排查

- 三个 API Server 均可访问。
- `kubectl auth can-i '*' '*'` 应返回 `yes`，实验安装需要集群管理员权限。
- 如果 Cluster API 中没有目标集群，只影响管理关系展示；只要 kubeconfig 可用，Argo CD 仍可注册目标集群。

本章不创建资源，无需清理。
