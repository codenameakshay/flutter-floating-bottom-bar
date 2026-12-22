# Minimize the tab bar on scroll, like iOS 26

Scrolling can shrink the bar into a small pill, instead of hiding it. iOS 26 calls this `tabBarMinimizeBehavior`. The bar then has a third state between shown and hidden: minimized.

{{code minimize}}

{{golden minimize_glass}}

{{demo minimize}}

- `onScrollDown` minimizes the bar when the content scrolls toward its end
  and expands it when the content scrolls back. `onScrollUp` does the
  opposite. `never` is the default and keeps the hide behaviour.
- A minimize mode takes precedence over `hideOnScroll` and `reverse`. A
  scroll then minimizes the bar and never hides it. `showAtStart`,
  `showOnScrollEnd`, `keepVisibleOnFocus` and `deltaThreshold` apply as they
  do to hiding, with "show" meaning "expand".
- The pill shows the selected `BottomBarItem`'s icon and badge. Set
  `BottomBar.compactChild` to show your own widget, like a now-playing pill.
  The default pill needs `child` itself to be a `BottomBarItems` with a
  `selectedIndex`, not one wrapped in a `Padding` or another widget. With no
  such selection and no `compactChild`, the bar has no pill and hides
  instead.
- The pill sits at the bar's leading edge, on the right in RTL, as on iOS.
  It is centred vertically and inset from the leading edge as far as from
  the top. This is the same whatever the bar's alignment.
- The bar's outline shrinks onto the pill on the bar's own spring. Width,
  height and corner radius move together, and the glass, fill, border and
  shadows follow it. The items shrink with the outline and fade, and the
  pill grows in, so the glass is never empty. A notch closes as the centre
  action fades. The move can be interrupted both ways, and reduced motion
  snaps.
- **Groups.** The detached `leading` and `trailing` pieces keep their size
  and place while the bar minimizes. A leading piece stays at the leading
  edge, and the pill sits one `groupSpacing` after it. A trailing piece
  stays at the trailing edge, like the iOS 26 search button. Taps in the
  empty space between them reach the body.
- **Semantics.** To a screen reader the pill is one collapsed button with an
  "Expand" hint. The default pill reads the selected item's label. A
  `compactChild` reads its own text, so a now-playing pill reads "Midnight
  City, button, Expand". Controls inside a `compactChild` merge into that one
  button. Minimizing and expanding announce nothing, as on iOS.
- **Focus.** While minimized the full bar's items take no pointer, focus or
  semantics. When the bar minimizes with focus on one of its items, focus
  moves to the pill. When the pill expands by Enter, Space or a mouse
  click, or while it has focus, focus moves to the selected item. A touch
  moves no focus, so `keepVisibleOnFocus` does not stop the next scroll
  from minimizing the bar.
- `BottomBarController` has `minimize()`, `expand()` and a `visibility`
  listenable (`shown`, `minimized`, `hidden`). `isVisible` stays true while
  minimized. `minimize()` works in every mode.

**Padding rule.** `BottomBarBodyPadding` and `BottomBarScope.barHeight` keep
the full bar's height while the bar is minimized or hidden, so content never
jumps. `BottomBarScope.visibleHeight` is what the bar covers now: the full
footprint when shown, the pill's footprint when minimized, and 0 when hidden.
Use it for things that float above the bar, like a button.

## Common mistakes

- The bar hides instead of shrinking. The pill needs `child` to be a `BottomBarItems` with a `selectedIndex`. A `Padding` around it is enough to break that. Remove the `Padding`, or set `compactChild`.
- The icon of an item has a `GlobalKey` and the bar hides. The pill shows that icon a second time, and a `GlobalKey` cannot be used twice. Set `compactChild`.
- You use a `BottomBarSwitcher` as `child`. Set `compactChild` for it too.
