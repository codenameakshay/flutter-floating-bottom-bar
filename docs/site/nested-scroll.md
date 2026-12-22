# Bottom bar with NestedScrollView

The bar works with a `NestedScrollView`. Use `predicate` to choose which scroll events move it.

{{code nested-scroll}}

{{demo nested-scroll}}

`BottomBarController.scrollToStart()` always targets the minimum extent and
`scrollToEnd()` always targets the maximum extent. In a `NestedScrollView`, the
controller automatically chooses the correct coordinated boundary controller:

- `scrollToStart()` drives the outer controller so pinned/expanded header
  slivers return to their true top state.
- `scrollToEnd()` drives the inner controller so the body scrolls to the end
  and the header collapses naturally.

In a `NestedScrollView`, outer header scroll notifications arrive at
`depth == 0` and inner body list notifications arrive at `depth == 1`.
`notification.depth <= 1` follows both while filtering out deeper nested
scrollables (for example, a horizontal carousel inside the list). Use
`notification.depth > 0` if you want only the inner list to move the bar.

## Common mistakes

- You call `scrollToStart()` and expect the header to stay closed. It opens the header, because that is the true top of the page.
- Nothing moves the bar after you add a `predicate`. It returns false for every event. Print `notification.depth` to see what your page sends.
