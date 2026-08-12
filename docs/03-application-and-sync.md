# 03 Application 与第一次同步

## 目标

先创建 AppProject，再由 ApplicationSet 为两个业务集群各生成一个订单 Web Application。

```bash
kubectl --kubeconfig "$MGMT_KUBECONFIG" apply -f applications/project.yaml
kubectl --kubeconfig "$MGMT_KUBECONFIG" apply -f applicationsets/order-platform.yaml
```

主要配置：

- `applications/project.yaml` 限定 Git 仓库和目标集群。
- `applicationsets/order-platform.yaml` 选择带 `iwei.io/workload-cluster=true` 标签的 Cluster Secret。
- `apps/order-web/overlays/mw` 与 `sida` 保存环境差异。

本实验网络无法从集群直接连接 GitHub，因此 Argo CD 使用 `ghproxy.net/https://github.com/...` 作为只读加速地址。代码、分支和 Pull Request 仍只写入 GitHub；网络可直连的环境可把所有 `repoURL` 改回 GitHub 原地址。选择代理前必须比较其 `git ls-remote HEAD` 与 GitHub Commit SHA，避免缓存旧版本。

## UI 操作

进入 `Applications`，应看到 `order-web-mw` 和 `order-web-sida`。打开任意一个 Application：

1. 顶部显示 Git Revision、`Synced` 和 `Healthy`。
2. 资源树包含 Namespace、ConfigMap、Deployment、ReplicaSet、Pod 和 Service。
3. 点开 ConfigMap 的 `MANIFEST` 可看到对应环境名称。
4. `sida` Deployment 为 3 副本，`mw` 为 2 副本。

预期命令结果：

```bash
kubectl --kubeconfig "$MW_KUBECONFIG" -n iwei-order get deploy order-web
kubectl --kubeconfig "$SIDA_KUBECONFIG" -n iwei-order get deploy order-web
```

两边均 Ready，副本数分别为 2 和 3。若 Application 为 `OutOfSync`，在 UI 中点击 `APP DIFF`，先看渲染失败还是 Live 状态不同，不要直接反复 Sync。
