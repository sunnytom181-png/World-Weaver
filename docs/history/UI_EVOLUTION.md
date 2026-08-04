# World Weaver 界面演进记录

本文记录重要视觉节点及可恢复产物。所有历史包只包含源码、构建产物与公开测试素材；模型凭据、个人路径配置和未授权内容不进入归档。

## 2026-08-04 · 四主题改造前

- 分支：`archive/pre-four-theme-2026-08-04`
- 提交：`0e65256`
- 标签：`ui-history/pre-four-theme-2026-08-04`
- 源码 ZIP SHA-256：`0ECC2B583353F190C8BC5465129C17E7BDC8A92D7B5C3AA22753F4778EA672F6`
- Git bundle SHA-256：`9DED5A51CE258C4C3FE950055498437B984A7B6C4008F5BF1695EAAD6620E155`
- 外部归档：`E:\CodexData\world-weaver\archives\2026-08-04-pre-four-theme\`
- 状态：Windows 基线包已保存；Android 基线构建在限定时间内未完成并已终止；遵守用户要求，没有操控窗口补截屏。

## 2026-08-05 · 主题引擎 v1

- 分支：`feature/four-theme-system`
- 标签：`ui-history/theme-engine-v1`
- 主题：苍绿图志、暗夜编年、蓝电宣言、鎏金秘典；功能完全平级。
- 默认：蓝电宣言。
- 内容：全局/单世界主题、主题工坊、视觉资产、世界主视觉、统一人物/国家档案、MG 语义动效、本地 MODNet 抠图、图片字段、世界画布、家族图谱和主题化 HTML。
- 数据：SQLite v13；`.worldsim` 快照 v8。
- 视觉基线：`test/goldens/kinetic_world_home.png`。该文件用于离屏布局回归，Flutter 测试字体会以方块代替中文，不能作为字体效果验收图。
- 验证：静态分析及定向测试通过；Windows Debug 与 Android arm64 Debug 构建成功。完整测试、Release 候选包和真机人工验收留到发布门禁。

## 后续节点

- `ui-history/kinetic-editorial-v1`：默认主题完成原生安装包视觉与性能验收后创建。
- `ui-history/four-theme-v1`：四主题通过桌面、手机、明暗、中英文、文字放大、减少动态效果和完全断网矩阵后创建。

每个节点至少保存源码包、Git bundle、校验文件和代表截图；主题引擎、默认主题及最终四主题节点额外保存 Windows 包与 Android APK。人工截图只能由用户自行操作或明确允许后补入，自动化过程不控制用户屏幕。

## 2026-08-05 · 主题引擎 v1 引用清理补丁

- 内容：删除图片前统计视觉槽位与自定义图片字段引用；确认删除后同步解除字段引用并清理透明衍生图。
- 归档：`E:\CodexData\world-weaver\archives\2026-08-05-theme-engine-v1-postfix\`
- 产物：当前源码 ZIP、完整 Git bundle、Windows x64 Release 便携包、Android arm64 Debug APK、离屏布局基线及 SHA-256 清单。

## 2026-08-05 · 四主题换皮版（保留的失败节点）

- 分支起点：`feature/four-theme-system`
- 提交：`f37a748cab6d7828c85ac905be35ebd55d61a7b4`
- 标签：`ui-history/four-theme-skin-v1`
- 外部归档：`E:\CodexData\world-weaver\archives\2026-08-05-four-theme-skin-v1\`
- 源码 ZIP SHA-256：`41FECB72963737DFB1F2C1036FDD171D88B6353EF0A7E28AA81BB5A595F8118E`
- Git bundle SHA-256：`612B1A0F4AD1D80370E041DC40186D58323C0170A35CD2B644A8F383F775813C`
- Android Debug APK SHA-256：`38AF0A9775ED2CE11114377B8503BF3F4AD1A0FAA16C45D72806D37A434EFA86`
- 状态：四套主题只有换色和少量背景装饰，仍共享同一四宫格仪表盘。本节点明确记录为视觉纠偏的起点，不作为四主题完成版。

## 2026-08-05 · 四主题旗舰构图视觉门禁

- 工作分支：`feature/four-theme-visual-correction`
- 实现提交：`c63db7e5cd87d8a39ca7dc893fe50d9a677d3352`
- 历史标签：`ui-history/four-theme-visual-correction-v1`
- 首页：地图档案、电影编年、蓝电剪贴和书册跨页四种独立构图。
- 档案：人物/国家使用四种独立场景，保留完全一致的图片、模型、编辑、AI 丰富和删除操作。
- 实际证据：`test/goldens/*_world_home_{desktop,mobile}.png` 与 `test/goldens/*_entity_dossier_{desktop,mobile}.png`，共 16 张。
- 对照证据：`test/design_qa/*_comparison.png` 与根目录 `design-qa.md`。
- 外部归档：`E:\CodexData\world-weaver\archives\2026-08-05-four-theme-visual-correction-v1\`
- 源码 ZIP SHA-256：`7D8E9CA5C25040BCF741D704FFF9D6ADC0E47741DF39C8E5D71FFA50F60C5506`
- Git bundle SHA-256：`AABA85FEF3EB34B5FB6D5A97341A12F6E23EE03D7EAE8B130E50E7EE1B34A823`
- Windows x64 Debug ZIP SHA-256：`24DF745C05458FC816349DA2B7659D4E2FF6874C1460D07CA5AF1D5625950DE1`
- Android arm64 Debug APK SHA-256：`A02FABC14E8A84AD2FD8EE83BC581B61C0547C2A7611C3ACEAAEDD3EE50E1D59`
- 状态：1440×900、412×915 视觉门禁、定向测试、Windows/Android 构建和历史归档均已完成；按快速迭代约定，本节点未运行耗时的完整 Flutter 测试套件。
