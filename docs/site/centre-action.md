# Add a centre button to a bottom navigation bar

`BottomBarItems.centerAction` adds a button to the middle of the row, such as
"create". It can sit inside the bar, above it, or in a notch. It is not a tab. It does not count
toward `selectedIndex`.

{{code centre-action}}

{{golden center_action_notched}}

{{demo center-action}}

- Give it a `semanticLabel` or a `tooltip`. The constructor asserts that one
  of them is set.
- `inline` is a filled button in the middle slot, inside the bar. It is the
  default.
- `raised` sits partly above the bar's top edge. By default its centre sits on
  the edge.
- `notched` is raised too. The bar's outline is cut around it with a smooth
  circular notch. The bar's fill, border and shadow follow the cut.
- The action takes the slot at `children.length ~/ 2`. With an even number of
  children it is exactly centred. It mirrors in RTL.
- The indicator, `onSelected`, `onReselected`, `onLongPressed`, `dragToSelect`
  and selection semantics skip it. A drag across it passes to the next item.
- `raised` and `notched` need an enclosing `BottomBar`. The part above the bar
  is tappable and in the accessibility tree. It counts in
  `BottomBarScope.barHeight` and `BottomBarBodyPadding`. It hides and shows with
  the bar. While hidden, it takes no focus, taps or semantics.
- Outside a `BottomBar`, or in a row too narrow for its items (which scrolls),
  the action sits inline.
- It follows `pressedScale`, `haptics` and `motion` from the item theme.
  Reduced motion snaps the press.

Style every centre action through `BottomBarCenterActionThemeData`, set as
`BottomBarItemThemeData.centerAction`.

{{code centre-action-theme}}

The fields are `backgroundColor`, `foregroundColor`, `size`, `shape`,
`elevation`, `shadowColor`, `raise` and `notchMargin`. Every field is optional.
`size` defaults to 48 inline and 56 raised or notched. `elevation` defaults to 0
inline and 3 raised or notched. `raise` defaults to half the size, so the
centre sits on the edge. `notchMargin` defaults to 6.

Precedence matches the item theme. The order is built-in defaults,
`ThemeData.extensions`, `BottomBar(theme:)`, then the arguments on
`BottomBarCenterAction`, which win.

## Common mistakes

- The button is not in the middle. It takes the slot at `children.length ~/ 2`, so use an even number of items.
- You kept `Scaffold.floatingActionButton`. The page then has two buttons. Remove the old one.
- A `raised` or `notched` button sits inside the row. It needs a `BottomBar` around it and a row that does not scroll.
