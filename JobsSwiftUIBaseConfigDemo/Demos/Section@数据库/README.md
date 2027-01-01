# 数据库

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、内容与入口](#contents)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：14（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

对应「数据库」分组。通过首页的 HomeSection 和 DemoFeature查看列表顺序和页面入口。

## 一、<span id="contents">内容与入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [LocalDatabaseDemoView](<./LocalDatabaseDemoView>)。
- [CoreDataDemoView.swift](<./CoreDataDemoView.swift>)。

**离线消息演示**　点击 [**JobsMobileDB**](<./JobsMobileDBDemoView/JobsMobileDBDemoView.swift>) 进入。主工程在[依赖清单](../../../Podfile.deps)中用 [**CocoaPods**](https://cocoapods.org/) 引入本地模块 [**JobsMobileDB** 0.1.0-dev](<../../../JobsSwiftModules/JobsMobileDB@Pods/README.md>)，内置 [**SQLite**](https://www.sqlite.org/) 3.53.0，无需另行下载数据库。执行 `pod install` 后打开工作区，[读写代码](./JobsMobileDBDemoView/JobsMobileDBDemoStore.swift)通过 `import JobsMobileDBKit` 使用演示接口。

1. 默认读取账号 A。生成 1,000 条消息并离线发送一条，待发为 1。关闭应用并重新进入，确认待发记录仍在。
2. 点「重开数据库」和「重复确认两次」。总数应保持 1,001，待发为 0，已发送为 1。点「验证事务回滚」，总数不变。
3. 每页 50 条，第 2 页应从第 951 条开始。切换到 B，首次进入应为 0 条。切回 A，消息仍在。
4. 独立压测写入 10,000 条并核对，结果栏显示本次耗时，页面消息仍来自当前账号。确认重置只会清空当前账号的测试消息和待发队列。

样例在应用私有目录 `Application Support/JobsMobileDBDemo` 里明文保存，不要写入真实聊天内容。详见[资产与实测](<../../../.项目相关报告/App骨架功能盘点.md#jobs-mobile-db>)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
