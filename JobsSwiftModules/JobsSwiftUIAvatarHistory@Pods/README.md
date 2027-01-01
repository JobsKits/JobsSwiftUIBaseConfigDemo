# JobsSwiftUIAvatarHistory

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、宿主接入](#api)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：77（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**历史头像浏览**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsSwiftUIAvatarHistory/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

下拉放大头像，横滑浏览历史照片和视频，收起时把当前页的标识交回宿主。

**适用环境**　`JobsSwiftUIAvatarHistory 0.0.1` · `iOS 16.0 及以上 · Swift 5.0`　[JobsSwiftUIAvatarHistory.podspec](./JobsSwiftUIAvatarHistory.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　[JobsPhotoSourceSheet](../JobsPhotoSourceSheet@Pods/.官网/index.html)。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsSwiftUIAvatarHistory', :path => 'JobsSwiftModules/JobsSwiftUIAvatarHistory@Pods'
```

**调用示例**　示例用文字代替图片，传入稳定且唯一的媒体 ID。关闭自动翻页以便逐张选择。接入视频时同步传入 videoIDs，页面是否处于播放状态由 page 的第二个参数给出。

```swift
import SwiftUI
import JobsSwiftUIAvatarHistory

struct ProfileHeader: View {
    @State private var selected = "林"
    @State private var ids = ["林", "晓", "夏"]
    let edit: () -> Void

    var body: some View {
        JobsSwiftUIAvatarHistory(history: ids,
                                 editLabel: "编辑头像",
                                 expandLabel: "查看历史",
                                 collapseLabel: "收起",
                                 deleteLabel: "删除",
                                 onEdit: edit,
                                 onSelect: {
                                     selected = $0
                                 },
                                 onDelete: { id in
                                     ids.removeAll {
                                         $0 == id
                                     }
                                 },
                                 currentID: selected,
                                 allowsAutomaticPaging: false,
                                 avatar: {
                                     Text(selected)
                                 },
                                 page: { id, _ in
                                     Text(id)
                                 },
                                 content: {
                                     Text("个人资料")
                                 })
    }
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsSwiftUIAvatarHistory"]
  P --> A["JobsSwiftUIAvatarHistory"]
  A --> B["按历史 ID 翻页并收起"]
  P -.-> D["JobsPhotoSourceSheet"]
```

**关键流程图**

```mermaid
flowchart LR
  A["下拉展开头像"] --> B["JobsSwiftUIAvatarHistory"] --> C["按历史 ID 翻页并收起"] --> D["onSelect 回传可见项"]
```

**数据库与版本**　头像列表、当前头像和下载文件由宿主保存与清理。组件只控制展开、翻页和播放状态，不维护独立数据库。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsSwiftUIAvatarHistory.podspec 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | JobsSwiftUIAvatarHistory.podspec 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsSwiftUIAvatarHistory@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。XCTest 通过 2 项，失败 0，跳过 0。视频仅在属于当前头像或历史头像时阻止自动翻页，无关视频不影响翻页。 |
| 应用联验 | 0 / 5 |  **待验证宿主流程「按历史 ID 翻页并收起 → onSelect 回传可见项」。** |
<!-- /component-guide -->

SwiftUI 头像头部随下拉连续放大，展开后浏览宿主传入的历史媒体。

## 一、<span id="api">宿主接入</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- `JobsSwiftUIAvatarHistory` 接收稳定历史 ID、当前头像视图、每页及页面主体。下拉展开，横滑翻页，上滑收起并回传可见项。离页或进入后台时复位。
- 点圆形头像触发 `onEdit`。需要相册和相机时，用 `jobsAvatarPhotoSource` 绑定弹层显隐并接收来源回调。弹层复用本地 `JobsPhotoSourceSheet`，相册和相机同组，红色「取消」独立显示。媒体权限与导入由宿主管理。
- 向组件提供 `currentID` 及全量媒体对应的 `videoIDs`。数据含任意视频时暂停自动翻页，当前页继续播放。纯图轮播由 `allowsAutomaticPaging` 控制，收起、离页和后台停止计时。
- 宿主可在添加媒体后把新 ID 传给 `requestedHistoryID`，展开并定位到对应历史页。
- 下拉高度受展开上限约束，成功展开触发一次轻触反馈，可传 `onSuccessfulExpansion` 播放短音效。
- `JobsSwiftUIAvatarMedia` 支持静态图、GIF 和本地视频。需要下载进度与声音开关时，在展开视频页使用 `JobsSwiftUIAvatarVideo`，传已缓存的 `localFile` 或提供可取消的 `download` 回调。下载用字节比例更新，未知总长度时传 `nil`。播放页等首帧或缓冲时在画面中央显示旋转提示。活动页默认静音自动播放，有音轨时右上角可切换声音。页面失活时停止下载并恢复静音。
- 选择、删除、当前头像资源、持久化及授权由宿主处理。完整接入示例见[功能实验室](../../JobsSwiftUIBaseConfigDemo/JobsAvatarHistoryDemoView/JobsAvatarHistoryDemoView.swift)。

示例以分块拷贝已内置的样片演示实际字节进度。下载回调和本地文件的生命周期由宿主管理。

<a id="🔚" href="#前言">返回首页</a>
