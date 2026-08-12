# 11 清理实验

清理会删除：管理集群中的 Argo CD，以及两个业务集群中的订单应用、平台基线、Argo Rollouts 和 `argocd-manager` 权限。

```bash
make cleanup
```

脚本不会删除业务集群现有的 Contour、CSI、监控系统或 Cluster API 对象。执行前应确认这些 Namespace 没有混入非实验资源：

- `argocd`
- `argo-rollouts`
- `iwei-order`
- `iwei-rollout`
- `iwei-platform-system`

本文实验为方便继续学习默认保留，`cleanup.sh` 只作为显式回收入口。

