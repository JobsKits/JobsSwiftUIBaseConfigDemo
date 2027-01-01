# SwiftUI 持续集成

## 🔥 <span id="前言">前言</span>

> 当前总行数：14（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[**GitHub Actions**](https://docs.github.com/actions) 的 [Build Simulator App](./workflows/build_simulator_app.yml) 对 `main`、`codex/**` 推送和 Pull Request 自动运行，也可从 Actions 页面手动触发当前分支。

## 一、<span id="stages">构建阶段与产物</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 阶段 | 检查与产物 |
| --- | --- |
| 环境 | `xcode-27` runner，明确选择 Xcode 27.1，拒绝低于 iOS 27.1 的 Simulator SDK |
| 共享依赖 | 在 `SwiftUI/` 旁检出 [**JobsSwiftBaseConfigDemo**](https://github.com/JobsKits/JobsSwiftBaseConfigDemo) 的 `SWIFT_PODS_SHA` 指定提交。优先使用 `JobsSwiftModules/`，旧提交只有 `JobsByPods/` 时在临时检出中复制到 `JobsSwiftModules/`。安装前核对提交、[锁文件](../Podfile.lock) 中的跨仓路径与稀疏检出清单，逐个检查 `.podspec` |
| 依赖 | Ruby 3.3、CocoaPods 1.17.0，按已提交锁文件执行 `pod install --deployment --no-repo-update`；临时 runner 显式使用源模块的 CDN 模式，避免 Specs Git 冷克隆；Gem / Pods 安装各限时 5 分钟，分别保留日志；不运行 CodeGraph 后台索引 |
| 构建 | 独立执行 Debug、Release 的完整 arm64 Simulator App 构建，保留原工程 Build Phases，不要求签名 |
| 产物 | 核对 Bundle ID、实际可执行文件、Simulator 平台和 SDK 后，上传完整 `.app` ZIP |
| 证据 | 依赖安装日志、构建日志、xcresult 与平台检查输出；失败也保留已生成的证据，保存 7 天 |

## 二、<span id="verification">本机复现与测试范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

应用工程没有独立测试目标。工作流构建两种配置，组件测试另行运行。[JobsMobileDB](../JobsSwiftModules/JobsMobileDB@Pods/README.md) 随本仓检出，按[依赖清单](../Podfile.deps)生成 `JobsMobileDB-Unit-Stability` 测试方案。[本地验证](../.项目相关报告/JobsMobileDB/CocoaPods.json)列明组件测试与宿主界面操作范围。构建通过只表示对应提交的两种配置可编译；Duo 的折叠姿态、分屏、安全区换边和浮钮交互仍需可用的模拟器或真机验收。任一构建或产物检查失败会保留失败结果。

本机复现时，在本仓副本的同级准备 `JobsBaseConfig@JobsSwiftBaseConfigDemo/`。变更共享 Pod 时，同步核对 [依赖声明](../Podfile.deps)、工作流中的提交与目录清单，以及锁文件的子规格、传递依赖和校验和。构建前先用仓内脚本生成 OCR 核心，再按锁文件安装。共享 Pod 的 `Package.swift` 仅供包管理器解析，[Podfile](../Podfile) 对误收清单的三个目标单独排除该文件。

原工程自动打包脚本会替换当前检出目录的 `build/`。runner 每次使用新的检出目录；本机复现应在独立副本中执行，DerivedData 与日志放在副本 `build/` 之外。发布到远端前，新增工作流不代表 GitHub 已运行或通过。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
