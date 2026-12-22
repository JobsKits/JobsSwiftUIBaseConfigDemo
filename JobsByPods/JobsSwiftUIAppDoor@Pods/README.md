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

> 当前总行数：17（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

JobsSwiftUIAppDoor 提供登录、注册和忘记密码三种 SwiftUI 卡片，需要 iOS 17 或更高版本。组件处理键盘焦点、密码显示、输入清除、确认密码校验、用户名建议的高亮和行内提示。

## 一、<span id="usage">登录卡片接入与回调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```ruby
pod 'JobsSwiftUIAppDoor', :path => 'JobsByPods/JobsSwiftUIAppDoor@Pods'
```

宿主以 `usernameSuggestions` 提供本地用户名，使用 `onVerificationRequested` 请求验证码。通过 `requiresVerification` 配置需要验证码的模式，默认仅用于忘记密码。提交交由异步的 `onSubmit` 处理，返回 `FieldError` 即可在对应字段显示错误。密码、验证码和提醒状态均由当前卡片持有，账号历史和安全凭据保存由宿主管理。

```swift
import JobsSwiftUIAppDoor

JobsAppDoorCard(usernameSuggestions: { query in
    knownUsernames.filter { query.isEmpty || $0.localizedStandardContains(query) }
}, onVerificationRequested: { mode, username in
    requestCode(mode: mode, username: username)
}, onSubmit: { mode, values in
    await submit(mode: mode, values: values)
})
```

[功能实验室 Demo](../../JobsSwiftUIBaseConfigDemo/Demos/JobsAppDoorDemoView.swift) 使用本地示例数据展示三个模式。

<a id="🔚" href="#前言">返回首页</a>
