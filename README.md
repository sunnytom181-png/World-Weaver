# 世界织机（World Weaver）

一个本地优先、无固定题材的多 AI 世界创作与文字推演应用。项目使用 Flutter，一套代码面向 iOS、Android、macOS 和 Windows。

## 当前可用能力

- 创建空白世界、Markdown 世界文档、自定义实体类型、实体和关系
- AI 可按“世界背景、政权势力、角色人物、综合规划”生成逐项审核草案
- 卡片、列表与可平移缩放关系图，以及可审计的关系增删改
- 支持多条件、公式、随机与关系属性效果的安全规则工作室和只读模拟预览
- 配置实体席位、主持权限、创作者/沉浸视角
- OpenAI、Anthropic、Gemini、Ollama 与 OpenAI 兼容协议适配
- 系统安全存储中的模型凭据与自定义请求头
- 经用户显式授权、最多尝试一次的席位备用模型
- 可维护的精确模型价格表，以及按步骤、Token、费用和并发上限保护的有限自动运行
- 行动提案、人工裁定、安全规则执行和原子事件提交
- 按主动性排序的人物行动队列
- 宏观回合提交前的冲突、反制、资源与规则裁定面板
- 可检索、可回放、可迁移的公开阶段摘要，以及进入席位上下文的长期记忆
- 宏观回合推进、人物场景锚定且不重复推进的逻辑世界时间
- 真实状态、公开叙事、席位认知三层信息边界
- 不可变事件历史、嵌套分支、分支状态回放与双分支可视化比较
- 可审计、可搜索、可随存档迁移的资源附件
- Argon2id + AES-256-GCM 加密的 `.worldsim` 导入导出
- 空世界三步引导、键盘操作、200% 动态字号布局与无障碍自动检查

详细完成度与下一步见 [实施状态](docs/IMPLEMENTATION_STATUS.md) 和 [v1 跨里程碑验收审计](docs/V1_ACCEPTANCE_AUDIT.md)。构建候选安装包前请先阅读 [Beta 发布清单](docs/BETA_RELEASE.md) 与 [无障碍验收清单](docs/ACCESSIBILITY_QA.md)。

## 本地开发

要求 Flutter stable、Dart 3.12+。移动与桌面构建还分别需要对应平台工具链。

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run -d macos
```

若系统没有全局 Flutter，可使用本机单独安装的 stable 工具链；工具链目录不提交到仓库。

## 应用内接入模型 API

可直接在首页右上角打开“设置”，也可进入世界后在“控制”页找到“模型服务”。选择“添加模型服务”，然后选择 OpenAI、Anthropic、Gemini、DeepSeek、通义千问、豆包、智谱、Moonshot、OpenRouter、Ollama 或自定义 OpenAI 兼容服务。填写服务商要求的默认模型和 API 密钥，保存后使用“测试连接”验证。

API 密钥和自定义请求头值只保存在系统安全存储中。配置成功后，可从“世界”页选择“AI 协助”生成背景，也可从“实体”页选择“AI 生成政权 / 角色”。AI 输出必须经用户逐项勾选才会写入；新生成的政权和角色带有 `AI草稿` 标签并默认暂停，不会自行参与推演。

## 数据与安全边界

- SQLite/Drift 保存世界数据，正式状态变化与行动状态在同一事务中提交。
- API 密钥只写入系统 Keychain/Keystore，不进入 SQLite、日志或 `.worldsim` 文件。
- 自定义请求头的值同样只写入安全存储；SQLite 只保存请求头名称与凭据别名。
- 备用模型默认关闭，启用时明确提示跨服务商数据发送与额外费用。
- 模型价格由用户按实际服务合同维护，只保存在本机；费用是估算值，最终以服务商账单为准。
- 自动运行在请求前保守预留预算；暂停会取消尚未完成的流式草稿，未完成输出不会提交。
- `.worldsim` 会加密完整项目快照；导入总是创建新项目，不覆盖或自动合并现有项目。
- 附件二进制内容随 `.worldsim` 加密迁移，并在导入时校验大小、哈希和对象引用。
- 导出前会清除模型配置中的凭据别名和备用凭据引用。
- 错误口令、密文篡改、危险压缩路径、超限 KDF 参数和过大项目会被拒绝。
- Android release 缺少真实上传证书时会明确失败，不会回退到调试签名。

## 代码结构

```text
lib/src/domain/       领域类型与安全 DSL
lib/src/data/         Drift 数据库、分支回放、快照与加密归档
lib/src/models/       多厂商模型网关
lib/src/simulation/   上下文、规则、行动与席位调度
lib/src/worldbuilding AI 创作建议与差异审核
lib/src/ui/           响应式手机/桌面界面
test/                 数据、分支、规则、隔离、网关与归档测试
```

## 当前机器的构建限制

`flutter analyze`、`flutter test` 和本机 Windows Debug/Release 构建均已验证。原生 macOS/iOS 构建仍需完整 Xcode；Android SDK 已存在，但还需从 Android Studio 安装 cmdline-tools、接受许可证并连接真机或创建模拟器。CI 会在具备工具链的托管环境中执行分析、测试和手动触发的 Beta 产物构建。
