# Style bottom bar items: colours, icons and labels

Style and animate every `BottomBarItem` through `BottomBarItemThemeData`. Set it as `BottomBarThemeData.items`, and you do not have to fork the widget.

{{code item-theme}}

{{golden item_theme_bold}}

{{demo item-theme}}

It sets:

- Colours, through `color` and `selectedColor`.
- Icon sizes, through `iconSize` and `selectedIconSize`.
- Label styles, through `labelStyle` and `selectedLabelStyle`. A heavier selected weight animates in.
- When labels show, through `labelBehavior`.
- Padding and the gap between icon and label, through `padding` and `iconLabelGap`.
- Labels beside the icons in a wide row, through `sideLabelBreakpoint` and `sideLabelPadding`. It is off by default. `sideLabelBreakpoint: 600` switches a row that is at least 600 wide, and `0` switches every bounded row.
- Ink radius, overlay and splash, through `inkBorderRadius`, `overlayColor` and `splashFactory`. `NoSplash.splashFactory` removes the ripple.
- `pressedScale`, which scales the icon and label while the item is pressed.
- The `motion` spring for item transitions.
- The default `indicator` and `indicatorMotion` for `BottomBarItems` rows.

Precedence, lowest to highest:

1. Built-in defaults.
2. `ThemeData.extensions`.
3. `BottomBar(theme:)`.
4. `BottomBarItems` arguments (`indicator`, `indicatorMotion`, `labelBehavior`). Any active indicator's foreground colour beats `BottomBarItemThemeData.selectedColor`.
5. `BottomBarItem` arguments (`color`, `selectedColor`).

Items outside a `BottomBar` or `BottomBarAdaptive` read the `ThemeData.extensions` level only. Use `BottomBarIndicator.none()` to opt one row out of a theme indicator.

Selection changes animate colour, icon and label style on a spring; with `BottomBarLabelBehavior.onlySelected` the label grows in and the indicator follows it, and reduced motion skips all of it.

## Common mistakes

- `BottomBarItemThemeData.selectedColor` has no effect. The foreground colour of a `pill`, `tint`, `underline` or `container` indicator wins over the theme's `selectedColor`. Set the colour on the indicator, or set `BottomBarItem.selectedColor` on the item.
- A custom label widget loses its state when the window is resized. A `StatefulWidget` used as a label starts again when the row crosses `sideLabelBreakpoint`. Keep that state above the bar.
- Items outside a `BottomBar` or `BottomBarAdaptive` ignore `BottomBar(theme:)`. They read `ThemeData.extensions` only.
