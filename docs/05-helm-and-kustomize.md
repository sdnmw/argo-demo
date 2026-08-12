# 05 Helm 与 Kustomize

## Kustomize 管理环境差异

`apps/order-web/base` 保存共同的 Deployment、Service 和页面；`overlays/mw`、`overlays/sida` 只覆盖环境名称与副本数。ApplicationSet 根据集群名称选择对应目录。

在 UI 点开 `order-web-mw` 和 `order-web-sida` 的 Deployment，比较 `DESIRED MANIFEST`，可以看到差异来自 Git overlay，而不是集群上的手工参数。

## Helm 管理应用参数

创建订单 Worker：

```bash
kubectl --kubeconfig "$MGMT_KUBECONFIG" apply -f applications/order-worker-sida.yaml
```

Application 指向 `apps/order-worker-chart`，并覆盖：

```yaml
helm:
  parameters:
    - name: replicaCount
      value: "2"
    - name: environment
      value: sida
```

在 UI 的 Application Details 中查看 `PARAMETERS`，应看到这两个参数；资源树显示 2 个 Worker Pod。Helm 负责模板参数化，Argo CD 负责持续比较 Helm 渲染结果与集群实际状态。

若 Helm 渲染失败，先在 UI 查看 `ComparisonError`，再核对 Chart 路径、模板缩进和 values 类型。

