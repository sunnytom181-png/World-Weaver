# World Weaver 四主题视觉纠偏 Design QA

## 比较目标与证据

- 状态：固定“瓦洛里亚王国”示例世界；同一分支、人物、地图、关系、事件和指标。
- 桌面实现视口：1440×900 CSS 像素，devicePixelRatio 1，截图 1440×900。
- 手机实现视口：412×915 CSS 像素，devicePixelRatio 1，截图 412×915。
- 源参考图：均为 1487×1058；比较时使用等比裁切归一化到 1440×900。没有比较浏览器或窗口外壳。
- 实现截图：Flutter widget-test 直接渲染主题场景；通过同步预加载生产图片、测试人物图片、中日韩字体和 Material Icons 后截图。

### 源视觉真值

- 苍绿图志：`docs/design/four-theme-references/atlas-parchment.png`
- 暗夜编年：`docs/design/four-theme-references/midnight-chronicle.png`
- 蓝电宣言：`docs/design/four-theme-references/kinetic-editorial.png`
- 鎏金秘典：`docs/design/four-theme-references/illuminated-codex.png`

### 桌面实现截图

- `test/goldens/atlasParchment_world_home_desktop.png`
- `test/goldens/midnightChronicle_world_home_desktop.png`
- `test/goldens/kineticEditorial_world_home_desktop.png`
- `test/goldens/illuminatedCodex_world_home_desktop.png`

### 同图并排比较证据

- `test/design_qa/atlasParchment_world_home_desktop_comparison.png`
- `test/design_qa/midnightChronicle_world_home_desktop_comparison.png`
- `test/design_qa/kineticEditorial_world_home_desktop_comparison.png`
- `test/design_qa/illuminatedCodex_world_home_desktop_comparison.png`

### 档案页与手机补充证据

- `test/design_qa/four_theme_entity_dossier_contact_sheet.png`
- `test/goldens/*_world_home_mobile.png`
- `test/goldens/*_entity_dossier_mobile.png`

手机端没有一一对应的源参考稿，因此只把它作为响应式、信息顺序和可操作性验证，不伪称像素级复刻。

## 全图比较结论

- 苍绿图志保持约 45/55 的地图—档案分屏，地图、徽记、统治者、分支、态势、情报和因果事件均进入首屏；不再是四宫格仪表盘。
- 暗夜编年以暗色地图作为整页底层，大幅人物肖像、目标、指标、关系弧线和事件因果叠加呈现；构图不依赖苍绿页的位置规则。
- 蓝电宣言形成地图窄栏、蓝色世界切片、巨型标题、大幅人物图、公开/秘密情报与横向因果链的编辑式版面。
- 鎏金秘典使用真实离线书册纹理形成跨页结构，左页关系谱、右页人物主张/盟友/反对者/事件及底部操作区明确分栏。
- 四套人物/国家档案场景继续使用相同的五个操作 ID，视觉编排不同但业务结果一致。

## 必查视觉面

### 字体与排版

- 中文正文使用系统中文字体栈，主题展示标题分别采用宋体取向、电影式衬线、粗黑编辑体和手稿衬线层级。
- 1440×900 与 412×915 实拍未出现正文溢出；苍绿手机标题改为两行自适应，不再沿用桌面字号。
- 金图最初缺少 Material Icons 字体，按钮图标显示方框；现已加载 Flutter 自带 Material Icons 字体并重新生成全部 16 张金图。

### 间距与布局节奏

- 四套首屏轮廓互不相同；首要视觉对象分别是地图、肖像、蓝色世界切片和书册跨页。
- 手机端使用纵向章节顺序，而不是按比例压缩桌面。所有场景已通过无 RenderFlex overflow 的 412×915 实测。
- 桌面场景保留足够的操作热区，主要操作始终在首屏或首屏末端。

### 颜色与视觉令牌

- 苍绿使用纸张、松绿与铜金；暗夜使用深蓝黑、青绿与琥珀；蓝电使用高饱和蓝、黑、米白与警示红；秘典使用羊皮纸、蓝金与封蜡红。
- 状态色在四套主题中保持语义一致，不以颜色作为唯一信息载体。

### 图片质量与资产一致性

- 地图、书册、人物和徽记均为离线光栅资产，不使用占位框、emoji、手绘 SVG 或网页渐变伪造素材。
- 人物主图在四套首页和档案页均成为主要画面；裁切由同一个视觉资产绑定控制。
- 参考图含多名独立角色插画，而测试数据只提供一张真实人物图；实现对未提供的关联人物不虚构肖像，使用明确的主题空状态。这是产品数据约束，不是遗漏。

### 文案与内容

- 界面固定文案均使用 World Weaver 的分支、认知、因果、公开/秘密与推演语义，没有复制参考图的品牌文本。
- 示例世界中的附件审计事件会如实显示；正式产品数据会展示用户世界的实际叙事。

## 交互与可访问性

- 首页的主要操作、地图、关系/因果入口均保留稳定 key 和回调。
- 档案页的图片、模型、编辑、AI 丰富、删除五个操作在每个主题中均存在且映射到相同结果。
- 动效遵守系统 `disableAnimations`；关闭动效时直接显示，开启时主要入场不超过 520ms。
- 手机操作按钮最小高度使用 Material 按钮约束；滚动内容不会遮住关闭或关键操作。

## 比较历史

### 第 1 次比较 — blocked

- [P2] 金图中的 Material 图标显示为方框。
  - 证据：第一轮四套首页与档案金图中的关闭、地图、操作按钮图标均不可读。
  - 影响：对照图会把测试字体问题误判为真实产品图标缺失，且无法检查图标风格和按钮可读性。
  - 修复：在两套视觉捕获测试中显式加载 Flutter SDK 的 `MaterialIcons-Regular.otf`，并重新渲染全部桌面/手机金图。
  - 修复后证据：`test/goldens/kineticEditorial_entity_dossier_desktop.png` 及全部更新后的 `test/goldens/*`。

### 第 2 次比较 — passed

- 先前 P2 已消除；关闭、地图、编辑、上传、AI、删除及因果箭头均显示真实 Material 图标。
- 未发现仍会破坏主要构图、隐藏操作、造成响应式溢出或让四套主题退化为同一页面的 P0/P1/P2 问题。

## Focused region 检查

- 检查区域：蓝电宣言的巨型标题—人物肖像—公开/秘密情报交界；鎏金秘典的人物主张—盟友/反对者—底部操作区。
- 这些区域在 1440×900 原尺寸金图中可清楚读取，无需额外放大裁切。人物裁切清晰，标题未压住脸部，信息栏和操作栏边界明确。

## Follow-up polish（P3，不阻塞）

- 苍绿地图与档案之间可在后续加入更明显的纸张缺口轮廓。
- 暗夜地图可在地图编辑里存在真实势力区域后增加分支色域，而不在缺少数据时伪造。
- 鎏金秘典在关联实体也上传肖像后，可把当前空状态圆章替换成各自的版画化头像。

final result: passed
