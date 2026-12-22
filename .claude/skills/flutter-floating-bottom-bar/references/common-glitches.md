# Common glitches and how to fix them

A debugging guide for the package's known footguns. Read this when the user says "the bar is glitchy", "doesn't hide", "jumps", or pastes broken-looking code.

## The bar ignores the app's colours or theme

**Symptoms:** the bar is lavender or grey in a green app, `showBottomBarPanel` throws for missing `MaterialLocalizations`, or passing `BottomBarThemeData` to `ThemeData(extensions: ...)` / `ColorScheme` to `material3Toolbar(vibrant:)` fails to compile.

**Cause:** the app builds its `MaterialApp` or theme from `package:flutter/material.dart`. Since 3.0.0 the package reads the theme from `package:material_ui/material_ui.dart`. They are different classes with the same names: `MaterialApp.theme` and `ColorScheme` from `flutter/material.dart` are silently ignored (the bar falls back to default colours, and `showBottomBarPanel` throws for missing `MaterialLocalizations`), whereas passing `BottomBarThemeData` to `flutter/material.dart`'s `ThemeData(extensions: ...)` or passing `flutter/material.dart`'s `ColorScheme` to `material3Toolbar(vibrant:)` fails to compile.

**Fix:** run `flutter pub add material_ui`, migrate the app's Material imports (`dart fix --apply --code=migrate_design_widgets`), and wrap `MaterialApp.builder` in `MaterialUiCompatibilityBridge` if remaining files or third-party packages still import `package:flutter/material.dart`.

## The bar hides instead of minimizing

**Cause:** the bar has no pill. `child` is not itself a `BottomBarItems` with a `selectedIndex` (often a `Padding` is around it), or the icon, `selectedIcon` or `badge` of an item has a `GlobalKey`.

**Fix:** remove the wrapper, or set `BottomBar.compactChild`.

## A clear bar at the end of the list

**Cause:** `glass()` clears its surface when no content is under the bar. A short list, or a list in `BottomBarBodyPadding` that is scrolled to its end, has nothing under it.

**Fix:** if the user does not want this, pass `clearScrollEdgeSurface: true` to `copyWith` (3.3.0+), or set `scrollEdgeSurface` to the same surface as `surface`.

## `selectedColor` has no effect

**Cause:** the foreground colour of a `pill`, `tint`, `container` or `underline` indicator wins over `BottomBarItemThemeData.selectedColor`.

**Fix:** set `foregroundColor:` on `pill`, `tint` or `container`, `color:` on `underline`, or `selectedColor:` on the `BottomBarItem` (`BottomBarItem.selectedColor` also wins for the label).

## Bar doesn't hide on scroll

**Symptoms:** scrolling does nothing, bar stays visible.

**Likely causes (most → least common):**

1. **The scrollable isn't a descendant of `BottomBar.body`.** The bar listens to `ScrollNotification` from the subtree of `body`. If the user has the scrollable elsewhere (e.g. as a sibling in a `Column`), the bar can't see it.

   **Fix:** wrap the scrollable in `BottomBar.body`, or restructure so it's inside the subtree.

2. **The scrollable can't scroll** (content fits on screen). No scroll → no notifications.

   **Fix:** make sure the user has enough content to scroll. Or remove `hideOnScroll` if they never wanted it.

3. **`hideOnScroll: false`** on `BottomBarScrollBehavior`.

   **Fix:** remove it (or set `hideOnScroll: true`).

4. **`predicate` returns `false` for the relevant notification.**

   **Fix:** check `predicate` logic. Try removing it temporarily to confirm.

## Bar twitches / oscillates on slow scrolls

**Symptoms:** bar rapidly shows/hides on small scroll movements (e.g. a trackpad fine-scroll, or an over-eager `ScrollPhysics`).

**Cause:** `deltaThreshold` too low.

**Fix:** bump `BottomBarScrollBehavior.deltaThreshold` from default `8` to `16` or `24`:

```dart
const BottomBarScrollBehavior(deltaThreshold: 16)
```

## NestedScrollView: bar doesn't hide, or hides at the wrong time

**Symptoms:** with `NestedScrollView`, the bar reacts to outer header scroll instead of inner content scroll, or vice versa.

**Cause:** `NestedScrollView` emits notifications from both its outer header and its inner scrollables. The dispatcher sees both.

**Fix 1 — let the package handle it:** the default `BottomBarScrollBehavior` works fine for most `NestedScrollView` setups. Try without `predicate` first.

**Fix 2 — disambiguate with `predicate`:**

```dart
BottomBar(
  scrollBehavior: BottomBarScrollBehavior(
    predicate: (n) {
      // Only respond to the inner scrollable (depth > 0).
      return n.depth > 0;
    },
  ),
  body: NestedScrollView(...),
  child: ...,
);
```

Or filter to only the outer:
```dart
predicate: (n) => n.depth == 0,
```

`ScrollNotification.depth` is `0` for the outermost scrollable in the notification dispatch and increments inward.

## Content clipped behind the bar

**Symptoms:** last list item is hidden behind the bar; user has to scroll past it.

**Cause:** scrollable's content padding doesn't account for the bar's height.

**Fix:** wrap the body in `BottomBarBodyPadding`. It reserves the measured height, the offset and the safe area.

```dart
body: BottomBarBodyPadding(child: ListView.builder(...)),
```

To let the list scroll under a glass bar, pad the end of the list instead. Never use both.

<!-- example/lib/docs/snippets.dart#bar-height -->
```dart
BottomBar(
  body: Builder(
    builder: (context) => ValueListenableBuilder<double>(
      valueListenable: BottomBarScope.of(context).barHeight,
      builder: (context, barHeight, _) => ListView.builder(
        padding: EdgeInsets.only(bottom: barHeight),
        itemCount: 50,
        itemBuilder: (_, i) => ListTile(title: Text('Item $i')),
      ),
    ),
  ),
  child: const SizedBox(height: 56, child: Center(child: Text('Compose'))),
)
```

Read `BottomBarScope.of(context)` below the `BottomBar`, so use a `Builder`.

## A FAB that overhangs the bar is clipped

**Fix:** since 3.1.0, use `BottomBarItems.centerAction` with the `raised` or `notched` style and remove the `Scaffold` FAB. See [features.md](features.md#centre-action). Only for a custom `Stack` child, set `clipBehavior: Clip.none` on that inner `Stack` (`BottomBarLayout.clip` applies to the outer host `Stack`, not `BottomBar.child`).

## Custom transition flickers / inverts / scales weirdly

**Symptoms:** with `BottomBarMotion.cupertino(...)` + `transitionBuilder`, the bar briefly inverts, flickers, or scales beyond `1`.

**Cause:** Cupertino springs overshoot. `anim.value` can briefly be `1.05` or `-0.02`. Unclamped values into `Opacity` (out of `0..1`), `Transform.scale` (negative scale flips the widget), or `SizedBox` (negative sizes throw) cause artifacts.

**Fix:** clamp inside the builder:

```dart
transitionBuilder: (context, anim, child) {
  final v = anim.value.clamp(0.0, 1.0);
  return Opacity(opacity: v, child: Transform.scale(scale: v, child: child));
}
```

This clamp is mentioned multiple times across the docs because it's the #1 source of custom-transition bugs.

## "Controller is already attached to a BottomBar"

**Symptoms:** an error when navigating between two pages that both use the same `BottomBarController`.

**Cause:** a `BottomBarController` cannot be attached to two `BottomBar`s at once. It throws a `FlutterError` in debug and release.

**Fix 1 — use one controller per `BottomBar`.** Don't share a global controller across pages.

**Fix 2 — if both pages need the same controller**, dispose / detach before navigating. The simplest pattern is one controller per `State`:

```dart
class _MyPageState extends State<MyPage> {
  final _barController = BottomBarController();

  @override
  void dispose() {
    _barController.dispose();
    super.dispose();
  }
  ...
}
```

## Bar height is `0` on first frame

**Symptoms:** `BottomBarScope.of(context).barHeight.value` is `0` initially.

**Cause:** the bar hasn't been laid out yet — the height is measured in a post-frame callback.

**Fix:** use `ValueListenableBuilder` so your widget rebuilds when the height updates:

```dart
ValueListenableBuilder<double>(
  valueListenable: BottomBarScope.of(context).barHeight,
  builder: (context, height, _) => SizedBox(height: height),
)
```

Don't read `.value` directly in `build` and expect a real number on first frame.

## `scrollToStart()` does nothing

**Cause:** no vertical list is mounted, laid out and on screen, or the page only uses `reportScroll` (a WebView).

**Fix:** check that the list is inside `BottomBar.body`. Call it after the first frame, not in `initState`. For a WebView, scroll the page through its own controller.

## v1 leftovers

**Symptoms:** "The named parameter 'barColor' isn't defined", "The argument type '(BuildContext, ScrollController) => Widget' can't be assigned to 'Widget'", etc.

**Cause:** partial migration from v1.

**Fix:** see [migration-v1-to-v2.md](migration-v1-to-v2.md) for the full mapping. Common ones:

- `barColor: Colors.white` → `theme: BottomBarThemeData(barDecoration: BoxDecoration(color: Colors.white))`
- `body: (ctx, controller) => ListView(...)` → `body: ListView(...)`  (drop the builder; v2 listens to notifications)
- `start: 2, end: 0` → `slideStart: Offset(0, 2), slideEnd: Offset.zero`
- `scrollDeltaThreshold: 12` → `scrollBehavior: BottomBarScrollBehavior(deltaThreshold: 12)`

## `setState` inside `onVisibilityChanged` causing rebuild loops

**Symptoms:** infinite loop / "setState called during build".

**Cause:** the user is using `onVisibilityChanged` to mirror visibility into local state, then using that state to drive the bar's visibility. Feedback loop.

**Fix:** if you need to *react* to visibility changes (e.g. for analytics, coordinating other UI), `setState` is fine — but don't loop the value back into the bar. If you need imperative control over visibility, use `BottomBarController.show()` / `.hide()` directly; don't drive it through state + `onVisibilityChanged`.

```dart
// OK — analytics ping
onVisibilityChanged: (visible) {
  analytics.log(visible ? 'bar_shown' : 'bar_hidden');
}

// NOT OK — feedback loop
onVisibilityChanged: (visible) {
  setState(() => _hidden = !visible);
}
// ...if _hidden is then used elsewhere to call controller.hide(), you have a loop.
```

## Spring feels wrong after duration change

**Symptoms:** user sets `duration:` on a Cupertino motion expecting an exact, fixed animation time — the spring finishes earlier or settles longer than the given duration.

**Cause:** in `motor ^1.1.0`, `CupertinoMotion` passes `duration` into `SpringDescription.withDurationAndBounce(duration: duration, bounce: bounce)`. Changing `duration` does lower stiffness and slow the spring, but it is still an approximate perceptual spring duration rather than a fixed curve timing — actual settle time depends on the spring physics and bounce.

**Fix:** if the user wants an exact deterministic duration, switch to `BottomBarMotion.curved(duration: ..., curve: ...)`. If they want a softer spring without overshoot, use `BottomBarCupertinoMotion.smooth`.

## Two bars on screen, only one reacts

**Cause:** a bar reacts only to the lists inside its own `body`.

**Fix:** don't nest `BottomBar`s. If the user needs two, give each one its own list and its own controller.
