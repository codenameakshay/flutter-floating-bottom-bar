# Bottom bar on phones, navigation rail on tablets

`BottomBarAdaptive` shows a bottom bar on narrow screens and a navigation rail
on wide ones. Both come from the same `BottomBarItems`, theme and presets.

{{code adaptive-rail}}

{{golden rail_glass_floating}}

{{demo adaptive-rail}}

- Below `breakpoint` the widget is a `BottomBar`. The default is 600, the
  Material 3 compact width.
- At or above `breakpoint` the items run down a rail on the start side. That
  is the right side in RTL. The body sits beside the rail.
- The breakpoint is measured against the width this widget gets, not the
  screen.

Crossing the breakpoint keeps the body's state. The body moves between the
bar and the rail without a rebuild, so scroll positions and text fields
survive. The selected index survives too, because your app owns it. The bar
comes back shown.

Rail options:

- `railStyle` takes `BottomBarRailStyle.attached` for a full-height rail on
  the start edge, or `BottomBarRailStyle.floating` for a vertical capsule
  inset from the edge. It defaults to `attached` for a docked layout, such
  as `material3()`, and to `floating` for any other.
- `railLabelBehavior` sets when labels show in the rail. It defaults to the
  `labelBehavior` of `items`, then to the theme's.
- `railLeading` and `railTrailing` are widgets above and below the items,
  such as a logo or a settings button.

Presets fit the rail too. `BottomBarThemeData.material3()` gives an attached
Material 3 rail. `BottomBarThemeData.glass()` gives a floating glass capsule.

Some bar features do not apply in rail mode.

- The rail never hides on scroll.
- The hidden back-to-top action and minimize on scroll apply to the bar only.
- `controller` is attached only while the bar shows.
- `BottomBarItems.scrollToStartOnReselect` works in both modes.

The rail keeps clear of the safe area, including a notch in landscape. The
body drops the start-side inset, because the rail already covers it.
`BottomBarBodyPadding` reserves only the bottom inset while the rail shows,
plus the `accessory` when there is one.

`BottomBarItems(direction: Axis.vertical)` stacks the items in a column. It
is the same column the rail uses. The centre action moves to the top. A
column taller than its space scrolls, and `dragToSelect` has no effect then.

## Common mistakes

- The rail does not show on a tablet. The breakpoint is measured on the width that `BottomBarAdaptive` gets. A side panel can make that less than 600.
- `controller.hide()` does nothing. The controller is attached only while the bar shows.
- You put the `BottomBarItems` in a `Padding`. `items` takes a `BottomBarItems` only.
