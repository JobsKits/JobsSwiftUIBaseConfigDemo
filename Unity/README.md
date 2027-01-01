# SwiftUI 与 Unity 场景通信

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、构建时选择哪个包](#runtime)
- [二、把消息收发接进自己的场景](#bridge)
- [三、启动、返回和排查](#lifecycle)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：23（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

在 [**SwiftUI**](https://developer.apple.com/xcode/swiftui/) 宿主首页打开「实用UI@Sys → Unity as a Library」。输入 `你好，Unity`，点「启动 Unity」。配好下文的 [**Unity**](https://docs.unity3d.com/6000.0/Documentation/Manual/UnityasaLibrary-iOS.html) 场景后，首条消息会在场景就绪时发出。底栏显示 `Unity → 你好，Unity` 才代表收到回传。点「返回 SwiftUI」卸载引擎，宿主页保留最近一条回传，重启应用后清空。

## 一、<span id="runtime">构建时选择哪个包</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**Xcode**](https://developer.apple.com/xcode/) 构建阶段通过 `/usr/bin/ruby "$SRCROOT/Unity/embed.rb"` 调用[嵌入脚本](./embed.rb)。直接从工作区运行宿主即可。需要本机 Xcode 命令行工具和系统 [**Ruby**](https://www.ruby-lang.org/)。

| 构建条件 | App 中的结果 |
| --- | --- |
| 模拟器或 `JOBS_SKIP_UNITY=1` | 移除上次嵌入的包，保留检查页，禁用启动。 |
| 真机且本仓已有 `Frameworks/UnityFramework.framework` | 优先使用本仓包，包损坏时直接报出原因。 |
| 真机 Debug 且本仓没有包 | 尝试相邻的 [**Flutter**](https://flutter.dev/) 靶场 `../JobsBaseConfig@JobsFlutterBaseConfigDemo/JobsByPubs/JobsPlatformLabByPub/ios/Frameworks/UnityFramework.framework`。此预编译场景可用于接入检查，不能据此认定存在 `JobsBridge`。 |
| 真机 Release 或其他非 Debug 配置 | 只使用本仓包，避免把邻仓样例带入交付。 |
| 缺包、关键文件有误或签名失败 | 默认提示并继续构建宿主。真机设置 `JOBS_REQUIRE_UNITY=1` 可要求构建失败。显式跳过优先。 |

脚本每次只清理当前构建 App 内的 `Frameworks/UnityFramework.framework`。它检查真机 arm64、框架入口和 Data 关键文件，去掉副本中的开发头、模块与旧签名，再使用本次构建身份签名并严格验签。设置 `CODE_SIGNING_ALLOWED=NO` 时只验证组装，不能用来证明能在真机安装。源包不变。

## 二、<span id="bridge">把消息收发接进自己的场景</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

1. 将 [JobsBridge.cs](./Assets/JobsBridge.cs) 和 [JobsUnityBridge.mm](./Assets/Plugins/iOS/JobsUnityBridge/JobsUnityBridge.mm) 按这里的 `Assets` 相对目录复制到 Unity 工程。按[原生插件规则](https://docs.unity3d.com/es/current/Manual/PluginsForIOS.html)将插件限定为 iOS。两个文件都由 Unity 导出工程编译，不加入宿主 target。
2. 在启动场景创建唯一且激活的 `GameObject`，命名为 `JobsBridge`，挂载同名脚本。保留 `public void ReceiveFromSwiftUI(string message)` 作为接收入口。
3. 导出 iOS 工程，用真机 SDK 构建 `UnityFramework` target。将同一次导出的 `Data` 文件夹加入该 target 的资源，保留目录层级。把成品框架放在本仓 `Frameworks/` 下（该本地导出包已忽略，目录不存在时先创建），确认框架内含 `Data/boot.config`、`Data/globalgamemanagers`、`Data/Managed/Metadata/global-metadata.dat` 和相应场景。
4. 重建真机宿主。脚本 `Start()` 通过插件发布 `JobsUnityBridgeReady`，宿主才发送首条消息。C# 通过 `JobsUnityBridgeReply` 回传 UTF-8 文本。8 秒内没有回传，先核对对象名称、脚本和插件，再点底栏「发送到 Unity」重发。

## 三、<span id="lifecycle">启动、返回和排查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [检查页](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnityDemoView/JobsUnityDemoView.swift)读取当前窗口。缺包时「重新加载」只重新检查已安装的 App，重新打包才能更换引擎。
- [框架适配](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnityFramework/JobsUnityFramework.swift)按 `UnityFramework.h` 声明动态调用，传入宿主 Mach-O 头和框架标识，再调用 `runEmbedded`。同一进程只用一个引擎。
- [会话控制](../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnitySession/JobsUnitySession.swift)恢复原窗口，调用 `unloadApplication` 后等待 `unityDidUnload` 再允许启动。如果引擎主动退出并触发 `unityDidQuit`，需重启应用。
- 真机验收要分别确认场景可见、中文回传、手动重发、返回、再次进入和切换横竖屏。模拟器检查页、签名校验和接口替身测试均不能覆盖这些操作。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
