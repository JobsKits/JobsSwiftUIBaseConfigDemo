# JobsSwiftUIBaseConfigDemo 依赖图谱生成器

![Jobs出品，必属精品](../../../icon.png)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、从工程根核对](#run)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

[脚本](./generate_graph.rb) · [数据中心](../../../.官网/index.html) · [底稿](../../../.官网/Dependencies/graph.json)

读取 JobsSwiftModules 的本地 Podspec 和 Scripts 下的 CodeGraph 挂载 Pod。共享组件从 Podfile.deps 与锁文件确认，保留外部仓库边界。post_integrate 注册成功退出回调，等锁文件写完后才更新。精简模式仍同步，跳过、只读、集成失败或锁文件缺失时保留上一版。 pod install 或 pod update 成功退出后读取最终锁文件。跳过、只读和失败路径保留上一版。

## 一、<span id="run">从工程根核对</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

```shell
pod install
ruby Scripts/ScriptsByPods/generate_graph.rb/generate_graph.rb --root . --check
node .官网/Tools/site.mjs --check
```

第一条会实际安装依赖。单独校验只执行后两条。手动同步用第二条去掉 `--check`。相同内容不重写，输出通过同目录临时文件替换。写入时一并刷新被忽略的本地离线缓存，安装脚本不会提交或推送。

<a id="🔚" href="#前言">我是有底线的➤点我回到首页</a>
