# Use a bottom bar with IndexedStack, PageView or TabBarView

`BottomBar` follows the active tab in an `IndexedStack`, a `PageView` or a
`TabBarView` with no extra wiring.

{{code tabs}}

{{demo tabs}}

**Which list drives the bar.** The bar follows one vertical list at a time:

- It must be visible. Lists in an inactive `IndexedStack` child, under a
  hidden `Visibility` or an `Offstage`, or in a covered route do not count.
- Inside a `PageView` or `TabBarView`, it must be on the page in view, shown
  in full. A neighbour page that peeks in, or a kept-alive page that was
  swiped away, does not count.
- Of those, the list that scrolled last wins. Before any list scrolls, the
  list that laid out last wins, so a fresh tab works at once.

The horizontal page swipe never hides or shows the bar. While a page swipe is
in progress, nothing under the moving pages drives the bar, and the bar keeps
its target and its scroll edge surface. When the swipe settles, the page in
view becomes the target for hide on scroll, `scrollToStart()`,
`scrollToStartOnReselect`, the hidden back-to-top action and the scroll edge
surface. The scroll edge surface reads the new tab's list on the first frame,
with no transition and no scroll needed.

**Tab changes.** The bar sees a tab change when the list it follows moves to
another `IndexedStack` child or another settled page. Pushing a route inside
a tab is not a tab change. `BottomBarScrollBehavior.visibilityOnTabChange`
picks what happens.
`show` is the default, and it shows the bar on every tab change.

With `restore`, each tab gets back the visibility it had when the user left
it. A tab seen for the first time shows the bar. You no longer need to call
`BottomBarController.show()` on a tab change. Remove that call if you use
`restore`, because it would override the restored state.

## Common mistakes

- You call `BottomBarController.show()` on each tab change and `restore` seems broken. Remove that call.
- The bar follows the wrong list in your own tab widget. Hide the other tabs with `Offstage`, `Visibility` or an `IndexedStack`, so that their lists do not count.
- Every tab starts at the top again. You build a new page on each change. Put the pages in an `IndexedStack`.
