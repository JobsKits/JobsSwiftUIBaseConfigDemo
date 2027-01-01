# JobsSwiftUIMediaGrid

## 🔥 <span id="前言">前言</span>

> 当前总行数：49（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**媒体九宫格**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsSwiftUIMediaGrid/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

用同一份媒体数组驱动三列布局，编辑时支持拖动排序和删除，阅读时支持分页预览。

**适用环境**　`JobsSwiftUIMediaGrid 0.1.0` · `iOS 16.0 及以上 · Swift 5.0`　[JobsSwiftUIMediaGrid.podspec](./JobsSwiftUIMediaGrid.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　[JobsMediaGrid](../../../JobsBaseConfig@JobsSwiftBaseConfigDemo/JobsSwiftModules/JobsMediaGrid@Pods/.官网/index.html)。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsSwiftUIMediaGrid', :path => 'JobsSwiftModules/JobsSwiftUIMediaGrid@Pods'
```

**调用示例**　宿主需同时接入共享的 JobsMediaGrid。编辑模式传入 Binding，删除或换位会写回数组。只读预览可改用 JobsSwiftUIMediaGrid(items: items)。调用相机需配置权限用途，录制含声音的视频还需麦克风权限。

```swift
import SwiftUI
import JobsMediaGrid
import JobsSwiftUIMediaGrid

struct AttachmentEditor: View {
    @State private var items: [JobsMediaGridItem] = []

    var body: some View {
        JobsSwiftUIMediaGrid(items: $items,
                             isEditing: true)
    }
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsSwiftUIMediaGrid"]
  P --> A["JobsSwiftUIMediaGrid"]
  A --> B["JobsMediaGridView 处理排序与拖删"]
  P -.-> D["JobsMediaGrid"]
```

**关键流程图**

```mermaid
flowchart LR
  A["传入媒体数组绑定"] --> B["JobsSwiftUIMediaGrid"] --> C["JobsMediaGridView 处理排序与拖删"] --> D["把最新顺序写回数组"]
```

**数据库与版本**　媒体数组由宿主持有，临时视频的生命周期交由 JobsMediaGrid 管理。组件不建库，长期保存附件时由宿主另行归档。

**工程评分 · 接入就绪度 90/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsSwiftUIMediaGrid.podspec 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | JobsSwiftUIMediaGrid.podspec 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsSwiftUIMediaGrid@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。XCTest 通过 2 项，失败 0，跳过 0。编辑后顺序回传，删除条目后网格收为一行，只读状态不显示添加入口。 |
| 应用联验 | 0 / 5 |  **待验证宿主流程「JobsMediaGridView 处理排序与拖删 → 把最新顺序写回数组」。** |
<!-- /component-guide -->

SwiftUI 媒体九宫格。通过 `UIViewRepresentable` 使用与 UIKit 工程同源的 `JobsMediaGrid`，支持静态图、动图和视频，每行三格，最多九项。

## 一、<span id="usage">接入示例与媒体权限</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import JobsMediaGrid
import JobsSwiftUIMediaGrid

JobsSwiftUIMediaGrid(items: $attachments, isEditing: editing)
JobsSwiftUIMediaGrid(items: post.media)
```

编辑时点击末尾加号打开相册／相机，长按资源格可拖动换位或移入删除区。剩余格子动画向前补齐，满九项时隐藏加号。只读时点按或长按打开黑底横向分页阅览，图片可缩放，视频默认静音，上下拖动可退出。有效资源格在两种模式下长按都有触感反馈。

使用相机时，宿主需声明相机权限用途。相机视频录制还需声明麦克风权限用途。模块支持可编辑 Binding 与只读资源数组，编辑顺序由宿主持有，所选临时视频的生命周期由共享模块维护。

本工程借助相对路径引用同级 Swift UIKit 工程的共享 Pod。主 App 的「九宫格」和「朋友圈」提供独立入口，使用同一份预置媒体。Stability 覆盖编辑 Binding、拖删后收敛行高和只读模式。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
