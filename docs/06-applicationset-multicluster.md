# 06 ApplicationSet 多集群交付

## 目标与生成逻辑

`applicationsets/order-platform.yaml` 使用 Cluster Generator。只有注册到 Argo CD 且带以下标签的集群会被选择：

```yaml
iwei.io/workload-cluster: "true"
```

模板把集群名同时用于 Application 名称和 Kustomize 路径：

```text
mw   -> order-web-mw   -> apps/order-web/overlays/mw
sida -> order-web-sida -> apps/order-web/overlays/sida
```

## UI 中检查什么

进入 `ApplicationSets -> order-platform`，查看生成参数和两个子 Application。回到 Applications，用标签 `iwei.io/cluster` 过滤，确认两个集群都由同一个模板管理。

成功标准是恰好生成两个 Application。若数量不对，检查 Cluster Secret 标签和 overlay 目录是否与 `{{name}}` 一致。新增业务集群时，必须同时完成集群注册、标签设置和对应配置目录，不能只创建 Cluster API `Cluster`。

