# 04 Drift、Self Heal 与 Prune

## 制造配置漂移

Git 中 `mw` 的副本数是 2。脚本绕过 Git，把 Live Deployment 改为 5：

```bash
make drift-demo
```

在 Argo CD UI 打开 `order-web-mw`，短时间内可以看到 `OutOfSync`。进入 `APP DIFF`，期望值为 2，Live 值为 5。由于 Application 开启 `selfHeal`，控制器会把副本数恢复为 2，`History and Rollback` 中可看到自动同步记录。

## 验证 Prune

`apps/order-web/base/configmap.yaml` 中的 `prune-demo-config` 仅用于演示。创建分支删除这个 ConfigMap，提交 Pull Request 并合并：

```bash
git checkout -b demo/prune
# 删除 prune-demo-config 这一段 YAML
git add apps/order-web/base/configmap.yaml
git commit -m "demo: remove obsolete config"
git push origin demo/prune
```

合并后，UI Diff 会把资源标记为需要删除；自动同步执行后，资源树不再包含该 ConfigMap。删除 Git 管理的资源才触发 Prune，Argo CD 不应删除未被该 Application 跟踪的对象。

## 常见问题

- 看不到 Drift：30 秒调谐周期可能已经完成自愈，可先在 UI 的 History 查看记录，再重新执行脚本并立即打开 Diff。
- 自愈反复发生：通常存在另一个 Controller 或人工脚本持续修改同一字段，应先确认字段所有权。
- Prune 未执行：检查 `syncPolicy.automated.prune` 和资源是否仍被其他清单渲染。

