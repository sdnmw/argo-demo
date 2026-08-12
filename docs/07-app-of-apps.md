# 07 App of Apps 引导平台基线

## 目标

Root Application 读取 `app-of-apps/children`，生成两个 Child Application；Child Application 分别在 `mw`、`sida` 创建 `iwei-platform-system`、ResourceQuota 和团队归属 ConfigMap。

```bash
kubectl --kubeconfig "$MGMT_KUBECONFIG" apply -f app-of-apps/root-application.yaml
```

## UI 中检查什么

打开 `iwei-platform-root`，资源树先显示两个 Application。继续打开 `mw-platform-baseline` 或 `sida-platform-baseline`，可以看到 ResourceQuota 和 ConfigMap。

App of Apps 适合管理集群的引导安装和具有明确父子关系的平台组件；它的 Root Application 往往拥有较大权限。单纯按集群批量生成同类应用时，优先使用 ApplicationSet。

如果 Root 为 Healthy 但 Child 失败，应进入 Child Application 查看目标集群、Namespace 或资源权限，Root 健康不代表所有业务工作负载都已健康。

