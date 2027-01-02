# SwiftUI · Bazel 一键构建

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、常用操作](#commands)
- [二、环境与影响](#environment)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：27（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

在 Finder 双击工程根目录的 [build-ios.command](../../build-ios.command)，阅读提示后按回车。也可以直接运行[脚本本体](./【MacOS】🚀Bazel一键构建.command)。入口编译可在 iPhone 和 iPad 模拟器运行的 App，运行与断点调试仍从 [Xcode 工作区](../../项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcworkspace/)进入。

## 一、<span id="commands">常用操作</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

在工程根目录任选一条命令。首次使用、修改 OCR 或依赖后选完整构建。

```shell
./build-ios.command
./build-ios.command --quick
./build-ios.command --quick --yes
./build-ios.command --native
./build-ios.command --xcode
./build-ios.command --xcode-all
./build-ios.command --help
```

| 参数 | 行为 |
| --- | --- |
| 不带参数 | 用 [bazelw](../../bazelw) 依次执行 `run //:install_ocr`、`run //:prepare`、`run //:app_modules` |
| `--quick` | 仅执行 `run //:app`，设置 `JOBS_SKIP_BUILD_IPA=YES` 跳过 IPA 快照，保留 `build/`，适合依赖不变时使用 |
| `--native` | 通过 `build --config=ios //Bazel/App:JobsSwiftUIBazel` 编译已迁移的 11 个 Swift 库，打包模拟器验证 App |
| `--xcode` | 通过 `run //Bazel/App:xcodeproj` 生成头像示例聚焦工程 |
| `--xcode-all` | 通过 `run //Bazel/App:xcodeproj_all` 展示所有已迁移库 |
| `--yes` | 免去入口的回车确认，可与任一模式组合。安装时只执行工程集成步骤 |
| `-h`、`--help` | 输出用法后退出 |

## 二、<span id="environment">环境与影响</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

使用 macOS 系统 `/bin/zsh`，由工程的 Ruby 启动器下载并校验 [**Bazel**](https://bazel.build/)。按[工程准备说明](../../README.md#bazel)配置 Xcode、CocoaPods、Rust 和同级 Swift UIKit 工程。

完整构建会安装 iOS OCR 库，旧产物有差异时备份到该 SDK 的 `.build-rust-ocr`。随后按锁文件执行 `pod install --deployment --no-repo-update`，跳过网络探测、PIF 恢复、CodeGraph 和 Skills 安装。构建主应用时读取 Xcode 依赖图并核对 15 个本地组件的二进制文件。完整和快速模式均跳过 IPA 快照，保留 `build/`。工程专属的 `HostDerivedData` 可通过 `JOBS_BAZEL_DERIVED_DATA` 另选目录。独立批编仍可执行 `./bazelw build //JobsSwiftModules:all_modules`。

模式互斥。原生和工程生成模式只需 Apple Silicon、完整 Xcode 和模拟器 SDK，首次使用需要联网下载工具链依赖。原生构建复用 `.jobs-bazel-cache/`，不自动安装或启动 App。`--xcode` 和 `--xcode-all` 都会覆盖根目录的 `项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBazel.xcodeproj`，保留传统宿主工程。打开生成的工程后选择 `JobsSwiftUIBazel` 和 iPhone 或 iPad 模拟器运行，示例用头像模块验证源码、链接和调试。工程结构变更后重新生成。[架构图与支持范围](../../README.md#bazel)

按 Ctrl+C 取消。没有交互终端时须显式传入 `--yes`。脚本显示本次私有阶段日志的临时路径，子命令详情直接输出到终端。任一步失败会停止并返回该步的退出码，已完成的步骤不会自动撤销。

<a id="🔚" href="#前言">我是有底线的➤点我回到首页</a>
