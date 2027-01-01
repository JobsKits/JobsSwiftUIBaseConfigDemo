# JobsContactIndex

## 🔥 <span id="前言">前言</span>

> 当前总行数：40（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**通讯录字母索引**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsContactIndex/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

给通讯录加上按字母和拼音跳转的侧边索引。

**适用环境**　`JobsContactIndex 1.0.0` · `iOS 12.0 及以上 · Swift 5.0`　[JobsContactIndex.podspec](./JobsContactIndex.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　[JobsAvatarInitials](../JobsAvatarInitials@Pods/.官网/index.html)。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsContactIndex', :path => 'JobsSwiftModules/JobsContactIndex@Pods'
```

**调用示例**　用 JobsContactIndexView.updateAvailable 同步分组，在选中回调中滚动列表，手动滚动时调用 showSelection。也可直接使用 JobsIndexedContactsViewController。

```swift
import JobsContactIndex

let names = ["Alice Lin", "王小明", "陈小雨"]
let contacts = JobsIndexedContactsViewController(contacts: names)
contacts.contactSelectionHandler = { name in
    print(name)
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsContactIndex"]
  P --> A["JobsIndexedContactsViewController"]
  A --> B["拼音分组与侧栏定位"]
  P -.-> D["JobsAvatarInitials"]
```

**关键流程图**

```mermaid
flowchart LR
  A["联系人姓名"] --> B["JobsIndexedContactsViewController"] --> C["拼音分组与侧栏定位"] --> D["联系人选择回调"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 90/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsContactIndex.podspec 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | JobsContactIndex.podspec 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsContactIndex@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。SwiftUI XCTest 通过 3 项，失败 0，跳过 0。中文姓名和带重音的姓名可按预期分组，无障碍导航会跳过不可用的分区。 |
| 应用联验 | 0 / 5 |  **待验证宿主流程「拼音分组与侧栏定位 → 联系人选择回调」。** |
<!-- /component-guide -->

`JobsContactIndexView` 提供 A–Z / # 索引、可用分组、当前选中分组、带尖头的触摸指示、触感回馈和 VoiceOver 调节操作。当前字形结合系统字号放大 15%，其他字形、底色及触摸范围保持原尺寸。指示器使用透明画布，主题气泡绘制自身底色。

## 一、<span id="usage">分组更新与宿主接入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

由宿主用 `updateAvailable` 提供实际存在的分组，在回调里滚动列表。列表主动滚动时用 `showSelection` 更新高亮。将索引垂直居中于导航栏下方的列表可用区域，以 `preferredHeight` 设置建议高度，并加上上下限约束。额外的星标分组、颜色、无障碍标签和轻触音效由宿主注入。

`JobsIndexedContactsViewController(contacts:)` 按字母及拼音分组。现有 `avatarText(for:)` 和 `avatarBackgroundColor(for:)` API 委托给与朋友圈共用的 `JobsAvatarInitials`，保留首个完整字符、十种稳定底色及白字。点击头像区域或同一行，`contactSelectionHandler` 将姓名交给宿主显示 Tips 或执行后续动作。SwiftUI 可用 `UIViewControllerRepresentable` 嵌入。JobsIM 使用同一个索引控件和头像文字规则，沿用自己的联系人模型和导航。 [头像组件](../JobsAvatarInitials@Pods/README.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
