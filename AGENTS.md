# World-Weaver 工程约定

- `docs/IMPLEMENTATION_STATUS.md` 是当前完成度与下一实现顺序的事实来源；每完成一个里程碑都要同步更新。
- `docs/无主题_AI_文游推演框架_v1_详细实施计划.md` 是产品与技术边界的长期计划。
- 所有世界状态变化必须通过事务提交，并留下可回放、可审计的正式事件；不要绕过 `AppDatabase` 直接修改物化状态。
- 模型凭据、私有请求头和本机服务配置不得写入导出包、日志、测试夹具或 Git。
- 每次工程改动至少运行 `flutter analyze` 和 `flutter test`；涉及原生打包时再运行对应平台的 release 构建。
- 不提交 `.dart_tool/`、`build/`、本地工具链、密钥文件或生成的安装包。
- 本机工程、Flutter SDK、Pub 缓存和测试临时目录均已迁至 `E:\CodexData\world-weaver\`。运行 Flutter 时使用该目录下的工具链，并把 `PUB_CACHE`、`TEMP`、`TMP` 指向 E 盘；不要在 C 盘重复下载工具链或生成大体积缓存。
