# Split tab bar with side buttons, like iOS 26

`BottomBar.leading` and `BottomBar.trailing` put a button beside the bar. iOS 26
sets its search circle apart from the tabs in this way. Each piece is as tall as the bar, at least as wide, and has the bar's
corner radius, so a capsule bar gets round pieces. The pill takes the width
that is left.

{{code groups}}

{{golden group_glass}}

{{demo groups}}

The pieces use the bar's surface, so glass stays glass. They hide and show with
the bar. Taps in the gaps reach the content under the bar.

`BottomBarLayout.groupSpacing` sets the gap between the pill and each piece. It
defaults to `8`.

When the row is too narrow, the pieces keep their size. The pill narrows
first, and its items scroll. If the pieces alone do not fit, the row overflows
at its end.

Wrap a child in `Center(widthFactor: 1)` to keep its own size.
A `BottomBarItem` is as wide as its content here. `BottomBarItemThemeData.color`
and `iconSize` apply to icons in the pieces.

## Common mistakes

- The items get narrow when you add a side button. `maxWidth` counts the side buttons too. Raise it by the height of the bar plus 8 for each one.
- The bar disappears when you add a side button. A plain `Center` around the button takes the whole row. Use `Center(widthFactor: 1)`.
- The side button is a wide pill. Its child is wider than the bar is tall. Use an `IconButton`, or give the child a width.
- The buttons do not show in a docked bar. A [docked bar](docked.md) is one surface and ignores `leading` and `trailing`. Put them in `child`.
- The side buttons are square. They use the corner radius of the bar. Set a large `borderRadius`, such as 999.
