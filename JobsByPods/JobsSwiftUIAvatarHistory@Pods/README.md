# JobsSwiftUIAvatarHistory

![Jobs出品，必属精品](https://picsum.photos/1500/400)

[toc]

---

## 🔥 <span id="前言">前言</span>

SwiftUI 头像头部随下拉连续放大，展开后浏览宿主传入的历史媒体。

## 一、<span id="api">宿主接入</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- `JobsSwiftUIAvatarHistory` 接收稳定历史 ID、当前头像视图、每页及页面主体。上滑回到顶部时回传可见项，离页或进入后台时复位。
- `JobsSwiftUIAvatarMedia` 支持静态图、GIF 和视频。视频层静音播放，非活动页暂停并清理动画。宿主按 `playing` 状态控制实际播放时机。
- 选择、删除、当前头像资源、持久化及授权由宿主处理。完整接入示例见[功能实验室](../../JobsSwiftUIBaseConfigDemo/JobsAvatarHistoryDemoView/JobsAvatarHistoryDemoView.swift)。

<a id="🔚" href="#前言">返回首页</a>
