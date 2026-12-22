# JobsListCellContextMenu

## 🔥 <span id="前言">前言</span>

> 当前总行数：8（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

Use this helper to add native context menus to table and collection view cells.

## 一、<span id="menu-actions">Menu actions and long presses</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

From the native table or collection context-menu delegate, return
`jobsContextMenu(enabled:makeMenu:)`. It returns a UIKit configuration when
enabled and accepts a custom menu builder. `deleteAndPin` provides the
standard delete and pin/unpin actions. Use `JobsListCellContextMenu.suppressLongPress(in:)`
when a row should ignore a held touch rather than treat its release as a tap.

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
