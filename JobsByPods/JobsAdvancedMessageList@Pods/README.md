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

> 当前总行数：36（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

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
