# Clear the bar at the end of the list

`scrollEdgeSurface` is the look of the bar when no content is under it, like `scrollEdgeAppearance` in UIKit. The bar paints
`surface` while content scrolls under it, and `scrollEdgeSurface` when nothing
is under it.

{{code scroll-edge}}

{{golden scroll_edge_clear}}

{{demo glass-surface}}

The bar follows the vertical list that scrolled last and is still on screen.
Tabs that are not visible do not count, and horizontal lists never count. The
bar is at the edge when that list does not reach under it:

- The list is scrolled to its end.
- The list is `reverse: true`, such as a chat, and is scrolled to its start.
- The list is shorter than the viewport.

With no list, the bar paints `surface`. Inside a `NestedScrollView`, the header
must be collapsed too.

When `surface` is null, the bar blends from the fill, gradient, border and
shadows of `barDecoration`, and drops its image.

In high contrast both states are opaque. A see-through `scrollEdgeSurface`
without a `fallbackColor` takes the fill of the rest of the bar.

## Common mistakes

- You see no content under the bar. `BottomBarBodyPadding` stops the list above it. [Let the list scroll under the bar](body-padding.md#let-the-list-scroll-under-the-bar).
- The bar of a `glass()` preset turns clear at the end of the list and you do not want that. Pass `clearScrollEdgeSurface: true` to `copyWith`, or set `scrollEdgeSurface` to the same surface.
