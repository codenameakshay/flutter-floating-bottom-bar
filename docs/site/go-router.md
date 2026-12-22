# Bottom bar with go_router StatefulShellRoute

Put the shell of a `StatefulShellRoute.indexedStack` in `BottomBar.body`. Each tab then keeps its own stack and its scroll position.

{{code go-router}}

{{demo go-router-shell}}

`BottomBar` hosts go_router's `StatefulShellRoute.indexedStack` with no extra
dependency in this package. Add `go_router` to your own `pubspec.yaml`.

A second tap on a tab goes back to its root, because `initialLocation` is true
when the index is the same.

## The full recipe

This version also scrolls the tab to the top when it is already at its root. It
handles Android back: a back pops the tab, then goes Home, then leaves the app.

{{include EXAMPLES.md#go_router-statefulshellroute}}

## Show a rail on wide screens

`BottomBarAdaptive` takes the shell as its `body`. The shell keeps the stack of
each tab when the window crosses the breakpoint. See [navigation rail](adaptive-rail.md).

{{code go-router-rail}}

## Common mistakes

- You use a plain `ShellRoute`. It builds the page again on each tab change, so stacks and scroll positions are lost. Use `StatefulShellRoute.indexedStack`.
- A reselect scrolls a page that is about to close. Set `scrollToStartOnReselect` only when the tab is at its root, as in the full recipe.
- Android back leaves the app from the second tab. Add the `PopScope` from the full recipe.
