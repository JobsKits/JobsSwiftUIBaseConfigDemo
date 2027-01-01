# [**Flutter**](https://flutter.dev/) 消息通道测试

![Jobs出品，必属精品](../../.github/assets/JobsSwiftUIBaseConfigDemo.gif)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、运行测试](#run)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：13（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[bridge_test.dart](./bridge_test.dart) 使用测试消息信使模拟原生收发。用例覆盖握手、拒绝缺字段的请求、预填、中文和表情回传、切换主题保留输入、失败重试及页面释放。

## 一、<span id="run">运行测试</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在靶场工程根目录执行。下列命令使用本机缓存，首次缺包时按[准备步骤](../README.md#prepare)补齐依赖。

```shell
cd my_flutter
flutter pub get --offline \
    --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
```

组件测试只检查 [Dart 页面](../lib/main.dart)和[通道约定](../README.md#channel)。框架装载、系统键盘、下滑取消和真机签名需在原生工作区单独验证。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
