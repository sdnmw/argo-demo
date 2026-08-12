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

