# 10 从空环境完整复现

## 1. 克隆并配置

```bash
git clone https://github.com/sdnmw/argo-demo.git
cd argo-demo
export MGMT_KUBECONFIG=/path/to/sks-mgmt-kubeconfig
export MW_KUBECONFIG=/path/to/mw-kubeconfig
export SIDA_KUBECONFIG=/path/to/sida-kubeconfig
export GITHUB_REPOSITORY=sdnmw/argo-demo
```

## 2. 检查并安装

```bash
make preflight
make install
make register-clusters
```

## 3. 创建 GitOps 应用

```bash
make bootstrap
make verify
```

UI 应出现订单 Web 双集群 Application、Helm Worker、App of Apps Root 及两个平台基线 Child。

## 4. 验证 Drift 与 Self Heal

```bash
make drift-demo
```

立即在 `order-web-mw -> DIFF` 查看副本数差异，再到 History 查看自动修复记录。

## 5. 验证灰度发布

```bash
make rollout-demo
```

先确认 blue 基线 Healthy，再通过分支和 PR 把镜像改成 yellow。Rollout 暂停于 20% 后执行：

```bash
make verify-all
```

## 6. 全部成功标准

- `mw`、`sida` 在 Argo CD 中连接成功。
- ApplicationSet 生成两个订单 Web Application。
- 所有 Application 为 Synced/Healthy。
- Drift 被 Self Heal，删除 Git 资源后执行 Prune。
- Helm 参数和 Kustomize overlay 与实际资源一致。
- 两个集群的 Canary 均能暂停、晋级和 Abort。
- 真实请求比例接近 HTTPProxy 权重。

清理命令已提供，但实验验收不会自动执行。

## 7. 本次验证记录

本仓库在三个 Kubernetes **v1.27.16** 集群完成验证：Argo CD v3.4.2 部署于 `sks-mgmt`，`mw`、`sida` 作为远端业务集群。最终状态如下：

```text
registered clusters: in-cluster, mw, sida
ApplicationSet generated Applications: 2
order-web-mw: Synced/Healthy, replicas=2
order-web-sida: Synced/Healthy, replicas=3
order-worker-sida: Synced/Healthy, replicas=2
order-rollout-mw: Synced/Healthy
order-rollout-sida: Synced/Healthy
```

实验还真实执行了三类变更：

- 把 `mw` 的 Deployment 手工扩到 5 副本，Argo CD Diff 显示 Live=5、Git=2；恢复 Self Heal 后回到 2。
- 通过 PR 删除 `prune-demo-config`，两个集群中的 ConfigMap 均被自动 Prune。
- Rollout 按 20% -> 50% -> 100% 晋级；另一个 Green Revision 在 20% 暂停时执行 Abort，流量回到 Yellow Stable。

复现时不要跳过 `ignoreDifferences`。Rollouts 会动态写入 HTTPProxy 权重，而 Argo CD Self Heal 管理 Git 期望；如果两边同时声明拥有 `weight` 字段，灰度控制会被持续覆盖。
