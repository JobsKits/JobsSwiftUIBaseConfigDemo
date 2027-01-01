# 实用UI@Sys

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、内容与入口](#contents)
- [二、通用控件修饰符](#swiftui-controls)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：56（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

对应「实用UI@Sys」分组。[首页列表](../../DemoListView.swift)管理显示顺序，[DemoFeature](../../DemoFeature.swift)登记标题和目标页面。

| 跨端示例 | 宿主和另一端 | 操作与接入 |
| --- | --- | --- |
| Flutter 双向通信 | [原生表单](./Demo@Flutter/JobsFlutterDemoView/JobsFlutterDemoView.swift) · [页面和通道](./Demo@Flutter/JobsFlutterPage/JobsFlutterPage.swift) · [Dart 编辑页](../../../my_flutter/lib/main.dart) | 点「发送给 Flutter」后编辑文字，返回时核对当前请求。取消不回传。[准备框架和验证通道](../../../my_flutter/README.md) |
| Unity as a Library | [检查页](./Demo@Unity/JobsUnityDemoView/JobsUnityDemoView.swift) · [框架](./Demo@Unity/JobsUnityFramework/JobsUnityFramework.swift) · [会话](./Demo@Unity/JobsUnitySession/JobsUnitySession.swift) · [场景脚本](../../../Unity/Assets/JobsBridge.cs) | 模拟器可刷新检查结果。真机启动后可重发消息或卸载返回。[准备 Data 和收发插件](../../../Unity/README.md) |
| SwiftUI ↔ JavaScript | [表单](./WebBridgeDemoView/WebBridgeDemoView.swift) · [内置网页](./WebBridgeDemoView/WebBridgePage.swift) · [消息校验](./WebBridgeDemoView/WebBridgeSession.swift) | 先发送再点网页按钮，分别核对消息编号和回传次数。[本地网页接入步骤](../../../README.md#web-bridge) |

## 一、<span id="contents">内容与入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [JobsRemoteKits](<./Demo@JobsRemoteKits/JobsRemoteDemoView.swift>) · [离线练习](<./Demo@JobsRemoteKits/JobsRemoteKitsDemo.html>)，入口 `JobsRemoteDemoView`。

- [AlertDialogDemoView.swift](<./AlertDialogDemoView.swift>)。
- [AnimationDemoView.swift](<./AnimationDemoView.swift>)。
- [AsyncLinkShareDemoView.swift](<./AsyncLinkShareDemoView.swift>)。
- [ButtonMenuDemoView.swift](<./ButtonMenuDemoView.swift>)。
- [CellContextMenuDemoView.swift](<./CellContextMenuDemoView.swift>)。
- [ConstraintAnimationsDemoView.swift](<./ConstraintAnimationsDemoView.swift>)。
- [ControlValuesDemoView.swift](<./ControlValuesDemoView.swift>)。
- [CountdownButtonDemoView.swift](<./CountdownButtonDemoView.swift>)。
- [CustomCircularGaugeView.swift](<./CustomCircularGaugeView.swift>)。
- [Demo@应用间跳转](<./Demo@应用间跳转>)。
- [Demo@语音消息播放](<./Demo@语音消息播放>)。
- [DemoCameraPicker.swift](<./DemoCameraPicker.swift>)。
- [DirectionalPushDemoView.swift](<./DirectionalPushDemoView.swift>)。
- [DisclosureOutlineDemoView.swift](<./DisclosureOutlineDemoView.swift>)。
- [ExternalURLDemoView.swift](<./ExternalURLDemoView.swift>)。
- [InputFieldsDemoView.swift](<./InputFieldsDemoView.swift>)。
- [JobsAppDoorDemoView.swift](<./JobsAppDoorDemoView.swift>)。
- [JobsContactIndexDemoView.swift](<./JobsContactIndexDemoView.swift>)。
- [JobsMessageListDemoView.swift](<./JobsMessageListDemoView.swift>)。
- [JobsOCRSDKAdapter.swift](<./JobsOCRSDKAdapter.swift>)。
- [JobsSwiftUIDebugPanelDemoView.swift](<./JobsSwiftUIDebugPanelDemoView.swift>)。
- [LayoutDemoView.swift](<./LayoutDemoView.swift>)。
- [ListFormDemoView.swift](<./ListFormDemoView.swift>)。
- [NavigationDemoView.swift](<./NavigationDemoView.swift>)。
- [PDFPreviewDemoView.swift](<./PDFPreviewDemoView.swift>)。
- [PickersDemoView.swift](<./PickersDemoView.swift>)。
- [PresentationDemoView.swift](<./PresentationDemoView.swift>)。
- [ProgressGaugeDemoView.swift](<./ProgressGaugeDemoView.swift>)。
- [RustOCRDemoModel.swift](<./RustOCRDemoModel.swift>)。
- [RustOCRDemoView.swift](<./RustOCRDemoView.swift>)。
- [TabPageDemoView.swift](<./TabPageDemoView.swift>)。
- [TextImageDemoView.swift](<./TextImageDemoView.swift>)。
- [TimerDemoView.swift](<./TimerDemoView.swift>)。
- [TraitChangeDemoView.swift](<./TraitChangeDemoView.swift>)。
- [WebSocketDemoConnection](<./WebSocketDemoConnection>)。
- [WebSocketDemoView](<./WebSocketDemoView>)。

## 二、<span id="swiftui-controls">通用控件修饰符</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftUIControls.swift](../../JobsSwiftUIControls/JobsSwiftUIControls.swift) 与示例页在同一主应用 target。以下方法扩展 `View` 并返回 `some View`，可继续接系统修饰符。输入值、是否可用和点击后的行为由页面管理。

| 调用入口 | 默认值和作用 |
| --- | --- |
| `.byPrimaryAction(enabled:)` | 默认 `true`，使用大号突出按钮。父容器禁用时仍受限制 |
| `.byField(submitLabel:onSubmit:)` | 圆角输入框，默认键盘动作 `.done`。提交时执行调用方的闭包 |
| `.byHeading(lines:)` | 默认 `nil`，允许换行，跟随动态字体并标为辅助功能标题 |
| `.byCard(inset:radius:)` | 默认内边距 16 点、圆角 14 点，内容沿当前容器起始边对齐 |
| `.byNavigationBar(_:trailing:)` | 传入已翻译的标题和右侧工具项，使用行内标题，保留系统返回入口 |

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
