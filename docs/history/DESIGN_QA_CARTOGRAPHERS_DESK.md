# World Weaver 旧版“制图师书桌”设计 QA 归档

本文件保存四主题视觉纠偏前根目录 `design-qa.md` 的结论，避免最新四主题 QA 覆盖旧视觉节点的验收记录。

## 对照目标

- source visual truth path: `docs/design/cartographers-desk-refined.png`
- implementation screenshot path: `docs/design/implementation-entities-windows.jpg`
- full-view comparison evidence: `docs/design/design-qa-comparison.jpg`
- focused region comparison evidence: `docs/design/design-qa-focused.jpg`
- viewport: Windows 原生窗口，1268×714 px
- state: “冷战”世界 → 人物与政权 → 卡片视图 → 已选择“华约”；右栏显示三条重要关系和实体上下文 AI 输入。

源图是 1488×1058 px 的宽屏概念稿；实现截图是 Windows 原生窗口 1268×714 px，均按 1× 图像密度检查。完整对照把源图等比缩放并居中放入 1268×714 的对照单元，没有拉伸；实现保持原生尺寸。因为纵横比不同，只比较结构、层级、密度、颜色和组件关系。

## Findings

没有可执行的 P0、P1 或 P2 问题。

- [P3] 无模型配置时不显示源图中的“待审核草稿”卡片。
  - 源图处于已有 AI 草稿的审核状态；实现处于尚未生成草稿的初始状态，只显示上下文输入和安全提示。
  - 不阻塞主要任务；属于状态差异，不是布局缺失。
  - 后续若继续贴近概念稿，可把最近一次未处理提案显示为右栏内联卡片；当时保留对话框审核以避免两套草稿状态源。

## 必查表面

- Fonts and typography：大标题使用 Windows 宋体/中文衬线回退，正文和 UI 使用中文无衬线回退；无截断或异常换行。
- Spacing and layout rhythm：窄主导航、240 px 分组索引、主文档和 296 px 关系/AI 栏结构稳定。
- Colors and visual tokens：暖白纸张、近黑墨色、松绿主色、矿物蓝辅助按钮和低对比描边符合当时的设计语言。
- Image quality and asset fidelity：该界面没有照片、插画或品牌图像；图标使用同一 Material 图标族，没有 emoji、手绘 SVG 或代码绘图替代物。
- Copy and content：“人物与政权”“重要关系”“AI 助手·背景”等文案独立可读，并明确 AI 只生成待审核草稿。
- Accessibility：主要点击目标不小于 48 px；焦点态清晰；动效尊重系统减少动态效果。

## 交互与运行检查

- 已验证世界志 / 人物与政权切换、实体卡片选择、卡片 / 列表 / 关系图切换、AI 共创入口和顶部快捷命令面板。
- 当时 `flutter analyze` 为 0 问题，完整 99 项测试通过。

## Comparison History

- Pass 1：没有 P0/P1/P2，首轮对照达到当时交付门槛。
- post-fix visual evidence：`docs/design/design-qa-comparison.jpg` 与 `docs/design/design-qa-focused.jpg`。

final result: passed
