# [**SwiftUI**](https://developer.apple.com/xcode/swiftui/) 与 [**Flutter**](https://flutter.dev/) 的双向文本示例

![Jobs出品，必属精品](../.github/assets/JobsSwiftUIBaseConfigDemo.gif)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、准备本地框架](#prepare)
- [二、核对通道与回包](#channel)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：24（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

在「功能实验室 → 实用UI@Sys → Flutter 双向通信」保留 `Hello, Jobs!` 或输入任意文字，点「发送给 Flutter」。在弹出的页面将它改为 `你好，SwiftUI 👋`，点「返回 SwiftUI」。原页的「从 Flutter 收到」应显示修改后的文字。每次打开编辑页时，原生页先清空上一次回包。点左上角「取消」或下滑关闭则不回传，原生输入保留。草稿和结果只保留在当前页面。

## 一、<span id="prepare">准备本地框架</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

使用安装了完整 [**Xcode**](https://developer.apple.com/xcode/) 的 [**MacOS**](https://www.apple.com/macos/) 环境，命令行能运行 [**Ruby**](https://www.ruby-lang.org/) 和 `flutter`。参考版本为 Flutter `3.50.2` 和 [**Dart**](https://dart.dev/) `3.14.2`。在[靶场工程根目录](../README.md)执行下列命令，阅读说明并按回车。已有预编译产物时，宿主构建阶段无须启动 Flutter 工具。

```shell
ruby my_flutter/prepare.rb
```

- 第一次使用若本地缓存缺失，先执行 `flutter precache --ios` 和 `(cd my_flutter && flutter pub get --enforce-lockfile)`，再重新准备。脚本在临时目录中按[锁文件](./pubspec.lock)离线解析依赖，用 `flutter build ios-framework` 生成配套切片，成功后才替换 `my_flutter/build/host/`。
- 打开 [项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace](../项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace)，按[靶场原有步骤](../README.md#swiftui-run)重新编译。项目层的 [JobsFlutter.xcconfig](./JobsFlutter.xcconfig) 只读取本地生成的 `build/host/Available.xcconfig`，主应用按配置和平台追加框架搜索路径，保留 CocoaPods 设置。修改 [Dart 页面](./lib/main.dart)或依赖后需重新准备。非交互环境可显式传入 `--yes`。不要把本地框架、绝对路径或 SDK 缓存加入版本库。
- 执行 `ruby my_flutter/prepare.rb --disable` 会将本模块缓存移到 `my_flutter/build/disabled-*/host/`。重新编译后，入口仅展示接入说明。若编译器还在复用切换前的模块判断，请用新的构建目录再编译。

| 宿主配置 | 本模块选择 | 体验 |
| --- | --- | --- |
| 模拟器 Debug | Flutter Debug，含 Dart 内核文件 | 运行编辑页和回传 |
| 真机 Debug、Release | Flutter Release，使用预编译的 Dart 代码 | 无须为 Dart 附着调试器，宿主仍遵循本机签名设置 |
| 模拟器 Release 或尚未准备 | 无可用切片 | 保留原生说明。模拟器请选择 Debug 后重新编译 |

[准备脚本](./prepare.rb)的 `--embed` 只供宿主构建使用。它校验本次源码与缓存是否一致，将同一套 `Flutter.framework` 和 `App.framework` 放入应用的 `Frameworks/`，按宿主设置签名。停用时只清理带本模块标记的产物。本例没有原生插件，也没有接入 `flutter attach` 的服务发现。需要调试服务时请参阅 [Flutter 官方的 iOS 接入说明](https://docs.flutter.dev/add-to-app/ios/project-setup#set-local-network-privacy-permissions)，避免给 Release 添加调试服务。

## 二、<span id="channel">核对通道与回包</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[原生表单](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Flutter/JobsFlutterDemoView/JobsFlutterDemoView.swift)负责发起请求与显示结果。[页面适配器](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Flutter/JobsFlutterPage/JobsFlutterPage.swift)把 `FlutterViewController` 放入 `sheet`，为每次展示创建独立通道。两端约定名称 `com.jobs/native_flutter`，均使用标准方法编解码器。

| 方法 | 方向 | 约定 |
| --- | --- | --- |
| `ready` | Flutter → SwiftUI | Dart 已经设置监听。收到确认后，宿主可以调用 `open` |
| `open` | SwiftUI → Flutter | 发送 `requestId`、`prefill`、`title`、`replyTitle`、`failure` 和 `dark`。同一请求更新主题时保留编辑内容 |
| `result` | Flutter → SwiftUI | 携带原 `requestId` 及 `data.text`。宿主校验通过才答复 `true` 并关闭。过期或字段错误时答复 `false` |

SwiftUI 等待初次握手和 `open` 确认最多 12 秒。关闭页面时解除监听并取消超时任务。Dart 回传超时或被拒绝时保留输入，允许再次发送。详见 [Dart 页面目录](./lib/README.md) 和 [通道测试](./test/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
