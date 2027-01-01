# JobsSwiftUIVoicePlayback

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、入口与生命周期](#entry)
- [二、验证](#verification)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：74（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**语音播放与倍速控制**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsSwiftUIVoicePlayback/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

用同一个播放器同步面板与消息进度，支持波形定位、暂停、倍速播放和临时录音。

**适用环境**　`JobsSwiftUIVoicePlayback 0.0.1` · `iOS 15.0 及以上 · Swift 5.0`　[JobsSwiftUIVoicePlayback.podspec](./JobsSwiftUIVoicePlayback.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsSwiftUIVoicePlayback', :path => 'JobsSwiftModules/JobsSwiftUIVoicePlayback@Pods'
```

**调用示例**　传入可读的本地音频 URL 和稳定的消息 ID。示例在页面出现后异步开播，失败时提示用户，退出时停止播放。录音功能另需宿主声明麦克风用途。

```swift
import SwiftUI
import JobsSwiftUIVoicePlayback

struct VoiceMessage: View {
    let file: URL
    let messageID: String
    @StateObject private var player = JobsVoicePlayback()
    @State private var failed = false

    var body: some View {
        VStack {
            if failed {
                Text("无法播放这条语音")
            }
            JobsVoicePlaybackPanel(player: player,
                                   title: "语音消息",
                                   playLabel: "播放",
                                   pauseLabel: "暂停",
                                   rateLabel: "倍速",
                                   closeLabel: "关闭")
        }
        .task(id: messageID) {
            failed = false
            do {
                try await player.play(file,
                                      id: messageID)
            } catch {
                if !Task.isCancelled {
                    failed = true
                }
            }
        }
        .onDisappear {
            player.stop()
        }
    }
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsSwiftUIVoicePlayback"]
  P --> A["JobsVoicePlayback"]
  A --> B["AVAudioEngine 播放并更新状态"]
```

**关键流程图**

```mermaid
flowchart LR
  A["本地音频与消息 ID"] --> B["JobsVoicePlayback"] --> C["AVAudioEngine 播放并更新状态"] --> D["面板同步进度与倍速"]
```

**数据库与版本**　播放状态驻留内存。录音结束会交付临时 M4A 文件，后续保存或删除由宿主负责。取消录音时清理未交付文件，无独立数据库。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsSwiftUIVoicePlayback.podspec 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | JobsSwiftUIVoicePlayback.podspec 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsSwiftUIVoicePlayback@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。XCTest 通过 2 项，失败 0，跳过 0。缺失音频生成低幅占位波形，双声道样本能读取第二声道并将峰值归一化。 |
| 应用联验 | 0 / 5 |  **待验证真机音频路由与播放中断。** |
<!-- /component-guide -->

SwiftUI 语音录制与播放组件。独立工程只需安装本地 Pod。播放器用 `AVAudioEngine` 读取宿主提供的文件，支持进度、暂停、关闭、波形定位与直接点击循环 1×／2×／3×／5× 倍速。

## 一、<span id="entry">入口与生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 页面持有 `JobsVoicePlayback`，传给 `JobsVoicePlaybackPanel`。异步调用 `play(_:id:startFraction:)` 后，播放器状态供消息行和顶部面板共同刷新。行内 `JobsVoiceWaveform` 提供横拖预览和无障碍步进。已载入语音调用 `seek(toFraction:)`，保留播放或暂停状态。
- 宿主声明麦克风用途后，可异步调用 `JobsVoiceRecorder.start()` 请求权限并录音。调用 `finish()` 获得临时 M4A 和时长，文件交给宿主维护。取消或录音中断时，组件清理未交付的临时文件。音频会话激活、录音文件读取和波形采样在后台执行。
- 宿主决定音源访问权限。播放结束、关闭、退到后台与收到系统音频中断时，播放器清除当前状态。页面离开或消息失权时调用 `stop()`。
- 在功能实验室搜索「语音消息与倍速播放」。可播放预置合成语音，也可录制临时语音。录音可从行尾左滑删除，删除正在播放的条目会停止播放。离开页面时清理该 Demo 的合成音频和录音。

## 二、<span id="verification">验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-27 在 Xcode 27.2 编译完整工作区，并在 iPhone 17（iOS 27.2 模拟器）验证倍速循环、5×实际进度、从波形中段开播、暂停时拖拽定位、系统麦克风授权、录音回放和左滑删除。通过临时目录前后对比确认删除录音及从搜索返回时的文件清理。[App 骨架功能盘点](../../.项目相关报告/App骨架功能盘点.md#voice-playback-20261127)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
