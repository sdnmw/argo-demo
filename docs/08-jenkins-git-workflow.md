# 08 Jenkins 与 GitOps 的分工

`jenkins/Jenkinsfile` 展示 CI 的边界：测试代码、构建并推送镜像、创建发布分支、修改 Git 中的镜像版本。流水线在推送 Git 后结束，不执行 `kubectl apply`。

推荐流程：

```text
代码提交 -> Jenkins 测试/构建 -> 镜像仓库
         -> 修改 GitOps 分支 -> Pull Request -> 合并 main
         -> Argo CD 同步目标集群
```

复现时可不用部署 Jenkins，手工创建分支完成同样的 Git 变更。GitHub PR 页面提供审阅、合并和审计记录；Argo CD UI 的 Revision 应与合并后的 Commit SHA 一致。

生产建议对 Git 分支启用保护规则，让 CI 账号只能创建发布分支或 Pull Request，不能绕过审核直接修改 `main`。

