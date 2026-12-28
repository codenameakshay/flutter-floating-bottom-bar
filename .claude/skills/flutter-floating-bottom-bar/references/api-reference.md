# API reference

Compact reference for `flutter_floating_bottom_bar` 4.0. For a class that is not here, read its dartdoc on [pub.dev](https://pub.dev/documentation/flutter_floating_bottom_bar/latest/) or its source in the pub cache. Do not guess a parameter. [features.md](features.md) has code for each feature.

## Table of contents

- [`BottomBar`](#bottombar) — the root widget
- [`BottomBarLayout`](#bottombarlayout) — size/shape/position
- [`BottomBarMotion`](#bottombarmotion) — show/hide animation
- [`BottomBarTransition`](#bottombartransition) — built-in transition presets
- [`BottomBarScrollBehavior`](#bottombarscrollbehavior) — scroll-detection knobs
- [`BottomBarThemeData`](#bottombarthemedata) — `ThemeExtension` for app-wide styling
- [`BottomBarController`](#bottombarcontroller) — imperative `show`/`hide`/`scrollToStart`
- [`BottomBarScope`](#bottombarscope) — `InheritedWidget` exposing `barHeight` + `isVisible`
- [`BottomBarBodyPadding`](#bottombarbodypadding) — reserves the bar's footprint inside `body`
- [`BottomBarAccessoryPlacement`](#bottombaraccessoryplacement) — `expanded` vs `inline` placement for `accessory`
- [`BottomBarItem` / `BottomBarItems`](#bottombaritem--bottombaritems) — nav-item helpers
- [Other constructors](#other-constructors) — rail, centre action, badge, indicator, surface, switcher, panel

## `BottomBar`

```dart
const BottomBar({
  required Widget child,
  required Widget body,
  Widget? leading,
  Widget? trailing,
  Widget? compactChild,
  Widget? accessory,
  BottomBarController? controller,
  BottomBarLayout? layout,
  BottomBarMotion? motion,
  BottomBarScrollBehavior? scrollBehavior,
  BottomBarThemeData? theme,
  BackToTopIconBuilder? icon,
  bool showIcon = true,
  String? iconSemanticLabel,
  String? iconTooltip,
  ValueChanged<bool>? onVisibilityChanged,
  VoidCallback? onBottomBarShown,
  VoidCallback? onBottomBarHidden,
  Key? key,
});
```

| Field | Type | Default | Notes |
|---|---|---|---|
| `child` | `Widget` | required | The floating widget itself (your tab bar / search bar / row). |
| `body` | `Widget` | required | The scrollable beneath. Any descendant scrollable drives hide/show. **No `ScrollController` needed.** |
| `leading`, `trailing` | `Widget?` | `null` | Buttons that stand apart from the bar and are painted like it, such as an `IconButton`. They take their width out of `maxWidth`. Ignored by a docked bar. |
| `compactChild` | `Widget?` | `null` | The minimized pill. Null shows the selected item's icon, if `child` itself is a `BottomBarItems` with a `selectedIndex`. |
| `accessory` | `Widget?` | `null` | A mini player or dock stacked above the bar, like iOS 26 `tabViewBottomAccessory`. Read `BottomBarAccessoryPlacement.of(context)` inside it to pick its shape. Its spacing is `layout.groupSpacing`. It hides with the bar, and tapping it never expands the bar. Docked and rail modes float it, see [the docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/accessory/). |
| `controller` | `BottomBarController?` | `null` | Imperative `show()` / `hide()` / `scrollToStart()`. |
| `layout` | `BottomBarLayout?` | `BottomBarLayout()` | See below. |
| `motion` | `BottomBarMotion?` | `BottomBarMotion()` (Cupertino snappy + slide) | See below. |
| `scrollBehavior` | `BottomBarScrollBehavior?` | `BottomBarScrollBehavior()` | See below. |
| `theme` | `BottomBarThemeData?` | `null` | Per-instance overrides. **Higher precedence than `Theme.of(context).extension`.** |
| `icon` | `BackToTopIconBuilder?` | built-in arrow-up | `Widget Function(double width, double height)`. |
| `showIcon` | `bool` | `true` | Show the back-to-top icon when bar is hidden. |
| `iconSemanticLabel` | `String?` | `null` | A11y label. |
| `iconTooltip` | `String?` | `null` | Defaults to `'Scroll to top'` or `'Scroll to bottom'` depending on `scrollOpposite` (via `BottomBarLocalizations`). |
| `onVisibilityChanged` | `ValueChanged<bool>?` | `null` | `true` = now visible. |
| `onBottomBarShown` | `VoidCallback?` | `null` | Convenience. |
| `onBottomBarHidden` | `VoidCallback?` | `null` | Convenience. |

**Resolution order (low → high):** built-in M3 defaults → `Theme.of(context).extension<BottomBarThemeData>()` → `theme:` arg → per-widget `layout`/`motion`/`scrollBehavior`.

## `BottomBarLayout`

```dart
const BottomBarLayout({
  double width = 300,
  double? maxWidth,
  double offset = 10,
  BorderRadius borderRadius = const BorderRadius.all(Radius.circular(28)),
  Offset iconOffset = Offset.zero,
  Alignment alignment = Alignment.bottomCenter,
  StackFit fit = StackFit.loose,
  Clip clip = Clip.hardEdge,
  bool respectSafeArea = true,
  bool avoidKeyboard = true,
  double groupSpacing = 8,
  AlignmentGeometry? directionalAlignment,
  BorderRadiusGeometry? directionalBorderRadius,
  Offset? directionalIconOffset,
});

// Full width on the bottom edge. No width, maxWidth, offset, alignment, directionalAlignment or groupSpacing.
const BottomBarLayout.docked({BorderRadius borderRadius = BorderRadius.zero, ...});

// Fills the available host width up to maxWidth (sets width: double.infinity).
const BottomBarLayout.adaptive({
  required double maxWidth,
  double offset = 10,
  BorderRadius borderRadius = const BorderRadius.all(Radius.circular(28)),
  BorderRadiusGeometry? directionalBorderRadius,
  Offset iconOffset = Offset.zero,
  Offset? directionalIconOffset,
  Alignment alignment = Alignment.bottomCenter,
  AlignmentGeometry? directionalAlignment,
  StackFit fit = StackFit.loose,
  Clip clip = Clip.hardEdge,
  bool respectSafeArea = true,
  bool avoidKeyboard = true,
  double groupSpacing = 8,
});
```

| Field | Default | Notes |
|---|---|---|
| `width` | `300` | Logical pixels. To fill the screen, use `BottomBarLayout.adaptive(maxWidth: ...)`. |
| `maxWidth` | `null` | Optional cap applied after `width` and viewport clamping. Must be finite and non-negative when provided. |
| `offset` | `10` | Padding from screen bottom and sides. Increase to `24` for breathing room. |
| `borderRadius` | `BorderRadius.circular(28)` | Matches the built-in M3 decoration. Pass `BorderRadius.zero` for a square bar, `999` for pill. |
| `iconOffset` | `Offset.zero` | Additional translation applied only to the built-in hidden action, without moving the bar. |
| `alignment` | `Alignment.bottomCenter` | The `Stack` alignment. |
| `fit` | `StackFit.loose` | Host `Stack.fit`. Pass `StackFit.expand` to stretch a `body` that does not fill the screen. |
| `clip` | `Clip.hardEdge` | Host `Stack.clipBehavior` (the whole `BottomBar`). Does not clip `BottomBar.child` to its corners; for an overhanging custom `Stack` child, set `clipBehavior: Clip.none` on that inner `Stack`. |
| `groupSpacing` | `8` | Gap between the bar and `leading`, `trailing` or `accessory`. |
| `directionalAlignment`, `directionalBorderRadius`, `directionalIconOffset` | `null` | Follow the reading direction. Each one wins over its physical field. |
| `respectSafeArea` | `true` | Avoids iOS home indicator. |
| `avoidKeyboard` | `true` | Pads the bar/hidden action by `MediaQuery.viewInsets.bottom` so they clear the on-screen keyboard. No-op when insets are 0 (typical `Scaffold` body). Does not change `barHeight`. |

`BottomBarLayout.adaptive({required double maxWidth, ...})` is a named constructor for the common "fill available width, cap at `maxWidth`" case — equivalent to the default constructor with `width: double.infinity`.

`copyWith({..., bool clearMaxWidth = false})` replaces given fields; pass `clearMaxWidth: true` to remove an existing `maxWidth` cap (cannot be combined with also passing a new `maxWidth`).

## `BottomBarMotion`

Four constructors. All accept `transition`, `transitionBuilder`, `slideStart`, `slideEnd`, `directionalSlide`.

```dart
// Default — Cupertino snappy spring + slide.
const BottomBarMotion();

// Cupertino preset spring.
const BottomBarMotion.cupertino({
  BottomBarCupertinoMotion preset = BottomBarCupertinoMotion.snappy,
  Duration duration = const Duration(milliseconds: 500),
  double extraBounce = 0,
  bool snapToEnd = true,
  BottomBarTransition transition = BottomBarTransition.slide,
  Widget Function(BuildContext, Animation<double>, Widget)? transitionBuilder,
  Offset slideStart = const Offset(0, 2),
  Offset slideEnd = Offset.zero,
  bool directionalSlide = false,
});

// Deterministic curve.
const BottomBarMotion.curved({
  Duration duration = const Duration(milliseconds: 240),
  Curve curve = Curves.easeOutCubic,
  ...
});

// Any motion. (4.0.0+; named `BottomBarMotion.motor` with `motorMotion` on 3.x)
const BottomBarMotion.custom(Motion customMotion, { ... });
```

`BottomBarCupertinoMotion` enum values: `smooth`, `snappy`, `bouncy`, `interactive`.

`BottomBarMotionMode` enum values: `cupertino`, `curved`, `custom` (`motor` on 3.x; set by the constructor you use; publicly exported by `flutter_floating_bottom_bar.dart`).

**`extraBounce`** — additional bounce on top of the preset (e.g. `0.04` makes `bouncy` bouncier).
**`snapToEnd`** — when the spring settles, snap exactly to the target value (avoids tiny perpetual oscillation).
**`slideStart` / `slideEnd`** — `Offset`s in multiples of bar size. Default `(0, 2)` → `(0, 0)` slides up from below. For `slide`, `slideStart` is measured from flush against the host edge it slides toward (`Offset(0, 1)` clears it); for `slideAndFade`, from the resting position as in `SlideTransition`.
**`transitionBuilder`** — when non-null, **overrides `transition`**. Receives the `Animation<double>` (0 hidden → 1 shown). **Spring progress can overshoot**, so clamp opacity/size: `final v = anim.value.clamp(0.0, 1.0);`. Pass `clearTransitionBuilder: true` to `copyWith` (3.3.0+) to go back to `transition`.

## `BottomBarTransition`

Enum values:

| Value | Effect |
|---|---|
| `slide` | Edge-relative slide from `slideStart` to `slideEnd` (`Offset(0, 1)` clears the bottom edge). |
| `fade` | `FadeTransition`. |
| `scale` | `ScaleTransition`. |
| `slideAndFade` | `SlideTransition` composed with `FadeTransition`. |

## `BottomBarScrollBehavior`

```dart
const BottomBarScrollBehavior({
  bool hideOnScroll = true,
  bool reverse = false,
  bool scrollOpposite = false,
  double deltaThreshold = 8,
  bool showAtStart = false,
  bool showOnScrollEnd = false,
  bool keepVisibleOnFocus = true,
  bool Function(ScrollNotification)? predicate,
  BottomBarTabVisibility visibilityOnTabChange = BottomBarTabVisibility.show,
  bool followScroll = false,
  BottomBarMinimizeBehavior minimizeBehavior = BottomBarMinimizeBehavior.never,
});
```

| Field | Default | Notes |
|---|---|---|
| `hideOnScroll` | `true` | When `false`, scroll never hides the bar (imperative `controller.hide()` still works). |
| `reverse` | `false` | When `true`, bar hides on **upward** scroll instead of downward. |
| `scrollOpposite` | `false` | When `true`, the back-to-top icon scrolls to **end** instead of start. |
| `deltaThreshold` | `8` | Min scroll delta in px to flip visibility. Bump to `16+` if the bar feels twitchy. |
| `showAtStart` | `false` | When `true`, reaching `minScrollExtent` forces the bar visible (after `predicate` filtering). |
| `showOnScrollEnd` | `false` | When `true`, a `ScrollEndNotification` forces the bar visible (after `predicate` filtering). |
| `predicate` | `null` | Filter for `ScrollNotification`s. Return `false` to ignore. **Use this for `NestedScrollView`** to disambiguate inner vs outer scroll. |
| `keepVisibleOnFocus` | `true` | Scrolling does not hide the bar while a field in it has focus. |
| `visibilityOnTabChange` | `show` | `show` shows the bar on a tab change. `restore` gives each tab its last state. |
| `followScroll` | `false` | The bar moves with the finger, one pixel for each pixel. |
| `minimizeBehavior` | `never` | `onScrollDown` / `onScrollUp` shrink the bar into a compact pill (iOS 26 `tabBarMinimizeBehavior`) instead of hiding it. Takes precedence over `hideOnScroll` and `reverse`. The pill shows `BottomBar.compactChild`, or the selected `BottomBarItem`'s icon when `child` is a `BottomBarItems` with `selectedIndex` (not wrapped in another widget). With neither, the bar hides instead. |

## `BottomBarThemeData`

```dart
class BottomBarThemeData extends ThemeExtension<BottomBarThemeData> {
  const BottomBarThemeData({
    BoxDecoration? barDecoration,
    BoxDecoration? iconDecoration,
    double? iconWidth,
    double? iconHeight,
    BottomBarLayout? layout,
    BottomBarMotion? motion,
    BottomBarScrollBehavior? scrollBehavior,
    BottomBarItemThemeData? items,
    BottomBarSurface? surface,
    BottomBarSurface? scrollEdgeSurface,
  });

  // Presets. Each is a finished bar.
  factory BottomBarThemeData.glass({Color? accent, BottomBarIndicator? indicator});
  factory BottomBarThemeData.material3({Color? backgroundColor, Color? indicatorColor});
  factory BottomBarThemeData.material3Flexible({Color? backgroundColor, Color? indicatorColor}); // (3.3.0+)
  factory BottomBarThemeData.material3Toolbar({ColorScheme? vibrant}); // (3.3.0+)
  factory BottomBarThemeData.pill({Color? accent, BottomBarIndicator? indicator});
  factory BottomBarThemeData.minimal({Color? accent, BottomBarIndicator? indicator});
  // copyWith(...), lerp(other, t), merge(other) — other wins on conflict.
  // In copyWith, null keeps a value. clearSurface and clearScrollEdgeSurface
  // (3.3.0+) remove one. BottomBarMotion.copyWith has clearTransitionBuilder.
}
```

**Built-in M3 defaults** (when no theme is provided):
- `barDecoration: BoxDecoration(color: colorScheme.surfaceContainer, borderRadius: BorderRadius.circular(28))`
- `iconDecoration: BoxDecoration(color: colorScheme.primary, shape: BoxShape.circle)`
- `iconWidth: 30`, `iconHeight: 30`

Install app-wide:
```dart
MaterialApp(
  theme: ThemeData(
    useMaterial3: true,
    extensions: const [BottomBarThemeData(...)],
  ),
);
```

## `BottomBarController`

Extends `ChangeNotifier`.

| Member | Description |
|---|---|
| `bool isVisible` | Current visibility. True while minimized. |
| `ValueListenable<BottomBarVisibility> visibility` | `shown`, `minimized` or `hidden`. |
| `bool isAttached` | Whether attached to a live `BottomBar`. |
| `void minimize()` / `void expand()` | Shrink into the compact pill / expand back. A bar with no pill hides instead. `show()` also expands. |
| `void show()` | Show, or expand a minimized bar. Fires `onBottomBarShown` when transitioning from `hidden`. |
| `void hide()` | Hide. Fires `onBottomBarHidden`. Bypasses `hideOnScroll: false`. |
| `void toggle()` | Toggle. |
| `void reportScroll({required double delta})` | Drives visibility from non-`ScrollNotification` sources such as a WebView (positive hides, negative shows). Does not affect `scrollToStart` or `scrollToEnd`. |
| `Future<void> scrollToStart()` | Scrolls the newest eligible scrollable to start, then shows the bar. |
| `Future<void> scrollToEnd()` | Scrolls the newest eligible scrollable to end, then shows the bar. |

Boundary actions select the most recently observed scrollable that is still
mounted, owns its position, has laid out, and is on stage. They skip disposed
lists and scrollables hidden by `Visibility` or disabled `TickerMode`. With no
eligible target, the controller methods do nothing. The built-in hidden action
still shows the bar. Before any list scrolls, they use the list that laid out last.

**Cannot be attached to two `BottomBar`s simultaneously.** A second attach throws a `FlutterError`. If you need two bars, use two controllers.

## `BottomBarScope`

`InheritedWidget` automatically installed inside `BottomBar`. Exposes:

| Member | Type | Notes |
|---|---|---|
| `barHeight` | `ValueListenable<double>` | Rendered height in logical px. `0` before first frame; updates post-layout. |
| `isVisible` | `ValueListenable<bool>` | Current visibility. True while minimized. |
| `visibility` | `ValueListenable<BottomBarVisibility>` | `shown`, `minimized` or `hidden`. |
| `visibleHeight` | `ValueListenable<double>` | What the bar covers now: `barHeight` shown, the pill's footprint minimized, `0` hidden. `barHeight` itself never shrinks, so padding never jumps. |
| `bottomInset` | `double` | Bottom safe-area inset included in `barHeight` (0 when disabled or already consumed). |
| `BottomBarScope.of(context)` | `BottomBarScope` | Throws if absent. |
| `BottomBarScope.maybeOf(context)` | `BottomBarScope?` | Returns `null` if absent. |

Common use — bottom padding so content isn't clipped:
```dart
ValueListenableBuilder<double>(
  valueListenable: BottomBarScope.of(context).barHeight,
  builder: (context, height, _) => SizedBox(height: height + 24),
)
```

## `BottomBarBodyPadding`

```dart
const BottomBarBodyPadding({
  required Widget child,
  EdgeInsetsGeometry padding = EdgeInsets.zero,
});
```

Use inside `BottomBar.body` to reserve the bar's live footprint (measured height + `layout.offset` + bottom safe-area when enabled) as bottom padding, so content stays clear of the floating bar. The reserved space stays in place even while the bar is hidden, since it tracks `BottomBarScope.barHeight`'s layout footprint rather than the bar's animated transform. It only reserves bottom-edge clearance and does not account for `BottomBarLayout.alignment`.

## `BottomBarAccessoryPlacement`

```dart
enum BottomBarAccessoryPlacement { expanded, inline }
```

Read it inside `BottomBar.accessory` with `BottomBarAccessoryPlacement.of(context)` (or `maybeOf`, which returns `null` outside an accessory).

- `expanded`: above the bar, as wide as the bar between the leading and trailing pieces.
- `inline`: beside the minimized pill, in the width up to the trailing piece.
- The value flips at the midpoint of the minimize morph, in both directions.

## `BottomBarItem` / `BottomBarItems`

Optional helpers for the nav-item case. Skip them if you have a `TabBar`, search field, or anything more custom — pass the raw widget as `child` instead.

```dart
const BottomBarItem({
  required Widget icon,
  Widget? selectedIcon,
  Widget? label,
  Widget? badge,
  bool selected = false,
  VoidCallback? onTap,
  String? semanticLabel,
  String? tooltip,
  Color? color,
  Color? selectedColor,
  VoidCallback? onLongPress,
});

const BottomBarItems({
  required List<Widget> children,
  MainAxisAlignment? mainAxisAlignment, // (3.3.0+) spaceAround; `spacing` before 3.3.0 (removed in 4.0)
  int? selectedIndex,
  ValueChanged<int>? onSelected,
  BottomBarIndicator? indicator,
  Motion? indicatorMotion,
  BottomBarLabelBehavior? labelBehavior, // alwaysShow, onlySelected, alwaysHide
  ValueChanged<int>? onReselected,
  bool scrollToStartOnReselect = false,
  ValueChanged<int>? onLongPressed,
  bool dragToSelect = false,
  BottomBarCenterAction? centerAction,
  Axis direction = Axis.horizontal,
});
```

Set `selectedIndex` and `onSelected` on the row. It wins over `BottomBarItem.selected`. Use `selected:` and `onTap:` on each item only without a `selectedIndex`, and then there is no indicator.

**Accessible name precedence:** `semanticLabel`, else `tooltip`, else the `Text` label (also while it is hidden), else the child's own semantics. In a row, the badge and the position are added.

## Other constructors

A nullable field with no default takes the theme's value, then the built-in one.

```dart
const BottomBarAdaptive({
  required BottomBarItems items,
  required Widget body,
  double breakpoint = 600,
  BottomBarRailStyle? railStyle, // attached, floating
  BottomBarLabelBehavior? railLabelBehavior,
  Widget? railLeading,
  Widget? railTrailing,
  Widget? accessory,
  BottomBarController? controller,
  BottomBarLayout? layout,
  BottomBarMotion? motion,
  BottomBarScrollBehavior? scrollBehavior,
  BottomBarThemeData? theme,
});

const BottomBarCenterAction({
  required Widget icon,
  required VoidCallback? onPressed,
  String? semanticLabel, // this or tooltip is required
  String? tooltip,
  BottomBarCenterActionStyle style = BottomBarCenterActionStyle.inline, // inline, raised, notched
  Color? backgroundColor,
  Color? foregroundColor,
  double? size,
  ShapeBorder? shape,
});

const BottomBarBadge.dot({bool show = true, Color? color, BorderSide? outline, Offset? offset, String? semanticLabel});
const BottomBarBadge.count(int count, {int max = 99, bool showZero = false, Color? backgroundColor, TextStyle? textStyle, BorderSide? outline, Offset? offset, String? semanticLabel});
const BottomBarBadge.label(String text, {bool show = true, Color? backgroundColor, TextStyle? textStyle, BorderSide? outline, Offset? offset, String? semanticLabel});

const BottomBarIndicator.pill({Color? color, Color? foregroundColor, EdgeInsetsGeometry inset, BorderRadiusGeometry? borderRadius, bool stretch});
const BottomBarIndicator.tint({Color? color, Color? foregroundColor, EdgeInsetsGeometry inset, BorderRadiusGeometry? borderRadius, bool stretch});
const BottomBarIndicator.underline({Color? color, double thickness, double? width});
const BottomBarIndicator.dot({Color? color, double size});
const BottomBarIndicator.container({Color? color, Color? foregroundColor, Size size});
const BottomBarIndicator.builder(Widget Function(BuildContext, Rect rect, bool settled) builder);
const BottomBarIndicator.none();

const BottomBarSurface({double blur = 0, double saturation = 1, Color? tint, double fillOpacity = 1, Gradient? gradient, BoxBorder? border, Color? edgeHighlight, List<BoxShadow>? shadows, Color? fallbackColor});
const BottomBarSurface.solid({Color? color, Gradient? gradient, BoxBorder? border, List<BoxShadow>? shadows, Color? fallbackColor});
// edgeHighlight (Color(0x59FFFFFF)) and shadows (soft drop shadow) default non-null — pass null to turn either off.
const BottomBarSurface.glass({double blur = 16, double saturation = 1.6, Color? tint, double fillOpacity = 0.8, Gradient? gradient, BoxBorder? border, Color? edgeHighlight = const Color(0x59FFFFFF), List<BoxShadow>? shadows = const [BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 8))], Color? fallbackColor});

const BottomBarSwitcher({required Widget child, Motion? motion, AlignmentGeometry alignment = Alignment.center});

Future<T?> showBottomBarPanel<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double maxHeight = 0.9, // share of the height
  Color? barrierColor,
  String? barrierLabel,
  bool dismissible = true,
  String? semanticLabel,
});
```

`BottomBarItemThemeData` has the fields listed in [features.md](features.md#item-theme), including `sideLabelBreakpoint` (3.3.0+) and `sideLabelPadding` (3.3.0+). `BottomBarBadgeThemeData` has `backgroundColor`, `textColor`, `textStyle`, `dotSize`, `height`, `padding`, `offset`, `outlineColor`, `outlineWidth` and `motion`. `BottomBarCenterActionThemeData` has `backgroundColor`, `foregroundColor`, `size`, `shape`, `elevation`, `shadowColor`, `raise` and `notchMargin`.

## Motion types

For `BottomBarMotion.custom(...)` (`BottomBarMotion.motor(...)` on 3.x), item themes and indicators. Since 4.0.0 they are this package's own, not those of `package:motor`. Extend `Motion` and return a `Simulation` from `createSimulation` for your own (on 3.x, also override `needsSettle` and `unboundedWillSettle`):

```dart
Motion, CupertinoMotion, CurvedMotion, LinearMotion, SpringMotion, MaterialSpringMotion
```

## SDK requirements

```yaml
environment:
  sdk: ">=3.12.0 <4.0.0"
  flutter: ">=3.44.0"
```

Bump SDK constraints in the user's `pubspec.yaml` if their existing constraints are tighter.
