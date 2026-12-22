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

> 当前总行数：11（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

SwiftUI 语音录制与播放组件。独立工程只需安装本地 Pod。播放器用 `AVAudioEngine` 读取宿主提供的文件，支持进度、暂停、关闭、波形定位与直接点击循环 1×／2×／3×／5× 倍速。

## 一、<span id="entry">入口与生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 页面持有 `JobsVoicePlayback`，传给 `JobsVoicePlaybackPanel`。异步调用 `play(_:id:startFraction:)` 后，播放器状态供消息行和顶部面板共同刷新。行内 `JobsVoiceWaveform` 提供横拖预览和无障碍步进。已载入语音调用 `seek(toFraction:)`，保留播放或暂停状态。
- 宿主声明麦克风用途后，可异步调用 `JobsVoiceRecorder.start()` 请求权限并录音。调用 `finish()` 获得临时 M4A 和时长，文件交给宿主维护。取消或录音中断时，组件清理未交付的临时文件。音频会话激活、录音文件读取和波形采样在后台执行。
- 宿主决定音源访问权限。播放结束、关闭、退到后台与收到系统音频中断时，播放器清除当前状态。页面离开或消息失权时调用 `stop()`。
- 在功能实验室搜索「语音消息与倍速播放」。可播放预置合成语音，也可录制临时语音。录音可从行尾左滑删除，删除正在播放的条目会停止播放。离开页面时清理该 Demo 的合成音频和录音。

## 二、<span id="verification">验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

2026-11-27 在 Xcode 27.2 编译完整工作区，并在 iPhone 17（iOS 27.2 模拟器）验证倍速循环、5×实际进度、从波形中段开播、暂停时拖拽定位、系统麦克风授权、录音回放和左滑删除。通过临时目录前后对比确认删除录音及从搜索返回时的文件清理。[App 骨架功能盘点](../../.项目相关报告/App骨架功能盘点.md#voice-playback-20261127)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
