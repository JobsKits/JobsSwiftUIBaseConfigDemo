# JobsContactIndex

## 🔥 <span id="前言">前言</span>

> 当前总行数：5（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

`JobsContactIndexView` 提供 A–Z / # 索引、可用分组、当前选中分组、带尖头的触摸指示、触感回馈和 VoiceOver 调节操作。当前字形结合系统字号放大 15%，其他字形、底色及触摸范围保持原尺寸。指示器使用透明画布，主题气泡绘制自身底色。

## 一、<span id="usage">分组更新与宿主接入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

由宿主用 `updateAvailable` 提供实际存在的分组，在回调里滚动列表。列表主动滚动时用 `showSelection` 更新高亮。将索引垂直居中于导航栏下方的列表可用区域，以 `preferredHeight` 设置建议高度，并加上上下限约束。额外的星标分组、颜色、无障碍标签和轻触音效由宿主注入。

`JobsIndexedContactsViewController(contacts:)` 按字母及拼音分组。现有 `avatarText(for:)` 和 `avatarBackgroundColor(for:)` API 委托给与朋友圈共用的 `JobsAvatarInitials`，保留首个完整字符、十种稳定底色及白字。点击头像区域或同一行，`contactSelectionHandler` 将姓名交给宿主显示 Tips 或执行后续动作。SwiftUI 可用 `UIViewControllerRepresentable` 嵌入。JobsIM 使用同一个索引控件和头像文字规则，沿用自己的联系人模型和导航。 [头像组件](../JobsAvatarInitials@Pods/README.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
