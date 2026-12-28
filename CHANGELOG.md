## Unreleased

## 4.0.0

The [upgrade guide](docs/migrate/from-v3.md) lists what to change. Most apps
need no change.

### Breaking

- Remove the `motor` dependency. `Motion`, `CurvedMotion`, `LinearMotion`,
  `SpringMotion`, `CupertinoMotion` and `MaterialSpringMotion` are now this
  package's own classes, with the same names, constructors and defaults. If
  you never import `package:motor`, you need no change for this. If you do,
  import `package:flutter_floating_bottom_bar` for the motions that you give
  to a bar. A `Motion` from `motor` no longer fits, and the bar no longer
  limits which version of `motor` your app uses.

- Rename `BottomBarMotion.motor` to `BottomBarMotion.custom`,
  `BottomBarMotionMode.motor` to `BottomBarMotionMode.custom`, and the
  `motorMotion` field and `copyWith` argument to `customMotion`. They work as
  before.

- Remove `BottomBarItems.spacing`, which 3.3.0 deprecated. Use
  `mainAxisAlignment`, which takes the same values.

- Your own subclass of `Motion` needs only `createSimulation`. The
  `needsSettle` and `unboundedWillSettle` getters are gone.

### Fixes

- Two springs that differ only in `snapToEnd` are no longer equal, so a theme
  that changes only that takes effect.

- Report the real speed of a `CurvedMotion`. It was four times too high, so
  an animation that switched from a curve to a spring on its way jumped ahead.

- The `Animation` that a `transitionBuilder` gets has the status `completed`
  when the bar rests in view and `dismissed` when it rests out of view. It
  was `dismissed` until the bar first moved.

## 3.3.1

### Fixes

- A rebuild no longer restarts an animation that is still running when the
  new motion equals the old one. With a curve, such as `BottomBarMotion.curved`
  with an inline `transitionBuilder`, or a `CurvedMotion` in an item or badge
  theme, each rebuild started the full time again, so the bar, an item, a
  badge or a centre action could keep moving for as long as the page kept
  rebuilding. The default springs moved as they should. A curve such as
  `Cubic` equals only itself, so make it `const` or keep one instance.

- A rebuild with an inline `transitionBuilder` during a hide no longer changes
  the animation's status from `reverse` to `forward`. This happened with
  springs too.

## 3.3.0

### Presets

- Add two Material 3 Expressive presets. `BottomBarThemeData.material3Flexible()`
  is the 64 px flexible navigation bar. Labels sit below the icons in a bar
  narrower than 600 and beside them from 600.
  `BottomBarThemeData.material3Toolbar()` is the floating toolbar, in the
  standard colours or, with `vibrant: colorScheme`, the vibrant ones. Both are
  in the presets demo and the configurator.

- Add `BottomBarItemThemeData.sideLabelBreakpoint`, the row width from which labels
  sit beside their icons, and `sideLabelPadding`. Both default to null, which
  keeps labels below as before. `BottomBarIndicator.container` covers the icon
  and the label when they sit side by side.

### API

- Deprecate `BottomBarItems.spacing`. It is a `MainAxisAlignment`, not a gap
  in pixels. Use `mainAxisAlignment`, which takes the same values. `spacing`
  keeps working until 4.0.

- `copyWith` can remove three more fields. `clearSurface` and
  `clearScrollEdgeSurface` on `BottomBarThemeData` drop a preset's surfaces,
  and `clearTransitionBuilder` on `BottomBarMotion` goes back to `transition`.
  Null still keeps the current value.

- Document every public member and check it with the
  `public_member_api_docs` lint. The docs now say that a layout's
  `borderRadius` replaces the one in `barDecoration`, even when you leave it
  out.

### Fixes

- Keep an opaque bar colour in high contrast. Without a `fallbackColor`, a
  dark solid bar turned to the light `surfaceContainer` under its white
  icons. See-through surfaces still turn to `surfaceContainer`. A see-through
  `scrollEdgeSurface` now turns to the same fill as the rest of the bar.

- Focus an `autofocus` text field in a `BottomBarSwitcher` when a focused
  button in the same bar opens it. Focus stayed on the button.

- Read the name of a minimized pill whose item has a custom (non-`Text`)
  label. It read only the badge, such as "3 new". An empty tooltip no longer
  adds a stray comma.

- Keep a docked bar at the top of the screen clear of the status bar. It kept
  clear of the bottom inset instead.

- Size a `BottomBarItem` used as `BottomBar.compactChild` to its content. It
  made the pill as wide as the bar.

- Read an item with a custom (non-`Text`) label before its `BottomBarBadge`,
  also while the label is hidden.

- Keep item content centred in a bar shorter than it, such as 24, instead
  of overflowing.

- Size a `BottomBarItem` used as `BottomBar.leading` or `trailing` to its
  content. It took the whole row and left the bar no width. A `SizedBox` or a
  `ConstrainedBox` with a max width around it works as before.

- Line up both copies of a selected label that shrinks to fit at large text.
  They sat a few pixels apart under a pill, tint or underline indicator.

- Keep the underline and dot indicators inside a docked bar. Without a bottom
  inset they were cut off at the screen's edge. Other bars look the same.

- `showBottomBarPanel` gives its content the theme around the bar. A bar
  under its own `Theme`, such as a dark bar in a light app, had a dark panel
  with the app's dark text on it.

- Fix an error when a scrolling list became shorter with `followScroll` or
  `showOnScrollEnd` on. The scroll ended during layout, and the bar tried to
  rebuild there.

### Performance

- Stop a bar with side pieces from redrawing after it has settled. When the
  bar's height follows its width, as with long labels on a narrow screen, it
  drew 18 to 36 extra frames, and at some widths it never stopped. It now
  settles in its first frame.

- Repaint less while the bar moves. A bar that hides, shows, minimizes or
  moves its indicator no longer makes the page repaint, and a bar without a
  `surface` no longer repaints its content on every frame of a hide and show. With
  `followScroll`, the bar's visibility wrapper and the back-to-top action no
  longer rebuild on every frame of the drag. No API change.

- Leave a bar with a pill, tint, underline or builder indicator alone until
  an item moves. It was laid out and repainted on every frame of anything on
  screen, such as a scroll under it. With a pill, tint or underline, items
  also no longer rebuild on every frame of a tab change, unless the theme
  sets a selected icon size or label style, or labels show only when
  selected. No API change.

### Tooling

- Add `make bench`, which prints the bar's frame build and raster times from
  a macOS profile build, and build the playground for web with `--wasm` on
  every pull request.

- Add a golden gallery page at `/gallery/`, next to the playground. It shows
  every golden test as an image, grouped by feature. Goldens now draw real
  Roboto and Material Icons fonts on one pinned Linux setup in Docker, and
  they match pixel for pixel. Add `make goldens` to check them and
  `make goldens-update` to regenerate them. Add goldens for the container,
  builder and no-indicator styles, and for badges and the pill indicator at
  text scale 2. No API change.

- Test on Flutter 3.50.4 as well as Flutter 3.44.4. `motor` stays on
  `^1.1.0`: motor 2 adds members to `Motion`, which this package re-exports,
  so some custom motions would stop compiling. No API change.

### Docs and playground

- Add seven recipes in `example/lib/recipes/`: a composer, a selection
  dock, reader controls, scroll under, long labels, a mini player and a
  split bar. Each is the shortest page that does the job on today's API.
  `EXAMPLES.md` opens with a Recipes table and quotes the core of each,
  and a test keeps the quotes in sync with the code. Open them on the
  playground at `#/recipes`, or one at a time at `#/recipe-<name>`. No
  package changes.

- Add a bar showcase in `example/lib/showcase/`: ten finished bars, for
  music, chat, shop, maps, social, video, banking, fitness, reading and
  travel apps, each under 40 lines of bar code. Swipe through them on the
  playground at `#/showcase`, or open one at `#/showcase-<name>`.
  "Show code" shows and copies the exact source, and a test keeps it in
  sync. `EXAMPLES.md` lists what each bar uses.

- Add a docs site at `/docs/`, next to the playground, with one page for
  each feature, the recipes, the showcase and the migration guides. Its code
  comes from `example/lib/docs/`, which compiles and runs in the example app's
  tests. `make docs` builds it, and `make docs-check` fails CI on a drifted
  quote or a dead link.

- Add a page that compares this package with six other bottom bars and says
  when to pick each one. It names the versions and the date of the check.

- Shorten the README. The detail of each feature moved to the docs site, and
  the feature table links to it. The API tables stay.

- Bring the Claude Code skill up to 3.3, with compile-checked feature
  snippets in `references/features.md`.

- Example snippets in `EXAMPLES.md` and the docs site import
  `package:material_ui/material_ui.dart`, because Flutter 3.50 deprecates
  `package:flutter/material.dart`.

## 3.2.0

### Presets

- Add four presets on `BottomBarThemeData`: `glass()`, `material3()`,
  `pill()` and `minimal()`. Each is one line to a finished bar, built from
  the existing layout, surface, indicator, motion and item theme. Colours
  come from the `ColorScheme`, so light, dark and dynamic colour work. A
  preset is a plain theme. Pass it as `theme:`, add it to
  `ThemeData.extensions`, or change it with `copyWith` and `merge`.
  `material3()` matches `NavigationBar`'s height, type and 64 x 32
  indicator. `material3()`, `pill()` and `minimal()` keep their surface at
  the scroll edge, so merging one over `glass()` replaces the clear glass
  edge too. To change a preset's surface everywhere, set both `surface` and
  `scrollEdgeSurface`. Add a presets demo in
  `example/lib/demos/presets_demo.dart`.

- Add `BottomBarIndicator.container()`, the Material 3 `NavigationBar`
  indicator: a 64 x 32 capsule behind the icon in `secondaryContainer`, with
  the selected icon in `onSecondaryContainer` and the selected label in
  `onSurface`. `material3()` uses it.

- Add `BottomBarItemThemeData.labelBehavior`, so a theme can set when labels
  show. `BottomBarItems.labelBehavior` still wins when set. `minimal()`
  shows only the selected label.

### Layout and RTL

- Add `BottomBar.leading` and `BottomBar.trailing`, detached pieces beside the
  pill like the iOS 26 split tab bar. Each piece is as tall as the bar and at
  least as wide, uses the bar's surface and hides with it. Add
  `BottomBarLayout.groupSpacing` for the gap, default 8, and lerp it. A narrow
  row narrows the pill first, then its items scroll. Gaps pass taps through.

- Add directional layout fields for right to left: `directionalAlignment`,
  `directionalBorderRadius` and `directionalIconOffset` follow the reading
  direction and replace their physical field when set. Add
  `BottomBarMotion.directionalSlide` to mirror the slide offsets too. The
  physical fields are unchanged, so existing code does not move. Items,
  the indicator, badges, the centre action and groups already mirror.

- Add `BottomBarLayout.docked()`, a full-width bar on the bottom edge like the
  Material 3 docked toolbar. Its surface runs under the bottom inset while its
  items stay above it. It hides by sliding fully off screen. Corners are
  square unless `borderRadius` is set. A docked bar ignores `leading` and
  `trailing`, so put those widgets in the child.

- Fix safe-area padding. A bottom-aligned bar ignores the top inset.
  `BottomBarBodyPadding` counts the bottom inset once, even when a `ListView`
  or `SafeArea` sits inside it. Add `BottomBarScope.bottomInset`, the part of
  `barHeight` that is the bottom inset.

- Add a docked demo in `example/lib/demos/docked_demo.dart`, with switches
  for floating or docked, glass and right to left. The example app now runs
  edge to edge on Android with a transparent navigation bar.

### Minimize and accessory

- Add minimize on scroll, like the iOS 26 tab bar.
  `BottomBarScrollBehavior.minimizeBehavior` (`never`, `onScrollDown`,
  `onScrollUp`) makes scrolling shrink the bar into a compact pill at its
  leading edge instead of hiding it, and takes precedence over
  `hideOnScroll`. The outline morphs onto the pill on the bar's spring, with
  the glass and shadows following it. Tap the pill to expand. The pill shows
  the selected item's icon and badge, or `BottomBar.compactChild`. A bar
  with neither hides instead. `BottomBarController` gains `minimize()`,
  `expand()` and a `visibility` listenable. `BottomBarScope` gains
  `visibility` and `visibleHeight`. `barHeight` and `BottomBarBodyPadding`
  keep the full height while minimized. With the default `never`, nothing
  changes. Add a minimize demo in `example/lib/demos/minimize_demo.dart`.

- Finish minimize on scroll. The `leading` and `trailing` pieces keep their
  place while the bar minimizes, with the pill one `groupSpacing` after a
  leading piece. The items shrink into the outline as it morphs, so the
  glass is never empty. The pill is one collapsed button to screen readers,
  and a `compactChild`'s text becomes its label. Focus moves to the pill
  when the bar minimizes around it, and to the selected item when the pill
  expands. No new API.

- Add `BottomBar.accessory`, a mini player or dock above the bar, like the
  iOS 26 tab view bottom accessory. It moves inline beside the minimized
  pill on the morph's spring. `BottomBarAccessoryPlacement.of` tells it
  which placement it is in. Body padding counts it. `BottomBarAdaptive`
  forwards it and floats it over the body beside the rail. Add an accessory
  demo in `example/lib/demos/accessory_demo.dart`.

### Morph and panel

- Add `BottomBarSwitcher`, which swaps the bar's content with a morph of the
  bar itself. The height springs from the old child's size to the new one's
  and retargets mid-flight, and the outline, glass and shadows follow. The old
  and new children cross-fade and scale with an overlap. Add a switcher demo
  in `example/lib/demos/switcher_demo.dart`.

- Add `showBottomBarPanel`, which grows the bar into a panel above a scrim
  and shrinks it back into the bar when it closes. The morph follows the
  bar's motion. It starts from the bar, the pill or the bottom edge, and can
  turn around mid-flight. The panel paints the bar's glass and shadows, and
  the bar's content fades out as the panel's content fades in. It closes on
  pop, back with predictive back, Escape, a scrim tap or a drag down. Focus
  is trapped and returned. Add a panel demo in
  `example/lib/demos/panel_demo.dart`.

### Scroll

- Add `BottomBarScrollBehavior.followScroll`, which tracks the finger 1:1
  over the bar's full footprint, like Safari's toolbar. A fling keeps it
  moving until it is fully in or out. On release it settles on its spring to
  the nearer state, or the fling's direction. Try the switch in the Basic
  TabBar demo.

### Navigation and tabs

- The bar and `BottomBarController` follow the active tab in an
  `IndexedStack`, `PageView` or `TabBarView`. Only the list on the page in
  view drives the bar. A page swipe never hides or shows it, and a neighbour
  page mid-swipe never takes over. A tab change shows the bar and snaps the
  scroll edge surface to the new tab's list on the next frame. Add
  `BottomBarScrollBehavior.visibilityOnTabChange` and
  `BottomBarTabVisibility.restore` to give each tab back its own hidden or
  shown state. `scrollToStart()` and `scrollToEnd()` no longer log a debug
  error when there is no list to scroll.

- Add `BottomBarAdaptive`, a bar below 600 wide and a navigation rail on the
  start side at 600 and above. Both take the same `BottomBarItems`, theme and
  presets, and the body keeps its state when the window crosses the
  breakpoint. Add `BottomBarItems.direction`, which lays the items out in a
  column when set to `Axis.vertical`.

### Accessibility

- Add an accessibility pass. Each `BottomBarItem` in a row or rail is one
  semantics node named like "Inbox, 3 new, Tab 2 of 4", with the position from
  `MaterialLocalizations.tabLabel`; the centre action is not counted. Add
  `BottomBarLocalizations` and `BottomBarLocalizationsDelegate` to translate
  the hidden action and badge strings. A count badge now announces "3 new"
  and a dot announces "New". Item labels and badge text follow the text size
  up to 1.3x, like `NavigationBar`. A label that fits at the normal size
  never truncates at a larger one, and a long-press shows it at full size
  above 1.3x. Focused items, the centre action, the pill and the hidden
  action draw a focus ring. Add an accessibility demo in
  `example/lib/demos/accessibility_demo.dart`.

### Docs and playground

- Add a playground configurator at `#/configurator`. Knobs set the
  preset, indicator, surface, layout, motion, scroll rules, items, groups
  and accessory, and a live preview follows. Copy code gives a runnable
  `main.dart` with the preset plus `copyWith` for what differs. Share links
  encode the config in the URL and fall back to defaults when bad. Snapshot
  tests analyze the generated code. Code in `example/lib/configurator/`.

- Add migration guides in `docs/migrate/` from Flutter's
  `BottomNavigationBar` and `NavigationBar`, `google_nav_bar`,
  `convex_bottom_bar`, `salomon_bottom_bar`, `persistent_bottom_nav_bar_v2`
  and `animated_bottom_navigation_bar`. Each has before and after code, a
  property mapping and the behaviour differences. The after code lives in
  `example/lib/migrate/`, and a test keeps the guides in sync with it.

## 3.1.0

### Selection and indicator

- Add a selection indicator to `BottomBarItems`. Set `selectedIndex` and
  `onSelected` and pick `BottomBarIndicator.pill()`, `.tint()`,
  `.underline()`, `.dot()` or `.builder()`. It slides between items on a
  spring, carries its momentum when retargeted, follows resizes and label
  changes in the same frame, scrolls a narrow row to the selected item, and
  jumps under reduced motion. The pill, tint and underline show the selected
  colour only where they cover an item, so labels change colour as the
  indicator passes. `BottomBarItem` takes its selection from the row when one
  is set.

### Item theme

- Add `BottomBarItemThemeData`, set as `BottomBarThemeData.items`, to style
  and animate `BottomBarItem` without forking it: colours, icon sizes, label
  styles, padding, icon-label gap, ink radius, overlay, splash and a
  `pressedScale` press effect. It also sets the default indicator and
  indicator motion for `BottomBarItems`, and `BottomBarIndicator.none()` opts
  a row out. `BottomBar` now passes its resolved theme to its child. Selection
  changes animate colour, icon and label style on a spring, `onlySelected`
  labels grow in with the indicator following, and reduced motion skips it
  all.

### Badges

- Add `BottomBarBadge.dot()`, `.count()` and `.label()` for
  `BottomBarItem.badge`. Badges scale in from the top-end corner with a slight
  overshoot and scale out before they go. Counts roll their digits, the width
  follows the text, a change mid-flight retargets smoothly, and reduced motion
  snaps. The Material 3 placement mirrors in RTL. Set
  `BottomBarItemThemeData.badge` to a `BottomBarBadgeThemeData` to style every
  badge. The item's accessible name now includes its badge, such as "Inbox, 3
  new". Raw widgets in `badge:` keep working as before.

### Gestures

- Add `BottomBarItems.onReselected`, called when the selected item is tapped
  again or picked again by a drag. `onSelected` still fires after it. Add
  `scrollToStartOnReselect` to scroll the visible list back to its start on a
  reselect. Add `BottomBarItemThemeData.haptics` with `BottomBarHaptics` to
  play a selection click or a light impact. Add `BottomBarItem.onLongPress` and
  `BottomBarItems.onLongPressed`. While one is set, the tooltip shows on hover
  only, and the item exposes a long-press action to assistive technology. Add
  `BottomBarItems.dragToSelect`. The indicator follows the finger, and a
  release selects the item under it with the finger's velocity. It is off in
  narrow rows and in rows without an indicator. It works in RTL, and reduced
  motion keeps the indicator still during the drag. There is no double-tap
  callback on purpose. All defaults keep today's behaviour.

### Centre action

- Add `BottomBarItems.centerAction`, a `BottomBarCenterAction` button for the
  middle of a row. Its styles are `inline` (the default), `raised`, which sits
  partly above the bar's top edge, and `notched`, which also cuts a smooth
  circular notch in the bar. The notch follows the action, and the bar's fill,
  border and shadow follow the notch. The action takes the middle slot and is
  not a tab. The raised part is tappable, counts in `BottomBarScope.barHeight`
  and `BottomBarBodyPadding`, and hides with the bar. A row too narrow for its
  items falls back to inline, and so does an action outside a `BottomBar`. It
  works in RTL, and reduced motion snaps the press. Set
  `BottomBarItemThemeData.centerAction` to style it. Rows without a centre
  action are unchanged.

### Surface

- Add `BottomBarSurface` and `BottomBarThemeData.surface`.
  `BottomBarSurface.glass()` blurs and tints what scrolls under the bar, with an
  edge highlight and shadows. `.solid()` is an opaque fill, and both lerp. The
  glass clips to the bar's outline, notch included, and hides with the bar.
  Shadows never darken a translucent fill. High contrast swaps the glass for an
  opaque `fallbackColor`. Bars without a surface paint as before.
- Add `BottomBarThemeData.scrollEdgeSurface`, like UIKit's
  `scrollEdgeAppearance`. The bar paints `surface` while content scrolls under
  it and this surface at the edge: the end of the visible list, the start of a
  `reverse: true` list, or a list shorter than the viewport. It blends with
  `BottomBarSurface.lerp` on the bar's spring. Reduced motion snaps, high
  contrast paints the opaque fallback, and bars without it paint as before.

### Recipes

- Add a go_router `StatefulShellRoute` recipe to `EXAMPLES.md` and a
  `go-router-shell` demo. Only the example app depends on go_router.

### Fixes

- Fix the hidden action doing nothing when the body has no scrollable to
  scroll, such as a WebView driven by `reportScroll`, or after the scrolled
  list was disposed by a body swap. Tapping it now always shows the bar.
  Fixes #7.
- Fix the hidden action and `scrollToStart`/`scrollToEnd` scrolling a list
  that is no longer on screen, such as an inactive `IndexedStack` child or a
  disposed list. They now target the most recently scrolled list that is
  still attached and visible.
- Drop the unused `cupertino_ui` dependency.

## 3.0.1

- Allow compatible 1.x releases of `material_ui` and `cupertino_ui`, including
  their latest versions on Flutter 3.47, while retaining Flutter 3.44 support.
- Fix `BottomBarItem` growing to fill the screen height when used inside a
  `BottomBar`, which turned `BottomBarItems` bars into full-height cards.
  Items in an explicitly sized `BottomBarItems` row still fill its height.
- Fix `avoidKeyboard` remounting the bar when the keyboard opened, which
  dropped focus from text fields in `BottomBar.child` and closed the keyboard.
- Fix the hidden action remounting on every hide/show, which reset state in
  a custom `icon`, and stop the action taking focus while the bar is visible.
- Fix the hidden bar peeking above the screen edge when `layout.offset`, the
  bottom safe area or the keyboard lift exceeded the slide distance. For
  `BottomBarTransition.slide`, `slideStart` is now measured from the edge the
  bar slides toward, so the default `Offset(0, 2)` always clears it.
  `slideAndFade` keeps its offset relative to the bar's resting position.
- Fix taps and accessibility bounds lagging behind a bar that is sliding in.
- Fix the bar hiding again after a fling to the top on bouncing scroll
  physics: overscroll and its spring-back no longer count as scrolling, and a
  scroll that comes to rest at the start shows the bar (unless `reverse`).

## 3.0.0

### Breaking

- Requires Dart `>=3.12.0` and Flutter `>=3.44.0`.
- Material imports now come from `package:material_ui/material_ui.dart`.
  Apps still using the in-SDK Material must migrate their Material imports and
  theme to `material_ui`; migrated apps no longer need
  `MaterialUiCompatibilityBridge` for this package.
- `BottomBarLayout` and `BottomBarLayout.adaptive` now default `borderRadius`
  to 28. Pass `BorderRadius.zero` for a square bar.

### Added

- `BottomBarLayout.avoidKeyboard` (default `true`): pads the bar and hidden
  action by `MediaQuery.viewInsets.bottom` so they sit above the on-screen
  keyboard when the host hasn't already consumed it (e.g.
  `Scaffold(resizeToAvoidBottomInset: false)`). No-op when insets are already
  zero, and does not affect `BottomBarScope.barHeight` or
  `BottomBarBodyPadding`.
- `BottomBarController.reportScroll({required double delta})`: drives the
  bar's threshold/reverse/`hideOnScroll` visibility rules from a scroll
  source that never emits `ScrollNotification`s, such as an embedded WebView.
  Visibility-only — it does not affect `scrollToStart()`/`scrollToEnd()`,
  which still require a real `ScrollPosition`.
- `BottomBarLabelBehavior` (`alwaysShow`, `onlySelected`, `alwaysHide`) and
  `BottomBarItems.labelBehavior`: controls when descendant `BottomBarItem`
  labels render. Exposed to `BottomBarItem` via the new public
  `BottomBarItemsScope` inherited widget; items outside a `BottomBarItems`
  row keep the `alwaysShow` default.
- `BottomBarScrollBehavior.keepVisibleOnFocus` (default `true`): skips
  scroll-driven hide while the floating `BottomBar.child` holds focus, so a
  search field or composer in the bar isn't hidden mid-scroll while the user
  is typing. `BottomBarController.hide()` still hides the bar regardless of
  focus; the bar is not auto-shown on focus.

### Changed

- In bounded rows wide enough for each item's 48x48 minimum target,
  `BottomBarItems` wraps every child in `Expanded`, so items share the row's
  width equally. Narrow bounded rows use a horizontal scroll view to preserve
  the minimum targets; unbounded rows keep their raw children. A
  `BottomBarItem`'s `Text` label (with non-null `data`) is truncated to a
  single line with an ellipsis; `Text.rich` and other label widgets are
  unaffected.

- Migrated from `package:flutter/material.dart` to the standalone
  [`material_ui`](https://pub.dev/packages/material_ui) package. Material was
  decoupled from the Flutter SDK in 3.47; the in-SDK copy is
  [frozen to contributions](https://github.com/flutter/flutter/issues/184093)
  and [scheduled for removal](https://github.com/flutter/flutter/issues/172942).
  Apps that have already migrated no longer need
  `MaterialUiCompatibilityBridge` on account of this package — without it, the
  bar resolved `Theme.of(context).colorScheme` against the framework Material
  and silently fell back to a default theme.
- Minimum SDK constraints raised to Dart 3.12 / Flutter 3.44, which is what
  `material_ui` requires.
- Attaching a `BottomBarController` to a second bar now throws a
  `FlutterError` in debug builds as well, instead of an `AssertionError`.
- `BottomBarLayout` and `BottomBarLayout.adaptive` now default
  `borderRadius` to 28 so passing `layout:` no longer squares the bar.
  Pass `BorderRadius.zero` to opt out.

### Fixed

- Hidden bar descendants are excluded from keyboard focus, so a `TextField`
  in the floating child cannot be tab-focused while the bar is hidden.

## 2.1.0

### Added

- `BottomBarLayout.maxWidth` and `BottomBarLayout.adaptive(maxWidth: ...)` for
  width-capped adaptive layouts, plus `copyWith(clearMaxWidth: true)` for
  returning a derived layout to an uncapped width.
- `BottomBarBodyPadding` as the built-in way to reserve the live floating-bar
  footprint inside `BottomBar.body`.
- `BottomBarScrollBehavior.showAtStart` and
  `BottomBarScrollBehavior.showOnScrollEnd` for settling-based visibility
  restoration.

### Changed

- `BottomBarScope.barHeight` now reflects the full rendered footprint reserved
  by the bar, including configured offset and bottom safe-area when enabled.
- `BottomBarItem` accessible naming is now deterministic:
  `semanticLabel` wins, otherwise `tooltip`, otherwise descendant semantics.
  Explicit names exclude descendant semantics to avoid duplicate announcements;
  items also expose selected/enabled button state, keep a 48x48 minimum target,
  and place badges at the directional top-end in both LTR and RTL layouts.
- Custom `BottomBarMotion.transitionBuilder` usage is documented as a
  paint-only contract that must preserve layout footprint.
- The hidden action is direction-aware by default: glyph, tooltip, and
  semantics flip with `scrollOpposite`, the touch target stays at least 48x48
  when active, and the default glyph color follows `ColorScheme.onPrimary`.
- Hidden bar actions are non-interactive and excluded from semantics when the
  bar is visible.
- Reduced-motion environments snap directly to the target shown/hidden state
  instead of animating.
- `BottomBarController` ownership is strict: double-attach fails in debug and
  release, and visibility updates are accepted only from the owning bar.
- `BottomBarController` boundary scrolling now documents and uses explicit
  start/end semantics independent of `scrollOpposite`.

### Fixed

- `BottomBarController.scrollToStart()` always targets
  `ScrollPosition.minScrollExtent`, and `scrollToEnd()` always targets
  `ScrollPosition.maxScrollExtent`.
- `NestedScrollView` boundary scrolling now targets the correct coordinated
  controller so start/end actions reset both header and body as expected.
- Large `iconOffset` values keep the hidden action tappable because hit testing
  now follows the translated visual position.
- The hidden action's full 48x48 minimum target now accepts taps at its corners;
  circular clipping applies only to the animated visual.
- The example web app now uses Flutter's current generated bootstrap and
  package-specific, orientation-neutral PWA metadata.

## 2.0.2

- Fix: `BottomBarController.scrollToStart()` (and the back-to-top icon) did not
  fully reset a `NestedScrollView` — the collapsed
  `SliverAppBar`/`FlexibleSpaceBar` stayed collapsed and the list landed below
  its true top. A `NestedScrollView` scrolls on two coordinated positions (an
  outer header and an inner body), but the bar only animated the
  most-recently-active one. The controller now detects an enclosing
  `NestedScrollView` and drives its shared scroll coordinator with a single
  call — animating the outer controller to the top (which pulls the inner body
  up with it) for `scrollToStart`, and the inner controller to the bottom
  (which collapses the header) for `scrollToEnd`.
  ([#21](https://github.com/codenameakshay/flutter-floating-bottom-bar/issues/21))

## 2.0.1

- Fix: the back-to-top icon became unclickable when a large `iconOffset` was
  set. The icon was painted at the offset position but its `SafeArea` ancestor
  still hit-tested against the original (untranslated) rect, so a large offset
  moved the visible icon outside its tappable area. The offset now wraps the
  icon's `SafeArea` so hit-testing follows the painted position.
  ([#19](https://github.com/codenameakshay/flutter-floating-bottom-bar/issues/19))

## 2.0.0

Major release. Breaking changes — see the migration table in `README.md`.

Breaking:

- Dart SDK minimum is now `>=3.5.0` because the package uses Motor-backed
  motion.
- `BottomBar.body` is now `Widget` instead of
  `Widget Function(BuildContext, ScrollController)`. The bar listens to
  `ScrollNotification` from any descendant scrollable; you no longer wire a
  controller through the builder.
- The `barColor`, `width`, `offset`, `borderRadius`, `barAlignment`, `fit`,
  `clip`, and `respectSafeArea` parameters moved into `BottomBarLayout`.
- The `duration`, `curve`, `start`, and `end` parameters moved into
  `BottomBarMotion`. `BottomBarMotion()` now defaults to Cupertino spring
  motion; existing `BottomBarMotion(duration: ..., curve: ...)` calls remain
  curve-based. `start`/`end` (doubles) are now `slideStart`/`slideEnd`
  (`Offset`s).
- The `hideOnScroll`, `reverse`, `scrollOpposite`, and
  `scrollDeltaThreshold` parameters moved into `BottomBarScrollBehavior`.
  `scrollDeltaThreshold` is now `deltaThreshold`.
- The `iconWidth`, `iconHeight`, `iconDecoration`, and `barDecoration`
  parameters moved to `BottomBarThemeData` (per-instance overrides remain via
  the `theme:` argument).
- `BottomBarScrollControllerProvider` is replaced by `BottomBarScope`. The
  `scrollController` field is gone; new fields are `barHeight` and `isVisible`.
- The hardcoded `Colors.black` default is replaced with Material 3
  `colorScheme.surfaceContainer` for the bar and `colorScheme.primary` for the
  icon.

New:

- Motor-backed Cupertino motion is the default show/hide engine, with
  velocity-preserving redirection when scroll direction changes mid-animation.
- `BottomBarMotion.cupertino(...)`, `BottomBarMotion.curved(...)`, and
  `BottomBarMotion.motor(...)` constructors.
- `BottomBarThemeData` `ThemeExtension` for app-wide defaults.
- `BottomBarTransition` enum (`slide`, `fade`, `scale`, `slideAndFade`) plus
  `BottomBarMotion.transitionBuilder`.
- `BottomBarItem` and `BottomBarItems` helpers for the common nav-item case.
- `BottomBarScope.barHeight` exposes the live rendered bar height to
  descendants for content-padding purposes.
- `BottomBarScope.isVisible` exposes live visibility without owning a
  controller.
- Notification-based scroll detection works with `NestedScrollView`,
  `CustomScrollView`, multiple `TabBarView` children, and any user-supplied
  `ScrollController` with no wiring.
- `BottomBarScrollBehavior.predicate` for filtering unwanted notifications.
- `BottomBarController` now asserts on double-attach in debug.

Repository:

- Package source moved from `packages/flutter_floating_bottom_bar/` to repo
  root. The example app moved to `example/`. The `packages/` directory is
  removed.

## 1.4.0

- Upgrade project/tooling for Flutter `3.41.4` development via FVM.
- Update SDK constraints and refresh dependencies.
- Add `BottomBarController` for programmatic `show`, `hide`, `toggle`,
  `scrollToStart`, and `scrollToEnd`.
- Add `onVisibilityChanged` callback for visibility state transitions.
- Add `scrollDeltaThreshold` to reduce flicker from minor scroll movement.
- Add `iconSemanticLabel` and `iconTooltip` for better accessibility.
- Improve internal scroll/visibility handling and test coverage.

## 1.3.0

- Added `respectSafeArea` property to control whether the `BottomBar` should
  respect the safe area.
- Removed deprecated `alignment` property (use `barAlignment` instead).
- Fixed `ScrollController` issues with multiple attachments.
- Improved scroll listener management for better performance.

## 1.2.1+1

- Fix code formatting.

## 1.2.1

- Update to Flutter `3.22.1`.
- Fix divider error in example.
- Update dependencies.

## 1.2.0

- Add `offset`, `barAlignment`, `barDecoration`, and `iconDecoration`
  properties.
- Remove `bottom` property.
- Deprecate `alignment` in favor of `barAlignment`.
- Update all code examples and fix errors.

## 1.1.0

- Add `clip` property to support clip behavior.
- Add an example for a bar with a FAB.

## 1.0.1

- Support Flutter `3.10.5`.
- Update dependencies.

## 1.0.0+1

- Add documentation.

## 1.0.0

- Initial release with basic functionality.
