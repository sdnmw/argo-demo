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

本次双集群实测结果：

```text
20% 阶段：mw 82 blue / 18 yellow，sida 82 blue / 18 yellow
50% 阶段：mw 32 blue / 68 yellow
Promote 后：mw、sida 均为 Healthy，Current Step=5
Abort 后：Green Canary 为 Degraded/Aborted，HTTPProxy 回到 Stable=100
```

请求数只有 100 次，因此 **32:68 不表示 50% 配置失效**，它只能证明新旧版本都在接收流量。判断控制面是否正确，应同时检查 Rollout 的 Actual Weight 与 HTTPProxy 的权重；要判断统计分布，应扩大请求量并控制连接复用。

Abort 不会修改 Git。若 Git 仍声明失败的 Green 版本，Argo CD 仍会把它视为期望状态。本实验通过后续 PR 将 Git 恢复为已验证的 Yellow，再重建 Rollout 结束 Abort 状态。生产中也应把回退写回 Git，避免“集群已回退、仓库仍向前”的分裂状态。

若权重不变化，检查插件进程、`argo-rollouts-config`、Controller RBAC 和 HTTPProxy 名称。若权重正确但请求比例错误，检查 Contour 是否已接受 HTTPProxy、Host Header 和入口 IP/NodePort。

受限网络中，镜像代理也可能出现超时。可先在一台可拉取的节点导出镜像，再通过运维批准的离线链路导入目标节点的 containerd；这只是实验环境兜底，正式环境应把 Argo CD、Rollouts、Contour Plugin 和业务镜像同步到企业 Registry。
