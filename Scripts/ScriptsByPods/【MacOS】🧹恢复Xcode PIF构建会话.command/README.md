# `恢复 Xcode PIF 构建会话`

![Jobs出品，必属精品](https://picsum.photos/1500/400)

[toc]

---

## 🔥 <font id=前言>前言</font>

本目录提供独立的 MacOS `zsh` 脚本，用于处理 Xcode 偶发的依赖图会话冲突：

```text
Could not compute dependency graph:
MsgHandlingError(message: "unable to initiate PIF transfer session (operation in progress?)")
```

脚本既可由 `Podfile` 的 `post_integrate` 在 `pod install` 写入工作区后自动调用，也可在终端独立诊断和恢复。

## 一、脚本行为 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

恢复过程按以下顺序执行。安装钩子自动执行，独立修复由终端确认启动。

- 获取四套 iOS 工程在同一临时目录下共用的互斥锁，串行化并发的 `pod install` 收尾动作。
- 采集当前用户的 `xcodebuild`、`SWBBuildService` 和 `XCBBuildService` 进程快照。
- 检测到活动的 `xcodebuild` 或构建服务子进程时，安装钩子每秒重新采集进程快照，最多等待 30 秒。空闲后自动继续，超时则报告 PIF 尚未恢复。独立恢复遇到活动构建时安全跳过。
- 安装钩子仅定位所选 Xcode 的 GUI 构建服务。发送 `TERM` 前复核服务与父进程的身份以及活动状态，最多等待 5 秒退出。独立修复按终端确认执行。
- 在没有活动构建信号时，通过 `xcodebuild -workspace ... -list` 验证工作区依赖图入口，最长等待 60 秒。

## 二、安全边界 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 不关闭 Xcode 主进程。
- 不删除 `DerivedData`、ModuleCache、Pods 或工程文件。
- 同一临时目录下的恢复实例串行执行。
- 不终止其他用户的进程。
- 不打断可识别的活动 `xcodebuild` 或带子进程的构建服务。
- 验证超时时，只终止本脚本自己启动的 `xcodebuild`。
- 恢复或工作区验证失败时，`pod install` 返回非零并保留诊断。此时工作区已写入，本轮锁文件可能尚未写入。

## 三、运行方式 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1 `pod install` 后自动运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

终端、Finder 右键 Pod Install 和 Xcode Behaviors 共用 Podfile 收尾。工作区集成完成后自动解锁，无须再次确认。纯净模式、跳过可选任务及无交互终端都照常执行。Podfile 以 `--pod-install-hook` 同步调用。等待活动构建超时、恢复失败或工作区验证失败时，安装命令返回非零。需要只读诊断时可单独运行本脚本。

### 3.2 只读诊断 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
./【MacOS】🧹恢复Xcode\ PIF构建会话.command --check-only
```

该模式只报告哪些服务处于活动状态或可安全回收，不发送任何终止信号，也不启动依赖图验证。

### 3.3 独立恢复 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
./【MacOS】🧹恢复Xcode\ PIF构建会话.command
```

独立运行或由 Pod 辅助流程交互调用时，脚本先显示影响范围与确认提示。直接回车恢复，输入任意字符后回车取消，空格也算输入。输入结束或无交互终端时跳过。`JOBS_POD_INSTALL_INTERACTION=check-only` 等同于只读诊断，`skip` 明确跳过。

可选参数：

- `--project-root 路径`：指定包含 `.xcworkspace` 的工程根目录。
- `--skip-verify`：完成安全回收后不运行 `xcodebuild -list`。
- `--help`：显示参数说明。

## 四、日志 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

日志统一写入 `$TMPDIR`：

- `【MacOS】🧹恢复Xcode PIF构建会话.log`：进程判断、回收和汇总日志。
- `【MacOS】🧹恢复Xcode PIF构建会话.xcodebuild-list.log`：工作区依赖图验证输出。

## 五、常见问题 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1 为什么不直接删除 DerivedData？ <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

该错误的直接冲突点通常是构建服务中的并行 PIF 会话。先回收空闲会话的影响更小，也不会让所有工程重新编译。

### 5.2 检测到活动构建时怎么办？ <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果活动构建持续到等待超时，等构建结束后可复制诊断中打印的命令，仅重试 PIF 恢复和工作区验证。

### 5.3 自动恢复失败时的安装结果 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

四套 iOS 工程均要求安装钩子成功完成。失败时可从终端和临时日志查看诊断。构建结束并处理诊断中报告的故障后，重新运行 `pod install` 完成安装。单独重试 PIF 只恢复并验证会话，CocoaPods 仍需完成 `Podfile.lock` 和 `Pods/Manifest.lock` 等收尾写入。

**终端配色保护：** 独立运行时，在支持完整保存与恢复配色的交互终端中临时使用黑底白字及统一强调色；正常结束、失败或可捕获中断后恢复进入前的配色，不修改终端全局偏好或 Shell 启动配置。不支持完整保护、无交互终端、`NO_COLOR`、既有纯文本模式和 Sourcetree 场景不切换配色，并沿用纯文本输出约定。强制终止（如 `kill -9`）无法由脚本自身保证恢复，请使用运行时显示的独立恢复入口。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
