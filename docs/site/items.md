# Bottom bar items: icons, labels and selection

`BottomBarItems` is a row helper. `BottomBarItem` is a built-in item widget
with accessibility and RTL-aware badge placement.

{{code indicators}}

{{demo badged-nav}}

- A `BottomBarBadge` sits on the icon's top-end corner and mirrors in RTL. Any
  other `badge` widget uses `PositionedDirectional`, so it follows the top-end
  corner in both LTR and RTL layouts. See [Badges](badges.md).
- The item exposes button semantics, selection state, and enabled state.
- The tappable surface keeps at least a 48x48 target.
- Accessible naming is deterministic: `semanticLabel` wins, otherwise
  `tooltip`, otherwise the `Text` label, otherwise descendant semantics.
  `BottomBarItem` always adds its `BottomBarBadge`, and in a `BottomBarItems`
  row it also adds its position, as in "Inbox, 3 new, Tab 2 of 4". See
  [Accessibility](accessibility.md).
- Each item is one semantics node. Descendant semantics are excluded when the
  item has a name, so nothing is announced twice.
- In bounded rows wide enough for each item's 48x48 minimum target,
  `BottomBarItems` wraps every child in `Expanded`, so items share the row's
  width equally. Narrow bounded rows use a horizontal scroll view to preserve
  the minimum targets; unbounded rows keep their raw children.
- A `BottomBarItem`'s `Text` label (with non-null `data`) is truncated to a
  single line with an ellipsis. `Text.rich` and other label widgets keep their
  own wrapping and overflow settings, with text scaling still capped at 1.3x.
- `BottomBarItems.labelBehavior` controls when descendant labels render:
  `alwaysShow`, `onlySelected`, or `alwaysHide`. A row with no argument uses
  `BottomBarItemThemeData.labelBehavior`, then `alwaysShow`. An item used
  outside a `BottomBarItems` row always shows its label.

## Keep selection in each item

Without a `selectedIndex`, each item takes its own `selected` and `onTap`. Use
this when the bar mixes tabs and plain buttons.

{{code item-selected}}

The first item uses `semanticLabel` as its name. The second one uses `tooltip`.

## Common mistakes

- `spacing` is gone in 4.0. It never set a gap in pixels, and its new name is `mainAxisAlignment`. To move items closer together, make the bar narrower with `BottomBarLayout.maxWidth`.
- You set `selected: true` on an item and nothing changes. `selectedIndex` on the row wins over it.
- A row with many items scrolls sideways. Each item keeps a 48x48 target, so a narrow bar cannot fit them all. Use fewer items or a wider bar.
- `Text.rich` labels wrap or overflow instead of ellipsizing. Only a `Text` with a plain string gets an ellipsis automatically.
