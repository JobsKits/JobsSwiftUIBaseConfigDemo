# <span id="前言">JobsSwiftUISearcher</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、从输入到结果行](#query)
- [二、历史记录与清理](#history)
- [三、在宿主中核对](#example)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：78（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

<!-- component-guide -->
<span id="component-guide"></span>**搜索与本地历史**　[组件官网](https://jobskits.github.io/JobsSwiftUIBaseConfigDemo/JobsSwiftModules/JobsSwiftUISearcher/) · [本地官网](./.官网/index.html) · [AI 维护规约](./AGENTS.md)

输入关键词筛选宿主数据，高亮匹配文字，清空输入后可从历史记录继续查找。

**适用环境**　`JobsSwiftUISearcher 1.0.0` · `iOS 17.0 及以上 · Swift 5.0`　[JobsSwiftUISearcher.podspec](./JobsSwiftUISearcher.podspec)

最低系统按组件清单列出。宿主还需满足所选子模块及传递依赖的要求。

**清单依赖**　清单未列出额外的包依赖。

**接入示例**　在宿主 Podfile 的目标内声明本地路径，补齐本地依赖后运行 pod install，打开生成的工作空间。

```ruby
pod 'JobsSwiftUISearcher', :path => 'JobsSwiftModules/JobsSwiftUISearcher@Pods'
```

**调用示例**　结果项须符合 Identifiable。示例按城市名称筛选并高亮命中部分，选择后把城市名交给宿主。为不同业务设置独立的 historyKey。

```swift
import SwiftUI
import JobsSwiftUISearcher

struct CitySearch: View {
    struct City: Identifiable {
        let name: String
        var id: String {
            name
        }
    }

    let select: (String) -> Void
    private let cities = [City(name: "杭州"), City(name: "苏州")]
    private let labels = JobsSwiftUISearcherLabels(placeholder: "搜索城市",
                                                  history: "搜索历史",
                                                  emptyHistory: "暂无搜索历史",
                                                  clearHistory: "清空搜索历史？",
                                                  deleteHistoryItem: "删除记录",
                                                  noResults: "没有匹配城市",
                                                  noResultsDescription: "请更换关键词",
                                                  clearQuery: "清除输入",
                                                  clearHistoryAction: "清空",
                                                  cancelClearHistory: "取消")

    var body: some View {
        JobsSwiftUISearcher(labels: labels,
                            historyKey: "cities.search.history",
                            results: { query in
                                cities.filter {
                                    query.matches($0.name)
                                }
                            },
                            onSelection: {
                                select($0.name)
                            }) { city, query in
            Text(query.highlighted(city.name,
                                    background: .blue))
        }
    }
}
```

**架构图**　[**Mermaid**](https://mermaid.js.org)

```mermaid
flowchart TD
  H["iOS 宿主"] --> P["JobsSwiftUISearcher"]
  P --> A["JobsSwiftUISearchQuery"]
  A --> B["过滤结果并高亮命中范围"]
```

**关键流程图**

```mermaid
flowchart LR
  A["输入城市名称"] --> B["JobsSwiftUISearchQuery"] --> C["过滤结果并高亮命中范围"] --> D["记住关键词并回传所选城市"]
```

**数据库与版本**　历史词按 historyKey 存入 AppStorage，使用二进制属性列表编码字符串数组。默认最多保存 20 条，搜索结果本身不落库。

**工程评分 · 接入就绪度 95/100**　清单、入口、接入与说明共 70 分。可复核检查占 5 分，自动化通过率占 15 分，全过且无跳过再得 5 分，应用联验占 5 分。网页模拟不计分。 [验证记录](./.官网/验证记录.json)

| 维度 | 得分 / 满分 | 证据与扣分原因 |
| --- | ---: | --- |
| 发布信息 | 20 / 20 | JobsSwiftUISearcher.podspec 标明版本和适用环境。 |
| 入口与授权 | 15 / 15 | JobsSwiftUISearcher.podspec 可查。LICENSE 可查。 |
| 宿主接入 | 20 / 20 | JobsSwiftModules/JobsSwiftUISearcher@Pods 已出现在宿主依赖清单。 |
| 使用说明 | 15 / 15 | 提供安装、调用、边界说明和两张可编辑图。 |
| 自动化验证 | 25 / 25 | 2026-12-26 · Xcode 27.3 · iPhone 17 模拟器 · iOS 27.3 · Debug arm64。XCTest 通过 2 项，失败 0，跳过 0。空白查询不添加样式，忽略大小写匹配时能高亮全部 Unicode 命中区间。 |
| 应用联验 | 0 / 5 |  **待验证宿主流程「过滤结果并高亮命中范围 → 记住关键词并回传所选城市」。** |
<!-- /component-guide -->

## 一、<span id="query">从输入到结果行</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

在示例中输入「州」会同时匹配杭州和苏州。点选苏州时，`onSelection` 收到城市对象，历史列表记下的是搜索词「州」。清空输入会返回历史页，点选一条记录可重新查询。

- `JobsSwiftUISearchQuery` 去除首尾空格与换行，按当前区域设置忽略大小写。输入为空时显示历史，`matches` 不把空字符串当作命中。
- `results` 负责从宿主数据中返回匹配项。组件对返回值直接生成列表，结果的顺序、标识和业务跳转都由宿主决定。
- `resultRow` 同时接收结果和查询对象。`highlighted` 会依次标记所有不重叠的命中范围，可为不同页面指定文字和底色。
- 用 `JobsSwiftUISearcherLabels` 传入输入框、空态、删除按钮与清空确认文案。需要支持多语言时由宿主提供当前语言的文本。

## 二、<span id="history">历史记录与清理</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

提交非空查询、选择结果或点选历史项都会把该词移到首位。去重时忽略大小写。`maxHistoryCount` 默认为 20，低于 1 会按 1 处理。缩小上限后，在下次记住关键词时截取最近的记录。

`historyKey` 决定记录的共享范围。不同账号或不同业务不应共用一个键。可逐条删除，也可以在确认后清空全部历史。存储内容为空或解码失败时按空列表展示。避免用此入口搜索并保存敏感凭据。

## 三、<span id="example">在宿主中核对</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

[功能实验室搜索页](../../JobsSwiftUIBaseConfigDemo/DemoSearchView/DemoSearchView.swift)展示了宿主如何组织结果、配置文案并处理选中项。集成时可依次检查无结果、部分匹配、选择后返回、删除单条历史和取消清空。

<a id="🔚" href="#前言">我是有底线的➤点我回到首页</a>
