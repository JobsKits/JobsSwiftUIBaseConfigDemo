# <span id="前言">SwiftUI App 骨架增量盘点</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [媒体九宫格与朋友圈](#media-grid-and-moments)
- [一、最近使用资产](#recent-assets)
- [二、验证与后续维护](#verification)
- [三、项目报告存放位置](#report-folder)
- [四、Core Data 本地数据库资产](#coredata-assets)
- [五、首页悬浮时钟核查边界](#floating-clock-scope)
  - [5.1、世界时钟与首页标识新需求](#world-clock-requirement)
  - [5.2、当前实现与验证](#world-clock-assets)
- [当前时区卡片与制式标题合同（2026-11-16）](#jobs-toc-heading-10)
- [首页返回、侧栏与开屏浮控增量](#home-return-sidebar-20261116)
- [Rust OCR 独立 Demo 接线（2026-11-16）](#jobs-toc-heading-12)
- [六、中英混排核心与源码状态](#mixed-script-source-20261117)
- [七、应用间跳转、首页标识与 Widget](#app-jump-20261123)
- [八、搜索结果关键词高亮](#search-result-highlighting)
- [九、设置页导航与主题切换](#settings-theme-cycle)
- [十、功能实验室首页与 Swift UIKit 对齐](#swiftui-home-ui-alignment)
  - [10.1、验证状态](#jobs-toc-heading-18)
- [2026-11-24 原生 Demo 修复与数据库目录](#native-demo-fixes-20261124)
- [2026-11-26 搜索历史与首页抽屉](#ios-search-drawer-20261126)
- [2026-11-26 Demo 首页菜单](#demo-menu-theme-20261126)
- [十一、语音消息播放](#voice-playback-20261127)
- [十二、下拉头像为轮播图](#avatar-history-20261127)
- [十三、联系人字母索引](#contact-index-20261128)
- [十四、登录与注册](#app-door-20261128)
- [十五、消息](#message-list-20261129)
- [十六、WebSocket 双向通信](#websocket-lan-chat)
- [十七、本地组件稳定性测试](#pods-stability-20261204)
- [离线消息恢复与确认去重](#jobs-mobile-db)
- [JobsRemoteKits 离线授权练习](#jobs-remote-kits)
- [十八、官网双入口交互体验](#website-lab)

</details>
<!-- jobs-toc:end -->

---

自维护 Swift 源码按系统、第三方及 Jobs 模块紧凑分组。组内模块名从短到长，非系统导入在对齐的行尾标注中文用途。此轮整理 63 个文件，保留各导入的属性与条件编译分支，所有改动文件通过 Swift 语法解析。 实际工作区整理前后均因生成的 Pods 引用了旧 CodeGraphHook 路径而中止。隔离副本重新集成后，构建进入 `JobsTextTools`，因现有 podspec 将 SwiftPM 的 `Package.swift` 纳入 CocoaPods 编译，无法解析 `PackageDescription`。

时钟的当前时区卡片采用背景、主文字和次文字三个主题角色。首页悬浮时钟使用固定深蓝底色，保持白字对比。主题切换沿用现有设置，页面只取语义色。 SwiftUI 在 `AppPalette.swift` 中管理这些角色，配色跟随视图的有效外观。

2026-12-12 已使用 iOS 27.2 模拟器运行生产色板。八个角色在两种外观下的 16 个 RGB 均与预期一致。首页功能菜单、折叠卡与 OCR 页的说明文字、禁用文字和主操作底色也由 AppPalette 提供。本轮验收覆盖独立主题组件，完整 App 页面尚待端到端验证。

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：211（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

**Xcode 工程入口**　[主应用入口](../项目入口/JobsSwiftUIBaseConfigDemo入口/)直接存放工作区和工程。日常运行选择同名工作区，独立示例由 Bazel 生成到同一目录。窗口状态由 Xcode 保存，不改变应用生命周期或用户偏好。索引和构建规则见[根说明](../README.md#bazel)，模拟器构建由[工作流](../.github/workflows/build_simulator_app.yml)检查，真机另验。

<span id="swiftui-bridges"></span>**2026-12-31 · 跨端通信和控件修饰符**

[功能注册表](../JobsSwiftUIBaseConfigDemo/DemoFeature.swift)统一接入「实用UI@Sys」、组件速览、搜索和最近使用。Debug 42 项，Release 41 项，均含 `jobsRemoteKits` 与下列三项。原有最近使用仍按 ID 去重，保留最多 30 项。消息、回传和输入草稿不写入最近记录，不新增偏好键或设备权限。

| 入口和源码 | 默认值、操作和生命周期 | 构建与降级 |
| --- | --- | --- |
| [Flutter 双向通信](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Flutter/JobsFlutterDemoView/JobsFlutterDemoView.swift) · `flutterBridge` | 默认 `Hello, Jobs!`。每次打开清空上次结果，为弹层创建独立[控制器和通道](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Flutter/JobsFlutterPage/JobsFlutterPage.swift)。收到 `ready` 后发 `open`，只接受当前请求的 `result`。初次握手和确认限时 12 秒。取消不回传，关闭时移除处理器和超时任务，草稿与结果随宿主页释放 | [准备脚本和 Dart 入口](../my_flutter/README.md)提供模拟器 Debug 与真机框架。模拟器 Release 或未准备时显示接入说明 |
| [Unity as a Library](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnityDemoView/JobsUnityDemoView.swift) · `unityBridge` | 默认 `Hello, Unity!`。进程内共用一个[会话](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnitySession/JobsUnitySession.swift)。场景就绪后发送，8 秒未收到回传时提示检查 `JobsBridge`。同一窗口场景的底栏可重发或卸载返回。卸载回调前禁止重复启动，彻底退出后需重启 App。最后一次回传留在进程内，下次启动引擎时清空 | [框架适配](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnityFramework/JobsUnityFramework.swift)仅在真机动态加载。模拟器或缺包时可检查，禁止启动。Debug 缺本仓包时可取相邻 Flutter 靶场预编译包。Release 只用[本仓指定包](../Unity/README.md#runtime) |
| [SwiftUI ↔ JavaScript](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgeDemoView.swift) · `webBridge` | 默认 `Hello, WebKit!`。非空文本上限 200 个 UTF-16 码元。发出后显示编号，网页按钮每次回传递增计数，换消息清零。[会话](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgeSession.swift)核对主框架、来源、编号与原文，加载或发送超时 10 秒可重试 | [本地网页](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgePage.swift)只加载内置 HTML，使用非持久数据存储。退出时停止加载、清理脚本和消息处理器、取消计时，页面状态随视图释放 |

[JobsSwiftUIControls](../JobsSwiftUIBaseConfigDemo/JobsSwiftUIControls/JobsSwiftUIControls.swift)扩展主应用的 `View`，不新增组件包、路由或持久化。Flutter 和 Unity 页使用默认启用的 `byPrimaryAction`，Unity 额外判断框架与输入状态，并用 `byField` 的默认完成键收起焦点。另有标题、卡片、导航栏三个入口，参数和默认值见[控件对照](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/README.md#swiftui-controls)。后三项仅核对源码和编译。入口、代理、注册表和三类接入示例的导入和基础语法省去重复说明，保留与启动时机、窗口和数据流有关的注释。控件定义与对应教学片段一致，应用行为和持久化不变。

**本轮验证**　iPhone 17 Pro 模拟器、iOS 27.3、Debug 下三项 XCUITest 通过。Flutter 编辑并回传 `2026`，再打开并取消。内置网页实际执行 JavaScript，点击网页按钮后原生收到回传。Unity 确认真机提示、重新加载和禁止启动。Release 模拟器构建通过。同一构建目录停用和恢复 Flutter 均通过，已核对二进制链接和包内框架。[搜索路径配置](../my_flutter/JobsFlutter.xcconfig)仅对已准备的切片生效。无签名 arm64 真机 Debug 构建包含 `Flutter.framework`、`App.framework` 和 `UnityFramework.framework`。真机 Release 构建通过，保留 Flutter 与 App 两个框架，未带入邻仓 Unity。

**验证边界**　[官网预览](../.官网/README.md)的 15 组交互测试通过，包含 320 像素窄屏 200 字符输入、390 和 1280 像素宽度下搜索后点入。官网仅模拟流程。未在真机验证 Unity 场景启动、脚本回传、旋转及卸载重进，也未确认邻仓场景带有[配套脚本](../Unity/README.md#bridge)。本轮未执行全量冻结巡检，保留既有巡检基线和下方各批次证据。

**2026-12-31 · iPad 窗口适配**　[主应用和 Widget](../项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj) 的 Debug 与 Release 均已有设备族 `1,2`，主应用声明 iPad 四方向。iPadOS 26 起，[首页](../JobsSwiftUIBaseConfigDemo/DemoListView.swift)用系统导航栏避开三色窗口控件。其余系统与 iPhone 沿用原顶栏。窗口缩放时菜单按当前按钮重新定位。[模态展示](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/PresentationDemoView.swift)将浮层宽度限制在 320 点以内，高度不足时滚动。弹层状态归当前视图，退出不保留，不增加偏好键。

**实测**　Xcode 27.3 下用独立副本编译 Debug arm64，核对 App 和 Widget 设备族及主应用四方向。iPad Pro 11 英寸（M5）模拟器上通过两项独立界面测试。首页从竖屏切至横屏，实点抽屉与遮罩，巡检路由分别打开并关闭 Popover、Sheet 和全屏面板。从 834 × 1210 拖至 375 × 499 后实点右侧菜单与左侧抽屉，再从首页列表进入模态示例，打开 Popover、关闭并返回。截图确认窗口控件与左侧菜单分开。

**验证边界**　上轮界面测试在副本内映射共享依赖路径，随后按下方组件迁移记录刷新原工作区。[Fastlane](../Scripts/fastlane/README.md) 选机逻辑通过 9 项检查，含真实模拟器列表中的 iPad UDID。官网保留手机示例和原路由，站点校验通过。未验真机、旧系统、全部页面或签名分发。

2026-12-27 · [iOS OCR 构建](../BUILD.bazel) 已从仓内共享源码独立生成 XCFramework，并通过真机 arm64 与模拟器 arm64、x86_64 的 C 接口和 ONNX Runtime 链接检查。仅涉及构建输入，识别入口、界面、默认值、存储和生命周期不变。本轮未作该宿主的设备识别验收。

**SwiftUI 构建入口与组件路径**　[构建入口](../build-ios.command)默认依次准备 OCR、按锁文件安装依赖、编译 Debug 宿主并核对 15 个本地组件。完整和快速模式保留原有 `build/`，Bazel 准备步骤跳过 PIF、网络探测和辅助任务。注册表由[依赖图](../.官网/Dependencies/graph.json)生成。[独立示例](../Bazel/App/BUILD.bazel)仅链接 11 个纯 Swift 组件及两个资源包，保留主工作区。组件目录迁移不新增 App 路由、偏好、权限或存储。

**Bazel 验证**　CocoaPods 按锁文件安装，35 项版本和组件校验值不变，主工程文件保持原样。原工作区的 15 个本地组件和 6 个共享组件均能定位，完整宿主通过 `//:app_modules` 编译并核对本地框架，消息列表与两个依赖的单库构建、全部 15 个组件的批量构建均通过，逐个核对产物。独立工程可列出 3 个 Scheme。[三组测试](../Tests/README.md)通过 129 个断言。完整宿主、独立示例均在 iPad Pro 11 英寸（M5）27.3 模拟器安装并启动，检查宿主浅色和深色首页。两种安装包均含设备族 1、2 和 iPad 四方向。官网离线预览核对 10 种语言、3 种宽度和 39 条路由，本地导出 15 个组件与 6 个共享入口。沿用已有 OCR 二进制，未重编 Rust、签名发布或触发远端工作流。

**真机巡检**　[独立工具](../Scripts/ScriptsByDevTools/【MacOS】🧪iOS自动巡检.command/README.md)可选 iPhone 或 iPad。仍要求系统 17 及以上、已配对、已连接、开启开发者模式，签名和执行确认流程不变。使用 15 组模拟元数据检查筛选和设备标签，未连接真机巡检。

**共享组件路径**　[依赖声明](../Podfile.deps)优先读取同级 Swift UIKit 工程的 `JobsSwiftModules/`，旧版回退到 `JobsByPods/`。本工程的本地组件、页面入口、默认值、存储与生命周期保持原样。已核对六个共享 Pod 在新、旧及双目录下的路径，并复核[工作流](../.github/workflows/build_simulator_app.yml)固定提交的稀疏检出、依赖图及站点导出。

**集合字面量**　[主工程](../JobsSwiftUIBaseConfigDemo/)和[自有组件](../JobsSwiftModules/README.md)的多元素 `Set`、`Array` 逐项对齐，嵌套项按各自层级排版。首页路由、交互、默认值、存储和生命周期未变。Swift 解析、格式复查与隔离的 arm64 模拟器 Debug 构建通过。原工作区的两份锁文件只有 Podfile 校验值不同，隔离副本按既有安装清单验证，原件保留。未复测界面和真机。

<span id="component-sites"></span>**[SwiftUI/JobsSwiftModules](../JobsSwiftModules/.官网/index.html)**　15 个本地组件和 6 个共享组件。[汇总页生成器](../JobsSwiftModules/.官网/生成目录.mjs)从当前工程清单与各组件资料读取统计，支持 Three.js 分类环图、搜索、排序、卡片与列表切换。[扇区标注](../JobsSwiftModules/.官网/Directory.js)随扇区移动，常显分类数量和占目录总数的百分比，筛选不改变分母。已在离线 Chrome 逐项核对三维和平面模式的读数与点击筛选。桌面 Chrome 断网实测 320、375、912、1440 像素布局、主题、无 WebGL 回退和所有卡片新标签页跳转。筛选仅保留在当前页面。[组件说明](../JobsSwiftModules/README.md)列出站点和接入方式。自建组件从各包 `.官网/index.html` 离线打开，顶栏并排选择主题和语言，默认跟随系统，浏览器允许时在本地保留两项偏好。页头显示清单名。Three.js 演示响应具体操作，离屏暂停，没有 WebGL 时仍可用按钮。卡片居中，标题不编号，清单按来源分色链接官网和 GitHub。正文按主题常显，代码块单独折叠和复制。README 与官网按 `AGENTS.md` 同步，`.官网/验证记录.json` 提供评分依据。已在桌面 Chrome 验证离线加载、宽窄布局、演示状态、图表和复制接口。SwiftUI 的 15 个本地组件累计通过 36 项 XCTest。新增 7 个站点的 14 项由 iPhone 17 模拟器在 iOS 27.3 上独立复测，共享组件沿用源工程记录。主应用与真机另验。使用 Swift UIKit 工程的[生成器](../../JobsBaseConfig@JobsSwiftBaseConfigDemo/Scripts/组件官网.mjs/README.md)复验。接入示例在宽窄屏均先展示安装，再展示调用。README 与官网的闭包正文逐层缩进。调用代码右上角的「体验调用」打开本页 Three.js 模拟，关闭后焦点回到按钮。演示状态不持久化。离线核对本目录下 21 处体验入口的开关、操作反馈、折叠状态和无 WebGL 回退。[Pages 工作流](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/actions/runs/51934659900) 已部署并核对线上页面和目录跳转。

**2026-12-27 官网主题与语言**　[工程首页](../.官网/index.html)实测 320、390、768、1080、1360 像素宽度，检查三项主题、十种语言、刷新恢复及存储受限时的操作。[组件站控件](../JobsSwiftModules/.官网/Language.js)和[离线词典](../JobsSwiftModules/.官网/LanguageData.js)覆盖目录与子页。桌面浏览器断网逐页打开本地导出的 16 页，在 375 像素下切换中英文及明暗外观。目录、本地数据库组件另验十语切换和 1300 像素刷新恢复，目录支持按译文搜索。组件标题和导航支持十语，简介有简中、繁中和英文，技术长文、部分演示和图表保留原文。本轮未发布或验证真机。

首页导航核对日期为 2026-11-24。本文记录 App 骨架增量及各阶段验证证据，当前首页、侧滑和搜索接线汇总于 [首页 UI 对齐](#swiftui-home-ui-alignment)。

**iPhone Duo 首页复核（2026-12-22）**。入口为 [DemoHomeView](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) 的首页浮层。[HomeFloatingClock](../JobsSwiftUIBaseConfigDemo/HomeFloatingClock.swift) 按当前容器和实测内容大小默认停靠右下，拖动后由 [FloatingClockGeometry](../JobsSwiftUIBaseConfigDemo/FloatingClockGeometry.swift) 保持选定边。显隐仍由设置保存，位置仅在视图存续期间保留。此工程没有 UIKit 的独立旋转计时按钮。现有实现已满足本次定位要求，未改源码。

Xcode 27.3 Debug 构建与 95 项时钟断言通过。iOS 27.3 Duo 模拟器运行同一首页，按展开、闭合、半折、转向、再展开顺序截屏核对，右下浮钟和调试入口均可见，导航无覆盖。未实测左右分屏或真机。

## <span id="media-grid-and-moments">媒体九宫格与朋友圈</span>

| 入口 | 行为与默认值 | 生命周期 | 源码 |
| --- | --- | --- | --- |
| 功能实验室 → 九宫格 | 默认编辑，静态图、动图和开屏视频拼成示例。最多九项，编辑时末尾可添加，支持拖动换位、拖入删除区和补位动画。图片缩放、视频静音和上下拖退使用共享浏览器 | 资源与编辑状态随页面存在，选入的临时视频随资源释放 | [演示](<../JobsSwiftUIBaseConfigDemo/Demo@九宫格/JobsMediaGridDemoView/JobsMediaGridDemoView.swift>) · [独立模块](../JobsSwiftModules/JobsSwiftUIMediaGrid@Pods/README.md) |
| 功能实验室 → 朋友圈 | 默认正文折叠，媒体使用只读九宫格。显示时分，横排操作条点外或滚动时收起；点赞后可取消，评论使用系统键盘 | 状态按帖子保存在当前页面，刷新保留互动，退出后重新进入加载样例。媒体随包可离线使用，视频复用 `welcome_video.mp4` | [演示](<../JobsSwiftUIBaseConfigDemo/Demo@朋友圈/JobsMomentsDemoView/JobsMomentsDemoView.swift>) |
| 九宫格添加和头像来源 | 使用复制同步的 `JobsPhotoSourceSheet`。面板从当前窗口底部展示摄像机 Emoji、相册选项和独立取消区。矮窗口中可滚动来源选项，取消按钮固定在底部安全区。九宫格补充照片或视频说明。选中来源后先收起面板，再打开系统选择器。 | 选择面板状态与当前展示同生命周期。媒体暂存、相机权限和类型由宿主各自处理。 | [来源面板](../JobsSwiftModules/JobsPhotoSourceSheet@Pods/Core/JobsPhotoSourceSheet.swift) |

完整 iOS 模拟器 App 编译成功，`JobsSwiftUIMediaGrid` Stability 两项通过。已在 iPhone 17 Pro 的 iOS 27.2 模拟器打开两个页面检查首屏，并切到深色核对朋友圈作者名和正文。已确认图片、动图及视频文件进入 App 包，拍照与录制用途写入应用权限说明。相机拍摄、实际音视频播放和触感反馈待设备核验。

2026-12-31，iPad Pro 11 英寸（M5）模拟器独立运行 [JobsPhotoSourceSheet 的 5 项测试](../JobsSwiftModules/JobsPhotoSourceSheet@Pods/Tests/JobsPhotoSourceSheetStabilityTests/JobsPhotoSourceSheetStabilityTests.swift)，全部通过。用例将容器缩至 375 × 160，确认来源可滚动、取消可见，再将宽度恢复到 834 点。共享的 [JobsSwiftBaseDefines](../../JobsBaseConfig@JobsSwiftBaseConfigDemo/JobsSwiftModules/JobsSwiftBaseDefines@Pods/README.md) 从调用视图所在窗口读取尺寸，沿用组件声明，不新增持久化。

图文草稿样式来源面板同步后，iOS 27.2 模拟器 App 构建成功，`JobsPhotoSourceSheet` 的 4 项 Stability 通过，覆盖自定义文案、📷 和可选副标题、全宽与安全区、动作注册和重复展示。真机相机待验。

## 一、<span id="recent-assets">最近使用资产</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 编号 | 入口／资产 | 当前行为／默认 | 状态与边界 | 源码 |
| --- | --- | --- | --- | --- |
| SUI-RECENT-01 | 侧滑菜单最近入口 | 左上打开侧滑菜单，点击「最近使用」后收起菜单并进入独立最近页 | 按当前全局语言显示，复用首页导航栈 | [DemoHomeView](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) |
| SUI-RECENT-02 | 历史数据 | 默认空；保存 `DemoFeature.rawValue`，最近在前、去重、最多30项；只接受当前注册的ID | 删除／Release中不注册的条目在读取时过滤并回写；偏好类型损坏回空 | [DemoRecentHistory](../JobsSwiftUIBaseConfigDemo/DemoRecentHistory.swift) |
| SUI-RECENT-03 | 访问记录 | 普通列表、独立搜索结果、最近列表及组件速览通过统一目标路由，目标实际显示后写入历史 | 记录行为在目标的 `onAppear`，列表渲染阶段无写入 | [导航](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift)、[最近页](../JobsSwiftUIBaseConfigDemo/DemoRecentListView.swift)、[速览](../JobsSwiftUIBaseConfigDemo/Demos/Section@组件速览/DemoGalleryGrid.swift) |
| SUI-RECENT-04 | 列表／空态／重载 | 复用真实 `DemoFeature.destination`；空态含图标、标题、说明和重新加载；有数据支持下拉与按钮重载 | 本地注册目录与历史，无远端接口；重载读取当前偏好并清理失效ID | [DemoRecentListView](../JobsSwiftUIBaseConfigDemo/DemoRecentListView.swift) |
| SUI-RECENT-05 | 来源与返回 | 在最近页打开 Demo 后先返回最近页，再回到功能实验室 | 当前菜单入口的回归结果见 [首页 UI 对齐](#swiftui-home-ui-alignment) | [DemoHomeView](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) |
| SUI-RECENT-06 | 共享状态／持久化 | App根以 `StateObject` 持有同一历史模型，注入正常导航根和 Debug 独立巡检根；键为 `JobsSwiftUIBaseConfigDemo.recentDemoIDs` | 普通首页／速览／搜索／最近页消费同一对象；每次记录先读最新落盘值，不以旧实例覆盖其它Scene先写的新记录 | [App根](../JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemoApp.swift)、[DemoRecentHistory](../JobsSwiftUIBaseConfigDemo/DemoRecentHistory.swift) |
| SUI-RECENT-07 | 语言与主题 | 新增最近使用、尚无最近使用、说明三键，复用已有重新加载，沿用十语AppText与白天／黑夜／跟随系统 | 最近页不增私有语言或主题设置，文字和背景使用原生语义角色 | [AppText.json](../JobsSwiftUIBaseConfigDemo/Resources/AppText.json)、[AppPreferences](../JobsSwiftUIBaseConfigDemo/AppPreferences.swift) |

## 二、<span id="verification">验证与后续维护</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

以下是原最近使用入口的验证基线。

- [真实模型隔离测试](../Tests/DemoRecentHistoryTests.swift)13项断言通过：未知／重复过滤、净化回写、前插去重、持久恢复、跨实例合并、容量淘汰及损坏偏好回退。测试使用独立UserDefaults suite，不读取或改动用户历史。
- 工程引用通过属性列表校验；新源码已加入主 App Sources。独占DerivedData的Debug Simulator完整构建通过，包含最终App根注入版本。构建保留现有工具链路径与脚本输出声明告警，没有修改外部工具链或依赖。
- 模拟器限定UI实测：新安装无历史时显示完整空态且可重新加载；普通入口打开 `Text/Label/Image` 后返回，最近列表为1条；从最近再次打开，返回仍为最近列表且无重复。最终App根注入版重新安装、终止并冷启动后，该条记录仍恢复，最近重开后的返回来源和去重再次通过。搜索／速览实际打开、十语逐项画面与三主题逐项画面没有在本批实看，不将共享接线或模型结果扩大为这些UI验收。
- 新增或删除注册项时保持已有稳定ID；以后每次改 App，在同一任务更新对应行为、入口、默认、持久化、源码位置与验证结果。报告归本目录，根目录README保留。
- 本次没有迁移无关文档、修改第三方／生成代码、执行依赖安装或重生成巡检JSON。

## 三、<span id="report-folder">项目报告存放位置</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

**2026-12-15 · [Xcode 依赖管理](../Scripts/ScriptsByPods/README.md)**　`Pod Install` 和 `Pod Update` 默认回车执行基础模式，精确输入大写 `YES` 进入完整模式。选用官方 CDN 时，[Specs 适配器](<../Scripts/ScriptsByPods/【MacOS】🌐CocoaPods源自动选择.command/jobs_cocoapods_source.rb/jobs_cocoapods_source.rb>)在 HTTP/2 帧或流错误后，将同一 URL 的原生重试切到 HTTP/1.1。标记仅存于当前进程，不改变私有源和重试次数。工程定位、伪终端模式选择和请求回退已隔离验证，未执行完整依赖安装或更新。

| 编号 | 入口／资产 | 当前行为／默认 | 状态与边界 | 工程依据 |
| --- | --- | --- | --- | --- |
| SUI-REPORT-01 | 仓库根目录 `.项目相关报告/` | 直接从磁盘查阅，[**Xcode**](https://developer.apple.com/xcode/) 工程导航不显示报告目录 | 不关联任何 target，不参与编译、资源复制或打包。无 App 偏好或运行时生命周期。已解析工程配置，未实看 SwiftUI 导航 | [project.pbxproj](../项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj) |

## 四、<span id="coredata-assets">Core Data 本地数据库资产</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 编号 | 入口／资产 | 当前行为／默认 | 持久化／生命周期 | 状态与源码 |
| --- | --- | --- | --- | --- |
| SUI-CORE-01 | Demo 列表／搜索／速览 | `DemoFeature.coreData` 路由至原生 `CoreDataDemoView`，不加嵌套导航；最近记录沿用统一接线 | 稳定 ID `coreData` 自动补入旧排序 | [注册表](../JobsSwiftUIBaseConfigDemo/DemoFeature.swift)；iOS27.2独立测试设备已通过巡检路由到页，普通列表／搜索／速览的实际点击待验 |
| SUI-CORE-02 | 模型与真实数据库 | `DemoNote(id, title, createdAt, isComplete)`，默认空库与未完成；UUID唯一 | 模型编译入App，SQLite 在 Application Support 下 `CoreDataDemo/JobsSwiftUIBaseConfigDemo.sqlite`；每次写入立即保存，退出／重启保留 | [模型](../JobsSwiftUIBaseConfigDemo/Resources/JobsSwiftUIBaseConfigDemo.xcdatamodeld/JobsSwiftUIBaseConfigDemo.xcdatamodel/contents)、[Store](../JobsSwiftUIBaseConfigDemo/Persistence/CoreDataDemoStore.swift)；模型编译、完整Debug arm64模拟器构建与真实SQLite21项断言通过；iOS终止进程后读回并显示测试记录已验，记录由实际Store测试入口写入，非UI新增 |
| SUI-CORE-03 | 增删改查／空态与异常 | 新增、改名、切换完成、单删、清空确认、下拉与菜单重载；空态含说明和按钮，失败回滚并可重试 | 主Actor串行访问；页面进入与回前台重读，不依赖后台回调保存；不请求API或回退假记录 | [页面](../JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/CoreDataDemoView.swift)、[值快照](../JobsSwiftUIBaseConfigDemo/Persistence/CoreDataDemoRecord.swift)；存储层CRUD、独立容器／进程字段恢复及错误重试21项通过；首屏空态数量0和冷启动读回数量1已实看。后续点击遇元素失效／窗口切换／超时，完整UI CRUD与清空取消／确认待验 |
| SUI-CORE-04 | 全局设置与图片 | 复用全局十语与白天／黑夜／系统，不增私有设置；独立iconfont数据库图标随包 | 词条加入现有AppText，矢量PDF使用template随主题着色 | [资源](../JobsSwiftUIBaseConfigDemo/Resources/AppText.json)、[图标](../JobsSwiftUIBaseConfigDemo/Assets.xcassets/JobsCoreDataDatabase.imageset/Contents.json)；构建通过，首屏及读回画面已实看，十语／三主题全局设置切换待验；图标来源见核查报告 |

四工程模型使用差异、来源与逐项验证见[Core Data 使用核查](./CoreData使用核查.md)。本节是本次Demo增量，未扩展为其它所有Demo的全量盘点。

## 五、<span id="floating-clock-scope">首页悬浮时钟核查边界</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

2026-11-16起始源码核查：本工程首页、共享App根与主工程中没有 UIKit／Flutter 首页那种显示“当前时间＋HH:mm:ss”的可拖动悬浮按钮。当时首页右上 `clock.arrow.circlepath` 是最近使用入口，[TimerDemoView](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/TimerDemoView.swift) 属于独立计时示例，均不当作悬浮时间按钮。此“尚无浮钟”的起始结论保留为历史；用户随后明确要求补齐，原“不新增”范围已被新需求替代。

### 5.1、<span id="world-clock-requirement">世界时钟与首页标识新需求</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

2026-12-13 验证使用独立副本。原工作区的依赖锁与已安装清单存在 CodeGraphHook 路径差异。副本跳过 PIF 钩子并按相邻 Swift 工程现有本地 JobsSwiftBlock 和 JobsSwiftDSL 重新解析，移除旧 YTKNetwork、AFNetworking 依赖，未新增依赖。构建命令临时指定 `EXCLUDED_SOURCE_FILE_NAMES=Package.swift`，避免把 JobsTextTools 的包清单当作源文件编译。原仓库依赖、锁文件与构建设置保持原状。

2026-11-16 初版需求记录。SwiftUI 首页新增默认可见的蓝色悬浮时间按钮，文字为当前时间与24小时制时分秒。按语言、动态字号及设备安全区自适应，左右16／上下10留白；短按沿当前导航栈 push 世界时钟，长按起拖、松手四边吸附，拖动不兼触发导航。设置可控制显示并保存，位置仅当前视图存活期间保留。首页统一“功能实验室”，项目来源副标题为 `JobsSwiftUIBaseConfigDemo`。

世界时钟是 App 骨架页，不登记为 Demo、不增加列表数量、不写入最近记录。当前系统时区独立置顶；世界列表以同一瞬间有效UTC偏移分组，每个偏移一个知名代表，巴黎／纽约优先，覆盖半小时及四十五分钟。每行显示地区、IANA标识、UTC偏移、当地完整日期、星期和时分秒；由系统时区规则处理夏令时，不用固定偏移表。前台且页面可见时每秒读取绝对时间，进入／恢复立即更新，后台／被覆盖／离开停止；系统时区或显著时间改变后重算。十语三主题沿用全局设置，窄屏大字可滚动，异常／空数据提供完整空态和重载。

用户追加格式需求已确认：世界页提供“12小时制”Toggle，默认关闭即24小时制，开启后所有时区时间立即切换为12小时制并明确显示大写 AM／PM；午夜为12:xx AM、中午为12:xx PM。该选择持久化，只作用于世界时钟，不改变首页24小时浮钟；切换保持导航与滚动位置，边界测试与当前源码状态随后回填。

Swift UIKit `JobsSwiftTimer` 已作为实现参考：采用幂等启动／停止、主线程投递和停止后拒收迟到回调的原则。SwiftUI 工程未依赖该 UIKit 多内核 Pod，因此采用主工程轻量 ObservableObject 适配已有 Combine 调度，并由 scenePhase 和页面可见状态驱动，避免为秒级显示引入整套 UIKit 依赖。当前源码、专项测试与最终完整构建已完成，实际界面验证单列如下。

### 5.2、<span id="world-clock-assets">当前实现与验证</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

全屏拖动范围复核（2026-11-16，先登记后修正）：此前浮钟在 `List.overlay`，GeometryReader只获得列表承载范围，位于NavigationStack内部，不能据此声称已覆盖导航区域并保持可触。现已只将同一常驻浮钟提升到整个NavigationStack的外部overlay，覆盖其可用安全区域且位于导航条上方；底部仍由TabView的可用区域隔开Tab栏，不把allowedArea缩到导航条下方。首页可见／Tab选中／设置显隐及页面计时治理不变，没有修改浮钟几何算法或既有Debug层。90项生产模型回归重跑通过，Debug arm64完整增量构建通过；该范围修正后的物理长按／导航命中仍未验，具体阻塞见本节末。

| 编号 | 入口／行为 | 默认／持久化／生命周期 | 代码位置与状态 |
| --- | --- | --- | --- |
| SUI-CLOCK-01 | 功能实验室首页蓝色时间浮钮，标准Button短按 push 世界页；原地长按 0.5 秒后松手直接隐藏，达到 8 pt 转为拖动，松手四边就近吸附，取消或拖回起点不隐藏；simultaneousGesture协调序列，first(true)只重置会话，second(true, _)才锁存长按并抑制松手短按；保留无障碍默认动作 | 默认显示并停靠安全区右下角，设置开关键 `JobsSwiftUIBaseConfigDemo.showFloatingClock`；拖动位置仅当前浮控存活期间；长按关闭与设置共用开关，重启保持，设置可重新开启。关闭、打开侧滑菜单、进入子页及后台取消计时 | [首页导航](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift)、[浮钟](../JobsSwiftUIBaseConfigDemo/HomeFloatingClock.swift)、[几何](../JobsSwiftUIBaseConfigDemo/FloatingClockGeometry.swift)、[设置](../JobsSwiftUIBaseConfigDemo/AppSettingsView.swift)；2026-12-13 已实现，十种语言提示已更新，95 项模型断言通过。最终副本构建通过。iOS 27.0 模拟器临时 XCTest 用时 39.832 秒，0 失败。长按松手和重启后，无障碍树中均没有浮钮。设置恢复后，短按进入世界时钟，标题与页面中线误差 ≤ 2 pt，返回可见。浮钮仅在 active 时渲染，位置状态保留在外层。追加拖动后短按、返回仍停在原吸附位置的模拟器用例通过，用时 12.259 秒 |
| SUI-CLOCK-02 | 自然宽度以当前文字／字体测量，H16／V10留白；受当前可用安全区域约束，大字窄宽重新测高；尺寸变化保留吸边；从Button本体onGeometryChange读取实际尺寸供clamp使用 | 18pt粗体与等宽数字模板，DynamicType按body缩放；不以屏幕比例撑宽，不缩小文字；可用高度不足时ViewThatFits切换纵向滚动内容 | [ClockContentLayout](../JobsSwiftUIBaseConfigDemo/HomeFloatingClock.swift)；纯几何矩阵通过，最终真实Button尺寸接线及四边安全落点通过；模型矩阵不是实际绑定验收。其它设备／大字与内部滚动画面待验 |
| SUI-CLOCK-03 | 世界时钟用导航栏 principal 标题居中，返回按钮保留。当前时区独立圆角强调卡片、大号当前时间＋世界有效偏移分组；巴黎纽约优先，半小时／45分钟；贝克岛作为无人常住的UTC−12代表 | `TimeZone.knownTimeZoneIdentifiers`合并有效优先别名与 `Etc/GMT+12` 后按同一Date计算，范围−12…+14；无自建固定夏令时表／无授时API／不存世界时间快照 | [Catalog](../JobsSwiftUIBaseConfigDemo/WorldClockCatalog.swift)、[世界页](../JobsSwiftUIBaseConfigDemo/WorldClockView.swift)；与Swift UIKit同源算法；ICU城市／日期星期本地化，藏文巴黎名称依系统回退为Paris |
| SUI-CLOCK-04 | Toggle左标题随当前值显示“24小时制／12小时制”，关24h／开12h；当前及世界各行同步、明确AM／PM；首页仍24h | 默认关闭；键 `com.jobs.worldClock.uses12HourFormat`，保存在当前App偏好；切换不重建导航／列表ID | [AppPreferences](../JobsSwiftUIBaseConfigDemo/AppPreferences.swift)、[格式与计时](../JobsSwiftUIBaseConfigDemo/JobsSwiftUIClock.swift)；格式边界断言通过；真实开关轨道点击、返回重进保留及结束恢复24h已验；冷启动格式恢复仍待验 |
| SUI-CLOCK-05 | 前台且可见每秒重读Date，时区／系统时钟通知立即刷新；停止时取消Combine连接、generation拒收迟到回调 | 幂等启停，恢复立即更新；StateObject释放时订阅随之取消；不复用独立TimerDemo的常驻autoconnect | [JobsSwiftUIClock](../JobsSwiftUIBaseConfigDemo/JobsSwiftUIClock.swift)；真实主RunLoop启停／恢复与通知断言通过 |
| SUI-CLOCK-06 | 首页“功能实验室”＋项目来源副标题；世界页沿用首页导航，提供完整空态与重载 | 十语／白天黑夜系统沿用全局；世界页不登记Demo、不增加数量、不写最近 | [DemoListView](../JobsSwiftUIBaseConfigDemo/DemoListView.swift)、[词表](../JobsSwiftUIBaseConfigDemo/Resources/AppText.json)；12键均覆盖十语；首页标题来源与世界页导航已实看，十语／三主题全矩阵及空态仍待验 |

[WorldClockTests](../Tests/WorldClockTests.swift)直接调用生产模型／格式／几何和真实Combine主RunLoop，90项断言通过，包含冬夏完整系统偏移及UTC−12、去重、巴黎纽约夏令时切换、30／45分钟、当地跨日星期、十语城市、AM／PM午夜正午和首页默认24h、四边保位、停表后无更新及恢复／通知立即刷新。完整Debug arm64模拟器包构建通过，包含最终偏移覆盖、统一12小时制偏好键及高度不足时内部滚动；最后新世界页次文字对比增强亦再次完整增量构建成功并安装启动，生产计时与格式逻辑未变，90项断言不重复运行。无新增Swift编译错误，保留工具链搜索路径、资源脚本输出声明及无AppIntents依赖的既有告警。工程属性列表、73条本地文档链接、锚点唯一与差异空白检查通过；CodeGraph因本机Node缺libsimdutf不能运行，使用源码定位，没有修改环境。实际界面补验及最后视觉增量的证据边界如下。

Root限定实际界面补验（2026-11-16，iPhone18Pro／iOS27.2）：逻辑最终包安装启动后已实看首页“功能实验室＋项目来源”与蓝色自适应浮钟；短按push世界页，当前上海／IANA／UTC偏移、当地日期星期及跨日代表显示正常。开12h立即显示PM，返回重进仍开启，关闭恢复24h，返回首页恢复浮钟；尚未验证冷启动格式、物理长按拖动及全部主题语言画面。截图发现世界页次文字偏浅，随后只将新页时区／日期和分组标题改为主文字70%以提高局部对比，首页原来源副标题保持；此最后视觉增量完整增量构建成功且已安装启动，但再次进入世界页时CUA出现元素失效及30秒超时／内核重置，增强后的世界页画面未重新实看。此前逻辑包的限定交互仍记为已验，不外推最后视觉画面或全部主题对比通过。

全范围版本的真实手势验证记录：复用既有独立UI测试Runner工程，在仓外临时副本放入一条真实触点测试，计划检查初始中心点击、12h与返回、右／左／底／导航顶部四向0.75秒长按拖动、吸附后可触且不误push、导航上再次短按及返回保位，并在结束恢复24h偏好。App与小Runner均构建成功。首次专用模拟器因磁盘满，Runner安装被InstallCoordination的PromiseStaging目录创建失败拒绝，测试方法尚未执行，部分xcresult亦无法完整落盘；经明确授权仅关闭并删除本轮新建模拟器数据回收空间，保留全部日志与Runner产物，没有清理其它设备或项目。随后在已授权primary设备以 `parallel-testing-enabled NO` 执行同一唯一用例 `test-without-building`，11.5秒后因testmanagerd声明的unix-domain.socket文件不存在而无法建立Runner通信，同样没有进入测试方法、没有修改12h偏好。完整第二次xcresult与错误日志已保留；最终全范围App已安装primary，未为此反复大编译、重启设备或修改系统服务。该结果属于测试基础设施阻塞，不能记为手势通过或业务断言失败。

共享最终模拟器首次真实用例已运行（iPhone18Pro／iOS27.2）：浮钟实际frame为 `(8,110,113.33,63.33)`，位于导航／搜索区域；真实中心短按后仍在首页，世界页未出现，17.48秒用例以首个导航断言失败结束。该轮设备基础设施正常，属于真实交互缺陷，不能继续只列为测试环境阻塞。失败AX树中浮钟仅有标题与时间两条StaticText，未启用ViewThatFits备用ScrollView。原AX默认动作绕过 `LongPress.sequence.exclusively(Tap)` 路径，不能代替物理短按。按先登记的修正合同，当前源码已使用标准SwiftUI Button承接短按和无障碍，原长按→拖动序列改为Button的highPriorityGesture，移除exclusive Tap分支；外置导航overlay、几何与生命周期不改。此选择参考[Apple按钮与手势指引](https://developer.apple.com/documentation/swiftui/gestures)及[高优先级手势](https://developer.apple.com/documentation/swiftui/view/highprioritygesture%28_%3Aincluding%3A%29)；构建与同一真实用例复验将分别回填，失败日志／AX树／截图／录屏保留。

单变量诊断进一步区分：标准Button＋highPriority序列仍物理短按失败；临时DEBUG标记证实导航区域中心、可见标题、按钮底部以及拖出导航后的列表区域短按均未进入Button action（次数始终0），而同一起点的长按可以改变真实frame。仅在Button label内部追加contentShape后重测，结果仍相同。因此不再将问题归为原生导航层／路由布尔或单独的label形状，也不把初始点避开导航当修复。下一修正合同是同优先级simultaneousGesture协调Button与长按序列：按真实触摸会话锁存已长按／移动，阻止松手误触短按；新touchdown清除锁存，取消时由GestureState回收，不使用延时来猜测事件先后。原始失败与诊断证据全部保留，最终删除DEBUG探针后再运行完整真实场景。

最终诊断与修正闭环：以上早期标记位于onOpen回调，并不等于原始Button action；补充guard前raw计数后，真实短按raw每次增加而onOpen为0，first阶段已经出现但second未出现，备用ScrollView明确为false，证实simultaneous已将输入交给Button，新增长按门禁却在first(true)过早锁住短按。最终只在second(true, _)锁长按；first(true)表示识别进行中，只负责清除上一触摸会话门禁，移除额外min0触摸会话识别器，不加延时。源码保留一条why注释，临时DEBUG探针／计数／阶段日志全部删除。选择同优先级协调的API语义见[Apple simultaneousGesture](https://developer.apple.com/documentation/swiftui/view/simultaneousgesture%28_%3Aincluding%3A%29)，具体失效与修复以实际证据为准。

完整真实case还检出另一处接线问题：Button label内部Preference测量没有可靠传到外层，clamp收到零宽，右吸边使实际frame.maxX达到507.33而屏宽402。90项纯模型／几何断言通过并不能证明UI测量接线正确。最终改为Button本体onGeometryChange读取真实CGSize，安全区与四边公式保持；随后无探针最终App构建通过，原完整真实用例26.814秒、0失败：初始物理中心push、12h轨道点击、返回保留、静止0.75秒长按不push、左右／底／导航顶四向拖动不误push且吸附后可触、导航区域中心再次push、12h保留并关闭恢复24h、返回浮钟原落点均已验。实际frame：右 `(280.67,359,113.33,63.33)`、左x8、底maxY783（Tab栏minY791）、顶部y70并处于导航范围；返回顶部frame逐项一致。此前整行中心点点击Toggle未命中轨道的测试定位问题已改为真实右侧开关轨道，原值断言保留。

最后视觉增量另验：世界页两分组标题和两行次文字统一明确使用Color.primary.opacity(0.7)，避免Header环境把层级式.primary再次弱化；首页来源副标题不变。完整四拖case对应上一逻辑最终包，本次纯色小增量Debug arm64构建已成功。等待短链期间共享3C及原primary等整个available设备集消失，用户随后明确确认自己已清理模拟器并要求重建，属于用户确认的环境重置，既有真实证据仍有效。Root统一安排唯一Final2，各端串行交棒后，本工程冻结App的颜色／格式短链真实执行1项、12.803秒、0失败：中心push、真实轨道切12h且当前行明确AM／PM、12h截图、关回24h截图、返回浮钟可触均通过，结束恢复24h。两张最终截图已导出并实际查看，浅色世界页的分组标题与行次文字均清晰，上海IANA／偏移／日期星期、UTC−12的跨日及12／24h表达均可读；没有为纯色重复四向拖动。最后颜色短链首次过滤曾得到exit0但实际0 tests，未记为通过；核查发现先前轻Runner编译受旧设备被清理影响，重编轻Runner后核对xcresult的totalTestCount=1才计入本次结果。完整十语三主题／其它设备大字及SwiftUI冷启动格式恢复仍是待验项，不从这两张浅色截图外推。


## <span id="jobs-toc-heading-10" data-jobs-toc="v2">当前时区卡片与制式标题合同（2026-11-16）</span><!-- jobs-toc:heading-end -->

用户明确要求原生世界页向Flutter学习：开关下方独立圆角当前时区卡片，以适配白天／黑夜的柔和强调底色、清晰主副文字和大号当前时间形成层级；卡内保留城市／IANA／UTC偏移、日期及星期，支持大字换行。全球列表仍在卡片之后。开关左侧标题反映已持久化的实际制式：ON为12小时制，OFF为24小时制，即时切换且十语完整。仅表现层增量，不改变偏好键、AM／PM、时区模型、生命周期、Demo注册或最近记录。

盘点：三个UIKit工程原为普通首分组行；SwiftUI虽为insetGrouped首分组，但没有独立强调底色与大号当前时间。实施前状态为待补齐；现四端生产源码已改，Swift语法通过，35份原生词典与SwiftUI十语言制式词条有效；实际UIKit字体／生产formatter小测1项0失败（160组合）通过。卡片主／副字浅色与深色四对对比均≥4.5。字体测量不代替实际AutoLayout接线；本工程当前合并普通arm64模拟器构建通过，23.820秒真实当前时区卡片用例1项0失败：独立卡片完整IANA／UTC／星期、大号时间、24／12小时标题即时变换与AM／PM、秒值推进不改卡片frame，已捕获两态并实看12h图；测试结束恢复原格式。当前实际画面限iPhone18Pro／iOS27.2简中浅色，其它语言／深色／极端字号仍待验。


## <span id="home-return-sidebar-20261116">首页返回、侧栏与开屏浮控增量</span>

2026-11-16用户新需求，先登记后实现：设置增加真实开关“返回首页时收缩分组”，默认开；只从具体Demo返回主首页时自动收缩，关闭后保留离开时展开与滚动位置，手动单组／批量收缩仍可用。选择持久保存，不能被既有“返回回顶部并刷新”间接覆盖；设置、搜索、最近列表和世界时钟返回不冒充具体Demo返回。首页分组展开与浮钟坐标仍属视图内存，不泛称所有状态均跨启动保存。

用户报告左上侧栏点击无反应，并补充Swift疑似异常、OC正常：优先核查Swift实际按钮事件、宿主查找与呈现链路，OC只回归既有路径；没有既有侧栏的工程不额外创造侧栏入口。用户还报告浮钟盖住开屏：实际开屏呈现期间隐藏且不接收触摸，真正结束且首页可交互后恢复；重播／根切换／多Scene以当前owner的生命周期为准，不使用固定延迟。

收口复核补充：三UIKit时间Timer原先使用全局固定注册ID，两个首页实例会共用同一个Timer，按ID暂停可能影响另一Scene。现仅时间Timer改为每首页实例唯一ID：两OC懒注册`ViewController_1.suspendTimeBtn.<实例地址>`，Swift为`RootListVC.suspendBtn.<UUID>`；恢复／暂停／销毁使用自己的ID，旋转Timer与手势不扩围。原单Scene首页／开屏真实用例证据保留。另以生产源码逐字提取的两个ID及实际JobsTimerMgr／JobsSwiftTimerMgr后端验证暂停、恢复与移除隔离，独立XCTest两项／零失败；OC新旧Manager源码哈希相同。收口ID增量先受并行RustOCR集成阻断，旧失败日志保留；OCRowner修复guarded调用方及旧target membership后，两OC final6普通arm64增量均构建通过，独立冻结App及逐文件哈希，在A3以冻结包完成最终开屏短验：新10.225秒／旧7.214秒，两项／零失败；两端倒计时画面均无浮钟，skip后恢复可命中，四张截图已实看。该包未集成OCR Apple SDK，不代表OCR识别已验。Swift隔离副本已同步guarded OCR类与适配，唯一ID普通增量构建通过，在新共享设备A3（JobsDemoSharedFinal3）真实开屏短验1项／零失败（13.072秒），倒计时画面无浮钟、skip后恢复可命中且截图实看通过。各阶段包和证据明确对应，实际多Scene窗口组合仍待验。

起始缺口：新返回收缩开关尚未提供；UIKit原有返回刷新可能重建展开集合；SwiftUI当前只有一个未提供收缩交互的“系统 UI Demo”分组、没有侧栏，也没有独立开屏。新增开关须在SwiftUI补齐该既有组的手动展开／收缩语义；不新增侧栏或开屏。三个UIKit工程的侧栏按钮及开屏期间浮控命中需要本轮复测。当前源码已接入新开关及具体Demo返回门禁：OC新旧键com.BSports.JobsOCDemoListCollapseOnDemoReturn、Swift键RootList.collapseOnDemoReturn、SwiftUI键JobsSwiftUIBaseConfigDemo.collapseOnDemoReturn，均NSUserDefaults／UserDefaults，缺值默认开。三个UIKit的开屏以当前宿主树呈现前抑制、真实finish移除后的下一主队列恢复，首页不可交互时仍隐藏并暂停；不缩小原全屏拖动范围。Swift左菜单改factory显式注入真实drawer owner，避免可选祖先查找静默无动作。HOME-04：两OC/SUI首页按Swift卡片圆角14／H10V8留白、组17/13与内行17/12、基准行56及多行标题测高对齐，保留目录稳定ID和交互。当前源码、构建与限定真实UI验证均已完成，范围见下表；完整矩阵继续单列待验。


| 资产 | 当前行为／存储 | 本轮验证与边界 |
| --- | --- | --- |
| HOME-01 返回收缩开关 | 设置的原生UISwitch／Toggle；缺值默认开，只在本首页实际推入具体Demo后返回时处理；关闭优先保留离开前展开和滚动，普通设置／世界页及最近列表返回不当作Demo。新键UserDefaults落盘；展开集合与浮钟位置仍内存 | 四端实际开关ON／OFF、普通设置返回、具体Demo返回、冷启动新键恢复通过；当前只简中浅色，不冒称所有历史设置都已重新冷启验证 |
| HOME-02 左上侧栏 | Swift由根工厂把实际JobsSideDrawerVC弱引用注入首页，点按不再只依赖可选祖先查找；两OC未改正常侧栏实现；SwiftUI 在该轮尚无侧栏，现行入口见 [首页 UI 对齐](#swiftui-home-ui-alignment) | 三UIKit实际按钮点击、首页平移及收回通过并留图；用户信息／最近／设置等其它侧栏目的页不借本次入口测试冒称全验 |
| HOME-03 开屏浮钟 | 当前开屏宿主树中逐个抑制首页时间控件；skip／倒计时实际finish移除后下一主队列恢复，首页未可交互仍隐藏并暂停；多Scene只作用于该owner，不以秒数硬延迟，不限制既有全屏拖动 | 三UIKit实际开屏倒计时画面中控件AX不存在、结束后真实恢复且可点击通过；SwiftUI无开屏。实际多Scene／重播／根切换组合未穷举，源码按同一宿主树门禁处理 |
| HOME-04 首页目录视觉 | 两OC/SUI参照Swift：圆角14、卡片左右10／上下8；组17/13、内行17/12、基准行56，动态字号／自然增高与明暗语义色；两OC标题支持多行，代理高度和点按命中阈值同步；稳定Demo ID、拖排／置顶／最近入口不变 | OC收缩页与SwiftUI展开页实际简中浅色实看；SUI副文字改显式Color.primary的72%以消除控件层级继承变浅，最后纯色包另跑1真实用例；完整语言／主题／设备矩阵待验 |

当前代码入口：[DemoListView.swift](<../JobsSwiftUIBaseConfigDemo/DemoListView.swift>)、[AppSettingsView.swift](<../JobsSwiftUIBaseConfigDemo/AppSettingsView.swift>)、[AppPreferences.swift](<../JobsSwiftUIBaseConfigDemo/AppPreferences.swift>)、[DemoFeatureRow.swift](<../JobsSwiftUIBaseConfigDemo/DemoFeatureRow.swift>)。

新增开关实际保存位置已逐App只读核验：App沙盒`Library/Preferences/<bundleID>.plist`核验时对应新键为true，未读取／展示其它偏好；CLI证据在本机任务产物`native-home-settings/preferences-on-disk.json`。UI通过的是正常主应用，没有`--jobs-coverage-route`或新测试探针；仅语言／旧开屏／旧入口／旧浮钟显隐使用临时launch arguments，新增收缩键没有用启动参数覆盖，冷启动读取的是实际落盘值。已恢复测试前该新开关选择；测试没有清空用户排序或最近记录。 这些四App落盘与冷启证据采自原609设备；随后用户授权的其它任务清理了整个设备集，原设备及其沙盒已不存在，历史证据继续保留。Root按原授权重建的A3为全新沙盒，本轮三UIKit最终开屏短验未改新增收缩键，也未用旧数据冒称新设备已保存；四App在A3的当前值均不由旧证据推断。 A3首次启动的Swift及两OC都在系统通知授权框选择了“不允许”（Runner记录Swift8.45秒、新OC6.62秒、旧OC3.71秒）；该测试选择仅属于新设备的通知许可，不能称所有偏好未变。未为恢复未询问状态而卸载或重置App。两OC短验后已恢复现装最终Flutter首页并截图确认，设备明确交还Root。

本工程bundle为`com.jobs.jobsswiftuibaseconfigdemo`，新增键`JobsSwiftUIBaseConfigDemo.collapseOnDemoReturn`。首页完整链33.631秒／1test通过（所在旧两用例批次另一开屏夹具失败，未冒称整批全绿）；最后显式颜色包目录短链11.001秒／1test／0失败；普通arm64构建通过。

失败历史保留：外部Runner首轮误选离屏侧栏同名“设置”，改已有稳定菜单panel／cellID后真实补轮通过；早期Swift开屏夹具查询不存在控件的isHittable会自动等待，恰好跨过5秒开屏结束，已改为skip存在同帧检查clock.exists。末轮五用例批次共5项／0失败（105.043秒）。最后SUI颜色新增短case首Runner编译错误导致一次0tests，明确排除；修正坐标类型、确认非零后11.001秒通过。生产未因夹具修改而放宽门禁或修改开屏时长。



## <span id="jobs-toc-heading-12" data-jobs-toc="v2">Rust OCR 独立 Demo 接线（2026-11-16）</span><!-- jobs-toc:heading-end -->

入口为“实用UI@Sys → Rust OCR 离线识别”，页面位于 `JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/RustOCRDemoView.swift`，核心本地 Pod 归 `JobsSwiftModules/JobsRustOCR@Pods`。内置真实样例／选照片、识别／取消、结果与空态重试均已接线；图片和结果仅页面内存，离开取消并忽略过期回调，十语与宿主三主题同步。缺模块明确错误，不冒充识别成功。完整规范 SDK 已装配，原 workspace arm64 模拟器构建成功；专用 iPhone 17 Pro／iOS 27.2 真实样例已识别 35 行、1326 字符，约 603 ms，原图／入口／完成状态截图与 JSON 已保存。另已通过 iPhoneOS ARM64 真机目标编译／链接；无签名导出被既有 Save Build IPA 保护拒绝，总退出码 65，未签名 App 不能直接安装、未在真机运行。完整十语三主题交互及极端字号仍待验。详细入口、行为、默认、生命周期和证据位置见[OCR 接入盘点](./RustOCR接入盘点.md)。

## 六、<span id="mixed-script-source-20261117">中英混排核心与源码状态</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

当前[随仓源码](<../JobsSwiftModules/JobsRustOCR@Pods/Source/JobsOCR>)已同步本机验收通过的中英混排路由，包含 `pipeline.rs`、`runtime.rs`、`lib.rs`、`routing.rs`、独立 E2E 测试和 `MixedScript` 夹具。核心常规测试 30 项、显式 E2E 1 项覆盖 8 张真实夹具（其中 4 张精确逐行控制）通过；范围与证据见[共享核心回归记录](<../../../JobsProds/JobsOCR/.项目相关报告/混排回归/README.md>)。

本状态确认核心本机回归及随仓源码一致；本宿主尚未使用此次新核心重编、运行，原有 35 行样本／界面／Workflow 记录仍限原批次。使用新核心前先运行[SDK 本地构建入口](<../JobsSwiftModules/JobsRustOCR@Pods/Scripts/BuildRustOCR.command>)，源码输入哈希变化会使旧库缓存失效；保留本地构建方式，不分发自建 `.a`。显式 E2E 需指定本机 ORT 与随 SDK 的模型目录。

## 七、<span id="app-jump-20261123">应用间跳转、首页标识与 Widget</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

起始盘点（2026-11-23）：Demo 通过 `DemoFeature` 同时接入首页、搜索、速览和最近使用。工程未登记本产品的 URL Scheme，标题未显示图标，`AppIcon` 只有空槽，已有 `JobsLogo` 可复用。系统 UI 分组标题左侧没有图标。主工程和根导航的 `ScriptsByPods` 是手工分组，工程只有主 App target，未嵌入 Widget。

| 资产 | 入口与行为 | 默认值、生命周期与核验 |
| --- | --- | --- |
| 应用间跳转 | 「实用UI@Sys → 应用间跳转」提供 OC、Swift 和 Flutter，也可从现有搜寻、速览及最近使用入口进入。 [Demo](<../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@应用间跳转/AppJumpDemoView/AppJumpDemoView.swift>) | 点击时交给 iOS 打开，失败在当前页提示。无需新增偏好，App 返回前台可继续操作。已实测从普通列表进入、三行显示、Flutter 未安装提示、分别跳往 Swift、Flutter 及 OC 新旧并返回原列表。 |
| 被其他 App 唤起 | `jobsswiftuidemo://launch` 进入功能实验室首页。 [DemoHomeView](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) | 冷启动进入首页，热启动时收起侧滑菜单并回到导航栈根页。两版 OC、Swift 和 Flutter 已验证旧入口的 Scheme 连通，当前接线见 [首页 UI 对齐](#swiftui-home-ui-alignment)。 |
| App 图标与组标题 | 用原有 SwiftUI 标志完善桌面图标，标题前复用同一图像。分组按 Swift/UIKit 显示「实用UI@Sys」、数量与展开状态。 [首页](../JobsSwiftUIBaseConfigDemo/DemoListView.swift) | 图标随首页显示。分组沿用当前视图状态和原返回收缩偏好。模拟器已查看简中图标、标题和分组展开／收缩。 |
| Widget | 主 App 内嵌 `JobsSwiftUIWidgetExtension`，`JobsSwiftUIWidgetShared` 现由 App 和扩展共享。桌面提供小号与中号「功能实验室」小组件，显示日期，轻点唤起功能实验室首页。 [扩展](../JobsSwiftUIWidgetExtension/) [共享入口](../JobsSwiftUIWidgetShared/) | Widget 使用系统语言，包含简中、繁中、英文，默认日期来自设备，按午夜安排下一次时间线刷新，无独立存储。模拟器编译与扩展打包通过，已实测在系统面板添加到主屏幕并点按唤起 App。 |
| 蓝色文件夹 | [Xcode 工程](../项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj)里的 `JobsSwiftUIBaseConfigDemo` 和 `ScriptsByPods` 使用 `PBXFileSystemSynchronizedRootGroup`。 | 主 App 自动纳入源目录，Info.plist 单独处理。脚本目录用于根导航，CocoaPods 继续使用既有脚本。构建核对 AppText、十份 InfoPlist.strings、资产目录与 Core Data 模型仍随 App 打包。 |

## 八、<span id="search-result-highlighting">搜索结果关键词高亮</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

最初的系统搜索框按标题和副标题筛选 Demo。高亮规则已迁入独立搜索页，旧入口的运行证据保留于本节。

| 资产 | 当前行为与生命周期 | 源码 |
| --- | --- | --- |
| 搜索结果关键词 | 独立页按去掉首尾空白、基于当前区域忽略大小写的规则匹配；结果行即时高亮标题和副标题各处命中。输入留在搜索页内存，已提交的搜索词由搜索历史单独保存。 | [搜索页](../JobsSwiftUIBaseConfigDemo/DemoSearchView/DemoSearchView.swift) · [结果行](../JobsSwiftUIBaseConfigDemo/DemoFeatureRow.swift) |
| 随主题着色 | 按当前生效主题渲染，白天为深黄色 `#927000` 底，黑夜为灰色 `#616161` 底，均为白字。选择跟随系统时沿用系统外观。 | [色板](../JobsSwiftUIBaseConfigDemo/AppPalette.swift) |

2026-11-24，Debug arm64 模拟器构建通过，工程既有打包阶段刷新了 `build/模拟器.ipa`。iPhone 17 Pro／iOS 27.2 模拟器通过白天、黑夜两项系统搜索流程，覆盖混合大小写查询、同一标题三次命中、标题副标题同时命中、清空恢复与无结果状态。截图实看两种底色和白字，像素核对结果区在匹配时显示对应底色，清空后移除。结果行渲染另验证了中文「我的」与数字「12」各出现两次、空词及无命中。系统外观实时切换与真机画面未在本轮实测。

## 九、<span id="settings-theme-cycle">设置页导航与主题切换</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 资产 | 入口与当前行为 | 默认值、持久化与生命周期 | 源码 |
| --- | --- | --- | --- |
| 设置导航 | 侧滑菜单中的「设置」进入独立设置页，导航栏右上留空。 | 侧滑先收起，再沿功能实验室的导航栈打开设置。 | [导航入口](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) · [设置页](../JobsSwiftUIBaseConfigDemo/AppSettingsView.swift) |
| 主题切换 | 「外观」组的「主题」行显示当前值。整行每次点击前进一步，依次为跟随系统、白天、黑夜，再回到跟随系统。主题立即应用，无弹窗。 | 缺省为跟随系统，沿用原 `UserDefaults` 键，重新启动时恢复。系统模式继续随设备外观更新。 | [设置页](../JobsSwiftUIBaseConfigDemo/AppSettingsView.swift) · [全局偏好](../JobsSwiftUIBaseConfigDemo/AppPreferences.swift) |

2026-11-24，修改前设置页顶栏已经留空，主题行使用系统选单。最终 Debug 模拟器构建成功，工程既有打包阶段生成 `build/模拟器.ipa`。iPhone 17 Pro／iOS 27.2 的 XCUITest 从底部「设置」实际进入，验证顶栏留空、每次单击前进一项、设置页持续可操作、无弹窗及冷启动恢复，1 项通过。实测截图中，当前主题值对白天和黑夜的实际背景对比度分别为 6.99:1 和 9.42:1。

## 十、<span id="swiftui-home-ui-alignment">功能实验室首页与 Swift UIKit 对齐</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

起始盘点。SwiftUI 底部有 Demo、速览、关于和设置四个标签，搜索内嵌于首页，最近使用占用右上入口，组头卡片比内容卡片窄。Swift UIKit 的 `RootListVC` 使用居中图标与主副标题，左上菜单连接真实抽屉，组头与内行共用同一张折叠卡片。UIKit 主应用抽屉为左侧半屏，默认主内容跟随，支持固定模式。SwiftUI 复用该交互配置，菜单内容对应本项目已有的三个页面。

| 资产 | 当前接线、默认值与生命周期 | Swift/UIKit 参照和差异 | 源码 |
| --- | --- | --- | --- |
| 首页与导航 | 启动进入功能实验室，左上菜单与右上搜索独立，标题图标及两行文案按整页中心布局。设置、关于、最近使用、世界时钟和 Demo 共用类型化导航路径。导航及抽屉开合状态由当前窗口持有。浮钟默认停靠右下角，第一组组头完整展示。 | 参照 UIKit 导航的图标、标题、副标题和左右动作。SwiftUI 用单一 `NavigationStack` 承载页面。 | [首页列表](../JobsSwiftUIBaseConfigDemo/DemoListView.swift) · [导航壳](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) |
| 抽屉 Pod | 功能实验室左上点按或左缘拖动打开。点击遮罩或反向拖动收起，选择菜单项后先收起，再打开目标页。只在首页允许开启手势。默认左侧半屏、内容跟随，设置可切为固定。偏好键 `JobsSwiftUIBaseConfigDemo.sideDrawerContentMode`，记录在 UserDefaults。打开菜单时隐藏首页浮钟。 | Pod 支持上、下、左、右方向、比例、动画、跟随／固定、交互阈值与手势开启条件。UIKit 个人中心的用户信息、崩溃日志是独立业务页，SwiftUI 菜单承载最近使用、设置与关于。 | [侧滑 Pod](../JobsSwiftModules/JobsSwiftUISideDrawer@Pods/) · [设置](../JobsSwiftUIBaseConfigDemo/AppSettingsView.swift) |
| 组头与组件速览 | 「实用UI@Sys」默认展开，「组件速览」是独立分组且默认折叠。两组均可手动切换，组头和展开内容共用宽度、背景与圆角轮廓。实际 Demo 返回时按现有偏好收缩，站内非 Demo 目的页返回保留状态。展开状态属视图内存，普通 Demo 排序继续使用 `JobsSwiftUIBaseConfigDemo.demoFeatureOrder`。 | 参照 `RootFoldTableCell` 的 14 pt 圆角、64 pt 组头基准、16 pt 内容留白和主副标题层级。SwiftUI 用列表行与动态字号，速览仍为自适应网格。 | [首页列表](../JobsSwiftUIBaseConfigDemo/DemoListView.swift) · [速览](../JobsSwiftUIBaseConfigDemo/Demos/Section@组件速览/DemoGalleryGrid.swift) |
| 独立搜索 Pod | 首页右上进入，打开后自动聚焦。空输入显示历史或占位，输入变化即时筛选，支持清除输入、无结果状态、删除单项历史或清空历史。搜索提交或结果选择时保存历史，选择后进入真实 Demo，返回恢复搜索页会话。搜索历史默认空，通过 `JobsSwiftUIBaseConfigDemo.demoSearchHistory` 存放于 UserDefaults，最近在前，去重且最多 20 条。 | 参照 Swift 的筛选、历史及结果跳转。SwiftUI 独立推页，查询状态与首页排序和展开集合分开。 | [搜索 Pod](../JobsSwiftModules/JobsSwiftUISearcher@Pods/) · [App 搜索页](../JobsSwiftUIBaseConfigDemo/DemoSearchView/DemoSearchView.swift) |
| 依赖 | 自维护侧滑和搜索通过 `Podfile.deps` 的本地 path 声明供 Debug／Release 共用。 | UIKit 基准由原 Swift 工程维护。SwiftUI 通过自己的 Pod API 管理交互。 | [依赖清单](../Podfile.deps) |

### <span id="jobs-toc-heading-18" data-jobs-toc="v2">10.1、验证状态 <a href="#前言">🔼</a> <a href="#🔚">🔽</a></span><!-- jobs-toc:heading-end -->

- 已核对当前源码和路由，CocoaPods 离线安装成功，两项本地 Pod 已进入工作区与 `Podfile.lock`。
- 已重跑现有隔离模型测试，最近使用 13 项、世界时钟及浮钟几何 90 项断言通过。
- Xcode 27.2 的 Debug arm64 iOS 模拟器工作区构建通过，包含最终侧滑手势、组件速览导航和浮钟停靠布局。
- iPhone 17 Pro／iOS 27.2 运行独立 XCUITest，3 项通过（86.449 秒）。用例覆盖首页无底栏、组头与首行同宽、左上按钮和左缘拖动打开菜单、点遮罩收起、设置／关于／最近使用的导航、设置中切换抽屉跟随模式、速览折叠与展开及准确进入所选 Demo。搜索覆盖自动聚焦、无结果、清空、混合大小写匹配、进入 Demo、返回搜索、写入搜索历史及最近使用。
- 实屏查看了简中黑夜首页的居中图标与主副标题、统一组头宽度和右下角浮钟，也查看了英文白天搜索中标题和副标题的关键词高亮。附加窗口尺寸、完整十语三主题、Release 与真机运行仍待验。
- 巡检清单的首页、速览、关于、设置与搜索接线已对账，相关已登记文件哈希已核对。以修改前的提交为基线复核，冻结清单已有 34 处无关差异。独立 XCUITest 的结果对应当前正常 App 入口。

## <span id="native-demo-fixes-20261124">2026-11-24 原生 Demo 修复与数据库目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 入口 | 源码行为与状态 | 源码 |
| --- | --- | --- |
| 公共导航 | 普通 Demo 右上角进入同一个菜单，白天／黑夜／跟随系统用图标和短标题，设置页继续在正文切换。普通导航标题采用统一字号，默认返回项按当前 App 语言刷新。沿用主题和语言偏好。当前清单没有 Excel、用户与设备信息及图片编码三项入口。 | [DemoHomeView.swift](<../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift>) |
| 首页搜索与抽屉 | 搜索空态有图标。抽屉打开后顶部显示 App 图标和 Documents 创建时间，按设备时区格式化为 `yyyy.MM.dd HH:mm:ss`，菜单图标统一使用系统蓝。Documents 创建时间可随恢复和迁移变化。抽屉原手势及持久设置继续生效。 | [JobsSwiftUISearcher.swift](<../JobsSwiftModules/JobsSwiftUISearcher@Pods/Core/JobsSwiftUISearcher/JobsSwiftUISearcher.swift>) · [DemoHomeView.swift](<../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift>) |
| 数据库目录 | 首页数据库入口打开三项独立列表，分别为 FMDB、Realm 与 Core Data。FMDB 和 Realm 提供新增、实时查询、重命名与删除，各自保存到 Application Support 的独立文件，进入或回到前台时刷新。Core Data 沿用原模型和同页说明。iPhone 13／iOS 27.2 模拟器已从真实目录实测两种数据库的新增、搜索、改名、重启读取与删除，Core Data 同页说明回归通过。 | [DemoFeature.swift](<../JobsSwiftUIBaseConfigDemo/DemoFeature.swift>) · [FMDBDemoStore.swift](<../JobsSwiftUIBaseConfigDemo/Persistence/FMDBDemoStore/FMDBDemoStore.swift>) · [RealmDemoStore.swift](<../JobsSwiftUIBaseConfigDemo/Persistence/RealmDemoStore/RealmDemoStore.swift>) · [CoreDataDemoView.swift](<../JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/CoreDataDemoView.swift>) |
| 首页区组编号 | 数据库、实用 UI 与组件速览默认按此顺序排列。用组头拖动柄拖到另一组，落定后编号从 1 连续重算，`JobsSwiftUIBaseConfigDemo.homeSectionOrder` 按稳定组标识保存。Demo 行继续独立排序。组标题可换行，数量保持单行。iPhone 13 模拟器已验真实拖动、即时编号、重启恢复及移动后数据库入口。 | [DemoListView.swift](<../JobsSwiftUIBaseConfigDemo/DemoListView.swift>) |
| 输入框与系统弹框 | 密码输入使用随主题变化的高对比占位。系统弹框继续使用原生确定与取消，页面不再保留底部结果行。两个页面已通过 iOS 模拟器 SDK 类型检查。 | [InputFieldsDemoView.swift](<../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/InputFieldsDemoView.swift>) · [AlertDialogDemoView.swift](<../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/AlertDialogDemoView.swift>) |
| Rust OCR | 开始识别后才启用取消，闲置、完成和取消后置灰。沿用本机识别、原取消及离页清理路径。 | [RustOCRDemoView.swift](<../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/RustOCRDemoView.swift>) |

数据库说明区分 SQLite 单写事务与 WAL 下读写并行、InnoDB 按索引记录加锁、WCDB 连接池中的复用和读写并行。[SQLite 隔离](https://sqlite.org/isolation.html) · [InnoDB 锁](https://dev.mysql.com/doc/refman/8.4/en/innodb-locking.html) · [WCDB](https://github.com/Tencent/wcdb)

SwiftUI 最终 Debug arm64 模拟器构建通过并生成模拟器 IPA。iOS 27.2 模拟器实测抽屉、日期、英文 Back、亮暗主题切换、首页数据库区组显示连续编号的第一项、打开数据库列表、Core Data 新增与删除，以及 OCR 完成后取消重新置灰。存储断言 21 项通过。

## <span id="ios-search-drawer-20261126">2026-11-26 搜索历史与首页抽屉</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 条目 | 行为、默认与持久化 | 验证 | 源码 |
| --- | --- | --- | --- |
| SEARCH-1126 搜索历史 | 行尾仅显示红色垃圾桶图标，VoiceOver 仍读出删除动作与关键词。点按或滑动可单删，点关键词提交搜索。清空历史需要确认，弹窗左侧「清空」、右侧「取消」。历史默认空，沿用 `JobsSwiftUIBaseConfigDemo.demoSearchHistory`，最近在前，去重且最多 20 条。输入属于当前搜索页会话。 | 2026-11-29 iPhone 17e／iOS 27.2 XCUITest 实测图标读屏名称、单删保留邻项、按钮左右位置、取消保留历史及确认后清空。 | [JobsSwiftUISearcher.swift](<../JobsSwiftModules/JobsSwiftUISearcher@Pods/Core/JobsSwiftUISearcher/JobsSwiftUISearcher.swift>) · [DemoSearchView.swift](<../JobsSwiftUIBaseConfigDemo/DemoSearchView/DemoSearchView.swift>) |
| DRAWER-1126 首页抽屉开启范围 | 功能实验室首页允许从左缘打开抽屉。推入子页、独立搜索或模态页时将边缘返回交给子页导航，抽屉展开后可点遮罩或反向拖动关闭。 `JobsSwiftUIBaseConfigDemo.sideDrawerContentMode` 保存抽屉模式，缺省使用内容跟随。抽屉显隐和待跳转目标属于当前首页。 | 使用 iPhone 13／iOS 27.2 通过首页打开抽屉、数据库两层逐级左缘返回、搜索页返回以及返回首页后再开。 | [DemoHomeView.swift](<../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift>) · [JobsSwiftUISideDrawer.swift](<../JobsSwiftModules/JobsSwiftUISideDrawer@Pods/Core/JobsSwiftUISideDrawer.swift>) |

同批仪表盘、约束动画、环境监听、PDF、外链、长按菜单及计时 Demo 见 [四端逐项复核](<../../.项目相关报告/原生 iOS Demo 需求复核.md#native-demo-interaction-20261126>)。

## <span id="demo-menu-theme-20261126">2026-11-26 Demo 首页菜单</span>

首页右上角的「更多」在触发按钮底边下方 4 pt 锚定菜单。三行依次为搜索、全部展开或收缩、设置，图标在各行文字前。菜单默认关闭，按压背景覆盖完整一行，末行底部贴合圆角卡片。翻译和辅助字号参与测量，屏幕可用高度不足时菜单内部滚动。折叠操作更新当前首页全部可折叠分组，数据库沿用独立入口。菜单状态只在当前首页存在，搜索和设置沿用既有路由。

iOS 27.2 模拟器构建通过。实测三个动作、搜索输入框、连续的 48 pt 行框、4 pt 锚定和点外关闭。通过设置页真实切换白天、黑夜后重开菜单，均保留行首图标和贴底边界。[DemoListView.swift](../JobsSwiftUIBaseConfigDemo/DemoListView.swift) · [DemoHomeView.swift](../JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) · [多语言资源](../JobsSwiftUIBaseConfigDemo/Resources/AppText.json)

## 十一、<span id="voice-playback-20261127">语音消息播放</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

功能实验室可搜索「语音消息与倍速播放」。预置合成语音和本机临时录音共享播放面板。倍速按钮直接循环 1×／2×／3×／5×，初始为 1×，速度保留在当前页。横拖波形或用无障碍步进定位时沿用播放或暂停状态。麦克风授权后录制 M4A，结束后加入列表，从行尾左滑可删。后台或系统音频中断结束当前播放／录制，删除当前条先停播，退出页面清理演示文件。[SwiftUI 本地 Pod](../JobsSwiftModules/JobsSwiftUIVoicePlayback@Pods/README.md) · [Demo](<../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@语音消息播放/JobsVoicePlaybackDemoView/JobsVoicePlaybackDemoView.swift>)

2026-11-27 使用 Xcode 27.2 构建完整 `.xcworkspace`。历史验收包含未签名的 `Debug-iphoneos` arm64 和 iOS 27.2 模拟器构建。本轮在 iPhone 17（iOS 27.2 模拟器）实测 1×→2×→3×→5×→1×、5×实际进度、从波形中段开播、暂停时拖拽定位、系统麦克风授权、录音回放、左滑删除后停止播放。已核对删除或退出页面后临时目录无本轮新增录音残留。本轮未进行真机操作验收。

## 十二、<span id="avatar-history-20261127">下拉头像为轮播图</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

2026-11-28 增量：组件限制下拉高度。完整数据源含视频时关闭自动翻页，当前页的视频仍可播放，纯图片轮播遵从宿主的自动翻页开关。一次展开完成触发触觉及由 Demo 注入的短促声；收起、离页、退后台停止媒体。更新后的源已随工作区编译，动作与声效交互仍待实触。

功能实验室可搜索「下拉头像为轮播图」。顶部头像位于导航栏下方，点圆形头像打开底部照片来源弹层，相册和相机同组，红底白字的取消独立成组。相册使用系统照片选择器，接收照片和本地视频。照片更新当前头像，原头像加入历史。视频复制到本次会话的临时目录，置于轮播首位并展开播放，删除、离页时清理。照相使用系统相机权限。下拉展开后可左右翻页、长按删除。上滑收起时把当前可见的历史项设为当前头像，应用退至后台或离开时收起。默认提供静态图、GIF 和含 AAC 音轨的 H.264。示例变更只保留到离页，媒体展开使用矩形裁切。[SwiftUI 本地 Pod](../JobsSwiftModules/JobsSwiftUIAvatarHistory@Pods/README.md) · [照片来源 Pod](../JobsSwiftModules/JobsPhotoSourceSheet@Pods/README.md) · [Demo](../JobsSwiftUIBaseConfigDemo/JobsAvatarHistoryDemoView/JobsAvatarHistoryDemoView.swift)

2026-11-27 从完整 `.xcworkspace` 通过 `Debug-iphoneos` arm64 与 iOS 27.2 arm64 模拟器构建。完整模拟器 App 已打包 GIF 与无声音轨的 H.264 样例。实际 Demo 路由 `avatarHistory` 的 XCUITest 验证下拉展开、横滑选中 GIF、上推恢复后当前头像为选中的 GIF，1 项通过。结果保存在本机 `DeviceFinal.xcresult` 与 `AvatarSwiftUIRealApp.xcresult`，实机交互待验。

当前用 `JobsSwiftUIAvatarVideo` 接入视频页。样片首次分块复制显示实际字节进度，完整文件自动播放，右上角喇叭可开关内置音轨，默认静音。样片和播放器状态随当前 Demo 管理。切页和收起使播放器失活，离页清理缓存。公开组件和 Demo 通过类型检查及完整工作区的 Simulator arm64 构建。包内视频同时含 H.264 和 AAC。独立 iPhone 17e／iOS 27.2 的 XCUITest 已验证实际 Demo 下拉、翻至视频页、默认静音、开启与关闭声音，以及翻离视频后隐藏喇叭，1 项通过。真机听感和连接实际服务时的下载过程待验。[播放器](../JobsSwiftModules/JobsSwiftUIAvatarHistory@Pods/README.md)

隔离验收副本延长了样片的分块间隔，模拟较慢的下载。独立模拟器的 XCUITest 捕获到“下载中 33%”和对应进度条，然后验证视频开始播放与喇叭开关，1 项通过。正式 Demo 保留原有分块间隔。

2026-11-29 接入本地照片来源组件，移除轮播中专门的收起操作行。播放页在首帧等待或缓冲时显示中央转圈。完整工作区 Debug arm64 构建通过。iPhone 17e／iOS 27.2 XCUITest 核对导航栏下的头像位置、分组弹层、取消、打开系统相机和相册、下拉、滑到视频、静音切换和上滑收起，两项通过。实际设备拍照权限、声音和网络缓冲待复测。

2026-11-29 补齐本地视频导入和浅色文字对比。只有当前活跃且可播放的视频挂载播放层，收起保留视频封面。首页 Demo 行、抽屉安装日期、设置说明和一般站内信副标题使用 [AppPalette](../JobsSwiftUIBaseConfigDemo/AppPalette.swift) 的自适应辅助文字颜色。完整工作区构建通过。iPhone 17e／iOS 27.2 的 XCUITest 实测关合状态不显示播放层、用系统相册选中本地 MP4、展开至新增视频及切换声音，1 项通过。浅色辅助字在白底上的计算对比度为 7.23∶1。

## 十三、<span id="contact-index-20261128">联系人字母索引</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

功能实验室的列表、搜索和组件速览均可进入「联系人字母索引」。SwiftUI 宿主管理导航和语言，使用共享视图控制器展示本地联系人、拼音及字母分组。列表从导航栏下方的安全区开始。右侧 A–Z / # 索引在可见区纵向居中，紧凑布排，短屏随可用高度收缩。点按或沿索引拖动会定位并显示带尖头的气泡，松手收起气泡。当前分组字形放大 15%，触摸范围按字母格保持一致。调试浮标进入此页时避开索引和气泡，离页恢复原拖动范围。

每行圆形头像展示姓名的第一个完整字符，样例含字母、汉字、数字和组合 Emoji。点头像或同行任一处都会经过 `contactSelectionHandler`，Demo 用当前姓名显示两秒提示，VoiceOver 同步播报。初始显示列表开头；选区和提示由当前页面持有，提示在离页时清空，无数据持久化。[Demo](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsContactIndexDemoView.swift) · [本地 Pod](../JobsSwiftModules/JobsContactIndex@Pods/README.md)

2026-12-04，联系人头像的文字和背景色由共享 `JobsAvatarInitials` 计算。原联系人接口继续转发到该组件。空名称显示 `#`，组合字符保留完整字形，背景色按完整且规范化的名字计算。[头像工具](../JobsSwiftModules/JobsAvatarInitials@Pods/Core/JobsAvatarInitials.swift) · [联系人入口](../JobsSwiftModules/JobsContactIndex@Pods/Core/JobsContactIndexView/JobsContactIndexView.m)

2026-11-29 完整 `.xcworkspace` 的 Debug arm64 模拟器构建通过。在 iPhone 17e／iOS 27.2 黑夜模式经 XCUITest 核对导航栏下方的列表与索引居中、头像点击提示及自动消失、拖动 A 到 Q、点按 # 查看数字和组合 Emoji、点按 A 返回首段。截图也确认英文和汉字圆形头像。本轮 1 项通过，实体设备待复测。

## 十四、<span id="app-door-20261128">登录与注册</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

功能实验室列表、搜索与组件速览提供「登录与注册」。默认登录，支持注册和忘记密码。输入框聚焦且有内容时可清除，密码可切换可见性，点击用户名高亮建议填入样例账户。注册校验重复密码，忘记密码使用本地验证码样例，宿主负责异步提交并可返回字段错误。凭据只在当页持有，切换模式或离页清理密码及验证码，并取消未完成提交。[本地 Pod](../JobsSwiftModules/JobsSwiftUIAppDoor@Pods/README.md) · [Demo](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsAppDoorDemoView.swift)

2026-11-28 已通过 Pods 安装、工程目标检查及完整工作区 Debug iOS Simulator 构建。已在独立 iPhone 17 Pro／iOS 27.2 模拟器打开实际认证 Demo，核对默认登录画面、各模式入口、密码眼与署名。XCUITest 覆盖空提交提示、用户名建议、录入密码、显隐、清除、注册确认框和找回密码验证码入口，1 项通过。声效及触感待真机验收。

## 十五、<span id="message-list-20261129">消息</span>

功能实验室列表、搜索与组件速览提供「消息」总入口。点「一般站内信消息」推入原生 SwiftUI 列表，导航栏下保留 6 pt 留白。默认 20 条本地样例，支持下拉刷新、加载至 60 条、预览详情、编辑选择、排序与批量删除。[入口和普通列表](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsMessageListDemoView.swift)

「进阶系统消息页面」通过 SwiftUI 模态承载本地 `JobsAdvancedMessageList`。宿主固定使用原生表格，加载 24 条本地样例，清空后隐藏工具栏。编辑和完成使用图标。复选框、表格／网格 Cell、侧滑和长按由组件调用方配置。当前入口启用左滑删除，长按可置顶、取消置顶与删除。删除确认左侧红底白字「删除」，右侧「取消」。数据和操作状态随当前演示窗口，关闭后重置。[本地 Pod](../JobsSwiftModules/JobsAdvancedMessageList@Pods/README.md) · [侧滑 Pod](../JobsSwiftModules/JobsListCellSwipeActions@Pods/README.md) · [长按菜单 Pod](../JobsSwiftModules/JobsListCellContextMenu@Pods/README.md)

首版在 iPhone 17e／iOS 27.2 通过 XCUITest，覆盖普通列表导航栏下方位置、进阶表格、编辑选中、确认按钮的左右顺序、取消保留、确认删除、关闭返回及重新打开恢复样例。当前 SwiftUI 抽屉提供最近使用、设置和关于。

2026-11-29，进阶消息、联系人索引和照片来源面板同步 Swift UIKit 的随库 `Stability` 测试。三个独立 target 在 Xcode 27.2、iPhone 17 Pro／iOS 27.2 模拟器上共执行 10 项，零失败、零跳过。测试覆盖消息去重与多选、联系人分组与索引、照片来源弹层展示与按钮接线。[依赖声明](../Podfile.deps)

本轮同步进阶消息、单元格侧滑和长按三个本地 Pod 及 `Stability` target。Debug arm64 模拟器工作区构建和 iPhone 17e 启动通过。三个单元测试 bundle 在模拟器内由 XCTest 直接执行，共 8 项通过。Xcode 的界面自动化在进入用例前因 `testmanagerd` 套接字缺失中断。[依赖声明](../Podfile.deps)

## 十六、<span id="websocket-lan-chat">WebSocket 双向通信</span>

功能实验室列表、搜索和组件速览提供「WebSocket 双向通信」。默认地址为 `ws://192.168.1.15:8765`，断开时可修改，开始连接后锁定。默认消息为 `Hello WebSocket`，收到握手响应后可发送，离页断开。地址、消息和最多 80 条日志存在页面内。本地网络权限由 iOS 控制。[页面](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebSocketDemoView/WebSocketDemoView.swift) · [连接](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebSocketDemoConnection/WebSocketDemoConnection.swift)

Xcode 27.2 的 arm64 Debug 模拟器 App 构建通过。在独立 iPhone 17 Pro／iOS 27.2 上运行专项，两个 XCTest 场景通过。真实 WebSocket 握手、发送、接收和断开共六个流程步骤均有记录，截图附于 XCTest 结果包。真机计划校验通过，设备执行待验。原全量巡检的既有源码冻结值已漂移，专项清单独立核验此功能。[专项命令](../Scripts/ScriptsByDevTools/【MacOS】🧪iOS自动巡检.command/README.md#websocket-inspection)

## 十七、<span id="pods-stability-20261204">本地组件稳定性测试</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-12-04，SwiftUI 工程补齐侧边抽屉、搜索、登录卡片、头像历史、语音播放和调试面板的独立 `Stability` 测试。抽屉验证手势参数及方向，搜索和登录卡片验证文字匹配与高亮，头像历史验证参与自动翻页判断的视频识别，语音播放验证缺失文件回退和多声道波形，调试面板验证 URL 校验及配置快照。构建包中存在 Rust OCR 框架时注册其测试，验证链接的 Rust 核心版本、本地样图解码和无效输入的主线程回调。联系人共用的头像工具验证完整字符和姓名色值。[依赖声明](../Podfile.deps) · [锁定依赖](../Podfile.lock)

Xcode 27.2 在 iPhone 17／iOS 27.2 模拟器上实跑全部 13 套 `Stability` scheme，共 32 项通过，无失败及跳过。联系人三项使用共享头像工具的最终版本重新通过。

**2026-12-12 Demo 源码归档。** 首页 3 个分组有对应的源码目录说明。已迁移 39 项自维护示例或配套源码，导航注册、条目顺序、默认值、持久化键和页面生命周期沿用原实现。[Section 源码目录](<../JobsSwiftUIBaseConfigDemo/Demos/README.md>)。

验证通过的检查包括 Xcode 工程文件解析、Section README 内的本地链接和文件路径。已核对 39 个归档源码 target 成员与 Swift 文件语法；组件速览使用同一份数据库及实用 UI 页面。 此次验证范围为迁移后的源码与工程引用。

## <span id="jobs-mobile-db">离线消息恢复与确认去重</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

2026-12-15，[**JobsMobileDB**](<../JobsSwiftModules/JobsMobileDB@Pods/README.md>) 0.1.0-dev，由 [**CocoaPods**](https://cocoapods.org/) 按[依赖清单](../Podfile.deps)接入[本地模块](../JobsSwiftModules/JobsMobileDB@Pods/JobsMobileDB.podspec)，内置 [**SQLite**](https://www.sqlite.org/) 3.53.0。仅限明文样例。

| 资产 | 入口与行为 | 源码或证据 |
| --- | --- | --- |
| 入口与显示 | 首页 → 数据库 → [**JobsMobileDB**](<../JobsSwiftModules/JobsMobileDB@Pods/README.md>)。复用首页导航栈，用分段选择器切换账号。沿用宿主语言、语义色和动态字号 | [注册](<../JobsSwiftUIBaseConfigDemo/DemoFeature.swift>) · [页面](<../JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/JobsMobileDBDemoView/JobsMobileDBDemoView.swift>) · [十语资源](<../JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/JobsMobileDBDemoView/JobsMobileDBDemo.json>) |
| 默认与持久化 | 进入时读取账号 A，首次为空。A、B 各自在应用私有目录 `Application Support/JobsMobileDBDemo` 持有独立文件。每页 50 条，按编号倒序。重置需确认，只清空当前账号的样例和待发队列 | [调用与释放](<../JobsSwiftUIBaseConfigDemo/Demos/Section@数据库/JobsMobileDBDemoView/JobsMobileDBDemoStore.swift>) |
| 线程与生命周期 | 独立执行器调用，页面退出时取消消费结果。操作期间冻结重复触发，释放每次响应缓冲区。每次写入后关库重开核对。应用终止后再进页面仍能读到待发 1 条 | [冷启动](./JobsMobileDB/cold.png) |
| 预期与实测 | 生成 1,000 条并离线发一条。重启后总数 1,001，待发 1，已发送 0。重复确认后待发 0、已发送 1，总数不变。回滚、翻页、切 B 为 0、切回 A 为 1,001、确认重置清零和返回均通过 | [双确认](./JobsMobileDB/ack.png) · [实测记录](./JobsMobileDB/实测记录.tsv) |
| 独立压测 | 同一设备在独立库生成 10,000 条、关库重开并核对，核心返回 72.40 ms。页面仍显示账号 A 的 1,001 条。耗时包含数据库操作和核对，不含界面绘制，单次样本不代表真机性能 | [压测结果](./JobsMobileDB/bench.png) |

[模块测试](../JobsSwiftModules/JobsMobileDB@Pods/Tests/JobsMobileDBStabilityTests/JobsMobileDBStabilityTests.swift)覆盖重复提交、重开和无效请求。应用通过 `JobsMobileDBKit` 访问同一份原生库。上表为首轮界面实测。[本地组件复验](./JobsMobileDB/CocoaPods.json)通过。按[锁文件](../Podfile.lock)安装后，调试和发布配置均完成模拟器构建、打包、四个数据库符号与十语资源核验，组件测试各通过 2 项。调试版从注册路由直达演示页，核实了离线发送、终止进程后恢复、重开与双确认。

此前在隔离副本中使用 [**Xcode**](https://developer.apple.com/xcode/) 27.2（27B52），调试构建，iPhone 17 模拟器，[**iOS**](https://developer.apple.com/ios/) 27.2（24B8117），arm64。使用临时 [**XCUITest**](https://developer.apple.com/documentation/xcuiautomation) 从首页点击，逐步记录界面与耗时。首次不终止应用时独立压测耗时 51.06 ms，表内采用补测冷启动后的那轮结果。工作流文件已通过 [**actionlint**](https://github.com/rhysd/actionlint) 1.7.12。远端同一提交运行、真机、十种语言与全部主题的逐组合检查待验。

## <span id="jobs-remote-kits">JobsRemoteKits 离线授权练习</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 项目 | 资产与核对方式 |
| --- | --- |
| 入口 | [首页「实用UI@Sys」或「组件速览」](<../JobsSwiftUIBaseConfigDemo/DemoFeature.swift>) → JobsRemoteKits → [练习页面](<../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@JobsRemoteKits/JobsRemoteDemoView.swift>)。复用 Swift 基础工程 JobsSwiftModules 的 JobsSwiftDSL。 |
| 默认与操作 | 初始未共享。开始后只看，点击画布应被拦截。申请后可拒绝或允许 30 秒，获准点击显示坐标。收回或过期后点击重新拦截。 |
| 数据与退出 | 仅用[本地页面](<../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@JobsRemoteKits/JobsRemoteKitsDemo.html>)中的 [**WebAssembly**](https://webassembly.org/) 核心。状态不落库，停止或离开页面后清除练习画面。无需账号、网络、录屏、相机或麦克风权限。 |
| 差异 | 练习桌面在 [**WebKit**](https://developer.apple.com/documentation/webkit) 内执行。没有系统输入、跨设备传输或原生采集。页面内容为简体中文，支持明暗主题。 |
| 验证 | Xcode 27.3 本地工程编译通过。iPhone 17 Pro 模拟器 iOS 27.3 用调试路由 `jobsRemoteKits` 直达页面，自动点击通过未授权拦截、拒绝、允许、坐标反馈、收回再拦截和停止。另验深色下等待 30 秒自然过期后输入被拒。首页手点和真机待验。 |

## 十八、<span id="website-lab">官网双入口交互体验</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

> 2026-12-27 按 SwiftUI 的[DemoFeature](../JobsSwiftUIBaseConfigDemo/DemoFeature.swift)核对。范围限官网，不改应用目标、原生权限或系统数据。

| 项目 | 入口、实现与验证边界 |
| --- | --- |
| 入口 | [官网首屏的手机](../.官网/index.html#overview)和[交互体验](../.官网/index.html#lab)各自导航。上方原地进入、返回，下面可从目录检索和切换页面。由 [Three.js 投影与目录](../.官网/lab.js)、[屏内交互](../.官网/phone.js)和[手机样式](../.官网/phone.css)实现。 [交互布局](../.官网/lab.js)由中间手机决定桌面三栏高度。左右各自滚动，切换示例后详情回顶。首屏标题为完整工程名 `JobsSwiftUIBaseConfigDemo`，名称前不加图标。下方手机在首页时，右栏按[页面](../.官网/index.html)中 `#demo-nearby` 的 `data-examples` 顺序列出五个快捷示例，点选仅在下方手机打开。点机内手势条回首页，点边框或按 Home 复位角度。面板滚动位置不跨刷新保存。 |
| 目录与默认值 | [导出工具](../.官网/Tools/routes.mjs)从本工程生成[离线数据](../.官网/Phone/routes.js)。39 项含仅 Debug 可用的调试面板。数据库单独进入，实用 UI 默认展开，组件速览默认收起。 |
| [机内搜索](../.官网/phone.js) | 2026-12-28 从右上菜单进入，默认历史或空态。回车及点击结果保存最近 20 条，单删或确认清空。返回结果保留输入，退出搜索后再进显示历史。对照 [DemoSearchView](../JobsSwiftUIBaseConfigDemo/DemoSearchView/DemoSearchView.swift)，按默认登记顺序查译后的标题与副标题。词典缺项按应用规则回退英语。关键词忽略大小写去重。十语 39 项、1,449 个关键词在两种宽度和两台手机共 5,796 次匹配，结果、顺序与显示文字均与原生搜索代码一致。已测桌面和模拟触控，未复测真机。 |
| 持久化和退出 | 默认跟随官网外观，悬浮时间可见，抽屉半屏跟随。普通 Demo 返回默认收缩，可在设置中关闭。两处浏览器演示分别保存设置、最近 30 项、搜索历史和排序，存储不可用时仅保留本页状态。普通示例编辑内容在页面内存中，返回后停止计时并释放文件预览。 |
| 运行差异 | [JobsRemoteKits](../.官网/Phone/Remote.html)复用本仓离线授权练习，离页卸载。PDF 仅本机选文件预览，OCR 回放固定样本文字。示例数据库、音频进度和设备行为采用本地模拟，原始示例文字保留原文。39 项均可查看示例内容或操作。 |
| [组件官网版本范围](../JobsSwiftModules/.官网/index.html) | 目录含 15 个本地站和 6 个共享链接。系统下限显示为区间，共享项沿用来源站。[目录生成器](../JobsSwiftModules/.官网/生成目录.mjs)在生成或渲染时处理，精确版本保留原值，无新增设置或持久化。已核对本地导出和 320、375、1280 像素宽度下的区间显示，未发布。 |
| 实验结果 | Chrome 对全部目录 ID 开页和返回，桌面检查搜索、抽屉与外观，350 像素宽核对无整页横向溢出。另实测步进、开关及切换语言后数值保留、离线授权练习启停。路由可达不代表每项业务行为均等效，未逐页对照真机，也未验证线上部署。 |

<a id="🔚" href="#前言">返回首页</a>
