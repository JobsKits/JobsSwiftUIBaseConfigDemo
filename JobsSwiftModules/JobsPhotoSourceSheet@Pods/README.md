# JobsPhotoSourceSheet

## 🔥 <span id="前言">前言</span>

> 当前总行数：39（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**媒体来源选择面板**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsPhotoSourceSheet/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

从底部选择拍摄或打开相册。

**适用环境**　`JobsPhotoSourceSheet 0.0.1` · `iOS 15.0 及以上 · Swift 5.0`　[JobsPhotoSourceSheet.podspec](./JobsPhotoSourceSheet.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsPhotoSourceSheet', :path => 'JobsSwiftModules/JobsPhotoSourceSheet@Pods'
```

**调用示例**　从已入窗且没有其它弹窗的控制器调用。面板跟随当前窗口宽度。iPad 窗口变矮或字号增大时，拍摄与相册选项可滚动，取消按钮固定在底部安全区。openAlbum 和 openCamera 是宿主提供的无参闭包，分别处理授权与媒体采集。

```swift
import JobsPhotoSourceSheet

JobsPhotoSourceSheet.present(from: self,
                             albumTitle: "从相册选择",
                             cameraTitle: "拍摄",
                             cancelTitle: "取消",
                             onAlbum: openAlbum,
                             onCamera: openCamera)
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsPhotoSourceSheet"]
  P --> A["JobsPhotoSourceSheet"]
  A --> B["选择相册或相机"]
```

**关键流程图**

```mermaid
flowchart LR
  A["点击添加媒体"] --> B["JobsPhotoSourceSheet"] --> C["选择相册或相机"] --> D["收起后执行回调"]
```

**数据库与版本**　此接入流程不要求独立的业务数据库。业务数据的持久化和迁移策略由宿主决定。

**工程评分 · 接入就绪度 90/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsPhotoSourceSheet.podspec 标明版本和适用环境。 |
| 入口与授权 | 10 / 15 | JobsPhotoSourceSheet.podspec 可查。 **包根未见独立许可证。** |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsPhotoSourceSheet@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-31 · Xcode 27.3 · iPad Pro 11 英寸（M5）模拟器 · iPadOS 27.3 · Debug arm64。SwiftUI XCTest 通过 5 项，失败 0，跳过 0。验证全宽面板、来源选项、取消区和重复展示，覆盖 375 × 160 矮窗口及恢复至 834 × 1210。 |
| 应用联验 | 0 / 5 |  **待验证真机相册权限与取消返回。** |
<!-- /component-guide -->

从宿主控制器底部显示全宽深色来源面板。拍摄在首行，标题前显示 📷，可用 `cameraSubtitle` 提示支持「照片」或「照片或视频」。相册居第二行，底部单独放「取消」，背景填充底部安全区。点击遮罩、取消或执行无障碍退出都会收起面板。

## 一、<span id="usage">面板接入与文案</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 `JobsPhotoSourceSheet.present` 传入当前语言标题和相册、拍摄回调。默认省略副标题，既有相册、拍摄和取消的无障碍标识保持可用。面板关闭后执行选择回调，宿主负责授权、资源类型与业务存储。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
