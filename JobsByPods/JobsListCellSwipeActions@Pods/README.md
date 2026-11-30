# JobsListCellSwipeActions

Pass a `JobsListCellSwipeView` to `UITableViewCell.jobsInstallSwipeView` or
`UICollectionViewCell.jobsInstallSwipeView`. Place row content in its
`foreground`. Configure actions through `byActions` and close the previous
row through the `onOpen` callback. Pass an empty action array to disable
swiping during editing or for individual rows. Call `close(animated: false)`
during cell reuse.

`JobsListCellSwipeAction.delete` shows a white trash icon on red and retains
the supplied accessibility name. Custom actions can display text and an
optional symbol. The action strip scrolls when its contents exceed its width.
