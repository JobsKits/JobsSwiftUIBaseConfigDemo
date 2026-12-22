# JobsPhotoSourceSheet

## 🔥 <span id="前言">前言</span>

> 当前总行数：4（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

从宿主控制器底部显示全宽深色来源面板。拍摄在首行，标题前显示 📷，可用 `cameraSubtitle` 提示支持「照片」或「照片或视频」。相册居第二行，底部单独放「取消」，背景填充底部安全区。点击遮罩、取消或执行无障碍退出都会收起面板。

## 一、<span id="usage">面板接入与文案</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 `JobsPhotoSourceSheet.present` 传入当前语言标题和相册、拍摄回调。默认省略副标题，既有相册、拍摄和取消的无障碍标识保持可用。面板关闭后执行选择回调，宿主负责授权、资源类型与业务存储。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
