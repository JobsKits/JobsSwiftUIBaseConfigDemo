# JobsListCellContextMenu

From the native table or collection context-menu delegate, return
`jobsContextMenu(enabled:makeMenu:)`. It returns a UIKit configuration when
enabled and accepts a custom menu builder. `deleteAndPin` provides the
standard delete and pin/unpin actions. Use `JobsListCellContextMenu.suppressLongPress(in:)`
when a row should ignore a held touch rather than treat its release as a tap.
