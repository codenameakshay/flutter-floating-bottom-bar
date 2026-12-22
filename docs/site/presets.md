# Bottom bar presets: glass, Material 3 and more

A preset is one line to a finished bar. Pass it as `theme:`, and it takes its colours from your `ColorScheme`, so light, dark and dynamic colour work.

{{code preset}}

{{golden preset_glass}}

{{demo presets}}

## Glass

`glass()` is the iOS 26 tab bar. It is a floating glass capsule that clears at the scroll edge. A tinted capsule sits behind the selected item, with springs and a selection haptic. The glass is 98% opaque, so labels keep 4.5:1 contrast over a white or a black backdrop. `accent` colours the selected item and its tint. `indicator` replaces the tint.

## Material 3

{{golden preset_material3}}

`material3()` matches the size and indicator of Flutter's Material 3 `NavigationBar`. The bar is docked, full width, on a solid `surfaceContainer`, and 80 px tall, with a 64 x 32 stadium. Its `BottomBarIndicator.container()` gives the selected icon `onSecondaryContainer` and the selected label `onSurface`, as `NavigationBar` does. `backgroundColor` and `indicatorColor` replace the two fills.

## Material 3 flexible

{{golden preset_material3_flexible}}

`material3Flexible()` is the [Material 3 Expressive navigation bar](https://m3.material.io/components/navigation-bar/specs). It is docked and 64 px tall. In a bar narrower than 600, labels sit below the icons and a 56 x 32 stadium sits behind the selected icon. From 600, labels move beside the icons, a 40 px tall stadium covers both, and the items sit in the centre. `backgroundColor` and `indicatorColor` replace the two fills. Set `sideLabelBreakpoint` on the item theme to move the switch, or to use it with any other bar.

## Material 3 toolbar

{{golden preset_material3_toolbar_vibrant}}

`material3Toolbar()` is the [Material 3 Expressive floating toolbar](https://m3.material.io/components/toolbars/specs): a 64 px tall capsule with a shadow and icons only. The default is the standard colours. Pass `vibrant: Theme.of(context).colorScheme` for the vibrant ones. That call reads the scheme once, so make it in a `build` method. The bar is at most 272 wide, for five items. For another count, replace its `layout` with a `maxWidth` of 12 plus 52 for each item.

{{code toolbar-count}}

The bar does not shrink when it has fewer than five items. It stays up to 272
wide until you change `maxWidth`.

## Pill

{{golden preset_pill}}

`pill()` is a floating, fully rounded, solid bar with a soft shadow. A sliding pill sits behind the selected item, with a small press scale and a selection haptic. `accent` fills the pill (default `primary`). Covered content takes `onPrimary`, or black or white over a custom `accent`. `indicator` replaces it.

## Minimal

{{golden preset_minimal}}

`minimal()` is a flat floating bar with no shadow. A dot sits under the selected item, with no ink and short, quiet motion. The bar fades instead of sliding. `accent` colours the selected item and the dot. `indicator` replaces the dot, for example with `BottomBarIndicator.underline()`. Only the selected item shows its label. Set `labelBehavior` on `BottomBarItems` or on the item theme to change that.

## Change a preset

Each preset is a plain `BottomBarThemeData`. To change one field, use
`copyWith`:

{{code preset-copy}}

To put your own theme on top, use `merge`. A null field keeps the value of the
preset:

{{code preset-merge}}

To use one preset for the whole app, add it to `ThemeData.extensions`:

{{code preset-app}}

Every preset except `glass()` keeps its surface at the scroll edge. Merging one over `glass()` resets the glass edge surface. If you
replace a preset's `surface` with `copyWith` and want the same surface at the
edge, set `scrollEdgeSurface` to that surface too, or pass
`clearScrollEdgeSurface: true`. `clearSurface: true` removes a preset's surface.
In `copyWith`, a null argument keeps the current value.

## Common mistakes

- `glass()` looks solid. Nothing is behind it. [Let the list scroll under the bar](body-padding.md#let-the-list-scroll-under-the-bar).
- You changed the `surface` of a preset and the bar goes back to the old look at the end of the list. Set `scrollEdgeSurface` too, or pass `clearScrollEdgeSurface: true` to `copyWith`.
- A `material3Toolbar()` with three or four items has wide gaps. Set `maxWidth` to 12 plus 52 for each item.
- You call `material3Toolbar(vibrant: Theme.of(context).colorScheme)` once, outside `build`. The colours then stay the same when the theme changes.
- You pass `layout:` to a `BottomBar` with a preset. It replaces the whole layout of the preset, with its width, margin and corners.
