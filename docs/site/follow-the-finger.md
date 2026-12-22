# Move the bar with the finger, like Safari

Set `followScroll` and the bar moves with the list, one pixel for each pixel of scroll. The toolbar in Safari does the same.

{{code follow}}

{{demo basic-tab-bar}}

- Each logical pixel of scroll moves the bar one logical pixel. The bar
  travels its full footprint, the height `BottomBarBodyPadding` reserves. It
  stops when fully shown or fully hidden. Turning back moves it straight back,
  with no threshold.
- Overscroll does not move the bar. A fling keeps moving it until it is fully
  in or out.
- When the scroll ends, the bar settles on `BottomBarMotion` to the nearer
  state. A fling that runs into the end of the list settles the way it was
  going. Reduced motion still follows the finger, but the settle snaps.
- Callbacks and `BottomBarController` report the settled state, not each
  frame. The bar counts as shown, for taps and screen readers, until it is
  fully hidden.
- Only hiding follows the finger. With a `minimizeBehavior` on, minimizing
  still triggers past `deltaThreshold`, because iOS does not track it one to
  one. `BottomBarController.reportScroll` also keeps the threshold.
- `show()`, `hide()` and the scroll actions win over a scroll in progress. The
  bar then stays where it is until the scroll ends.

The Basic TabBar demo has a "Follow the finger" switch in its app bar.

## Common mistakes

- The bar fades under the finger and does not move. Its transition is a fade, as in the `minimal()` preset. Pass a `motion` with `BottomBarTransition.slide`.
- Minimizing does not follow the finger. Only hiding does.
- A bar driven by `reportScroll`, such as over a WebView, still waits for `deltaThreshold`.
- You wait for `onVisibilityChanged` during the drag. It runs once, when the bar settles.
