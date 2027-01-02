# **iOS**@[**SwiftUI**](https://developer.apple.com/xcode/swiftui/)<font color=red>靶场项目</font>蓝皮书📘

[![Swift · SwiftUI](https://img.shields.io/badge/Swift-SwiftUI-cf4c22?logo=swift&logoColor=white)](./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj) [![主 App 最低 iOS 版本](https://img.shields.io/badge/dynamic/regex?url=https://raw.githubusercontent.com/JobsKits/JobsSwiftUIBaseConfigDemo/main/Podfile&search=JOBS_DEPLOYMENT_TARGET%20%3D%20%27%28%5B0-9.%5D%2B%29%27&replace=%241%2B&label=iOS&color=0369a1)](./Podfile) [![CI 默认 Xcode](https://img.shields.io/badge/dynamic/regex?url=https://raw.githubusercontent.com/JobsKits/JobsSwiftUIBaseConfigDemo/main/.github/workflows/build_simulator_app.yml&search=Xcode_%28%5B0-9.%5D%2B%29%5B.%5Dapp&replace=%241&label=Xcode%20CI&color=1666ac&logo=xcode&logoColor=white)](./.github/workflows/build_simulator_app.yml) [![锁文件记录的 CocoaPods 版本](https://img.shields.io/badge/dynamic/yaml?url=https://raw.githubusercontent.com/JobsKits/JobsSwiftUIBaseConfigDemo/main/Podfile.lock&query=%24.COCOAPODS&label=CocoaPods&color=9b3b3b&logo=cocoapods&logoColor=white)](./Podfile.lock) [![Simulator · main](https://img.shields.io/github/actions/workflow/status/JobsKits/JobsSwiftUIBaseConfigDemo/build_simulator_app.yml?branch=main&label=Simulator&logo=githubactions&logoColor=white)](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/actions/workflows/build_simulator_app.yml?query=branch%3Amain) [![GitHub Stars](https://img.shields.io/github/stars/JobsKits/JobsSwiftUIBaseConfigDemo?style=flat&logo=github&logoColor=white&color=a66c00)](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo) [![GitHub Forks](https://img.shields.io/github/forks/JobsKits/JobsSwiftUIBaseConfigDemo?style=flat&color=2563a9)](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/forks) [![未关闭的 Issue](https://img.shields.io/github/issues/JobsKits/JobsSwiftUIBaseConfigDemo?color=c05621)](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/issues) [![开放的 PR](https://img.shields.io/github/issues-pr/JobsKits/JobsSwiftUIBaseConfigDemo?label=PRs&color=6554b9)](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/pulls) [![最近提交](https://img.shields.io/github/last-commit/JobsKits/JobsSwiftUIBaseConfigDemo?color=b43671)](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/commits/main/) [![GitHub 统计的语言数](https://img.shields.io/github/languages/count/JobsKits/JobsSwiftUIBaseConfigDemo?color=0f766e)](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo) [![GitHub 统计的代码大小](https://img.shields.io/github/languages/code-size/JobsKits/JobsSwiftUIBaseConfigDemo?color=0369a1)](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/tree/main)

![Jobs出品，必属精品](./.github/assets/JobsSwiftUIBaseConfigDemo.gif)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、工程信息](#swiftui-project)
- [二、入口流程](#jobs-toc-heading-3)
- [三、功能清单](#swiftui-features)
- [四、重点实现](#jobs-toc-heading-5)
  - [4.1、侧滑菜单与独立搜索](#jobs-toc-heading-6)
  - [4.2、列表推出 Demo 页面](#jobs-toc-heading-7)
  - [4.3、自定义双色圆形 Gauge](#jobs-toc-heading-8)
  - [4.4、Timer 定时器](#jobs-toc-heading-9)
  - [4.5、四向 Push 预览](#jobs-toc-heading-10)
  - [4.6、Debug 环境与动作](#swiftui-debug-panel)
  - [4.7、全局语言、外观与本地图片](#jobs-toc-heading-12)
  - [4.8、首页交互与世界时钟](#swiftui-home)
  - [4.9、媒体、存储与联调示例](#swiftui-examples)
  - [4.10、控件封装与跨端通信](#swiftui-bridges)
    - [4.10.1、本地网页双向通信](#web-bridge)
- [五、项目配置支持](#jobs-toc-heading-17)
  - [5.1、当前定位](#jobs-toc-heading-18)
  - [5.2、安装与构建自动挂载脚本](#jobs-toc-heading-19)
    - [5.2.1、真机 Run 构建后的 IPA 留存](#build-ipa-retention)
    - [5.2.2、Xcode 手动运行 Pod Install](#jobs-toc-heading-21)
  - [5.3、脚本日志](#jobs-toc-heading-22)
  - [5.4、文档目录的源仓维护与首次克隆验收](#markdown-toc-workflow)
- [六、运行方式](#swiftui-run)
  - [6.1、使用 Xcode 运行](#jobs-toc-heading-25)
  - [6.2、使用命令行编译](#jobs-toc-heading-26)
  - [6.3、生成 CodeGraph](#jobs-toc-heading-27)
  - [6.4、自动输出构建产物](#jobs-toc-heading-28)
- [七、扩展 Demo](#jobs-toc-heading-29)
- [八、注意事项](#jobs-toc-heading-30)
- [九、排查方式](#jobs-toc-heading-31)
- [十、项目统计与接手指南](#project-statistics)
  - [10.1、SDK、工具链与锁文件](#statistics-toolchain)
  - [10.2、页面、子页面与路由](#statistics-pages)
  - [10.3、本地数据与服务端联调](#statistics-backend)
  - [10.4、模块依赖与核心流程](#statistics-flows)
  - [10.5、功能实现与证据](#statistics-features)
  - [10.6、业务代码占比与复核命令](#statistics-code-share)
  - [10.7、直接依赖清单与风险](#statistics-dependencies)
  - [10.8、运行、构建、测试与常见问题](#statistics-run)
- [十一、iPhone Duo 与动态窗口适配](#iphone-duo)
- [十二、持续集成 GitHub Actions](#swiftui-ci)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：485（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[**Fastlane**](https://fastlane.tools/)　双击[本地任务菜单](./Scripts/fastlane/【MacOS】🚀Fastlane.command/【MacOS】🚀Fastlane.command)检查环境、读取版本、测试、编译模拟器 App 或导出开发 IPA。[使用说明与签名条件](./Scripts/fastlane/README.md)

<span id="bazel"></span>**[Bazel 构建](./Scripts/【MacOS】🚀Bazel一键构建.command/README.md)**　在 Apple Silicon Mac 上安装完整 Xcode。双击 [build-ios.command](./build-ios.command) 前，按[运行方式](#swiftui-run)放好同级 Swift UIKit 工程及 Rust、CocoaPods。默认准备 OCR 和锁定依赖，编译完整的模拟器 App，核对 [15 个本地组件](./JobsSwiftModules/modules.bzl)。常规调试仍打开原工作区。两种宿主构建都保留 `build/`，跳过 IPA 快照。

| 任务 | 从工程根目录执行 |
| --- | --- |
| 依赖已安装，编译宿主 | `./build-ios.command --quick` |
| 生成原生示例安装包，含 11 个纯 Swift 组件及两个资源包 | `./build-ios.command --native` |
| 在独立的 项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBazel.xcodeproj 调试头像示例 | `./build-ios.command --xcode`，展示所有原生组件用 `--xcode-all` |
| 按锁文件安装 Pods，跳过 PIF、联网探测、索引和 Skills 安装 | `./bazelw run //:prepare` |
| 复核依赖图、注册表、锁文件和安装目标 | `./bazelw run //:verify` |
| 运行最近使用、世界时钟、Core Data 三组[隔离测试](./Tests/README.md) | `./bazelw run //:tests` |
| 在真实工作区编译单库及其依赖，或批量编译 | `./bazelw build //JobsSwiftModules:JobsAdvancedMessageList` 或 `./bazelw build //JobsSwiftModules:all_modules` |

独立示例的[构建定义](./Bazel/App/BUILD.bazel)面向 iOS 17 及以上的 iPhone 和 iPad 模拟器。JobsContactIndex、JobsMobileDB、JobsRustOCR、JobsSwiftUIMediaGrid 涉及混编、二进制或同级共享依赖，使用完整工作区构建。新增组件或修改依赖后，先按[官网说明](./.官网/README.md#sync)刷新依赖图，再运行 `ruby Bazel/registry.rb` 更新注册表。

**iOS 离线文字识别**　[OCR 构建规则](./BUILD.bazel)仅使用本仓的 SDK。在装有 Xcode 和 rustup 的 Mac 上，从仓库根执行 `./bazelw build //:ocr_ios` 可生成真机与模拟器库。需要替换本地 iOS SDK 时执行 `./bazelw run //:install_ocr`，旧产物备份到 SDK 下的 `.build-rust-ocr`。原宿主构建入口保持不变。

[项目官网](./.官网/index.html) · [交互体验](./.官网/index.html#lab) · [依赖数据](./.官网/Dependencies/graph.json) · [更新及校验](./.官网/README.md) · [项目规约](./AGENTS.md) · [Pages 目标地址](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/)

<span id="component-sites"></span>**[SwiftUI/JobsSwiftModules](./JobsSwiftModules/.官网/index.html)** · [在线组件目录](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/)　15 个本地组件和 6 个共享组件。可按用途或名称筛选，点击组件在新标签页打开官网或本工程的接入说明。共享站点依赖同级 Swift UIKit 工程。[目录与维护说明](./JobsSwiftModules/README.md)

**JobsSwiftUIBaseConfigDemo** 是面向 [**iOS**](https://developer.apple.com/ios/) 开发者的 [**SwiftUI**](https://developer.apple.com/xcode/swiftui/) 示例工程。你可以在「功能实验室」体验导航、媒体交互和本地存储，再从[功能清单](#swiftui-features)打开对应源码。

## 一、<span id="swiftui-project">工程信息</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **运行环境**　使用 [**Xcode**](https://developer.apple.com/xcode/) 运行示例。支持 iPhone 和 iPad，最低系统分别为 iOS 17.0 和 iPadOS 17.0。可选真机（`iphoneos`）或模拟器（`iphonesimulator`）。
在[项目入口](./项目入口/)的 [JobsSwiftUIBaseConfigDemo入口](./项目入口/JobsSwiftUIBaseConfigDemo入口/) 中打开工程。此应用单独构建，工作区和工程均为实体包。生成的 Bazel 工程也在同一目录，重新生成时会被覆盖。安装依赖和执行构建命令仍从仓库根目录开始。

- **工作区**　安装依赖后打开 [`项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace`](./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace)，选择 `JobsSwiftUIBaseConfigDemo` Scheme。在 iPad 上旋转屏幕或调整分屏宽度，进入「实用UI@Sys」中的「Sheet / Popover / FullScreenCover」检查浮层与关闭按钮。
- **工程配置**　在 [`项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj`](./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj) 中查看主应用的签名与构建设置。Bundle ID 为 `com.jobs.jobsswiftuibaseconfigdemo`。依赖与编译入口见 [Bazel 构建](#bazel)和[组件目录](./JobsSwiftModules/README.md)。
- **应用入口**　[`JobsSwiftUIBaseConfigDemoApp.swift`](./JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemoApp.swift) 创建窗口，[DemoHomeView](./JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) 管理导航栈。
- **功能实验室**　[DemoListView](./JobsSwiftUIBaseConfigDemo/DemoListView.swift) 展示分组列表，[DemoGalleryGrid](./JobsSwiftUIBaseConfigDemo/Demos/Section@组件速览/DemoGalleryGrid.swift) 提供网格速览。两种入口都通过 [DemoFeature](./JobsSwiftUIBaseConfigDemo/DemoFeature.swift) 打开[示例页面](./JobsSwiftUIBaseConfigDemo/Demos/)。
- **跨端通信**　从「实用UI@Sys」打开 [Flutter 双向通信](./my_flutter/README.md)、[Unity as a Library](./Unity/README.md) 或 [SwiftUI ↔ JavaScript](#web-bridge)。不需要准备外部引擎时，直接从本地网页体验发送和回传。[控件封装与三种接入方式](#swiftui-bridges)
- [**JobsRemoteKits**](<./.项目相关报告/App骨架功能盘点.md#jobs-remote-kits>)　首页「实用UI@Sys」或「组件速览」打开离线练习。开始共享后点画布验证拦截，申请控制并允许 30 秒，再次点击查看坐标。收回后仍可观看，停止共享清空画布。只操作练习画面。
- **最近使用**　[DemoRecentHistory](./JobsSwiftUIBaseConfigDemo/DemoRecentHistory.swift) 按功能 ID 去重并保存最近打开的 30 项。[DemoRecentListView](./JobsSwiftUIBaseConfigDemo/DemoRecentListView.swift) 从侧滑菜单打开。
- **依赖管理**　[**CocoaPods**](https://cocoapods.org/) 从 [Podfile](./Podfile) 加载 [Podfile.deps](./Podfile.deps)。除本仓组件和公共依赖外，还需要同级 <u>[**Swift**](https://www.swift.org/)</u> [UIKit 工程](https://github.com/JobsKits/JobsSwiftBaseConfigDemo) 的共享组件。版本与用途见[直接依赖清单](#statistics-dependencies)。
- **本地组件**　[侧滑菜单](./JobsSwiftModules/JobsSwiftUISideDrawer@Pods/)、[独立搜索](./JobsSwiftModules/JobsSwiftUISearcher@Pods/)、[认证卡片](./JobsSwiftModules/JobsSwiftUIAppDoor@Pods/)和[离线数据库](./JobsSwiftModules/JobsMobileDB@Pods/README.md)可分别接入。[调试面板](./JobsSwiftModules/JobsSwiftUIDebugPanel@Pods/README.md)仅在 Debug 构建中启用。
- **安装脚本**　[安装脚本](./Scripts/ScriptsByPods/)在下载前检查网络并选择依赖源。[JobsSwiftUICodeGraphHook](./Scripts/ScriptsByPods/JobsSwiftUICodeGraphHook/) 负责接入安装流程，集成完成后可按提示用 [**CodeGraph**](https://github.com/colbymchenry/codegraph) 生成代码地图。
- **父仓检出**　[JobsBaseConfig](https://github.com/JobsKits/JobsBaseConfig) 在 [`.gitmodules`](https://github.com/JobsKits/JobsBaseConfig/blob/main/.gitmodules) 中将 `main` 分支登记到 `JobsBaseConfig@JobsSwiftUIBaseConfigDemo`。子仓相对地址 `../JobsSwiftUIBaseConfigDemo.git` 按父仓远端解析。复现父仓版本时，子仓须包含父仓锁定的提交。
  - 通过 SSH 从 [GitHub 父仓](https://github.com/JobsKits/JobsBaseConfig) 检出时，子仓为 [`git@github.com:JobsKits/JobsSwiftUIBaseConfigDemo.git`](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo)。
  - 通过 SSH 从 [Gitee 父仓](https://gitee.com/JobsGo/JobsBaseConfig) 检出时，子仓为 [`git@gitee.com:JobsGo/JobsSwiftUIBaseConfigDemo.git`](https://gitee.com/JobsGo/JobsSwiftUIBaseConfigDemo)。

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、入口流程 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

第一次使用，先按[运行方式](#swiftui-run)启动应用。点首页右上角的省略号，搜索「消息」，分别打开「一般站内信」和「进阶系统消息」，对比列表跳转与模态展示。

```mermaid
flowchart TD
    A["JobsSwiftUIBaseConfigDemoApp"] --> B["DemoHomeView / NavigationStack"]
    B --> F["DemoListView：实用UI@Sys、组件速览"]
    F --> I["DemoFeature"]
    F --> DB["数据库 → databaseFeatures"] --> I
    F --> Q["右上菜单 → 搜索 Demo → DemoSearchView"]
    Q --> I
    F --> D["左上菜单 / 左缘拖动 → JobsSwiftUISideDrawer"]
    D --> R["最近使用"]
    D --> S["设置"]
    D --> H["关于"]
    R --> I
    I --> J["destination → 对应页面"]
    J --> K["JobsSwiftModules 本地组件或 Persistence 存储层"]
```

- `JobsSwiftUIBaseConfigDemoApp` 使用 `WindowGroup` 加载 `DemoHomeView`。
- `DemoHomeView` 使用类型化路径管理首页、搜索和侧滑目的页。菜单先收起，再进入选中页面。
- `DemoListView` 将数据库入口、常规 Demo 行与速览网格分开。分组和普通行的排序分别持久化，网格按 `DemoFeature.allCases` 展示。
- `DemoFeature` 是 Demo 注册表，集中维护功能名、描述、图标和目标页面。
- 页面按 `Demos/Section@…` 归类。九宫格、朋友圈和头像轮播在主工程下有独立目录，数据库的视图与存储层分开维护。
- Debug 的 App 通过 `@UIApplicationDelegateAdaptor` 配置调试 Pod，并用 `.jobsSwiftUIDebugPanel()` 绑定业务场景。调试浮层使用独立导航栈，业务页保留原导航状态。

## 三、<span id="swiftui-features">功能清单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

从列表、搜索结果或组件速览打开同一项时，会进入同一个页面。下表按 [DemoFeature](./JobsSwiftUIBaseConfigDemo/DemoFeature.swift) 列出入口和对应源码，调试面板只在 Debug 下显示。

| 功能名 | 演示内容 | 对应文件 |
| --- | --- | --- |
| `Text / Label / Image` | 文本、`Label`、SF Symbols 与基础图片展示 | [TextImageDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/TextImageDemoView.swift) |
| `Button / Menu / ControlGroup` | 按钮样式、菜单、按钮组和角色按钮 | [ButtonMenuDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/ButtonMenuDemoView.swift) |
| `TextField / SecureField / TextEditor` | 单行输入、密码输入、多行文本和键盘焦点 | [InputFieldsDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/InputFieldsDemoView.swift) |
| `Toggle / Slider / Stepper` | 开关、滑杆、步进器等数值交互 | [ControlValuesDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/ControlValuesDemoView.swift) |
| `Picker / DatePicker / ColorPicker` | 分段选择、滚轮选择、日期和颜色选择 | [PickersDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/PickersDemoView.swift) |
| `ProgressView / Gauge` | 进度条、加载指示器、线性 Gauge 和自定义圆形 Gauge | [ProgressGaugeDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/ProgressGaugeDemoView.swift) |
| `List / Form / Section` | 列表、表单、分组和只读信息行 | [ListFormDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/ListFormDemoView.swift) |
| `NavigationStack / Toolbar` | 导航推出、工具栏按钮和层级页面 | [NavigationDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/NavigationDemoView.swift) |
| `Directional Push VC` | 从上、下、左、右四个方向按百分比 Push 页面 | [DirectionalPushDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/DirectionalPushDemoView.swift) |
| `Alert / ConfirmationDialog` | 系统弹窗、确认弹窗和破坏性操作 | [AlertDialogDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/AlertDialogDemoView.swift) |
| `Sheet / Popover / FullScreenCover` | 模态页面、浮层和全屏展示 | [PresentationDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/PresentationDemoView.swift) |
| `ScrollView / LazyVGrid / Grid` | 滚动容器、自适应网格和新式 `Grid` | [LayoutDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/LayoutDemoView.swift) |
| `TabView 分页` | 分页 `TabView` 和索引切换 | [TabPageDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/TabPageDemoView.swift) |
| `DisclosureGroup / OutlineGroup` | 折叠分组和树形结构 | [DisclosureOutlineDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/DisclosureOutlineDemoView.swift) |
| `AsyncImage / Link / ShareLink` | 远程图片、外链打开和系统分享 | [AsyncLinkShareDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/AsyncLinkShareDemoView.swift) |
| `Animation / Transition` | 状态驱动动画、转场和显隐 | [AnimationDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/AnimationDemoView.swift) |
| `Timer 定时器` | 非 UI 控件：`Timer.publish`、`autoconnect` 和 `onReceive` | [TimerDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/TimerDemoView.swift) |
| `语音消息与倍速播放` | 录音、播放、波形拖动和倍速切换 | [JobsVoicePlaybackDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@语音消息播放/JobsVoicePlaybackDemoView/JobsVoicePlaybackDemoView.swift) |
| `消息` | 一般站内信的导航跳转与进阶系统消息的模态展示 | [JobsMessageListDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsMessageListDemoView.swift) |
| `联系人字母索引` | 长按或滑动字母条定位分组 | [JobsContactIndexDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsContactIndexDemoView.swift) |
| `下拉头像为轮播图` | 更换头像，横滑预览历史图片与视频 | [JobsAvatarHistoryDemoView.swift](./JobsSwiftUIBaseConfigDemo/JobsAvatarHistoryDemoView/JobsAvatarHistoryDemoView.swift) |
| `九宫格` | 添加图片或视频，拖动换位、删除和全屏预览 | [JobsMediaGridDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demo@九宫格/JobsMediaGridDemoView/JobsMediaGridDemoView.swift) |
| `朋友圈` | 图文动态、展开正文、点赞与评论 | [JobsMomentsDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demo@朋友圈/JobsMomentsDemoView/JobsMomentsDemoView.swift) |
| `登录与注册` | 账号候选、模式切换和找回密码，验证码仅用于本地演示 | [JobsAppDoorDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsAppDoorDemoView.swift) |
| `长按 Cell 菜单` | 预览列表项、选用或复制名称 | [CellContextMenuDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/CellContextMenuDemoView.swift) |
| `打开外部 URL` | 用系统浏览器打开官网或输入的网址 | [ExternalURLDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/ExternalURLDemoView.swift) |
| [Flutter 双向通信](./my_flutter/README.md) | 弹出编辑页，按本次请求 ID 接收修改后的文本 | [JobsFlutterDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Flutter/JobsFlutterDemoView/JobsFlutterDemoView.swift) |
| [Unity as a Library](./Unity/README.md) | 检查框架和场景数据，真机全屏启动、收发消息和返回 | [JobsUnityDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnityDemoView/JobsUnityDemoView.swift) |
| [SwiftUI ↔ JavaScript](#web-bridge) | 向本地网页发送文本，点网页按钮回传并累计次数 | [WebBridgeDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgeDemoView.swift) |
| `WebSocket 双向通信` | 局域网连接、双向收发文本和断开 | [WebSocketDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebSocketDemoView/WebSocketDemoView.swift) |
| `PDF 预览` | 加载本地文档并滚动阅读 | [PDFPreviewDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/PDFPreviewDemoView.swift) |
| `界面环境变化` | 观察明暗、布局和动态字号变化 | [TraitChangeDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/TraitChangeDemoView.swift) |
| `约束动画` | 位置、尺寸与对齐方式切换 | [ConstraintAnimationsDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/ConstraintAnimationsDemoView.swift) |
| `倒计时按钮` | 配置起止秒数和前后缀 | [CountdownButtonDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/CountdownButtonDemoView.swift) |
| `Rust OCR 离线识别` | 从图片识别文字，需先构建本地 OCR 核心 | [RustOCRDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/RustOCRDemoView.swift) |
| `JobsRemoteKits` | 离线练习共享、控制授权和撤回 | [JobsRemoteDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@JobsRemoteKits/JobsRemoteDemoView.swift) |
| `应用间跳转` | 打开同一设备上已安装的其他 Demo App | [AppJumpDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@应用间跳转/AppJumpDemoView/AppJumpDemoView.swift) |
| `FMDB 本地数据库` | 使用 FMDB 执行参数化 SQLite 增删改查 | [FMDBDemoStore.swift](./JobsSwiftUIBaseConfigDemo/Persistence/FMDBDemoStore/FMDBDemoStore.swift) |
| `Realm 本地数据库` | 使用 Realm 对象查询、写事务和本地文件 | [RealmDemoStore.swift](./JobsSwiftUIBaseConfigDemo/Persistence/RealmDemoStore/RealmDemoStore.swift) |
| [**JobsMobileDB**](<./JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/README.md>) | 离线发消息、重开恢复、重复确认、事务回滚、分页和独立压测 | [JobsMobileDBDemoView.swift](<./JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/JobsMobileDBDemoView/JobsMobileDBDemoView.swift>) |
| `Core Data 本地数据库` | 真实模型、SQLite 增删改查、错误重试与持久恢复 | [CoreDataDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/CoreDataDemoView.swift) |
| `SwiftUI Debug 调试面板` | Debug 圆形悬浮按钮、环境选择、顺序动作、真实 `GET /get` 与失败回退 | [JobsSwiftUIDebugPanelDemoView.swift](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsSwiftUIDebugPanelDemoView.swift) |

## <span id="jobs-toc-heading-5" data-jobs-toc="v2">四、重点实现 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">4.1、侧滑菜单与独立搜索 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`JobsSwiftUISideDrawer` 接收打开状态绑定、手势配置、菜单和主内容。功能实验室使用左侧半屏，允许首页左缘拖动打开。内容默认跟随移动，可在「设置」切为固定，选择跨启动恢复。

`JobsSwiftUISearcher` 提供独立搜索界面。App 适配层提供 Demo 注册项和目标路由，标题、副标题命中按生效主题高亮。输入词即时匹配，提交或选择结果后保存到搜索历史。历史默认空，保留最近 20 条，可删除单条或清空。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">4.2、列表推出 Demo 页面 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

普通列表和组件速览通过 `DemoHomeRoute.feature` 使用同一导航栈。实际显示目标页时写入最近历史。

```swift
NavigationLink(value: DemoHomeRoute.feature(feature)) {
    DemoFeatureRow(feature: feature)
}
```

首页列表支持长按 cell 后拖拽排序，排序结果通过 `AppStorage` 写入 `UserDefaults`。再次进入 `DemoListView` 时，会优先读取已保存顺序；新增 Demo 未出现在旧顺序里时会自动追加到列表末尾。

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">4.3、自定义双色圆形 Gauge <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`CustomCircularGaugeView` 用 `Circle().trim(...)` 分别绘制两段弧线：

- 已走过的弧线使用 `completedColor`，默认蓝色。
- 未走过的弧线使用 `remainingColor`，默认浅灰。
- 小圆点根据 `progress` 计算角度和坐标，跟随当前进度移动。

这个写法用于解决系统 `Gauge` 圆形样式不方便细分“走过 / 未走过”颜色的问题。

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">4.4、Timer 定时器 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`TimerDemoView` 使用 `Timer.publish(every:on:in:)` 创建发布器，并通过 `onReceive` 每秒更新页面状态：

```swift
private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
```

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">4.5、四向 Push 预览 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`DirectionalPushDemoView` 使用分段选择控制 Push 方向，使用 `Slider` 控制 Push 百分比，并在预览区域模拟从上、下、左、右四个方向进入目标 VC 页面。

### 4.6、<span id="swiftui-debug-panel">Debug 环境与动作</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

圆形 `UIButton` 由 `UIViewRepresentable` 桥接，只显示本地打包背景图，点击推出工具 `List`，首项固定为“App 环境切换”，再按 `byActions` 数组顺序展示“SwiftUI 调试面板使用示例”和“查看当前环境”。入口保留在调试导航栈上方，菜单、环境页和使用示例中再次点击均关闭面板，返回打开前的业务页面；重新打开回到工具列表，保留业务导航状态与所选环境。入口支持单指拖动并钳制在安全区域，旋转后按相对位置重算；拖动不会额外触发点击或长按。长按隐藏当前进程全部按钮，前后台切换保持隐藏，重新启动 App 恢复。

根视图修饰符观察宿主真实 `colorScheme`，浮窗及已打开的工具页、环境页同步使用宿主主题。在应用设置中选择“跟随系统／白天／黑夜”，App 根视图以 `preferredColorScheme` 消费该演示偏好；跟随系统时保留实时系统变化。调试 Pod 不新增公开主题 API，也不读取宿主偏好键。

`JobsSwiftUIDebugAppDelegate` 使用 `byIdentifier`、`byTitle`、`byBaseURL` 配置“本地 Mock / 公共测试 / 联调测试”三组环境，默认地址依次为 `http://127.0.0.1:18080`、`https://httpbin.org`、`https://postman-echo.com`。选择标识写入 `UserDefaults`，启动时恢复；回调更新 Demo 的网络配置。

Demo 进入或重新请求时真实访问当前环境 `GET /get`，超时 3 秒，先显示本地示例，请求成功后使用服务器 JSON，失败或解析无效继续使用本地示例，重试成功自动恢复真数据。环境变更取消旧任务，避免旧环境响应覆盖新页面。真机使用本地 Mock 时需配置可访问的开发机 IP。

默认弱网项按能力边界省略。设备级弱网使用 Apple [**Network Link Conditioner**](https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/On_Demand_Resources_Guide/TestingPerformance.html) 的开发者设置。资源来源、许可、完整 DSL 与窗口穿透说明见 [调试 Pod README](./JobsSwiftModules/JobsSwiftUIDebugPanel@Pods/README.md)。

### <span id="jobs-toc-heading-12" data-jobs-toc="v2">4.7、全局语言、外观与本地图片 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

语言和主题从侧滑菜单进入「设置」后切换。`AppPreferences` 持久化选择，根视图应用 locale 与 `preferredColorScheme`，页面观察同一状态后即时更新文案；切换不会重建整个导航树或清空已输入的表单。语言支持跟随系统及简体中文、繁体中文、藏文、英文、日文、法文、西班牙文、德文、俄罗斯文、韩文；主题支持白天、黑夜、跟随系统。

[AppText.json](./JobsSwiftUIBaseConfigDemo/Resources/AppText.json) 按语言保存译文。`AppText.text` 查询全局语言，缺失时回退英文，再回退原键；`AppText.format` 保持参数占位。系统 API 名称保留原文。Debug Pod 通过 `.byTextProvider(AppText.text)` 共享宿主词库，语言改变后刷新已打开的工具页；Demo 页面不再提供独立外观或语言开关。

`AsyncImage` 示例继续异步加载远程图片；加载中与失败时使用本地 `JobsLogo`，并提供重新加载按钮。素材直接复用本仓已有 `icon.png`，打包到 `Assets.xcassets/JobsLogo.imageset`，离线可正常展示。列表无搜索结果时提供完整空态与清除搜索入口。共用深蓝强调色保持按钮与白字对比，各系统控件仍保留原生行为。

### 4.8、<span id="swiftui-home">首页交互与世界时钟</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **分组**　在右上角菜单中展开或收起全部分组。「设置」中的「返回首页时收缩分组」默认开启，关闭后从示例返回会保留展开状态和滚动位置。
- **浮钟**　短按进入世界时钟，原地长按 0.5 秒后松手可隐藏，长按后移动 8 pt 即可拖动，松手吸附到最近的边缘。可在设置中重新开启。应用会记住显隐选择，位置只在当前页面保留。
- **世界时钟**　当前时区置顶，下方按 UTC 偏移列出代表城市，包含半小时和四十五分钟时区。切换 12 小时制后显示 AM／PM，首页浮钟仍按 24 小时制显示。页面仅在前台可见时计时。
- **应用间跳转**　在「实用UI@Sys → 应用间跳转」打开同一设备上的 [Objective-C](https://github.com/JobsKits/JobsOCBaseConfigDemo)、[UIKit](https://github.com/JobsKits/JobsSwiftBaseConfigDemo) 或 [Flutter](https://github.com/JobsKits/JobsFlutterBaseConfigDemo) 示例。其他应用可用 `jobsswiftuidemo://launch` 唤起本工程，桌面「功能实验室」小组件也可直达首页。

### 4.9、<span id="swiftui-examples">媒体、存储与联调示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **媒体交互**　在「九宫格」添加照片或视频，长按拖动可换位或删除，点按进入全屏预览。「朋友圈」复用[媒体网格](./JobsSwiftModules/JobsSwiftUIMediaGrid@Pods/README.md)，还可展开正文、点赞和评论。「下拉头像为轮播图」支持换头像和[横滑预览](./JobsSwiftModules/JobsSwiftUIAvatarHistory@Pods/README.md)。在[语音消息](./JobsSwiftModules/JobsSwiftUIVoicePlayback@Pods/README.md)中可录音、拖动波形定位和切换倍速。
- **消息与联系人**　「一般站内信」使用原生列表，「进阶系统消息」通过模态页面打开[表格组件](./JobsSwiftModules/JobsAdvancedMessageList@Pods/README.md)。搜索[联系人字母索引](./JobsSwiftModules/JobsContactIndex@Pods/README.md)，按住右侧字母条滑动可定位分组。
- **本地存储**　分别用 [**FMDB**](https://github.com/ccgus/fmdb)、[**Realm**](https://github.com/realm/realm-swift) 和 [**Core Data**](https://developer.apple.com/documentation/coredata) 新增、重命名和删除记录，重启后核对保存结果。可对照[存储实现](./JobsSwiftUIBaseConfigDemo/Persistence/)查看参数绑定、对象写入和模型保存的区别。
- **离线消息**　在 [JobsMobileDB](./JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/README.md) 生成 1,000 条样例，再离线发送一条。重启后待发应为 1。点「重复确认两次」，待发变为 0，已发送变为 1，总数保持 1,001。演示库以明文保存数据，请只用样例。
- **双向通信**　启动[局域网联调终端](https://github.com/JobsKits/JobsBaseConfig/blob/main/README.md#websocket-lan-chat)，搜索「WebSocket 双向通信」。默认地址为 `ws://192.168.1.15:8765`，断开时可改为终端显示的地址。允许本地网络访问后连接，先在手机发送，再从终端回复。参见[连接管理](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebSocketDemoConnection/WebSocketDemoConnection.swift)和[收发巡检](./Scripts/ScriptsByDevTools/【MacOS】🧪iOS自动巡检.command/README.md#websocket-inspection)。

### 4.10、<span id="swiftui-bridges">控件封装与跨端通信</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftUIControls](./JobsSwiftUIBaseConfigDemo/JobsSwiftUIControls/JobsSwiftUIControls.swift) 在主应用内扩展 `View`。例如，Flutter 的「发送给 Flutter」用 `.byPrimaryAction()`，Unity 把可启动状态与非空输入传给 `.byPrimaryAction(enabled:)`。输入框用 `.byField` 指定提交动作，按下键盘完成键收起焦点。[实用 UI 目录](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/README.md#swiftui-controls)列出五个修饰符的参数和默认值。

| 打开示例 | 先准备 | 怎样确认回传 |
| --- | --- | --- |
| [**Flutter**](https://flutter.dev/) 双向通信 | 按[模块指南](./my_flutter/README.md)在工程根目录运行 `ruby my_flutter/prepare.rb`，再编译 Debug 模拟器或真机宿主 | 点「发送给 Flutter」，把 `Hello, Jobs!` 改成 `2026`，点「返回 SwiftUI」。原页应显示 `2026`。重新打开后点「取消」不会回传 |
| [**Unity**](https://docs.unity3d.com/es/current/Manual/UnityasaLibrary-iOS.html) as a Library | 按[场景指南](./Unity/README.md)挂载 `JobsBridge` 和 iOS 插件，把含匹配 Data 的真机框架放进 `Frameworks/` | 在真机点「启动 Unity」，场景就绪后自动发送 `Hello, Unity!`。核对回传后可重发，点「返回 SwiftUI」卸载。模拟器只提供检查页 |
| [SwiftUI ↔ JavaScript](#web-bridge) | 使用内置网页和系统 [**WebKit**](https://developer.apple.com/documentation/webkit)，无需外部服务 | 发出 `Hello, WebKit!` 后点网页上的「回传给 SwiftUI」，连续点两次核对同一条消息的计数 |

#### 4.10.1、<span id="web-bridge">本地网页双向通信</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

1. [页面](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgeDemoView.swift)用 `@StateObject` 持有会话。[WebBridgePage](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgePage.swift) 创建使用非持久化数据存储的 `WKWebView`，在主框架注册 `jobsWebBridge`，加载文件中内置的 HTML。语言和明暗切换通过 `window.configure` 更新。
2. 输入非空文本，最多 200 个 UTF-16 码元。点「发送到网页」后，[WebBridgeSession](./JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgeSession.swift) 用 `callAsyncJavaScript` 将编号和原文作为参数交给 `window.receive`。出现 `JavaScript #1` 表示网页已收到第 1 条消息。
3. 点网页按钮后，脚本调用 `window.webkit.messageHandlers.jobsWebBridge.postMessage`。宿主核对来源、主框架、编号和原文，显示 `#1 · ×1` 及原文，再把次数回给网页。重新发送会换编号并重置计数。
4. 加载或发送超过 10 秒可点「重新加载」。退出时移除消息处理器和注入脚本，停止加载并取消计时。[官网体验](./.官网/index.html#lab/webBridge)只模拟操作步骤。

## <span id="jobs-toc-heading-17" data-jobs-toc="v2">五、项目配置支持 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-18" data-jobs-toc="v2">5.1、当前定位 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`Podfile` 存在是为了和兄弟工程保持一致的工程维护入口：

- `Podfile` 负责安装前网络适配和公共源选择、CocoaPods 基础配置、加载 `Podfile.deps`、挂载 `post_integrate` 脚本。
- `Podfile.deps` 声明 `JobsSwiftUIBaseConfigDemo` target、`JobsMobileDB` 离线数据库、`JobsSwiftUICodeGraphHook` 脚本锚点及仅 Debug 生效的 `JobsSwiftUIDebugPanel` 本地 Pod。
- `JobsSwiftUIDebugPanel` 的菜单、环境页、自定义页面全部使用 SwiftUI，只用原生窗口桥接实现浮层；Release 的 import、AppDelegate、根视图修饰符和 Demo 入口均通过条件编译移除。
- `JobsSwiftUICodeGraphHook` 只用于让 CocoaPods 完整走 install 生命周期，不在 SwiftUI Demo 业务代码中 `import`。
- `Scripts/ScriptsByPods/【MacOS】codegraph_init.command` 在依赖完成集成后由 `post_integrate` 前台调用，经确认生成或更新 `.codegraph/codegraph.db`。
- `Scripts/ScriptsByPods/【MacOS】codegraph_export_md.command` 从数据库导出 `.codegraph/codegraph.md/`。

### <span id="jobs-toc-heading-19" data-jobs-toc="v2">5.2、安装与构建自动挂载脚本 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[工程脚本总览](./Scripts/README.md)集中列出 CocoaPods、开发工具和 [AI Skills 安装入口](./Scripts/ScriptsByAI.command/README.md)。普通 `pod install` 完成集成后，`post_integrate` 同步调用一次 `Scripts/ScriptsByAI.command/ScriptsByAI.command --yes`。它在本工程安装选定的 Skills，输出随安装终端显示。`pod update`、基础模式和 `JOBS_SKIP_AI_SKILLS=1` 跳过这一步。缺少入口、依赖或安装失败时会给出提示，已有的 CocoaPods 集成结果继续保留。

| 入口 | 挂载与行为 | 产物、依赖与失败边界 |
| --- | --- | --- |
| [Flutter 准备与嵌入](./my_flutter/prepare.rb) | 主应用按[本地配置](./my_flutter/JobsFlutter.xcconfig)追加匹配的框架路径。在 [Embed Optional Runtimes](./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj) 用系统 Ruby 执行 `--embed`，只读取已准备的本地缓存 | 模拟器 Debug 用调试包，真机使用预编译包。缓存缺失或模拟器 Release 保留说明页。源码与缓存不符时中止，按[接入指南](./my_flutter/README.md)重新准备 |
| [Unity 嵌入](./Unity/embed.rb) | 同一阶段运行，只为真机复制、按宿主配置签名并校验 `UnityFramework.framework`。Debug 缺本仓包时可取相邻 Flutter 靶场样例，Release 只取本仓包 | `JOBS_SKIP_UNITY=1` 跳过并清理上次嵌入的包。真机缺包或校验失败默认警告，`JOBS_REQUIRE_UNITY=1` 要求有效包。详见[构建条件](./Unity/README.md#runtime) |
| [网络适配包](<./Scripts/ScriptsByPods/【MacOS】🌐CocoaPods网络适配.command/README.md>) | Podfile 顶部、选源前同步执行；仅真实 `pod install` / `pod update` 查询 Git tag，优先验证显式代理或复用原链路，必要时并发测试系统已启用的 HTTPS / HTTP / SOCKS 代理 | 复用 Ruby、Git 与 `scutil`；只修改当前进程环境及子进程继承值，退出时恢复，不写全局代理、Git 配置或 shell profile；摘要在安装终端，所有链路失败时告警并继续原流程 |
| 同包 `jobs_cocoapods_download_fallback.rb` | 仅安装 / 更新时注册；原 Git 下载因网络失败时，对已核验 `AMPopTip 4.12.0` 尝试同一固定提交的官方归档 | 不变更 Pod 声明、版本、校验和或锁对象；其它版本 / 仓库、分支、认证错误不回退；兼容基线 CocoaPods `1.17.0` / downloader `2.1`，未知 API 告警跳过；本工程当前不依赖 AMPopTip |
| [公共源选择包](<./Scripts/ScriptsByPods/【MacOS】🌐CocoaPods源自动选择.command/README.md>) | Podfile 在 `source` 声明前同步测试官方 CDN 与 Git Specs；优先使用锁文件里的公开 Pod 样本，无样本时用内置公开规格 | 复用 zsh、curl、Git；保留私有源与锁定版本，不主动重写磁盘锁文件；双源失败时尝试原有效 Git 缓存或回用 CDN，交回 CocoaPods；脚本缺失 / 异常告警回用 CDN |
| [恢复 Xcode PIF 构建会话](<./Scripts/ScriptsByPods/【MacOS】🧹恢复Xcode PIF构建会话.command/README.md>) | `pod install` 在 `post_integrate` 先同步执行 `--pod-install-hook`，Bazel 准备依赖时跳过 | 遇到活动构建时最多等待 30 秒。空闲后同步回收当前用户在所选 Xcode 中的空闲 GUI 构建服务，并用 `xcodebuild -list` 验证工作区。等待超时或恢复失败时安装返回非零，诊断写入系统临时目录 |
| `./Scripts/ScriptsByPods/【MacOS】codegraph_init.command/【MacOS】codegraph_init.command` | 成功集成后在 `post_integrate` 用 `/bin/zsh` 前台调用，明确传入工程根目录并继承当前键盘输入；工程锁控制并发 | 展示自述并确认后体检、经选择补齐工具链、生成 / 刷新 `.codegraph/codegraph.db` 并导出 `.codegraph/codegraph.md/`；等待结束显示真实结果，`JOBS_SKIP_CODEGRAPH=1` 跳过，失败告警但不改变 CocoaPods 已完成的安装结果 |

终端、Finder 右键 Pod Install 和 Xcode Behaviors 共用 Podfile 收尾。工作区集成完成后自动解锁，无须再次确认。纯净模式、跳过可选任务及无交互终端都照常执行。遇到活动构建时最多等待 30 秒，空闲后自动继续。等待超时或恢复失败时，安装返回非零并显示诊断。

上述网络逻辑放在 Podfile 中，终端以及将来调用该 Podfile 的手动安装入口都会生效，无须为每个入口另配代理。查询命令不发送网络探测；Specs 可达不代表所有源码地址可达。缺少可用代理且 Git / 官方归档均受限时，安装仍可能失败。`--no-repo-update` 不关闭前置探测，也不保证完全离线；`--deployment` 保留原有严格锁文件校验。

CodeGraph 收尾与终端共用输入，先显示内置自述并等待回车，具体工具安装 / 升级和地图更新按脚本提示选择；`CODEGRAPH_AUTO_INIT`、`JOBS_POD_INSTALL_HOOK` 和 `JOBS_SKIP_README` 不能代替用户确认。完整体检包括系统 Shell / curl / Git / CLT、Brew 版本 / 配置 / doctor、Node.js 实际执行与 npm 配置、SQLite、CLI 子命令及隔离样例建图，再检查目标状态 JSON 的工程路径和完整性。Homebrew 没有该官方 [**CodeGraph**](https://github.com/colbymchenry/codegraph) 对应 formula；缺失或损坏的 Node/npm 经确认后优先通过 [**Homebrew**](https://brew.sh/) 的 `node@24` 补齐，CLI 使用官方 npm 包 `@colbymchenry/codegraph` 安装到用户独立前缀，安装前展示来源。已有健康工具复用，旧索引按实际能力与完整性检查决定更新或确认重建，不能把不完整状态当成功。重复任务由 `.codegraph/.jobs-update.lock` 工程锁处理。

Homebrew 尚未安装时，安装位置页按 `←` 返回安装确认页，安装确认页按 `←` 返回自述。 复用已有 Homebrew 时，首次软件源更新选择也可以返回自述。已发现旧索引需要全量重建时，可在精确 `YES` 提示按 `←` 返回地图更新选择。已经尝试增量同步后出现的失败确认沿用恢复流程。

CodeGraph 状态 JSON 在终端按字段分行并以两个空格缩进，原始 JSON 保留于系统临时目录的 `codegraph_init.<工程摘要>.log`。目标索引完整且通过校验时，`index.filesWithParseErrors` 大于零会显示解析告警，之后仍可按提示选择导出。索引未完成、仍有待处理变更或状态校验失败时，本次地图流程报错并停止导出。详见[CodeGraph 初始化说明](./Scripts/ScriptsByPods/【MacOS】codegraph_init.command/README.md)。

| `JOBS_POD_INSTALL_INTERACTION` | 收尾行为 |
| --- | --- |
| `interactive`（默认） | 在真实终端保留自述和业务选择；无 TTY 明确跳过辅助写任务，不把管道输入当授权 |
| `check-only` | 只读体检，不安装、不建图或导出；兼容 `JOBS_POD_INSTALL_POST_SCRIPTS_CHECK_ONLY=1` |
| `skip` | 跳过 CodeGraph 辅助任务 |

`JOBS_POD_INSTALL_PURE=1` 或 `JOBS_POD_INSTALL_SKIP_EXTERNAL_SCRIPTS=1` 同样跳过 CodeGraph。显式 `JOBS_POD_INSTALL_OFFLINE=1` 或 `CODEGRAPH_ALLOW_INSTALL=0` 禁止工具安装，已有健康工具仍可在确认后更新本地地图。

日常命令保持 `pod install`。`JOBS_POD_NETWORK_ADAPT=0` 关闭代理适配，`JOBS_POD_GITHUB_ARCHIVE_FALLBACK=0` 关闭白名单归档回退；`JOBS_SPECS_SOURCE=auto` 默认实测，也可设为 `cdn` / `git` 固定来源并继续报告测试结果。Git 单轮默认超时 `6` 秒，Specs 每条候选默认 `8` 秒，具体配置见两个包的 README。

自动选源时，大陆出口优先使用本机已登记且样本匹配的[清华 Specs 镜像](https://mirrors.tuna.tsinghua.edu.cn/help/CocoaPods/)和可用 CDN。境外和地区未知时，只比较官方 CDN 与 GitHub。即使官方超时或不可用，也不会自动探测本机已登记的大陆镜像。指定 `cdn` 或 `git` 时保持指定源。Git 引用探测达到 3 秒或失败时，若未指定代理，才并发比较系统已启用的代理。保留显式代理及空值。已审核的 GitHub 归档回退连续 12 秒低于 16 KiB/s 时停止，交回原 Git 错误。

选择官方 CDN 时，`Pod Install` 和 `Pod Update` 的基础、完整两种模式都支持请求级回退。若 `trunk` 下载规格遇到 HTTP/2 帧或流错误，CocoaPods 下次重试同一 URL 时改用 HTTP/1.1 新连接。终端和本次命令日志显示 `[Jobs Specs]` 提示。重试次数、私有源和锁文件校验沿用原规则，不重复执行安装或更新。

迁移工程需同时保留本工程 Podfile、上述工程内脚本包及锁文件；不引用兄弟工程绝对路径，不需要迁移临时日志。独立 `.command` 只读诊断入口先展示自述并等待回车，不触发安装。当前接入通过隔离网络、真实下载器夹具和完整 Podfile 只读解析验证，未执行真实 `pod install` 或构建。

```mermaid
flowchart TD
    A["pod install"] --> B["Load Podfile"]
    B --> N["同步验证已有网络与代理"]
    N --> R["注册已核验依赖归档回退"]
    R --> S["同步测试并选择公共 Specs 源"]
    S --> C["Load Podfile.deps"]
    C --> D["Target: JobsSwiftUIBaseConfigDemo"]
    D --> E["Debug: JobsSwiftUIDebugPanel"]
    E --> F["Local Hook Pod"]
    F --> G["post_install: patch build settings"]
    G --> H["post_integrate"]
    H --> PIF["自动解锁并验证 PIF"]
    PIF --> M{"辅助模式与终端"}
    M -->|interactive 且有终端| I["确认并前台执行 CodeGraph"]
    M -->|check-only| Q["只读体检"]
    M -->|skip 或无终端| X["跳过辅助写任务"]
    I --> J[".codegraph/codegraph.db"]
    I --> K[".codegraph/codegraph.md"]
```

#### 5.2.1、<span id="build-ipa-retention">真机 Run 构建后的 IPA 留存</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

主 App 的唯一 `Save Build IPA` 位于 [Build Phases](./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj) 最后，在 `[CP] Copy Pods Resources` 后调用 [IPA 留存脚本](./Scripts/ScriptsByDevTools/save_device_ipa_after_build.command/save_device_ipa_after_build.command)；完整说明见[脚本 README](./Scripts/ScriptsByDevTools/save_device_ipa_after_build.command/README.md)。这是主 App 构建阶段，真机 Run 触发构建后即可留存，不需要等 App 退出；它发生在 Scheme 后置动作和可能的测试之前，不能作为整个 Scheme 成功判据。

| 构建平台 | 项目根目录产物 | 使用边界 |
| --- | --- | --- |
| `iphoneos` | `./build/真机.ipa` | 需要有效签名身份和对应授权；安装范围取决于签名与描述文件，不替代 Archive / 正式分发导出 |
| `iphonesimulator` | `./build/模拟器.ipa` | 仅为模拟器 App 快照，可按需解压运行 `.app`，不能装到真机或用于商店分发 |

脚本在 build 外的临时目录创建标准 `Payload/<App>.app` 快照，保留 App 名称与资源结构。已有完整有效签名原样保留；未满足签名要求的真机快照按 Xcode 提供的身份补签，并完成严格验证后才压缩。签名、复制或压缩失败时保留旧包，不能用失败产物替换现有输出。

打包成功后清空 `./build/` 全部内容，包括隐藏文件、子目录及另一平台的 IPA，再写入本次唯一包；`build/` 只用于一次性产物，源码、原 App 和 DerivedData 必须放在外面。脚本拒绝清理符号链接 build 或含当前构建路径的 build。`clean`、非 iOS、Tests / Widget 不独立输出，测试若触发主 App 重建则按主 App 阶段更新。

Xcode 通过明确的 `XCODE_VERSION_ACTUAL` 和 `TARGET_BUILD_DIR` 识别构建上下文并自动执行；独立终端运行先展示自述并回车，再精确输入 `YES` 授权清理，仍需有效构建环境变量。无 TTY 且无 Xcode 构建上下文时拒绝写入。旧 `./Scripts/ScriptsByDevTools/save_device_ipa_after_build.sh` 仅保留转发兼容，不重复挂载。日志在 Xcode 输出与系统临时目录中的 `save_device_ipa_after_build.log` 同时可见。

已用临时 App、假签名器与系统压缩工具验证打包及失败保护分支，并核对唯一阶段的位置、输入与输出；未执行真实工程构建、开发者证书签名或真机安装。

#### <span id="jobs-toc-heading-21" data-jobs-toc="v2">5.2.2、Xcode 手动运行 Pod Install <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[当前工程通用入口](<./Scripts/ScriptsByPods/【MacOS@Xcode】🫘当前工程Pod Install.command/README.md>)随本工程保存在 `Scripts/ScriptsByPods/【MacOS@Xcode】🫘当前工程Pod Install.command/`，与其它安装辅助脚本一起复制即可。在 `Xcode → Behaviors → 🫘当前工程 · Pod Install` 手动调用；所有工程使用相同实现与同一菜单名称，不为工程增加专属菜单项。该入口只作手动动作和文件展示，不加入 App target、Podfile 钩子、Build Phase 或 Scheme 自动流程。

脚本优先读取本次 Xcode 工作区 / 工程路径，在当前工程与仓库边界内定位最近的 `Podfile`；没有上下文、没有 Podfile、生成依赖工程或明确非 iOS 声明时停止，不按历史工程猜测。终端先列出工程、Podfile 路径和两种模式的差异，等你选择时只提示一次按键。**直接回车启动基础安装，精确输入大写 `YES` 后回车启动完整流程。两种模式均会自动解锁 PIF。**其它输入、Ctrl+C 或输入结束（EOF）均取消；选择从真实终端的 `/dev/tty` 读取，确认前不运行 `pod` 或写安装日志。基础模式只运行 `pod install`，不先运行 `pod --version`，跳过附加网络 / 选源探测、源码归档回退和 CodeGraph 等可选辅助任务；正常依赖声明、`post_install` 内联工程配置和工程集成仍由 Podfile 执行，不代表无钩子或离线安装。完整模式保留原有 `pod --version` 检查与安装流程，辅助任务继续按目标 Podfile 的配置、既有环境开关及各自确认执行；`YES` 不代替子脚本的危险操作确认。

在支持彩色的交互终端中，Pod Install 和 Pod Update 的确认提示为红色加粗，成功的步骤整行显示为绿色加粗。最终结论按失败、跳过、成功的顺序判定，分别显示红色 `[ERROR]`、黄色 `[SKIP]`、绿色 `[OK]`，保留命令退出码。终端用绿色下划线标出下载源和代理地址，警告与错误行也保留这个标记。「下载出口」后紧跟的地址使用蓝色下划线。手动终端、Xcode、Sourcetree 与 Finder 的显示和纯文本日志规则见[终端输出说明](./Scripts/ScriptsByPods/jobs_pod_output.rb/README.md)。

两种模式均可能下载依赖、更新 `Pods/`、`Podfile.lock` 和工作空间，保留完整输出与真实退出码。基础模式只为本次 `pod install` 子进程设置 `JOBS_POD_INSTALL_PURE=1`、`JOBS_POD_INSTALL_SKIP_EXTERNAL_SCRIPTS=1`、`JOBS_POD_NETWORK_ADAPT=0` 和 `JOBS_POD_GITHUB_ARCHIVE_FALLBACK=0`；完整模式不注入这四项，不强制覆盖用户已有的禁用设置。入口不修改全局或父终端环境；确认后在系统临时目录建立独立 `jobs-xcode-pod-install.log.*`，多个工程互不覆盖。Xcode 成功打开终端仅代表入口已启动。

Xcode 的 Behaviors 由用户配置。安装脚本位于仓库根目录下的 `Scripts/ScriptsByPods/【MacOS@Xcode】🫘当前工程Pod Install.command/【MacOS@Xcode】🫘当前工程Pod Install.command`。本项目只有一个宿主，依赖清单仍在仓库根目录。换机时需重新登记行为。终端可用 `--xcode-path` 指定入口，加 `--check` 只读核对定位，不安装依赖或写入工程。

**Pod Update 对应入口**

[当前工程 Pod Update](<./Scripts/ScriptsByPods/【MacOS@Xcode】🫘当前工程Pod Update.command/README.md>)与 Pod Install 并列保存在 `Scripts/ScriptsByPods/【MacOS@Xcode】🫘当前工程Pod Update.command/`，内含自包含脚本及 README，随工程整体复制。空回车仅执行基础 `pod update`，精确输入大写 `YES` 才检查 `pod --version` 并走目标 Podfile 对 update 的现有完整流程；其它输入、EOF 或 Ctrl+C 取消。它不指定 Pod 名称，会按 Podfile 允许范围重新解析全部依赖，可能更新 `Pods/`、`Podfile.lock` 和工作空间。

单独运行 PIF 恢复脚本时，直接回车恢复，非空输入（含空格）或输入结束均取消本次恢复。CodeGraph 的选项单独占一行，输入时提示仍然可见。CodeGraph 工具维护与报告导出默认跳过，项目建图默认执行，全量重建仍须输入 `YES`。

基础更新复用上述四个进程级跳过开关，保留必要依赖声明与工程配置；完整更新保留已有环境开关、实际 update 钩子及子脚本确认，不强制触发仅限 install 的前置任务。入口不加入 App target、Podfile 钩子或构建动作；独立日志为系统临时目录的 `jobs-xcode-pod-update.log.*`，保留真实退出码。可用 `--check --xcode-path` 只读定位。

手动安装、更新和挂载辅助脚本的实际输入提示在交互终端整段红色加粗，读入前立即复位。Xcode 启动器捕获子进程日志时，已启用的辅助提示直接显示在当前终端，日志仍按纯文本写入。非 TTY、`NO_COLOR`、`TERM=dumb` 等环境沿用纯文本展示。

更新时选择 `Xcode → Behaviors → 🫘当前工程 · Pod Update`。更新脚本位于仓库根目录下的 `Scripts/ScriptsByPods/【MacOS@Xcode】🫘当前工程Pod Update.command/【MacOS@Xcode】🫘当前工程Pod Update.command`，定位规则与安装一致。完整参数见脚本包说明。

### <span id="jobs-toc-heading-22" data-jobs-toc="v2">5.3、脚本日志 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 日志 | 说明 |
| --- | --- |
| 安装终端中的 `[PodNetwork]` 摘要 | 本次链路验证与已核验归档回退结果；不打印代理凭据 |
| 系统临时目录中的 `jobs-cocoapods-source-<工程路径摘要>.log` | Podfile 自动选源测试日志，按工程路径隔离，运行时显示具体位置 |
| 系统临时目录中的 `jobs-cocoapods-network.log` | 独立网络诊断入口确认后覆盖的摘要日志 |
| 系统临时目录中的 `codegraph_init.<工程摘要>.log` | CodeGraph 前台初始化 / 同步日志；与安装终端同时显示，按工程路径隔离 |
| 系统临时目录中的 `codegraph_export_md.log` | Markdown 导出日志 |
| 系统临时目录中的 `save_device_ipa_after_build.log` | 主 App 最后构建阶段的 IPA 留存日志，与 Xcode 构建日志同时显示 |

### 5.4、<span id="markdown-toc-workflow">文档目录的源仓维护与首次克隆验收</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

目录转换能力统一在本仓的 [`.jobs-markdown-toc`](./.jobs-markdown-toc/README.md) 维护。本地编辑保留 `[toc]`，整文件暂存时生成按标题层级缩进的折叠目录，Git 对象保留发布形态；已配置驱动的克隆与拉取在检出时自动还原标签。

| 源仓文件 | 职责 |
| --- | --- |
| [MarkdownToc.mjs](./.jobs-markdown-toc/MarkdownToc.mjs) | `clean` / `smudge` 双向转换、只读验证与旧生成态的安全恢复 |
| [MachineRegistration.mjs](./.jobs-markdown-toc/MachineRegistration.mjs) | 从本仓部署可信机器副本，按本仓精确远端注册首次检出前的驱动，并提供独立撤回 |
| [fresh-clone.mjs](./.jobs-markdown-toc/tests/fresh-clone.mjs) | 验证全新克隆未运行 `install` 即为 `[toc]`，且 HEAD / 索引保留折叠目录、工作区干净 |

当前机器已为本仓注册条件驱动，直接克隆无需在下载目录再执行安装。其它未注册机器仍须先完成一次机器注册；仓库内的 `.gitattributes` 不会使 `.git/config` 随克隆传播，完整范围与撤回方式见[工具说明](./.jobs-markdown-toc/README.md#machine-first-clone)。

修改和修复落在本源仓；用户下载的实验副本作为首次检出验收样本，不对样本运行 `restore` 或直接改 README 后再宣称自动转换通过。源仓代码验证使用独立新目录，发布后的远端验收也使用新的普通克隆；未提交的源仓修改与远端已发布版本分别说明。

## 六、<span id="swiftui-run">运行方式</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先准备 [**Xcode**](https://developer.apple.com/xcode/) 和可用的 iOS 模拟器、[**CocoaPods**](https://cocoapods.org/)、Rust 1.92 或更新版本、Cargo 与 rustup。把 [UIKit 工程](https://github.com/JobsKits/JobsSwiftBaseConfigDemo) 放到本仓同级的 `JobsBaseConfig@JobsSwiftBaseConfigDemo/`。仅克隆 SwiftUI 仓会缺少 [Podfile.deps](./Podfile.deps) 引用的共享组件。需要与 CI 完全复现时，按[工作流](#swiftui-ci)指定的提交准备同级仓库。

首次运行或修改 [OCR 核心源码](./JobsSwiftModules/JobsRustOCR@Pods/Source/JobsOCR/README.md) 后，在仓库根目录先运行[本地构建器](./JobsSwiftModules/JobsRustOCR@Pods/Scripts/README.md)，再安装依赖。`libJobsOCRCore.a` 只在本机生成。编译前确认 `build/` 中没有需要保留的文件，自动打包成功后会替换其内容。

```shell
/bin/zsh ./JobsSwiftModules/JobsRustOCR@Pods/Scripts/BuildRustOCR.command --ios-only
pod install --deployment --no-repo-update
```

### <span id="jobs-toc-heading-25" data-jobs-toc="v2">6.1、使用 Xcode 运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

1. 使用 [**Xcode**](https://developer.apple.com/xcode) 打开工作区：

   ```shell
   open ./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace
   ```

2. 选择 `JobsSwiftUIBaseConfigDemo` Scheme。

3. 选择运行 iOS 17 或更高版本的模拟器。

4. 点击 Run。

需要复测交互时，使用 [iPhone 和 iPad 真机与模拟器巡检教程](./Scripts/ScriptsByDevTools/【MacOS】🧪iOS自动巡检.command/README.md)。巡检仅操作本工程已安装的应用，结果保存在脚本包内。其他工具见[开发脚本说明](./Scripts/ScriptsByDevTools/README.md)。

### <span id="jobs-toc-heading-26" data-jobs-toc="v2">6.2、使用命令行编译 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```shell
xcodebuild \
  -workspace ./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace \
  -scheme JobsSwiftUIBaseConfigDemo \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
build
```

### <span id="jobs-toc-heading-27" data-jobs-toc="v2">6.3、生成 CodeGraph <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

首次需要 CocoaPods 工作区或需要刷新 `.codegraph` 时，在工程根目录执行：

```shell
pod install
```

执行后会生成 / 更新：

- `./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace`
- `./Pods/`
- `./Podfile.lock`
- `./.codegraph/`

`Pods/` 是 CocoaPods 生成物，不修改其中源码；业务调试源码维护在 `./JobsSwiftModules/JobsSwiftUIDebugPanel@Pods/`，脚本锚点维护在 `./Scripts/ScriptsByPods/JobsSwiftUICodeGraphHook/`。仅安装和编译验证、不刷新索引时使用 `JOBS_SKIP_CODEGRAPH=1 pod install --no-repo-update`。

### <span id="jobs-toc-heading-28" data-jobs-toc="v2">6.4、自动输出构建产物 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

主 App 最后一个 Build Phase `Save Build IPA` 调用 [save_device_ipa_after_build.command](./Scripts/ScriptsByDevTools/save_device_ipa_after_build.command/save_device_ipa_after_build.command)，旧 [.sh 入口](./Scripts/ScriptsByDevTools/save_device_ipa_after_build.sh)保留转发。默认随 iOS App 构建执行，设置 `JOBS_SKIP_BUILD_IPA=YES` 时跳过，Xcode 内无须手动确认。按设备平台保存以下产物：

| 构建平台 | 本次唯一产物 |
| --- | --- |
| `iphoneos`（真机） | `./build/真机.ipa` |
| `iphonesimulator`（iOS 模拟器） | `./build/模拟器.ipa` |

1、将本次 `.app` 复制到系统临时目录的 `Payload/<App产品名>.app`，保留 App 原名与资源结构。

2、真机要求有效的 Xcode 签名身份：已有完整有效签名则保留原签名元数据，否则尝试补签，再执行严格签名校验。模拟器允许 `CODE_SIGNING_ALLOWED=NO`，不要求真机签名身份。

3、先在临时目录完成 IPA 压缩。App 不存在、签名失败或压缩失败时，构建阶段报错并保留原 `./build/` 内容。

4、打包成功后，清空 `./build/` 全部内容，包括隐藏文件、子目录、历史 IPA 和另一平台的包，再放入本次 IPA。真机和模拟器包不会同时留存；临时快照在脚本退出时自动清理。

**目录边界：** `./build/` 只存放可丢弃的构建产物，不要放源码、文档或需要保留的文件。DerivedData、构建中间目录和源 App 必须位于 `./build/` 外；命令行可使用 `-derivedDataPath ./DerivedData`。脚本拒绝清空作为软链接的 build 目录，或包含当前构建工作路径的 build 目录。

**使用边界：** `模拟器.ipa` 是模拟器 `.app` 的 Payload 压缩快照，不能安装到真机，也不能用于 App Store 分发；解压后使用其中的 `.app` 安装到兼容的模拟器。`真机.ipa` 的安装范围取决于当前签名及描述文件，不能替代 Archive / 正式分发导出。

`clean`、非 iOS 平台、Tests / Widget 构建不独立输出 IPA；该阶段只挂在主 App，测试触发主 App 重建时仍会更新产物。Build Phase 发生在 Scheme 后置动作之前，产物存在不代表整个 workspace 或测试已成功完成。输入只声明脚本文件，不把整个 App 目录列为输入，避免签名、扩展和测试包造成依赖循环；输出声明 `./build/` 目录，以覆盖平台切换及全部内容清理。

日志同步输出到 Xcode 构建日志与系统临时目录中的 `save_device_ipa_after_build.log`。终端手动运行会先展示内置自述并等待回车，仍需提供 Xcode 构建环境变量。

## <span id="jobs-toc-heading-29" data-jobs-toc="v2">七、扩展 Demo <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

新增示例时，依次完成页面、注册和导航绑定。

- 在 `Demos/Section@…/` 的对应分组下新建 <u>[**Swift**](https://www.swift.org/)</u> 文件，每个文件放一个主 `View`。依次导入系统框架、第三方依赖和自维护模块。同组按模块名从短到长排列，在第三方与自维护模块行尾注明用途。

- 在 `DemoFeature` 中新增具有稳定 ID 的 `case`。数据库示例还要加入 `databaseFeatures`，否则会归入「实用UI@Sys」。

- 在 `title`、`subtitle`、`symbol` 中补齐列表展示信息。

- 在 `destination` 中绑定目标页面。

- 确认新文件已加入 `JobsSwiftUIBaseConfigDemo` target。

- 使用 `xcodebuild` 或 [**Xcode**](https://developer.apple.com/xcode) 编译验证。

## <span id="jobs-toc-heading-30" data-jobs-toc="v2">八、注意事项 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 系统 UI Demo 保持原生 SwiftUI 写法；新增调试能力集中在独立本地 `JobsSwiftUIDebugPanel` Pod，不套用 UIKit 版面板或增加无关依赖。
- `pod install` 维护 Debug 依赖及资源集成，并可生成 / 刷新 `.codegraph`，保持和兄弟工程一致的 CocoaPods 生命周期入口。
- `AsyncImage` 页面依赖网络图片，网络不可用时会显示失败占位。
- [AppIcon 资源](./JobsSwiftUIBaseConfigDemo/Assets.xcassets/AppIcon.appiconset/)已包含图标，分发前仍需核对目标平台的图标要求。
- 当前工程面向 Demo 演示；Debug 环境 Demo 包含短超时网络请求及环境标识持久化，其它页面不扩展为完整业务网络层或登录系统。
- 命令行编译示例使用 `CODE_SIGNING_ALLOWED=NO`，适合本地模拟器构建；真机运行需要按实际开发者账号配置签名。

## <span id="jobs-toc-heading-31" data-jobs-toc="v2">九、排查方式 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 现象 | 处理方式 |
| --- | --- |
| Xcode 打不开工程 | 优先打开 `./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace`；未执行过 `pod install` 时再打开 `./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj` |
| 找不到新增 Demo 页面 | 确认新文件已加入 target，并已在 `DemoFeature.destination` 注册 |
| Demo 列表排序不符合预期 | 删除 App 后重装，或清空 `JobsSwiftUIBaseConfigDemo.demoFeatureOrder` 对应的 `UserDefaults` 值 |
| 命令行编译提示签名问题 | 模拟器构建命令加上 `CODE_SIGNING_ALLOWED=NO` |
| `pod install` 后没有 `.codegraph` | 查看前台收尾提示与 `codegraph_init.<工程摘要>.log`，核对地图是否跳过、取消或失败。CocoaPods 集成结果保留 |
| 只想验证 Podfile，不想启动 CodeGraph | 执行 `JOBS_SKIP_CODEGRAPH=1 pod install --no-repo-update` |
| 不想刷新 CodeGraph | 只用 `xcodebuild` 或 Xcode 运行工程，不执行 `pod install` |
| 远程图片加载失败 | 检查网络，或观察 `AsyncImage` 的失败占位是否正常展示 |
| 自定义 Gauge 颜色不符合预期 | 修改 `CustomCircularGaugeView` 的 `completedColor` 和 `remainingColor` |
| Debug 按钮没有出现 | 确认使用 Debug 构建、AppDelegate 已 `byStart()`，且 WindowGroup 根视图已添加 `.jobsSwiftUIDebugPanel()`；长按关闭后需冷启动恢复 |
| 本地 Mock 请求回退 | 确认对应地址的服务已启动；Demo 继续显示本地示例，服务恢复后点击重新请求即可显示服务器数据 |
| Release 出现调试入口 | 检查 Podfile 的 `:configurations => ['Debug']`，且 Release 未定义 `DEBUG` |

## 十、<span id="project-statistics">项目统计与接手指南</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

工具链与版本以工程配置和锁文件为准。页面与路由可对照[功能清单](#swiftui-features)，构建产物见[持续集成](#swiftui-ci)。

### 10.1、<span id="statistics-toolchain">SDK、工具链与锁文件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **语言与界面**　[工程设置](./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj)选用 <u>[**Swift**](https://www.swift.org/)</u> 5.0 语言模式，界面使用 [**SwiftUI**](https://developer.apple.com/xcode/swiftui/)。编译器版本随 Xcode 变化。
- **部署目标**　主应用的 Debug 和 Release、侧滑菜单与搜索组件均要求 iOS 17.0 或更高版本。
- **构建工具**　[模拟器工作流](./.github/workflows/build_simulator_app.yml)选择 [**Xcode**](https://developer.apple.com/xcode/) 27.1，要求 iOS Simulator SDK 27.1 或更高版本。
- **依赖管理**　[Podfile.lock](./Podfile.lock) 已入库，记录生成时使用的 [**CocoaPods**](https://cocoapods.org/) 1.17.0。工程未用 Bundler 固定命令版本。
- **可选组件**　[依赖声明](./Podfile.deps)仅在 Debug 下加载调试面板。离线识别依赖本地构建的 OCR 核心，首次构建步骤见[运行方式](#swiftui-run)。

### 10.2、<span id="statistics-pages">页面、子页面与路由</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

核对日期为 **2026-12-31**。按主 App 的独立页面实现计数，侧滑容器、组件速览、列表行、预览、模态内容、桌面小组件与 Debug 浮层不另计。路由只数 `DemoFeature` 的枚举项，搜索和最近记录复用同一入口。

| 端 / 配置 | 页面数（含子页面） | 子页面数 | 注册路由数 | 计数依据 |
| --- | ---: | ---: | ---: | --- |
| iOS Debug | 51 | 3 | 42 | 功能实验室、数据库选择、搜索、最近使用、设置、关于、世界时钟共 7 页，另有 41 种 Demo 页面实现和 3 个子页面 |
| iOS Release | 50 | 3 | 41 | 7 个基础页面、40 种 Demo 页面实现和 3 个子页面。排除仅 Debug 注册的 `debugPanel` |
| Android / Web | 不适用 | 不适用 | 不适用 | 本工程仅 iOS target |

FMDB 与 Realm 向同一 [LocalDatabaseDemoView](./JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/LocalDatabaseDemoView/LocalDatabaseDemoView.swift) 注入不同的存储对象，因此有两个功能入口和一种页面实现。子页包括 `NavigationDetailView`、`DirectionalPushDetailView` 和「消息」中的 `OrdinaryMessageListDemo`。导航示例的 3 个参数目标共用一个组件，四向 Push 也共用一个详情页。`PresentationContentView` 的 Sheet、Popover、FullScreenCover 和进阶消息模态页均不计入。

两种配置都登记 `jobsRemoteKits`、`flutterBridge`、`unityBridge` 和 `webBridge`。缺外部引擎时仍保留相应的原生入口，Flutter 弹层、Unity 窗口和内嵌网页不重复计数。

计数依据见 [Demo 注册表](./JobsSwiftUIBaseConfigDemo/DemoFeature.swift) 和 [功能实验室路由](./JobsSwiftUIBaseConfigDemo/DemoHomeView.swift)。

### 10.3、<span id="statistics-backend">本地数据与服务端联调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

本地数据库示例可以离线运行。需要调试网络时，在 Debug 面板切换请求环境。服务不可用时页面保留本地示例，恢复后点「重新请求」。手机与电脑互发文本见[双向通信示例](#swiftui-examples)。 本仓不包含独立部署的业务后端。

### 10.4、<span id="statistics-flows">模块依赖与核心流程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
flowchart LR
    A["JobsSwiftUIBaseConfigDemoApp.swift"] --> B["DemoHomeView.swift"]
    B --> C["DemoListView / DemoGalleryGrid / DemoSearchView"]
    B --> S["JobsSwiftUISideDrawer：最近使用、设置与关于"]
    C --> Q["JobsSwiftUISearcher"]
    C --> D["DemoFeature.swift destination"]
    D --> E["各 Demo 页面及本地组件"]
    E --> F["Apple SwiftUI / UIKit / Combine"]
    E --> M["FlutterMethodChannel ↔ Dart 编辑页"]
    E --> U["UnityFramework ↔ JobsBridge"]
    E --> W["WKWebView ↔ 本地 JavaScript"]
    A --> G["Debug：JobsSwiftUIDebugAppDelegate.swift"]
    G --> H["JobsSwiftModules/JobsSwiftUIDebugPanel@Pods"]
    H --> I["JobsSwiftUIDebugNetworkEnvironment.swift"]
    E --> X[["Debug URLSession /get：外部 HTTP 边界"]]
    J["Scripts/ScriptsByPods/JobsSwiftUICodeGraphHook"] -. "只负责安装生命周期" .-> A
```

```mermaid
flowchart TD
    A["App WindowGroup / DemoHomeView"] --> B["进入 DemoListView"]
    B --> C["从 DemoFeature.allCases 选择功能"]
    C --> D["NavigationStack 推出 destination"]
    D --> E{"选择的演示"}
    E -->|系统控件| F["本地状态更新并重新绘制"]
    E -->|导航| G["具名详情页面"]
    E -->|Debug 网络| H["GET 当前环境 /get；超时 3 秒"]
    H --> I{"响应与 JSON 可解析"}
    I -->|是| J["服务端结果替换本地内容"]
    I -->|否| K["显示本地演示结果；可重新请求"]
    J --> D
    K --> D
```

图按已有 `.codegraph/` 查询与入口 / Demo 源码核实。`JobsSwiftUICodeGraphHook` 是安装锚点，不是业务网络层；Debug 浮层属于诊断工具，Release 不链接该 Pod。

### 10.5、<span id="statistics-features">功能实现与证据</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以下“未核实”表示未完成该项实现 / 配置 / 运行的端到端核查，不表示系统 API 或依赖包本身没有能力。核对日期为 **2026-12-19**。

| 类目 | 是否涉及 | 实现方式与证据 / 边界 |
| --- | --- | --- |
| 网络 / 加密 / 鉴权 / 证书 | 局域网与 Debug 请求 | WebSocket 收发文本。调试页使用 URLSession 请求 `/get`，3 秒超时，失败时保留本地数据。登录与注册在本地演示表单，生产鉴权、接口加密、证书绑定和密钥管理均需另行评估 |
| 数据持久化 / 数据库 / 缓存 / 迁移 | 本地偏好与数据库示例 | UserDefaults 保存排序和偏好。FMDB、Realm、Core Data 与 JobsMobileDB 分开演示，数据库迁移和缓存策略按所选组件验证 |
| 端能力 | 设备交互与媒体 | AsyncImage、外链、分享、相机相册、录音和离线文字识别。蓝牙、推送、定位、生物识别、扫码、NFC 和支付不在上述功能清单中 |
| 国际化 / 埋点 / 崩溃 / 热更新 | 语言与主题已接入 | AppPreferences 和 AppText 提供语言切换与回退。[构建工作流](#swiftui-ci)覆盖两种模拟器配置。生产埋点、崩溃上报及远程更新需另行核查 |
| 多环境 / 空态 / 重试 | Debug 已实现 | JobsSwiftUIDebugAppDelegate 配置本地 / httpbin / Postman Echo；本地请求失败保留演示结果并可重新请求。DemoListView 是静态注册列表，不等于服务端动态数据列表 |
| 后端可靠性 | 不适用 | 不交付幂等、限流、熔断、锁、事务、链路追踪、灰度与对账服务 |
| 隐私 / 权限 / 数据日志脱敏 | 按功能申请授权 | [工程设置](./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj)包含相机、麦克风等使用说明。真实用户数据、生产日志脱敏与隐私清单完整性待核实 |

### 10.6、<span id="statistics-code-share">业务代码占比与复核命令</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

统计时间为 **2026-12-19（Asia/Shanghai）**。按下方复核脚本的扩展名清单计入自有 Rust 源码和 zsh 脚本。统计单位为物理文本行：`read_text().splitlines()`，包含空行与注释，末尾没有换行的非空尾行仍计一行；不是去注释后的有效代码行。分母只含业务、测试、配置与脚本三类。第三方和生成物只展示排除规模，未扫描的未跟踪依赖缓存不填入排除规模。

| 类别 | 文件数 | 物理行数 | 分母内占比 |
| --- | ---: | ---: | ---: |
| 业务代码（含自有基础模块 / 平台胶水） | 182 | 82,052 | 75.71% |
| 测试代码与回归脚本 | 36 | 8,238 | 7.60% |
| 配置与脚本 | 64 | 18,092 | 16.69% |
| 已跟踪第三方源码 / 配置（排除） | 0 | 0 | 不入分母 |
| 已跟踪生成 / 缓存 / 构建文本（排除） | 0 | 0 | 不入分母 |

```mermaid
pie showData
    title 自维护文本物理行占比（2026-12-19）
    "业务代码" : 82052
    "测试代码" : 8238
    "配置与脚本" : 18092
```

只读复核时在仓库根运行下列脚本。它只读取 `git ls-files` 返回的文件；路径排除先于测试分类，资源与文档不计入代码，供应商测试不会混进自有测试。`Data.3rd` / `UI.3rd` 下的自维护使用示例属于业务，实际第三方实现按供应商路径与文件头排除。

```shell
python3 - <<'PY_STATS'
from pathlib import Path
from collections import defaultdict
import re, subprocess
source = {'.swift','.m','.mm','.h','.c','.cpp','.cc','.hpp','.dart','.kt','.java','.rs'}
config = {'.command','.sh','.zsh','.rb','.podspec','.py','.bat','.ps1','.yml','.yaml',
          '.json','.xml','.plist','.pbxproj','.xcconfig','.gradle','.kts',
          '.properties','.cmake','.entitlements','.mjs','.toml',
          '.xcworkspacedata','.xcscheme'}
names = {'Podfile','Podfile.deps','Gemfile','CMakeLists.txt','gradlew','.fvmrc'}
excluded = {'.git','.dart_tool','build','DerivedData','.build','.ios','.macos',
            '.fvm','.codegraph','Unity','Flutter','ephemeral','gen','l10n','Generated','generated'}
totals = defaultdict(lambda: [0, 0])
for name in subprocess.check_output(['git','ls-files','-z']).decode().split('\0'):
    if not name:
        continue
    path = Path(name)
    parts, ext = path.parts, path.suffix.lower()
    if ext not in source | config and path.name not in names:
        continue
    if any(x in {'Pods','node_modules'} or x.startswith(('ManualBy','PodsManual')) for x in parts):
        category = 'thirdparty'
    elif any(x in excluded for x in parts) or re.search(
        r'(?:\.generated\.swift|\.g\.dart|\.freezed\.dart|\.gr\.dart|GeneratedPluginRegistrant\.\w+|'
        r'generated_plugin_registrant\.\w+|generated_plugins\.cmake)$', name):
        category = 'generated'
    elif any(x.lower() in {'assets','assets.xcassets','resource','resources','res'}
             or x.endswith('.xcassets') for x in parts) or any(x.endswith('.md') for x in parts):
        continue
    else:
        try:
            text = path.read_text()
        except (UnicodeError, OSError):
            continue
        author = re.search(r'Created by ([^\n]+?) on ', text[:2000])
        if author and not re.search(r'\b[Jj]obs\b|J0bs', author[1]):
            category = 'thirdparty'
        elif any(re.search(r'(?i)(?:^test$|^tests$|tests$|^integration_test$)', x)
                 for x in parts) or '.github/tests/' in name:
            category = 'tests'
        else:
            category = 'business' if ext in source else 'config'
    try:
        lines = len(path.read_text().splitlines())
    except (UnicodeError, OSError):
        continue
    totals[category][0] += 1
    totals[category][1] += lines
for category, (files, lines) in sorted(totals.items()):
    print(category, files, lines)
PY_STATS
```

### 10.7、<span id="statistics-dependencies">直接依赖清单与风险</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-12-19 按[声明](./Podfile.deps)和[锁文件](./Podfile.lock)核对，主 App 有 24 项直接依赖，包含 2 项公共依赖、6 项同级 Swift 仓依赖和 16 项本仓依赖。Stability 测试子规格不重复计数。Rust OCR 在 Apple SDK 已构建时加入，调试面板仅供 Debug。版本按锁文件与 podspec 核对，组件使用范围以声明和实际入口为准。

| 依赖名 | 锁定版本 / 声明 | 来源 | 地址 / 本地位置 | 许可证 | 关系 | 用途模块 | 使用证据 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| FMDB | 2.7.12 | 公共仓库 | [FMDB](https://github.com/ccgus/fmdb) | MIT | 直接 | SQLite 参数化读写 | FMDBDemoStore |
| Realm | 20.0.6 | 公共仓库 | [Realm](https://github.com/realm/realm-swift) | Apache-2.0 | 直接 | 对象查询与事务 | RealmDemoStore |
| JobsAdvancedMessageList | 0.0.1 | 本仓 path | [组件](./JobsSwiftModules/JobsAdvancedMessageList@Pods/README.md) | Apache-2.0 | 直接 | 进阶消息列表 | [依赖声明](./Podfile.deps) |
| JobsAvatarInitials | 0.1.0 | 本仓 path | [组件](./JobsSwiftModules/JobsAvatarInitials@Pods/README.md) | Apache-2.0 | 直接 | 头像首字母与背景色 | [依赖声明](./Podfile.deps) |
| JobsContactIndex | 1.0.0 | 本仓 path | [组件](./JobsSwiftModules/JobsContactIndex@Pods/README.md) | Apache-2.0 | 直接 | 联系人字母索引 | [依赖声明](./Podfile.deps) |
| JobsGetWindow | 0.1.14 | 同级 Swift 仓 | [组件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/main/JobsSwiftModules/JobsGetWindow@Pods) | MIT | 直接 | 读取当前窗口 | [依赖声明](./Podfile.deps) |
| JobsListCellContextMenu | 0.0.1 | 本仓 path | [组件](./JobsSwiftModules/JobsListCellContextMenu@Pods/README.md) | Apache-2.0 | 直接 | 列表长按菜单 | [依赖声明](./Podfile.deps) |
| JobsListCellSwipeActions | 0.0.1 | 本仓 path | [组件](./JobsSwiftModules/JobsListCellSwipeActions@Pods/README.md) | Apache-2.0 | 直接 | 列表滑动操作 | [依赖声明](./Podfile.deps) |
| JobsMediaGrid | 0.1.0 | 同级 Swift 仓 | [组件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/main/JobsSwiftModules/JobsMediaGrid@Pods) | MIT | 直接 | UIKit 媒体网格与预览 | [依赖声明](./Podfile.deps) |
| JobsPhotoSourceSheet | 0.0.1 | 本仓 path | [组件](./JobsSwiftModules/JobsPhotoSourceSheet@Pods/README.md) | Apache-2.0 | 直接 | 相机与相册选择面板 | [依赖声明](./Podfile.deps) |
| JobsSwiftBaseDefines | 0.1.6 | 同级 Swift 仓 | [组件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/main/JobsSwiftModules/JobsSwiftBaseDefines@Pods) | MIT | 直接 | 基础定义 | [依赖声明](./Podfile.deps) |
| JobsSwiftBlock | 0.1.0 | 同级 Swift 仓 | [组件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/main/JobsSwiftModules/JobsSwiftBlock@Pods) | MIT | 直接 | 闭包工具 | [依赖声明](./Podfile.deps) |
| JobsSwiftDSL | 0.1.0 | 同级 Swift 仓 | [组件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/main/JobsSwiftModules/JobsSwiftDSL@Pods) | MIT | 直接 | 链式调用封装 | [依赖声明](./Podfile.deps) |
| JobsSwiftUIAppDoor | 1.0.0 | 本仓 path | [组件](./JobsSwiftModules/JobsSwiftUIAppDoor@Pods/README.md) | MIT | 直接 | 登录、注册与找回密码 | [依赖声明](./Podfile.deps) |
| JobsSwiftUIAvatarHistory | 0.0.1 | 本仓 path | [组件](./JobsSwiftModules/JobsSwiftUIAvatarHistory@Pods/README.md) | MIT | 直接 | 头像轮播 | [依赖声明](./Podfile.deps) |
| JobsSwiftUIMediaGrid | 0.1.0 | 本仓 path | [组件](./JobsSwiftModules/JobsSwiftUIMediaGrid@Pods/README.md) | MIT | 直接 | SwiftUI 媒体网格 | [依赖声明](./Podfile.deps) |
| JobsSwiftUIVoicePlayback | 0.0.1 | 本仓 path | [组件](./JobsSwiftModules/JobsSwiftUIVoicePlayback@Pods/README.md) | MIT | 直接 | 录音与语音播放 | [依赖声明](./Podfile.deps) |
| JobsTextTools | 0.1.14 | 同级 Swift 仓 | [组件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/main/JobsSwiftModules/JobsTextTools@Pods) | MIT | 直接 | 多语言工具 | [依赖声明](./Podfile.deps) |
| JobsSwiftUICodeGraphHook | 1.0.0 | 本仓自维护 path | `./Scripts/ScriptsByPods/JobsSwiftUICodeGraphHook` | MIT（podspec 声明） | 直接 | CodeGraph hook anchor for JobsSwiftUIBaseConfigDemo. | 安装生命周期锚点；App 不 import |
| JobsSwiftUIDebugPanel | 1.0.0 | 本仓自维护 path | `./JobsSwiftModules/JobsSwiftUIDebugPanel@Pods` | MIT（podspec 声明） | 直接 | Debug-only scene-aware SwiftUI tools and URL environments. | import `JobsSwiftUIDebugPanel`（`JobsSwiftUIBaseConfigDemo/DemoFeature.swift`） |
| JobsSwiftUISideDrawer | 1.0.0 | 本仓自维护 path | `./JobsSwiftModules/JobsSwiftUISideDrawer@Pods` | MIT | 直接 | 侧滑容器与手势 | `DemoHomeView.swift` |
| JobsSwiftUISearcher | 1.0.0 | 本仓自维护 path | `./JobsSwiftModules/JobsSwiftUISearcher@Pods` | MIT | 直接 | 独立搜索界面 | `DemoSearchView/DemoSearchView.swift` |
| [**JobsMobileDB**](./JobsSwiftModules/JobsMobileDB@Pods/README.md) | 0.1.0-dev | 本仓本地模块 | [组件声明](./JobsSwiftModules/JobsMobileDB@Pods/JobsMobileDB.podspec) | [Apache-2.0](./JobsSwiftModules/JobsMobileDB@Pods/LICENSE) | 直接 | 离线写入、重开与回执 | [调用与释放](./JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/JobsMobileDBDemoView/JobsMobileDBDemoStore.swift) |
| JobsRustOCR | 0.1.0 | 本地 path，按 Apple SDK 存在性接入 | `./JobsSwiftModules/JobsRustOCR@Pods` | 见 podspec 与随附依赖许可 | 条件直接 | OCR 核心与资源 | [本地构建说明](./JobsSwiftModules/JobsRustOCR@Pods/Scripts/README.md) |

本地 path 依赖的实际内容随工作树变化。当前 [依赖声明](./Podfile.deps) 还引用同级目录 `../JobsBaseConfig@JobsSwiftBaseConfigDemo/JobsSwiftModules/` 下的六个共享 Pod。若同级 Swift UIKit 工程只有旧目录 `JobsByPods/`，本地安装自动从旧目录读取。复现构建时按 [CI 说明](./.github/README.md) 准备[工作流](./.github/workflows/build_simulator_app.yml)中 `SWIFT_PODS_SHA` 指定的提交，并保留本地 Pod 目录。

### 10.8、<span id="statistics-run">运行、构建、测试与常见问题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先按[运行方式](#swiftui-run)准备同级 Swift 仓与本地 OCR 核心，再从本仓根目录安装依赖。安装会联网、写 Pods / workspace / 锁文件，并触发现有 post_integrate 任务；这属于实际运行步骤，文档统计没有执行。

```shell
pod --version
pod install
open ./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace
xcodebuild \
  -workspace ./项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace \
  -scheme JobsSwiftUIBaseConfigDemo \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath ./DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  build
```

当前工程没有注册 XCTest / UI Test target，不能提供一个注定找不到 target 的 `xcodebuild test` 作为已具备的测试方案。可按各 Demo 的可视交互与 ScriptsByPods 已有隔离回归入口验收；独立 Ruby 网络模块测试不是 App 页面测试。

| 环境 / 问题 | 配置位置与处理 |
| --- | --- |
| dev / test / prod | `JobsSwiftUIDebugAppDelegate.swift` 仅在 Debug 配置本地 `http://127.0.0.1:18080`、httpbin、Postman Echo；它们是诊断地址，没有正式生产后端。`JobsSwiftUIDebugNetworkEnvironment.swift` 保存本次地址 |
| 本地 /get 请求失败 | 对照选择的环境、端口和 JSON；默认 3 秒超时后保留本地结果，可点击重新请求。真机 localhost 指真机自身，需要实际可访问的服务地址 |
| Release 找不到调试符号 | 保留 `#if DEBUG` 与 Podfile 的 `:configurations => ['Debug']` 配对，不把 Debug Pod 加进 Release 来绕过编译 |
| 安装缺少本地包 | 保留 [Podfile.deps](./Podfile.deps) 所列的本地包目录，再安装依赖并打开工作区 |
| 无网络 / 离线 | 系统控件和本地状态 Demo 可离线演示；AsyncImage / 外链 / 网络调试需要网络。图片加载失败处理见对应 Demo，不代表全项目存在统一动态列表回退层 |
| 构建输出覆盖 | `Save Build IPA` 会在成功打包后清空 `build/` 并仅保留当前平台 IPA；DerivedData 应放在 `./DerivedData`，不要放进 `build/`。模拟器 IPA 不能用于真机分发 |

## 十一、<span id="iphone-duo">iPhone Duo 与动态窗口适配</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-12-22 在 iOS 27.3 Duo 模拟器连续检查展开、闭合、半折、转向和再展开。首页浮钟始终默认停靠当前安全区右下，导航保持可见。浮钟与调试入口的实测范围见[首页资产盘点](./.项目相关报告/App骨架功能盘点.md)。

以 [**Apple 的适配步骤**](https://developer.apple.com/iphone-duo/prepare/)及 Xcode 导出的 `app-resizability` 为检查依据，构建时使用 Xcode 27.1 / iOS 27.1 SDK 或更新版本；最低部署版本仍为 iOS 17。主界面保留 `WindowGroup`、`NavigationStack`、系统列表和弹层，由系统响应窗口尺寸与竖排栏变化。侧滑菜单按当前容器宽度布局。

| 路径 | 原行为 | 当前行为 |
| --- | --- | --- |
| `JobsSwiftUIDebugOverlayView` | 浮钮容器忽略安全区，再手工套用宿主窗口 inset | 容器直接位于 SwiftUI 当前安全区，只对可用尺寸计算拖动范围；安全区换边时无需缓存或镜像左右数值 |
| `AnimationDemoView` | 展开卡片固定宽度 260 点，内容不可滚动 | 260 点为宽度上限，窄窗口自动收缩；矮窗口可滚动到动作按钮，动画状态保留 |
| `TabPageDemoView` | 分页和 Picker 在矮窗口中可能超出可见范围 | 纵向滚动承载分页与 Picker，保留当前选页 |
| `PresentationDemoView` | Popover 内容固定宽度 320 点 | 宽度上限为 320 点，窗口窄时收缩，高度不足时可滚动到关闭按钮 |

iPadOS 26 及以上版本的[首页](./JobsSwiftUIBaseConfigDemo/DemoListView.swift)使用系统导航栏，让左侧菜单避开窗口控件。iPhone 与较早版本的 iPadOS 沿用原顶栏。背景层的 `ignoresSafeArea()` 为有意全出血，设计间距的 `.padding(.horizontal)` 不代替系统 inset，均保留。`DemoGalleryGrid` 与 `LayoutDemoView` 已使用 adaptive 网格。Debug / Release 均声明启动画面、iPad 四方向与场景入口，没有 `UIRequiresFullScreen`。

验证基线（2026-10-24）：前轮 iOS 27.1 Simulator SDK 的独立模块编译与 App Debug / Release 类型检查通过；本轮另从已提交源码创建全新副本，按锁文件完成 `pod install --deployment --no-repo-update`，保留全部原工程 Build Phases，Debug / Release 的完整 arm64 Simulator App 构建及工作流原文的产物校验、打包均通过。原仓工程、Pods 和锁文件未因验证修改。前轮新建 Duo 模拟器首次启动和一次重启均报 `Data Migration Failed`，仅见系统壁纸与黑屏，已删除该自建设备；闭合、展开、半折、左右分屏、极窄 / 极矮窗口、安全区换边及浮钮交互仍待可用运行环境验收，不能据构建成功宣称全部姿态通过。

项目采用系统容器的基础自适应方案，没有新增相机双屏、铰链交互或自绘内容的保留区排版。App Store 截图与上架操作由发布流程单独完成。

## 十二、<span id="swiftui-ci">持续集成</span> [**GitHub Actions**](https://docs.github.com/actions) <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[Build Simulator App](./.github/workflows/build_simulator_app.yml) 在推送到 `main` 或 `codex/**`、收到 Pull Request 时运行，也支持在[运行记录](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/actions/workflows/build_simulator_app.yml)中手动选择分支触发。同一引用有新任务时取消旧任务。Debug 与 Release 分别运行，每项限时 30 分钟，一项失败后另一项仍可继续。

| 阶段 | 通过条件与排查入口 |
| --- | --- |
| 准备环境 | `xcode-27` runner 选择 Xcode 27.1，检查 Simulator SDK ≥ 27.1。使用 Ruby 3.3、CocoaPods 1.17.0 与 Rust 1.95.0 |
| 检出共享组件 | 按 `SWIFT_PODS_SHA` 检出 Swift 仓的指定目录，对照 [Podfile.lock](./Podfile.lock) 检查提交、跨仓路径与各组件的 `.podspec`。提示缺失时先比对检出清单和锁文件 |
| 编译 | 源码构建 iOS OCR 核心，执行 `pod install --deployment --no-repo-update`，再用工作区和主 Scheme 编译免签名的 arm64 模拟器 App，保留工程原有构建阶段 |
| 校验与下载 | 检查 Bundle ID、可执行文件、架构、平台和 SDK。通过后在本次运行的 Artifacts 下载 `SwiftUI-Debug-iOS-Simulator` 或 `SwiftUI-Release-iOS-Simulator`，解压得到模拟器 App |

工作流保留制品 7 天。失败时也尝试上传 `SwiftUI-配置名-build-evidence`，可查看已生成的依赖日志、构建日志、`.xcresult` 和平台信息。按对应提交核对两种配置的结果。工作流不运行组件测试、界面巡检或签名发布，真机权限和折叠姿态需单独验证。[CI 说明](./.github/README.md) · [设备巡检](./Scripts/ScriptsByDevTools/【MacOS】🧪iOS自动巡检.command/README.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
