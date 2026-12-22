# Hide a bottom bar on scroll in Flutter

A `BottomBar` hides when the list scrolls down and shows when it scrolls up, with no setup. To keep it on screen, set `hideOnScroll` to false.

{{code keep-visible}}

{{demo minimal-api}}

## Choose when it hides

Set these fields on `BottomBarScrollBehavior`. The [API tables](api.md#bottombarscrollbehavior)
list every field.

- `deltaThreshold` is how far a scroll must move in one direction before the
  bar reacts. It is 8 logical pixels by default. Raise it if the bar reacts too
  soon.
- `reverse` hides the bar on a scroll up instead.
- `showAtStart` shows the bar as soon as the list reaches its start.
- `showOnScrollEnd` shows the bar when the scroll stops.
- `keepVisibleOnFocus` keeps the bar while a widget in it (such as a text field)
  has focus. It is on by default.

The default motion is a spring. If the user turns back while the bar moves, the
spring keeps its speed and turns with them. With reduced motion, the bar jumps
to its final state.

The bar can also [shrink into a pill](minimize-on-scroll.md) or
[follow the finger](follow-the-finger.md) instead.

## The back-to-top button

While the bar is hidden, a round button takes its place. A tap scrolls the list
to its start and shows the bar.

- It works only while the bar is hidden. While the bar is visible, it takes no
  taps and screen readers skip it.
- Its hit area is at least 48x48. Its icon is `ColorScheme.onPrimary`.
- Its icon and tooltip follow its direction. `scrollOpposite` makes it scroll to
  the end instead.
- `showIcon: false` removes it. `icon` draws your own.

## Hide or show it from code

{{code controller}}

`BottomBarController` has `show()`, `hide()`, `toggle()`, `scrollToStart()` and
`scrollToEnd()`. Create it in your `State` and call `dispose()` on it.

## Common mistakes

- The bar never hides because the content fits on the screen. A list that cannot scroll sends no scroll events.
- Two bars share one `BottomBarController`. A controller works with one bar at a time, and a second one throws an error.
- You call `hide()` to keep the bar hidden. The next scroll up shows it again. Set `predicate: (_) => false` if you want scroll events to neither hide nor show the bar (note that `scrollToStart()` and `scrollToEnd()` then have no tracked list).
- A page inside a WebView does not hide the bar. See [WebView](webview.md).
