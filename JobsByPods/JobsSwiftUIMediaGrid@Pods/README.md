# JobsSwiftUIMediaGrid

## 🔥 <span id="前言">前言</span>

> 当前总行数：10（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

SwiftUI 媒体九宫格。通过 `UIViewRepresentable` 使用与 UIKit 工程同源的 `JobsMediaGrid`，支持静态图、动图和视频，每行三格，最多九项。

## 一、<span id="usage">接入示例与媒体权限</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import JobsMediaGrid
import JobsSwiftUIMediaGrid

JobsSwiftUIMediaGrid(items: $attachments, isEditing: editing)
JobsSwiftUIMediaGrid(items: post.media)
```

编辑时点击末尾加号打开相册／相机，长按资源格可拖动换位或移入删除区。剩余格子动画向前补齐，满九项时隐藏加号。只读时点按或长按打开黑底横向分页阅览，图片可缩放，视频默认静音，上下拖动可退出。有效资源格在两种模式下长按都有触感反馈。

使用相机时，宿主需声明相机权限用途。相机视频录制还需声明麦克风权限用途。模块支持可编辑 Binding 与只读资源数组，编辑顺序由宿主持有，所选临时视频的生命周期由共享模块维护。

本工程借助相对路径引用同级 Swift UIKit 工程的共享 Pod。主 App 的「九宫格」和「朋友圈」提供独立入口，使用同一份预置媒体。Stability 覆盖编辑 Binding、拖删后收敛行高和只读模式。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
