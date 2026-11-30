# JobsContactIndex

`JobsContactIndexView` 提供 A–Z / # 索引、可用分组、当前选中分组、带尖头的触摸指示、触感回馈和 VoiceOver 调节操作。当前字形结合系统字号放大 15%，其他字形、底色及触摸范围保持原尺寸。指示器使用透明画布，主题气泡绘制自身底色。

由宿主用 `updateAvailable` 提供实际存在的分组，在回调里滚动列表。列表主动滚动时用 `showSelection` 更新高亮。将索引垂直居中于导航栏下方的列表可用区域，以 `preferredHeight` 设置建议高度，并加上上下限约束。额外的星标分组、颜色、无障碍标签和轻触音效由宿主注入。

`JobsIndexedContactsViewController(contacts:)` 按字母及拼音分组。圆形头像通过 `avatarText(for:)` 提取首个完整字符。使用 `avatarBackgroundColor(for:)` 按完整姓名确定背景。先去首尾空白，执行 Unicode NFKC 并以 POSIX 规则转小写，再对 UTF-8 字节计算 FNV-1a 32 位哈希，映射到十种固定颜色。空名使用最后一色。白字与十种背景的最低对比度为 5.34∶1。点击头像区域或同一行，`contactSelectionHandler` 将姓名交给宿主显示 Tips 或执行后续动作。SwiftUI 可用 `UIViewControllerRepresentable` 嵌入。JobsIM 使用同一个索引控件和头像文字规则，沿用自己的联系人模型和导航。
