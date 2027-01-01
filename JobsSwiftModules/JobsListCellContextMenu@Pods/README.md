# JobsListCellContextMenu

## 🔥 <span id="前言">前言</span>

> 当前总行数：45（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**单元格长按菜单**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsListCellContextMenu/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

给表格与集合单元格添加系统长按菜单。

**适用环境**　`JobsListCellContextMenu 0.0.1` · `iOS 15.0 及以上 · Swift 5.0`　[JobsListCellContextMenu.podspec](./JobsListCellContextMenu.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsListCellContextMenu', :path => 'JobsSwiftModules/JobsListCellContextMenu@Pods'
```

**调用示例**　在 UITableView 的菜单代理中返回 configuration。removeItem 和 togglePin 是宿主提供的无参闭包，按稳定标识操作对应记录。

```swift
import UIKit
import JobsListCellContextMenu

let configuration = tableView.jobsContextMenu(enabled: true) {
    JobsListCellContextMenu.deleteAndPin(deleteTitle: "删除",
                                         pinTitle: "置顶",
                                         isPinned: false,
                                         delete: removeItem,
                                         togglePin: togglePin)
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsListCellContextMenu"]
  P --> A["jobsContextMenu"]
  A --> B["构造删除与置顶菜单"]
```

**关键流程图**

```mermaid
flowchart LR
  A["长按列表行"] --> B["jobsContextMenu"] --> C["构造删除与置顶菜单"] --> D["用户选择操作"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 90/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsListCellContextMenu.podspec 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | JobsListCellContextMenu.podspec 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsListCellContextMenu@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。SwiftUI XCTest 通过 2 项，失败 0，跳过 0。列表和网格可分别启用原生菜单，置顶项显示取消置顶图标，删除操作标为破坏性操作。 |
| 应用联验 | 0 / 5 |  **待验证宿主流程「构造删除与置顶菜单 → 用户选择操作」。** |
<!-- /component-guide -->

Use this helper to add native context menus to table and collection view cells.

## 一、<span id="menu-actions">Menu actions and long presses</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

From the native table or collection context-menu delegate, return
`jobsContextMenu(enabled:makeMenu:)`. It returns a UIKit configuration when
enabled and accepts a custom menu builder. `deleteAndPin` provides the
standard delete and pin/unpin actions. Use `JobsListCellContextMenu.suppressLongPress(in:)`
when a row should ignore a held touch rather than treat its release as a tap.

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
