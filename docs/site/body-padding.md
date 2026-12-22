# Set the bar width and keep content clear of it

`BottomBarLayout.adaptive` fills a phone and stops at a maximum width on a tablet. `BottomBarBodyPadding` keeps the last row of your list above the bar.

{{code body-padding}}

{{demo minimal-api}}

`BottomBarScope.barHeight` and `BottomBarBodyPadding` use the bar's measured
layout footprint, not its animated transform. The reported value includes the
bar height plus vertical `layout.offset` padding (top and bottom) and bottom
safe-area when `respectSafeArea` is enabled. It stays the same while the bar is
hidden, so the content does not jump.

## Let the list scroll under the bar

`BottomBarBodyPadding` makes the list shorter, so nothing shows behind the bar.
For a [glass](glass-surface.md) bar, pad the end of the list instead:

{{code bar-height}}

## Common mistakes

- The bar is 300 wide on every phone. That is the default. Use `BottomBarLayout.adaptive(maxWidth: ...)` to fill the screen.
- You guess a bottom padding such as 96. It breaks with large text or another safe area. Use `BottomBarBodyPadding`.
- You read `BottomBarScope.of(context)` with a context from above the `BottomBar`. Wrap the body in a `Builder`.
- You use both `BottomBarBodyPadding` and `barHeight`. The space is then counted twice.
