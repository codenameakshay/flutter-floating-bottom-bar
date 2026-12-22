# Animated tab indicators for a bottom bar

`BottomBarItems` can own selection and draw an indicator that slides between
items on a spring. The indicator carries its momentum when you tap again
mid-flight, and it jumps under reduced motion.

{{code indicators}}

{{golden indicator_pill}}

{{demo indicators}}

- `BottomBarIndicator.pill()` is a solid capsule that fills the item's slot.
  Add `stretch: true` to make it stretch as it travels.
- `BottomBarIndicator.tint()` is a soft wash with accent-coloured content.
- `BottomBarIndicator.underline()` is a bar under the content that stretches
  like a worm as it moves.
- `BottomBarIndicator.dot()` is a dot that stretches into a capsule as it moves.
- `BottomBarIndicator.container()` is Material 3's 64 x 32 capsule behind the
  icon, in `secondaryContainer`. The selected icon takes
  `onSecondaryContainer` and the selected label `onSurface`.
- `BottomBarIndicator.builder((context, rect, settled) => ...)` draws your own
  indicator at the animated rect. The example app's `indicators` demo builds a
  "tubelight" with it.

The pill, tint and underline styles show the selected colour and
`selectedIcon` only where they cover an item. While the pill slides, a label
changes colour exactly where the pill passes over it.

When `selectedIndex` is set, it wins over `BottomBarItem.selected`. Tapping an
item runs its `onTap`, then `onSelected`. An item's `selectedColor` overrides
the indicator's foreground colour.

## Draw your own

{{code indicator-builder}}

{{golden indicator_builder}}

## Common mistakes

- No indicator shows. The row needs a `selectedIndex`. Without it, each item keeps its own `selected` flag and nothing is drawn.
- One row still shows the indicator of the theme. Pass `BottomBarIndicator.none()` to that row.
