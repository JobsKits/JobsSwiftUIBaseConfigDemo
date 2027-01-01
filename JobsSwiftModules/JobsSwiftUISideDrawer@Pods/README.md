# <span id="前言">JobsSwiftUISideDrawer</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、方向、尺寸与主页布局](#layout)
- [二、处理拖动和关闭回调](#gesture)
- [三、在宿主中核对](#example)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：65（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**四向侧边抽屉**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsSwiftUISideDrawer/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

通过一个布尔绑定控制抽屉，支持从四个方向拖出菜单，并选择主页跟随移动或保持原位。

**适用环境**　`JobsSwiftUISideDrawer 1.0.0` · `iOS 17.0 及以上 · Swift 5.0`　[JobsSwiftUISideDrawer.podspec](./JobsSwiftUISideDrawer.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsSwiftUISideDrawer', :path => 'JobsSwiftModules/JobsSwiftUISideDrawer@Pods'
```

**调用示例**　示例沿用左侧展开、主内容跟随的默认配置，抽屉占可用宽度的一半。按钮和手势都通过同一个 isOpen 绑定更新状态。

```swift
import SwiftUI
import JobsSwiftUISideDrawer

struct DrawerHome: View {
    @State private var isOpen = false

    var body: some View {
        JobsSwiftUISideDrawer(isOpen: $isOpen,
                              drawer: {
                                  Button("收起菜单") {
                                      isOpen = false
                                  }
                              }) {
            Button("打开菜单") {
                isOpen = true
            }
        }
    }
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsSwiftUISideDrawer"]
  P --> A["JobsSwiftUISideDrawer"]
  A --> B["按方向与进度决定展开或收起"]
```

**关键流程图**

```mermaid
flowchart LR
  A["点击菜单或发起拖动"] --> B["JobsSwiftUISideDrawer"] --> C["按方向与进度决定展开或收起"] --> D["更新 isOpen 并在收起后回调"]
```

**数据库与版本**　开关由宿主的 Binding 提供，拖动进度只保存在视图状态中。组件不建库，若需记住布局偏好可由宿主单独保存。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsSwiftUISideDrawer.podspec 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | JobsSwiftUISideDrawer.podspec 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsSwiftUISideDrawer@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。XCTest 通过 2 项，失败 0，跳过 0。手势阈值与展示比例限制在允许范围，四个方向分别按对应轴与方向计算开启距离。 |
| 应用联验 | 0 / 5 |  **待验证宿主流程「按方向与进度决定展开或收起 → 更新 isOpen 并在收起后回调」。** |
<!-- /component-guide -->

## 一、<span id="layout">方向、尺寸与主页布局</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

抽屉容器接收 `isOpen`、`configuration`、`drawer` 与 `content`。菜单和业务内容分别放入两个视图构造闭包，外层视图持有唯一的开关状态。这样按钮打开、手势关闭与外部程序控制都能同步。

| 配置项 | 默认值 | 调整效果 |
| --- | --- | --- |
| `direction` | `.left` | 可选上、下、左、右，决定使用水平还是垂直方向的尺寸 |
| `contentMode` | `.following` | 主页随抽屉移动，设为 `.fixed` 时保持原位 |
| `presentedRatio` | 0.5 | 占对应方向尺寸的比例，限制在 0.1 到 1 之间 |
| `animationDuration` | 0.28 秒 | 配置动画时长，实际收尾时间会结合剩余距离、速度和减少动态效果设置调整 |

要让右侧菜单覆盖固定的主页，可将以下配置作为第二个参数传入示例中的容器。

```swift
let configuration = JobsSwiftUISideDrawerConfiguration(direction: .right,
                                                       contentMode: .fixed,
                                                       presentedRatio: 0.7)
```

## 二、<span id="gesture">处理拖动和关闭回调</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- 仅允许按钮控制时可关闭 `allowsInteractiveTransition`。若只想在某些页面阻止打开手势，使用 `shouldBeginOpeningGesture` 判断当前页面是否允许展开。
- 松手时组件综合拖动进度、投影和速度决定最终状态。默认完成阈值为 0.28，速度阈值为每秒 360 点，投影时间为 0.18 秒。快速甩动与慢速短拖可能得到不同结果。
- 切换页面等需要等待收起完成的动作可以放入 `onDidClose`。关闭过程中重新展开时，本次回调会取消。不要同时在修改绑定与回调中重复执行跳转。

## 三、<span id="example">在宿主中核对</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

[功能实验室首页](../../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift)展示了如何把偏好设置与抽屉配置连接起来。切换方向后，分别检查轻拖回弹、快速展开、点按收起，以及收起途中再次打开时的回调次数。

<a id="🔚" href="#前言">我是有底线的➤点我回到首页</a>
