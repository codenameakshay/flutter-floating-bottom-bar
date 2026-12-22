# Bottom bar with edge-to-edge and safe areas

The bar stays above the Android navigation bar and the iOS home indicator by default. To draw behind a clear Android navigation bar, set edge-to-edge mode before `runApp`.

{{code edge-to-edge}}

{{golden landscape_side_insets}}

{{demo docked}}

Import `package:flutter/services.dart` for `SystemChrome`.

Android 15 forces edge-to-edge for apps that target SDK 35. The body draws
behind the system bars, so the bar and the body need the insets.

- `respectSafeArea` is true by default. It keeps the bar above the gesture or
  3-button navigation, the home indicator and the side insets in landscape.
- A bottom-aligned bar ignores the top inset. A top-aligned bar ignores the
  bottom one.
- `avoidKeyboard` lifts the bar by `viewInsets.bottom`. The bar does not jump
  when the keyboard opens. Flutter drops the bottom padding once the keyboard
  covers the navigation area, so the bar does not move twice.

Body padding follows one rule. `BottomBarBodyPadding` reserves the bar height,
the `offset` and the bottom inset exactly once.

- The footprint already includes the bottom inset. `BottomBarBodyPadding`
  removes the bottom padding from `MediaQuery` below it, so a `ListView` or
  `SafeArea` inside does not add it again.
- A `SafeArea` between the `BottomBar` and `BottomBarBodyPadding` already pads
  the body by the inset. `BottomBarBodyPadding` then reserves that much less.
- A `SafeArea` above the `BottomBar` removes the inset. The bar sees none, so
  the footprint leaves it out.

## Common mistakes

- There is a large gap under the bar. You wrapped the bar in your own `SafeArea` and also added padding for the inset. Remove one.
- The bar covers the home indicator. `respectSafeArea` is false. Remove it.
- The keyboard covers the bar. `avoidKeyboard` is false. Remove it.
