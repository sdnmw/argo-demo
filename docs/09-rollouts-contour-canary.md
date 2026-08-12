# 09 Argo Rollouts 与 Contour 真实流量灰度

## 资源关系

- Rollout 管理 Stable 和 Canary ReplicaSet。
- `order-rollout-stable`、`order-rollout-canary` 分别选择两个版本。
- Contour `HTTPProxy` 将入口流量按权重发送到两个 Service。
- Rollouts Contour Plugin 根据 `setWeight` 修改 `HTTPProxy`。

Argo CD 仍管理 `HTTPProxy` 的域名、路由和 Service 引用，但 Application 通过 `ignoreDifferences` 忽略两个动态 `weight` 字段，并启用 `RespectIgnoreDifferences`。否则 Self Heal 会把 Rollouts 写入的 80/20 恢复成 Git 中的 100/0，两套 Controller 会持续争夺同一字段。

安装入口：

```bash
./scripts/install-rollouts.sh
make rollout-demo
```

安装脚本默认将 Quay 镜像改写到 DaoCloud 代理，可通过 `QUAY_MIRROR` 替换为企业内部镜像仓库。

首次同步运行 `blue` 基线。创建分支，将 `rollouts/base/rollout.yaml` 中镜像从 `blue` 改为 `yellow`，提交并合并。Argo CD 同步新 Revision 后，Rollout 在第一步暂停：

```text
stable=80, canary=20
```

## UI 验证

1. Argo CD 中打开 `order-rollout-mw`、`order-rollout-sida`，查看 Rollout、两个 ReplicaSet、两个 Service 和 HTTPProxy。
2. 分别 port-forward 两个集群的 `argo-rollouts-dashboard`，查看 `Paused`、当前 Step 和 Stable/Canary 副本。
3. 在 HTTPProxy Manifest 中确认权重为 80/20。

验证真实请求：

```bash
./scripts/test-canary-traffic.sh
```

脚本请求 Demo 的 `/color` 接口。100 次请求的 blue/yellow 数量应接近 80/20，少量波动属于随机负载均衡结果。随后在 Dashboard 执行 Promote，进入 50/50，再到 100%；另一次升级可执行 Abort，确认流量恢复到 Stable。

若权重不变化，检查插件进程、`argo-rollouts-config`、Controller RBAC 和 HTTPProxy 名称。若权重正确但请求比例错误，检查 Contour 是否已接受 HTTPProxy、Host Header 和入口 IP/NodePort。
