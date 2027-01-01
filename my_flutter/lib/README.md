# [**Flutter**](https://flutter.dev/) 文本编辑页

![Jobs出品，必属精品](../../.github/assets/JobsSwiftUIBaseConfigDemo.gif)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、修改交互](#editor)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：9（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[页面入口](./main.dart)只处理宿主交给本次请求的文本、文案和明暗主题。页面随[原生表单](../README.md#prepare)启动。单独运行 [**Dart**](https://dart.dev/) 文件时没有原生通道，不能验证消息回传。

## 一、<span id="editor">修改交互</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 在 `_handleCall` 中解析 [open 参数](../README.md#channel)。仅新请求覆盖输入框，避免主题刷新冲掉草稿。
- 在 `_reply` 中发送编辑结果并等待确认。失败时允许重试，关闭页面时释放输入控制器和消息监听。
- 修改交互后运行[组件测试](../test/README.md)，再回到靶场根目录运行 `ruby my_flutter/prepare.rb` 重新编译。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
