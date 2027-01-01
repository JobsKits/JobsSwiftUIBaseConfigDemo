# <span id="前言">JobsSwiftUIAppDoor</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、登录卡片接入与回调](#usage)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：64（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**登录与注册卡片**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsSwiftUIAppDoor/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

在同一张 SwiftUI 卡片里切换登录、注册和密码找回，按字段显示校验结果。

**适用环境**　`JobsSwiftUIAppDoor 1.0.0` · `iOS 17.0 及以上 · Swift 5.0`　[JobsSwiftUIAppDoor.podspec](./JobsSwiftUIAppDoor.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsSwiftUIAppDoor', :path => 'JobsSwiftModules/JobsSwiftUIAppDoor@Pods'
```

**调用示例**　宿主传入验证码请求和异步提交回调。示例将手机号作为用户名，注册和找回密码时显示验证码输入框。校验失败时从 submit 返回对应的 FieldError，成功后由宿主完成跳转。

```swift
import SwiftUI
import JobsSwiftUIAppDoor

struct AccountEntry: View {
    let requestCode: (JobsAppDoorCard.Mode, String) -> Void
    let submit: (JobsAppDoorCard.Mode, JobsAppDoorCard.Values) async -> JobsAppDoorCard.FieldError?

    var body: some View {
        JobsAppDoorCard(requiresVerification: {
            $0 != .login
        },
                        onVerificationRequested: requestCode,
                        onSubmit: submit)
    }
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsSwiftUIAppDoor"]
  P --> A["JobsAppDoorCard"]
  A --> B["校验必填项及注册密码一致性"]
```

**关键流程图**

```mermaid
flowchart LR
  A["选择登录、注册或找回密码"] --> B["JobsAppDoorCard"] --> C["校验必填项及注册密码一致性"] --> D["提交表单或显示字段错误"]
```

**数据库与版本**　用户名、密码和验证码只存于当前表单状态，组件不建库。账号历史及凭据的安全保存由宿主管理。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsSwiftUIAppDoor.podspec 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | JobsSwiftUIAppDoor.podspec 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsSwiftUIAppDoor@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。XCTest 通过 2 项，失败 0，跳过 0。姓名建议在本地化匹配时高亮命中部分并保留原文，空白或未命中时不添加样式。 |
| 应用联验 | 0 / 5 |  **待验证宿主流程「校验必填项及注册密码一致性 → 提交表单或显示字段错误」。** |
<!-- /component-guide -->

JobsSwiftUIAppDoor 提供登录、注册和忘记密码三种 SwiftUI 卡片，需要 iOS 17 或更高版本。组件处理键盘焦点、密码显示、输入清除、确认密码校验、用户名建议的高亮和行内提示。

## 一、<span id="usage">登录卡片接入与回调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```ruby
pod 'JobsSwiftUIAppDoor', :path => 'JobsSwiftModules/JobsSwiftUIAppDoor@Pods'
```

宿主以 `usernameSuggestions` 提供本地用户名，使用 `onVerificationRequested` 请求验证码。通过 `requiresVerification` 配置需要验证码的模式，默认仅用于忘记密码。提交交由异步的 `onSubmit` 处理，返回 `FieldError` 即可在对应字段显示错误。密码、验证码和提醒状态均由当前卡片持有，账号历史和安全凭据保存由宿主管理。

```swift
import JobsSwiftUIAppDoor

JobsAppDoorCard(usernameSuggestions: { query in
    knownUsernames.filter {
        query.isEmpty || $0.localizedStandardContains(query)
    }
},
                onVerificationRequested: { mode, username in
                    requestCode(mode: mode,
                                username: username)
                },
                onSubmit: { mode, values in
                    await submit(mode: mode,
                                 values: values)
                })
```

[功能实验室 Demo](../../JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsAppDoorDemoView.swift) 使用本地示例数据展示三个模式。

<a id="🔚" href="#前言">返回首页</a>
