# 01 在管理集群安装 Argo CD

## 目标与资源关系

Argo CD 只安装在管理集群。`argocd-repo-server` 拉取并渲染 Git，`argocd-application-controller` 比较目标集群状态，`argocd-server` 提供 API 和 Web UI。

```bash
make install
```

默认将 Quay、GHCR 和 Redis 官方镜像改写到 DaoCloud 代理。企业内网可以在执行前设置 `QUAY_MIRROR`、`GHCR_MIRROR`、`DOCKER_MIRROR` 指向内部镜像仓库；网络可直连时可将它们设回官方域名。

脚本执行 `scripts/install-argocd.sh` 和 `scripts/install-rollouts.sh`。若只安装 Argo CD：

```bash
./scripts/install-argocd.sh
```

预期所有 Argo CD Pod 为 `Running`，Deployment 为 Available。打开 UI：

```bash
kubectl --kubeconfig "$MGMT_KUBECONFIG" -n argocd port-forward svc/argocd-server 8080:443
```

浏览器访问 `https://127.0.0.1:8080`。初始管理员密码来自 `argocd-initial-admin-secret`，只在本地查看，不写入 Git 或截图。

## UI 中检查什么

登录后进入 `Settings -> Clusters`，此时只有管理集群本身。进入 `Applications`，列表为空。

## 常见问题

- `server-side apply` 报 API 兼容错误：设置经过验证的 v2.13.x，再执行 `ARGOCD_VERSION=v2.13.x ./scripts/install-argocd.sh`。
- 镜像拉取失败：先检查节点到 Quay/GitHub Container Registry 的访问或配置企业镜像代理。
- UI 证书告警：实验使用 Argo CD 自签名证书；生产应通过企业 Ingress/Gateway 配置可信证书。

清理会删除整个 `argocd` Namespace，见 `docs/11-cleanup.md`。
