# World Weaver 设计 QA

## 对照目标

- source visual truth path: `docs/design/cartographers-desk-refined.png`
- implementation screenshot path: `docs/design/implementation-entities-windows.jpg`
- full-view comparison evidence: `docs/design/design-qa-comparison.jpg`
- focused region comparison evidence: `docs/design/design-qa-focused.jpg`
- viewport: Windows 原生窗口，1268 × 714 px
- state: “冷战”世界 → 人物与政权 → 卡片视图 → 已选择“华约”；右栏显示三条重要关系和实体上下文 AI 输入

源图是 1488 × 1058 px 的宽屏概念稿；实现截图是 Windows 原生窗口 1268 × 714 px，均按 1× 图像密度检查。完整对照把源图等比缩放并居中放入 1268 × 714 的对照单元，没有拉伸；实现保持原生尺寸。因为源图与用户当前显示器的纵横比不同，本次只比较可验证的结构、层级、密度、颜色和组件关系，不把纵向可见内容量差异当作像素误差。聚焦对照另行裁取了主文档与右侧上下文栏，以检查标题、正文、分隔线、关系标签和 AI 输入区域。

## Findings

没有可执行的 P0、P1 或 P2 问题。

- [P3] 无模型配置时不显示源图中的“待审核草稿”卡片
  - Location: 人物与政权 / 右侧 AI 助手栏
  - Evidence: 源图处于已有 AI 草稿的审核状态；实现截图处于尚未生成草稿的初始状态，只显示上下文输入和“AI 不会直接修改正式内容”的安全提示。点击“AI 生成政权 / 角色”后会打开完整审核对话框。
  - Impact: 不阻塞主要任务；属于状态差异，不是布局缺失。
  - Fix: 后续若要进一步贴近概念稿，可把最近一次未处理的提案同步为右栏内联卡片；当前保留对话框审核以避免两套草稿状态源。

## 必查表面

- Fonts and typography: 大标题使用 Windows 宋体/中文衬线回退，正文和 UI 使用中文无衬线回退；字重、行高和层级与源图一致。1268 px 窗口下正文更大一些，属于低高度窗口的可读性取舍，无截断或异常换行。
- Spacing and layout rhythm: 窄主导航、240 px 分组索引、主文档、296 px 关系/AI 栏的结构稳定；分隔线、内边距、留白和弱阴影保持源图的纸张式节奏。工具栏在较窄窗口中更紧凑，但主要操作仍完整可见。
- Colors and visual tokens: 暖白纸张、近黑墨色、松绿主色、矿物蓝辅助按钮和低对比描边均与源图设计语言一致；选中、聚焦和禁用状态保持可辨识。
- Image quality and asset fidelity: 该界面没有照片、插画、品牌图像或非标准可视资产；图标全部使用同一 Material 图标族，没有 emoji、占位图、手绘 SVG 或 CSS/代码绘图替代物。
- Copy and content: “人物与政权”“重要关系”“AI 助手·背景”“仅参考当前世界设定”等文案独立可读，并明确 AI 只生成待审核草稿。
- Accessibility and resilience: 主要点击目标不小于 48 px；焦点态清晰；动效尊重系统减少动态效果；既有 390 × 844 和 200% 字号测试继续通过。

## 交互与运行检查

- 已在 Windows 原生窗口验证世界志 / 人物与政权切换。
- 已验证实体卡片选择与主文档、关系栏联动。
- 已验证卡片 / 列表 / 关系图切换；关系图可显示真实节点和关系。
- 已验证 AI 共创入口及“先草稿、后审核”的安全说明；无模型时正确引导到控制页。
- 已验证顶部快捷命令面板可打开并显示全部主要工作区。
- 原生应用未出现错误对话框、渲染异常或持久控件溢出；`flutter analyze` 为 0 问题，完整 99 项测试通过。

## Comparison History

### Pass 1

- earlier P0/P1/P2 findings: 无。
- fixes made in response: 无；首轮对照已达到可交付门槛。衬线标题回退、响应式三栏比例和 AI 安全状态在截图前已经实现并通过原生检查。
- post-fix visual evidence: `docs/design/design-qa-comparison.jpg` 与 `docs/design/design-qa-focused.jpg`

## Implementation Checklist

- [x] 宽屏工作台外壳与窄导航
- [x] 分组实体索引、主文档、关系/AI 上下文栏
- [x] 世界文档对应三栏工作区
- [x] 90–260 ms 分级动效、按压反馈与减少动态效果支持
- [x] 卡片 / 列表 / 关系图、AI 共创与快捷命令交互
- [x] 静态分析、完整测试、Windows 原生构建与视觉对照

## Follow-up Polish

- 可在未来把“未处理 AI 草稿”持久化到右栏，形成与源图完全一致的内联审核状态。

final result: passed
