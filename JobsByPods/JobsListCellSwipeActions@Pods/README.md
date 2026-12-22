# JobsListCellSwipeActions

## 🔥 <span id="前言">前言</span>

> 当前总行数：12（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

Use `JobsListCellSwipeView` to add swipe actions to table or collection view cells.

## 一、<span id="swipe-actions">Installation and cell reuse</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Pass a `JobsListCellSwipeView` to `UITableViewCell.jobsInstallSwipeView` or
`UICollectionViewCell.jobsInstallSwipeView`. Place row content in its
`foreground`. Configure actions through `byActions` and close the previous
row through the `onOpen` callback. Pass an empty action array to disable
swiping during editing or for individual rows. Call `close(animated: false)`
during cell reuse.

## 二、<span id="buttons">Action buttons</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`JobsListCellSwipeAction.delete` shows a white trash icon on red and retains
the supplied accessibility name. Custom actions can display text and an
optional symbol. The action strip scrolls when its contents exceed its width.

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
