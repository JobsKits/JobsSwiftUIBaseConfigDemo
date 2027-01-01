# <span id="前言">JobsAdvancedMessageList</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、配置列表](#jobs-toc-heading-2)
- [二、操作与持久化](#jobs-toc-heading-3)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：69（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**消息列表**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsAdvancedMessageList/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

将系统消息放进支持置顶和批量选择的列表。

**适用环境**　`JobsAdvancedMessageList 0.0.1` · `iOS 15.0 及以上 · Swift 5.0`　[JobsAdvancedMessageList.podspec](./JobsAdvancedMessageList.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　[JobsListCellSwipeActions](../JobsListCellSwipeActions@Pods/.官网/index.html)、[JobsListCellContextMenu](../JobsListCellContextMenu@Pods/.官网/index.html)。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsAdvancedMessageList', :path => 'JobsSwiftModules/JobsAdvancedMessageList@Pods'
```

**调用示例**　用稳定 ID 创建 JobsAdvancedMessageItem，设置标题、摘要和 byTap 回调。交给 JobsAdvancedMessageListViewController，刷新时沿用原 ID 以保留选择。

```swift
import JobsAdvancedMessageList

let item = JobsAdvancedMessageItem(id: "notice-1").byTitle("系统消息")
    .bySubtitle("今晚维护")
let list = JobsAdvancedMessageListViewController().byItems([item])
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsAdvancedMessageList"]
  P --> A["JobsAdvancedMessageItem"]
  A --> B["去重与置顶"]
  P -.-> D["JobsListCellSwipeActions · JobsListCellContextMenu"]
```

**关键流程图**

```mermaid
flowchart LR
  A["带稳定标识的消息"] --> B["JobsAdvancedMessageItem"] --> C["去重与置顶"] --> D["消息列表"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 90/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsAdvancedMessageList.podspec 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | JobsAdvancedMessageList.podspec 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsAdvancedMessageList@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。SwiftUI XCTest 通过 5 项，失败 0，跳过 0。消息按置顶顺序展示并按 ID 去重，列表更新后仅保留仍存在的选中项。 |
| 应用联验 | 0 / 5 |  **待验证宿主流程「去重与置顶 → 消息列表」。** |
<!-- /component-guide -->

供 [**UIKit**](https://developer.apple.com/documentation/uikit) 和 [**SwiftUI**](https://developer.apple.com/documentation/swiftui) 宿主复用的本地 [**CocoaPods**](https://cocoapods.org/) 组件。最低支持 iOS 15，默认使用表格和系统长按菜单。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、配置列表 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

宿主为每条记录提供唯一且稳定的 ID。标题、摘要和时间走默认视图。需要自定义时，用 `byContent` 构建行视图，或通过 `byTableCell` 和 `byCollectionCell` 配置两种原生 Cell。复选框可用 `bySelectionView` 覆盖。默认左滑菜单仅显示红底白色垃圾桶，读屏提示「删除」。`bySwipeActions` 可替换整组按钮，并用 `showsTitle` 控制操作文字。动作超出可视范围时横向滚动。

```swift
import UIKit
import JobsAdvancedMessageList

let item = JobsAdvancedMessageItem(id: "notice-1")
    .byTitle("系统消息")
    .bySubtitle("维护将在今晚开始")
    .byTime("20:00")
    .byTap { source in
        let detail = UIViewController()
        detail.title = "系统消息"
        detail.view.backgroundColor = .systemBackground
        source.navigationController?.pushViewController(detail, animated: true)
    }

let list = JobsAdvancedMessageListViewController()
    .byListTitle("进阶系统消息页面")
    .byItems([item])
    .byLayout(.table)
    .byAllowsSwipeActions(true)
    .byAllowsContextMenu(true)
    .byShowsCloseButton(true)

let navigation = UINavigationController(rootViewController: list)
navigation.setNavigationBarHidden(true, animated: false)
navigation.modalPresentationStyle = .pageSheet
present(navigation, animated: true)
```

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、操作与持久化 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 选中状态随编辑模式退出清除。列表与网格共用当前选择和顺序。长按提供删除、置顶或取消置顶，可用 `byAllowsContextMenu(false)` 关闭。
- 删除确认左侧为红底白字「删除」，右侧为「取消」。面板关掉之后应用已确认的删除。默认修改列表内存数据。需要持久化时，用 `byOnDelete` 执行宿主存储删除并返回成功的 ID。列表保留宿主未确认删除的记录。
- 双列网格可通过 `byLayout(.collection(columns: 2))` 使用原生 `UICollectionViewCell`。容器会根据可用宽度减少列数。
- 使用 `bySections` 描述有序分组。组内置顶，空组隐藏。需要连续列表和空页收起工具栏时，设置 `byTableStyle(.plain)` 和 `byHidesToolbarWhenEmpty(true)`。
- 左滑和长按适配独立管理，普通的 UIKit 表格可直接使用相同依赖。[JobsListCellSwipeActions](../JobsListCellSwipeActions@Pods/README.md) · [JobsListCellContextMenu](../JobsListCellContextMenu@Pods/README.md)
- SwiftUI 可用 `UIViewControllerRepresentable` 托管同一控制器。确认提示和操作的读屏文案通过 `byStrings` 接入宿主语言。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
