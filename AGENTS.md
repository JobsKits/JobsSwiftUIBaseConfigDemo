# JobsSwiftUIBaseConfigDemo 项目级 AI 工作规约

![Jobs出品，必属精品](./icon.png)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、每次改动都同步受影响的官网内容](#diff)
- [二、差异与入口](#scope)
- [三、依赖数据中心与交付](#dependencies)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

适用本仓。先读[根说明](./README.md)、[资产盘点](./.项目相关报告/App骨架功能盘点.md)、[组件规约](./JobsSwiftModules/AGENTS.md)和目标包的维护要求。项目约束直接写在 AGENTS.md，保留各组件自己的说明和验收入口。

## 一、<span id="diff">每次改动都同步受影响的官网内容</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

1. 从本仓根执行 `git status --short`、`git diff --name-status`、`git diff --cached --name-status`。核对未跟踪文件、删除与重命名，跨提交按明确基线和目标比较。分清本轮与并行改动，保留他人工作。
2. 每次修改项目代码，都在同一任务中据差异核对并更新[项目官网](./.官网/index.html)。沿直接消费方定位影响，仅同步对应部分。确认现有说明仍准确时记录判断依据，无须逐页重审或改日期。
3. 只改 Jobs 自维护内容。供应商、缓存、签名配置及自动生成的第三方工程保持原样。项目脚本和测试归 [Scripts](./Scripts/)，报告归 [.项目相关报告](./.项目相关报告/)，首页、资源和公开数据归 [官网](./.官网/README.md)，只保留一份主站入口。

## 二、<span id="scope">差异与入口</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 变更 | 对应检查 |
| --- | --- |
| 包、API、样例和约束 | 同步包内 README、AGENTS、独立站和[组件目录](./JobsSwiftModules/.官网/index.html)，实测调用、上下游和评分依据。 |
| 宿主路由、交互、资源和默认值 | 更新资产盘点、受影响的说明、截图、热区与交互。官网项目名完整单行，模型内示例原地打开和返回，保持外页滚动位置。区分设备实测、模拟和待验。 |
| 依赖清单、安装、脚本与构建 | 核对入口、分支条件、工作流、图表与真实产物。安装入口及工程补丁留在 Podfile，组件清单和 Debug 条件留在 Podfile.deps。邻仓共享 Pod 不复制成本仓自建项。 |
| 测试、评分、Git 过滤和发布 | 按证据更新范围和结果，分清失败、未执行、跳过和通过。变更公开文件时同步检查属性白名单和导出脚本。 |

## 三、<span id="dependencies">依赖数据中心与交付</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

- [graph.json](./.官网/Dependencies/graph.json) 是唯一底稿。人用网页查上下游，AI 按 schemaVersion 读取声明及 resolved，边从使用方指向依赖方。读取 JobsSwiftModules 的本地 Podspec 和 Scripts 下的 CodeGraph 挂载 Pod。共享组件从 Podfile.deps 与锁文件确认，保留外部仓库边界。post_integrate 注册成功退出回调，等锁文件写完后才更新。精简模式仍同步，跳过、只读、集成失败或锁文件缺失时保留上一版。 解析缺失不视作无依赖，不另建长报告。
- [生成器](./Scripts/ScriptsByPods/generate_graph.rb/README.md)和[官网说明](./.官网/README.md)列明触发与手动核验方式。校验 `ruby Scripts/ScriptsByPods/generate_graph.rb/generate_graph.rb --root . --check`、`node .官网/Tools/site.mjs --check` 和[文档过滤器](./.jobs-markdown-toc/README.md)，按变更验证桌面与窄屏、深浅主题、离线读取及发布目录。禁止手改底稿或把本机路径、账户、密钥带入静态制品。
- 只有获得相应授权后才提交或推送。推送 main 会触发 [Pages](./.github/workflows/website-pages.yml)，核对同一提交的工作流、线上地址与工程回归。父仓指针和其他仓库单独处理。

- **[Bazel 构建](./README.md#bazel)**　组件依赖变化后按官网说明更新底稿，用 `ruby Bazel/registry.rb` 同步注册表，再执行 `./bazelw run //:verify`。维护[原生组件](./Bazel/native.bzl)时核对生产源码、资源和混编边界。Bazel 独立示例和宿主工作区分别构建，不编辑生成的 Xcode 工程。

- **JobsOCR 双向维护**　任一使用端或产品仓修改共享实现时，AI 在同一任务内核对产品与全部已接入的副本。逐项合并 Rust 核心、CLI、C 接口、测试、Cargo 依赖及锁、许可和 [Bazel 规则](./Bazel/OCR/defs.bzl)。用产品仓的 `Bazel/check_consumers.rb` 传入各 SDK 目录做只读比对。保留宿主的打包方式、目录和独立改动，冲突未判明时保留两侧并列出差异。构建只用仓内文件，禁止引入本机产品仓路径、跨仓软链接或自动覆盖脚本。

<a id="🔚" href="#前言">我是有底线的➤点我回到首页</a>
