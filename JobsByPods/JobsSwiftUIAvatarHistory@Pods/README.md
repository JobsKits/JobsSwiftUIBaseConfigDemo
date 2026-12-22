# JobsSwiftUIAvatarHistory

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、宿主接入](#api)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：14（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

SwiftUI 头像头部随下拉连续放大，展开后浏览宿主传入的历史媒体。

## 一、<span id="api">宿主接入</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- `JobsSwiftUIAvatarHistory` 接收稳定历史 ID、当前头像视图、每页及页面主体。下拉展开，横滑翻页，上滑收起并回传可见项。离页或进入后台时复位。
- 点圆形头像触发 `onEdit`。需要相册和相机时，用 `jobsAvatarPhotoSource` 绑定弹层显隐并接收来源回调。弹层复用本地 `JobsPhotoSourceSheet`，相册和相机同组，红色「取消」独立显示。媒体权限与导入由宿主管理。
- 向组件提供 `currentID` 及全量媒体对应的 `videoIDs`。数据含任意视频时暂停自动翻页，当前页继续播放。纯图轮播由 `allowsAutomaticPaging` 控制，收起、离页和后台停止计时。
- 宿主可在添加媒体后把新 ID 传给 `requestedHistoryID`，展开并定位到对应历史页。
- 下拉高度受展开上限约束，成功展开触发一次轻触反馈，可传 `onSuccessfulExpansion` 播放短音效。
- `JobsSwiftUIAvatarMedia` 支持静态图、GIF 和本地视频。需要下载进度与声音开关时，在展开视频页使用 `JobsSwiftUIAvatarVideo`，传已缓存的 `localFile` 或提供可取消的 `download` 回调。下载用字节比例更新，未知总长度时传 `nil`。播放页等首帧或缓冲时在画面中央显示旋转提示。活动页默认静音自动播放，有音轨时右上角可切换声音。页面失活时停止下载并恢复静音。
- 选择、删除、当前头像资源、持久化及授权由宿主处理。完整接入示例见[功能实验室](../../JobsSwiftUIBaseConfigDemo/JobsAvatarHistoryDemoView/JobsAvatarHistoryDemoView.swift)。

示例以分块拷贝已内置的样片演示实际字节进度。下载回调和本地文件的生命周期由宿主管理。

<a id="🔚" href="#前言">返回首页</a>
