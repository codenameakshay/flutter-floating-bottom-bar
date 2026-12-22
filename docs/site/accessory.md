# Mini player above the tab bar

`BottomBar.accessory` puts a widget above the bar, such as a mini player. iOS 26 calls this `tabViewBottomAccessory`. When the bar shrinks, the accessory moves beside the pill.

{{code accessory}}

{{golden accessory_expanded_glass}}

{{demo accessory}}

The accessory reads its placement and draws the shape that fits:

{{code accessory-placement}}

{{golden accessory_inline_glass}}

- The placement tells the accessory which shape to draw. `expanded` sits
  above the bar, as wide as the bar between the leading and trailing
  pieces. `inline` sits beside the minimized pill, in the width up to the
  trailing piece. Read it with `BottomBarAccessoryPlacement.of(context)`,
  like SwiftUI's `tabViewBottomAccessoryPlacement`.
- The placement flips at the midpoint of the minimize morph, in both
  directions. The accessory moves on the bar's spring, so it changes shape
  as it moves.
- Spacing: above the bar, the accessory sits `BottomBarLayout.groupSpacing`
  above the bar's top. With a raised centre action, the gap counts from the
  action's top.
- Padding: `BottomBarScope.barHeight` and `BottomBarBodyPadding` include the
  accessory and its spacing. They keep the full height while the bar is
  minimized, so content never jumps. `BottomBarScope.visibleHeight` is what
  the bar covers now.
- It hides and shows with the bar. Tapping the inline accessory runs its own
  controls and never expands the bar.
- Docked: in a `BottomBarLayout.docked()` bar, the accessory floats above the
  docked bar, inset `groupSpacing` from each side, plus the side safe area.
- Shape: expanded, the accessory takes the bar's corner radius. As it moves
  inline, its corners round into the pill's capsule.
- Rail: with `BottomBarAdaptive`, the accessory floats at the bottom of the
  body pane, inset `BottomBarLayout.offset`. It is always expanded. Body
  padding reserves its space. Its state survives the switch between the bar
  and the rail.

The [mini player recipe](recipes.md#mini-player) is a full page.

## Common mistakes

- The accessory overflows beside the pill. It must draw a small shape when the placement is `inline`.
- The accessory never moves beside the pill. The bar must [minimize on scroll](minimize-on-scroll.md).
- A tap on the player does not expand the bar. That is by design. Its own buttons take the tap.
