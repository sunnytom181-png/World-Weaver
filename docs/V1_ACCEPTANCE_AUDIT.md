# V1.0.0 跨里程碑验收审计

审计日期：2026-07-26

本文把详细实施计划中的 11 步端到端剧本映射到可重复执行的自动证据，并记录 V1.0.0 源码与 Windows 便携版的发布门禁。其他平台的签名、商店分发和真机无障碍验收仍须执行 `BETA_RELEASE.md` 和 `ACCESSIBILITY_QA.md`，不会被 Windows 本机结果替代。

## 自动门禁

当前 Windows 开发环境使用 Flutter 3.44.8、Dart 3.12.2。以下门禁必须同时通过：

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

最近一次完整门禁结果：格式检查零差异、静态分析零问题、120 项测试全部通过，并成功生成 Windows Release 应用。

## 端到端剧本证据

| 步骤 | 自动证据 | 结论 |
| --- | --- | --- |
| 1. 从空白项目创建原创世界 | `widget_test.dart`、`app_database_test.dart`、`worldbuilding_assistant_test.dart` | 首页无需模型配置即可创建世界，数据库同时建立主分支，并把创建简介写入默认世界概览。 |
| 2. AI 生成建议且只接受部分内容 | `worldbuilding_assistant_test.dart` | 世界名、创建简介和重点文档始终进入模型上下文；偏离锚点的输出会被拒绝。只写入勾选的草稿，非法选择在任何写入前失败。 |
| 3. 创建多类实体和自定义规则 | `editor_content_event_replay_test.dart`、`editor_studio_widget_test.dart`、`rule_engine_test.dart` | 文档、类型、实体、关系和规则可编辑、审计、模拟与分支回放。 |
| 4. 为多个席位分配不同模型 | `agent_turn_runner_test.dart`、`model_provider_contract_test.dart` | 三个席位分别走 OpenAI Responses、Anthropic Messages 和 Gemini 协议，私有认知不串席；五类协议均有离线流式契约。 |
| 5. 运行带秘密命令的宏观回合 | `simulation_coordinator_test.dart` | 秘密行动、冲突、资源检查、人工规则决策和一次性事务提交已覆盖。 |
| 6. 从宏观事件进入人物场景 | `simulation_coordinator_test.dart`、`simulation_service_test.dart` | 场景时间锚点、参与者、主动性队列、关闭回写和不重复推进世界时间已覆盖。 |
| 7. 沉浸接管人物后交还 AI | `perspective_control_test.dart`、`immersive_workspace_widget_test.dart`、`long_term_memory_test.dart`、`agent_turn_runner_test.dart` | 视角绑定、界面过滤、接管/释放、秘密安全交接和 AI 续接已覆盖。 |
| 8. 创作者接管裁定主持 | `editor_event_replay_test.dart`、`simulation_coordinator_test.dart` | 四类主持权独立审计、分支回放，宏观裁定可明确应用或跳过。 |
| 9. 有限自动运行并中途暂停 | `auto_run_controller_test.dart`、`model_request_coordinator_test.dart` | 步骤、Token、费用、并发、备用模型、中央取消及未完成草稿不提交已覆盖。 |
| 10. 回滚并创建新分支 | `checkpoint_test.dart`、`branch_comparison_test.dart`、`editor_content_event_replay_test.dart` | 任意事件分叉、检查点恢复、双分支差异和继续推演已覆盖。 |
| 11. 加密导出、导入并继续 | `worldsim_archive_service_test.dart`、`attachment_archive_test.dart`、`project_snapshot_migration_test.dart` | 分支、规则、附件和事件完整迁移，ID 重映射；凭据与本机用量不迁移。 |

这些证据共同覆盖一条逻辑上的完整用户旅程，但不会把多个平台、真实模型供应商和签名安装包伪装成已在本机执行的单次物理旅程。

## 终审发现与修复

### 规则生命周期

审计发现编辑器原先暴露五种触发器，但引擎只执行 `actionSubmitted`。现已补齐：

- `turnStart` 在宏观回合建立时执行。
- `actionSubmitted` 在人物行动或宏观命令裁定时执行。
- `eventCommitted` 对每个主生命周期事件执行一次，不对规则生成的子事件递归执行。
- `turnEnd` 在宏观回合汇总提交前执行。
- `sceneClosed` 在人物场景关闭时执行。

生命周期规则按照触发器顺序和记录的随机种子计算。实体、既有关系属性、规则审计和规则生成事件在同一事务中提交；重放与加密导入从正式事件中的 `stateDiff`、`relationDiff` 恢复。编辑器只允许“提交行动”使用 AI 建议或人类裁定；若旧存档含有这类生命周期组合，规则不会自动改变状态，只记录为待裁定，有限自动运行也会停止。

### AI 草案应用

“部分接受”现按索引排序并在写入前验证全部选择。文档和实体类型作为一个事务写入；任何非法选择或写入失败都不会留下半批草稿。

### 跨协议隔离

新增三席位并行契约证明每个席位使用自己的服务配置、模型和私有认知。测试不发送真实网络请求，不产生模型费用。

### 响应式证据

除 390×844、200% 字号手机布局和 1280px 桌面工作台外，新增 1024×768 平板深色宽布局测试，确认使用侧栏导航且无布局异常。

### 简化模式与双语界面

V1.0.0 增加简化 / 高级工作台，并保证两种模式直接读取同一个项目 ID 和同一组文档、实体与关系。自动测试覆盖简化模式完成度、入口导航、切换到高级模式后原有数据仍在，以及已有世界升级后默认保持高级模式。

界面支持中文与 English。自动测试覆盖英文首页、设置、创建世界、简化工作台和高级工作台，检查动态数量与状态不会残留中文。英文新世界会生成英文时间线、世界概览和初始正文，世界构建 AI 的系统约束也要求所有面向用户的字段使用英文；中文世界保持简体中文。

## 2026-07-27 增量需求审计

| 需求 | 当前证据 |
| --- | --- |
| 关闭主持裁定、世界构建、场景或手动行动后恢复 | `workspace_draft_records` 与各对话框的保存 / 恢复 / 成功清除路径；v5 快照迁移携带草稿。 |
| 精简 / 沉浸文本 | 世界级 `NarrativeDensity`；沉浸行动 1000–1400 字、判词 1200–1800 字，完整重写一次后仍不合格即拒绝提交。 |
| 国策本 / 个人本的参演差异 | 世界级 `GameType`、`ActorPlayPolicy` 和丰富的政权 / 角色内置模板；正式推演后锁定类型。 |
| 从属与绝对忠诚 | 主体引用和 `LoyaltyPolicy` 进入实体状态；绝对忠诚席位会阻止针对主体的敌对行动。 |
| 统一回合界面 | 创作者顶部不再切换宏观 / 人物模式；事件聚焦场景只作为回合内可选深入工具。 |
| 按行动者查看推演记录 | `simulation_page_widget_test.dart` 覆盖剧情 / 审计分离、展开记录和主持确认结算。 |
| 可拖动关系图 | `EntityRelationGraph` 保存归一化节点位置到世界草稿记录，重开后恢复。 |
| AI 阵营与一键资料 | `FactionAssistant` 生成层级阵营；世界一键生成分四阶段执行并逐阶段保存草稿。 |
| 场外通讯 | 公开、群聊、私聊均按成员过滤；AI 公开回应限制并发为 2，并按 4–18 秒送达。 |
| 正式交易 / 谈判 | `interaction_records` 保存接受、拒绝和还价；`SimulationCoordinator` 在所有目标明确回复前阻止行动结算。 |
| 沉浸接管专用 UI | 接管后工作台只保留身份与通讯，提供退出扮演；创作者工具、导出和全量实体页不可见。 |
| 玩家与 AI 防透视 | `ActorViewService` 是沉浸 UI、AI 行动、协商回复和聊天的共同数据入口，按公开、熟悉、可信和显式秘密授权过滤。 |
| 双语增量界面 | 新增模式、密度、阵营、通讯、协商、草稿和推演动态文案均已加入 English 映射；静态扫描未发现本轮 `AppText` 中文漏项。 |

本轮 `flutter analyze` 为零问题；世界构建、AI 行动、主持判词、推演协调、存档迁移与推演界面关键测试通过。一条英文首页组件测试在当前 Flutter runner 中不退出，按用户取舍不再重复等待，不能作为已通过证据。Windows Release 重构建还需先启用系统“开发人员模式”以允许 Flutter 插件符号链接。

## 仍需候选安装包完成的验收

- Android：用真实上传证书生成 APK/AAB，在至少一台真机验证安装、升级、文件选择器、安全存储和后台/前台切换。
- iOS：生成分发签名 IPA、上传 TestFlight，并在真机完成导入导出、取消流式请求与 VoiceOver。
- macOS：签名、公证或商店归档后验证 Keychain、文件权限和附件另存为。
- Windows：生成签名安装器或商店包，运行 Windows App Certification Kit，并完成 Narrator 与干净用户目录测试。
- 所有平台：检查数据库、日志、崩溃报告、导出文件和 CI 产物中不存在 API 密钥、私有请求头或发布证书。

上述项目依赖当前仓库之外的原生工具链、签名身份、发布账户和真机，不阻止 V1.0.0 源码与 Windows 便携版发布，但在完成前不得宣称对应平台已经通过签名安装、商店审核或完整无障碍认证。
