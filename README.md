# Floating Bottom Bar

A Flutter package that floats any widget above your content and reacts to
scrolling. Use it as a tab bar, bottom navigation bar, search bar, command
surface, or any custom child.

<p align="center">
  <a href="https://codenameakshay.github.io/flutter-floating-bottom-bar/">
    <img src="https://img.shields.io/badge/Try_it-live-0A7CFF?logo=flutter"
      alt="Try it live" />
  </a>
  <a href="https://flutter.dev">
    <img src="https://img.shields.io/badge/Platform-Flutter-02569B?logo=flutter"
      alt="Platform" />
  </a>
  <a href="https://pub.dev/packages/flutter_floating_bottom_bar">
    <img src="https://img.shields.io/pub/v/flutter_floating_bottom_bar.svg"
      alt="Pub Package" />
  </a>
  <a href="https://opensource.org/licenses/MIT">
    <img src="https://img.shields.io/github/license/codenameakshay/flutter-floating-bottom-bar?color=red"
      alt="License: MIT" />
  </a>
  <a href="https://www.paypal.me/codenameakshay">
    <img src="https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal"
      alt="Donate" />
  </a>
</p>

![A floating bar that hides on scroll, comes back and changes tab](https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar/805c1a6/screenshots/15-hero.gif)

- **[Read the docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/)**. One page per feature, with code and common mistakes.
- **[Try it live](https://codenameakshay.github.io/flutter-floating-bottom-bar/)**. Every demo runs in your browser. Link one demo with `#/<demo>`, for example `#/issues-dock`.
- **[Build your bar in the browser](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/configurator)**. Pick a preset, change it, copy the code, or share a link to the same bar.

## Install

Requires Dart `>=3.12.0` and Flutter `>=3.44.0`.

```bash
flutter pub add flutter_floating_bottom_bar material_ui
```

See the [changelog](./CHANGELOG.md) for what is new in each version.

<a name="basic-usage"></a>

## A first bar

Put a `BottomBar` in `Scaffold.body`. `body` is your page, and `child` is the
bar. The bar hides when the list scrolls down and shows when it scrolls up,
with no `ScrollController`.

<!-- example/lib/docs/snippets.dart#first-bar -->
```dart
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BottomBar(
        layout: const BottomBarLayout.adaptive(maxWidth: 420),
        body: BottomBarBodyPadding(
          child: ListView.builder(
            itemCount: 50,
            itemBuilder: (_, i) => ListTile(title: Text('Item $i')),
          ),
        ),
        child: BottomBarItems(
          selectedIndex: index,
          onSelected: (i) => setState(() => index = i),
          indicator: const BottomBarIndicator.pill(),
          children: const [
            BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
            BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
            BottomBarItem(icon: Icon(Icons.person), label: Text('Profile')),
          ],
        ),
      ),
    );
  }
}
```

The code imports Material from `package:material_ui/material_ui.dart`. The
[install page](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/basic-usage/) has the imports and shows how to use any
other widget as the bar.

## Presets

A preset is one line to a finished bar, and it takes its colours from your
`ColorScheme`. Pass one as `theme:` or add it to `ThemeData.extensions`.

| Glass | Material 3 |
| --- | --- |
| ![Glass](https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar/main/test/goldens/preset_glass_light.png) | ![Material 3](https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar/main/test/goldens/preset_material3_light.png) |
| **Material 3 flexible** | **Material 3 toolbar, vibrant** |
| ![Material 3 flexible](https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar/main/test/goldens/preset_material3_flexible_light.png) | ![Material 3 toolbar, vibrant](https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar/main/test/goldens/preset_material3_toolbar_vibrant_light.png) |
| **Pill** | **Minimal** |
| ![Pill](https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar/main/test/goldens/preset_pill_light.png) | ![Minimal](https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar/main/test/goldens/preset_minimal_light.png) |

<!-- example/lib/docs/snippets.dart#preset-app -->
```dart
ThemeData(extensions: [BottomBarThemeData.material3()])
```

The six are `glass()`, `material3()`, `material3Flexible()`,
`material3Toolbar()`, `pill()` and `minimal()`. The
[presets page](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/presets/) shows how to change one.

<a name="why-this-package"></a>
<a name="common-recipes"></a>

## Features

| Feature | What it does | Live |
| --- | --- | --- |
| <a name="adaptive-width--stable-body-padding"></a>[Width and body padding](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/body-padding/) | Fills a phone, stops at a maximum width on a tablet, and keeps the last row clear of the bar. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/minimal-api) |
| <a name="bottombaritems-and-bottombaritem"></a>[Items](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/items/) | A row of icon and label items with 48x48 targets. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/badged-nav) |
| <a name="indicators"></a>[Indicators](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/indicators/) | A pill, tint, underline, dot, Material 3 capsule or your own, on a spring. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/indicators) |
| <a name="item-theme"></a>[Item theme](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/item-theme/) | Colours, sizes, label styles and press scale for every item. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/item-theme) |
| <a name="badges"></a>[Badges](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/badges/) | A dot, a count that rolls its digits, or a short label. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/badged-nav) |
| <a name="reselect-and-gestures"></a>[Reselect and gestures](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/reselect-and-gestures/) | Tap again to scroll to the top, long-press, haptics, and drag to select. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/indicators) |
| <a name="centre-action"></a>[Centre action](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/centre-action/) | A button in the middle of the row: inline, raised or in a notch. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/center-action) |
| <a name="glass-surface"></a>[Glass](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/glass-surface/) | Frosted glass or a solid fill. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/glass-surface) |
| <a name="scroll-edge-surface"></a>[Scroll edge](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/scroll-edge-surface/) | Another look when no content is under the bar. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/glass-surface) |
| <a name="groups"></a>[Side buttons](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/groups/) | Buttons beside the bar, like the split tab bar in iOS 26. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/groups) |
| <a name="accessory"></a>[Mini player](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/accessory/) | A widget above the bar that moves beside the pill. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/accessory) |
| <a name="docked"></a>[Docked bar](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/docked/) | A full-width bar on the bottom edge. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/docked) |
| <a name="minimize-on-scroll"></a>[Minimize on scroll](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/minimize-on-scroll/) | The bar shrinks into a pill, like the tab bar in iOS 26. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/minimize) |
| <a name="follow-the-finger"></a>[Follow the finger](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/follow-the-finger/) | The bar moves one pixel for each pixel of scroll, like the toolbar in Safari. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/basic-tab-bar) |
| <a name="custom-transitions"></a>[Motion](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/custom-transitions/) | Springs, curves and your own transition. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/custom-transition) |
| <a name="nested-scroll-views"></a>[NestedScrollView](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/nested-scroll/) | Collapsing headers, and which scroll events count. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/nested-scroll) |
| <a name="non-notification-scroll-sources-eg-webview"></a>[WebView](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/webview/) | Hide the bar when a WebView scrolls. |  |
| <a name="tabs-and-pages"></a>[Tabs and pages](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/tabs-and-pages/) | Follows the active tab in an `IndexedStack`, `PageView` or `TabBarView`. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/tabs) |
| <a name="works-with-go_router"></a>[go_router](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/go-router/) | A `StatefulShellRoute` recipe. The package does not depend on go_router. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/go-router-shell) |
| <a name="adaptive-rail"></a>[Navigation rail](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/adaptive-rail/) | A bar on phones and a rail on tablets, from the same items. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/adaptive-rail) |
| <a name="morph-between-bars"></a>[Morph between bars](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/morph-between-bars/) | Change the bar for a selection or a message field. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/switcher) |
| <a name="expand-into-a-panel"></a>[Panel](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/expand-into-a-panel/) | The bar grows into a menu or a sheet. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/panel) |
| <a name="rtl"></a>[Right to left](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/rtl/) | Alignment, corners and slide follow the reading direction. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/docked) |
| <a name="edge-to-edge-and-safe-area"></a>[Edge-to-edge](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/edge-to-edge-and-safe-area/) | Counts the bottom inset once. | [Demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/docked) |

The docs also have seven full-page [recipes](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/recipes/), a
[showcase](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/showcase/) of ten finished bars, and a
[golden gallery](https://codenameakshay.github.io/flutter-floating-bottom-bar/gallery/) with an image of every style in light, dark, RTL and large text.

## Accessibility

- Each item is one button for a screen reader, with its position and its badge,
  as in "Inbox, 3 new, Tab 2 of 4".
- Every hit area is at least 48x48.
- The bar works from a keyboard and shows a focus ring.
- Labels grow with the system text size up to 1.3x, like `NavigationBar`.
- Presets keep 4.5:1 contrast for labels, and high contrast replaces the glass
  with a solid fill.
- With reduced motion, the bar jumps to its final state.

<a name="translate-the-strings"></a>

The [accessibility page](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/accessibility/) has the details and shows how to
translate the strings.

<a name="migration-from-v1x"></a>

## Migrating from another bar

Still choosing? The
[comparison page](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/compare/) covers six
other packages, and says when to pick one of them.

Each guide has code before and after, a table of properties and the
differences in behaviour:
[`BottomNavigationBar`](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/bottom-navigation-bar/),
[`NavigationBar`](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/navigation-bar/),
[`google_nav_bar`](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/google-nav-bar/),
[`convex_bottom_bar`](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/convex-bottom-bar/),
[`salomon_bottom_bar`](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/salomon-bottom-bar/),
[`persistent_bottom_nav_bar_v2`](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/persistent-bottom-nav-bar-v2/)
and [`animated_bottom_navigation_bar`](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/animated-bottom-navigation-bar/).

Already on this package? The
[3.x guide](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/from-v3/) lists the few names
that changed in 4.0. For [version 1.x](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/from-v1/),
there is a parameter mapping table.

## Claude Code skill

This repo has a [skill for Claude Code](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/claude-skill/) that adds a bar to
your app, moves you from another bar, and helps you fix problems.

## API quick reference

### `BottomBar`

| Parameter | Type | Default | Notes |
| --- | --- | --- | --- |
| `child` | `Widget` | required | Floating content shown above the body. |
| `body` | `Widget` | required | Descendant scrollables here drive hide/show via notifications. |
| `leading` | `Widget?` | `null` | A detached piece before the bar. See [Groups](#groups). |
| `trailing` | `Widget?` | `null` | A detached piece after the bar. See [Groups](#groups). |
| `compactChild` | `Widget?` | `null` | What the minimized pill shows. Defaults to the selected item's icon and badge when `child` is a `BottomBarItems` with a `selectedIndex`. See [Minimize on scroll](#minimize-on-scroll). |
| `accessory` | `Widget?` | `null` | A mini player or dock above the bar. See [Accessory](#accessory). |
| `controller` | `BottomBarController?` | `null` | Imperative show/hide/scroll API. |
| `layout` | `BottomBarLayout?` | `null` | Falls back to theme layout, then `const BottomBarLayout()`. Any layout also sets the corners. See [`BottomBarLayout`](#bottombarlayout). |
| `motion` | `BottomBarMotion?` | `null` | Falls back to theme motion, then `const BottomBarMotion()`. |
| `scrollBehavior` | `BottomBarScrollBehavior?` | `null` | Falls back to theme scroll behavior, then `const BottomBarScrollBehavior()`. |
| `theme` | `BottomBarThemeData?` | `null` | Per-instance theme overrides. |
| `icon` | `BackToTopIconBuilder?` | `null` | Custom hidden action visual. |
| `showIcon` | `bool` | `true` | Enables or removes the built-in hidden action. |
| `iconSemanticLabel` | `String?` | `null` | Defaults to `iconTooltip`, else the direction-aware tooltip text. |
| `iconTooltip` | `String?` | `null` | Defaults to `Scroll to top` or `Scroll to bottom`. |
| `onVisibilityChanged` | `ValueChanged<bool>?` | `null` | Called with `true` when the bar shows and `false` when it hides. |
| `onBottomBarShown` | `VoidCallback?` | `null` | Called when a hidden bar shows. |
| `onBottomBarHidden` | `VoidCallback?` | `null` | Called when a visible bar hides. |

The hidden action is only interactive while the bar is hidden. While the bar is
visible it is ignored for hit testing and removed from the semantics tree.
Tapping it scrolls the newest eligible scrollable, then shows the bar. If no
scrollable is eligible, it still shows the bar.

### `BottomBarItems`

| Parameter | Type | Default | Notes |
| --- | --- | --- | --- |
| `children` | `List<Widget>` | required | The items, usually `BottomBarItem`s. |
| `selectedIndex` | `int?` | `null` | The selected child. Null leaves selection to each item's `selected`. |
| `onSelected` | `ValueChanged<int>?` | `null` | Called when an item is tapped, also when it is already selected. |
| `onReselected` | `ValueChanged<int>?` | `null` | Called when the selected item is tapped again. |
| `onLongPressed` | `ValueChanged<int>?` | `null` | Called when an item is long-pressed. |
| `scrollToStartOnReselect` | `bool` | `false` | Tapping the selected item scrolls the visible list to its start. |
| `dragToSelect` | `bool` | `false` | Sliding along the row picks an item. |
| `labelBehavior` | `BottomBarLabelBehavior?` | `null` | Falls back to the item theme, then `alwaysShow`. |
| `indicator` | `BottomBarIndicator?` | `null` | Falls back to the item theme. See [Indicators](#indicators). |
| `indicatorMotion` | `Motion?` | `null` | Falls back to the item theme, then a snappy spring. |
| `centerAction` | `BottomBarCenterAction?` | `null` | See [Centre action](#centre-action). |
| `direction` | `Axis` | `Axis.horizontal` | `Axis.vertical` stacks the items, as in a rail. |
| `mainAxisAlignment` | `MainAxisAlignment` | `spaceAround` | The row's alignment. Items inside a bar share its full width, so it rarely shows. |

`onSelected`, `onReselected`, `onLongPressed`, `scrollToStartOnReselect`,
`dragToSelect`, `indicator` and `indicatorMotion` do nothing while
`selectedIndex` is null. `dragToSelect` also needs an indicator.

### `BottomBarLayout`

**A layout sets the bar's corners.** Its `borderRadius` replaces
`barDecoration.borderRadius`, even when you leave it out:
`BottomBarLayout(width: 340)` over a decoration with a radius of 8 gives
corners of 28. Repeat the radius in the layout to keep it. The decoration's
radius counts only when neither the bar nor the theme sets a layout.

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `width` | `double` | `300` | Requested bar width before viewport/max-width clamping. |
| `maxWidth` | `double?` | `null` | Optional explicit width cap after host constraints. |
| `offset` | `double` | `10` | Outer padding applied around the bar or hidden action. |
| `borderRadius` | `BorderRadius` | `BorderRadius.circular(28)` | Replaces `barDecoration.borderRadius`, also when left out. `BorderRadius.zero` when docked. |
| `iconOffset` | `Offset` | `Offset.zero` | Extra translation applied only to the hidden action. |
| `alignment` | `Alignment` | `Alignment.bottomCenter` | Shared alignment for the bar and hidden action. |
| `fit` | `StackFit` | `StackFit.loose` | Host stack fit. |
| `clip` | `Clip` | `Clip.hardEdge` | Host stack clip behavior. |
| `respectSafeArea` | `bool` | `true` | Wraps the bar and hidden action in `SafeArea`. |
| `avoidKeyboard` | `bool` | `true` | Pads the bar and hidden action by `MediaQuery.viewInsets.bottom` so they sit above the keyboard. No-op when insets are 0 (typical inside a `Scaffold` body). |
| `directionalAlignment` | `AlignmentGeometry?` | `null` | Reading-direction alignment, such as `AlignmentDirectional.bottomStart`. Replaces `alignment` when set. |
| `directionalBorderRadius` | `BorderRadiusGeometry?` | `null` | Reading-direction corners, such as `BorderRadiusDirectional`. Replaces `borderRadius` when set. |
| `directionalIconOffset` | `Offset?` | `null` | Like `iconOffset`, but `dx` points to the end side. Replaces `iconOffset` when set. |
| `groupSpacing` | `double` | `8` | Gap between the bar and its side pieces, and below the accessory. |
| `docked` | `bool` | `false` | Set by `BottomBarLayout.docked()`. The surface reaches the bottom edge under the inset. |

Use `BottomBarLayout.adaptive(maxWidth: ...)` to fill available width up to a
hard cap. Use `BottomBarLayout.docked()` for a full-width bar on the bottom
edge. When deriving layouts, `copyWith(clearMaxWidth: true)` explicitly
removes an existing cap. `effectiveAlignment`, `effectiveBorderRadius` and
`resolveIconOffset(textDirection)` return the directional value when it is
set, else the physical one.

### `copyWith` and null

In every `copyWith`, null keeps the current value. These flags remove one:

| Class | Flag | Effect |
| --- | --- | --- |
| `BottomBarLayout` | `clearMaxWidth` | No width cap. |
| `BottomBarThemeData` | `clearSurface` | Paints `barDecoration` again. |
| `BottomBarThemeData` | `clearScrollEdgeSurface` | Paints `surface` at the scroll edge too. |
| `BottomBarMotion` | `clearTransitionBuilder` | Uses `transition` again. |

For any other field, pass the value that means off, such as
`BottomBarIndicator.none()` or `shadows: const []`.

### `BottomBarMotion`

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `mode` | `BottomBarMotionMode` | `cupertino` | `BottomBarMotion()` defaults to Cupertino spring mode. |
| `duration` | `Duration` | `500ms` in Cupertino mode, `240ms` in the other modes | Estimated spring duration in Cupertino mode; curve duration and scroll-to-boundary animation timing otherwise. |
| `curve` | `Curve` | `Curves.easeOutCubic` | Used by curved motion and controller boundary scrolling. |
| `cupertinoPreset` | `BottomBarCupertinoMotion` | `snappy` | Default Cupertino preset. |
| `extraBounce` | `double` | `0` | Bounce added to the Cupertino preset, such as `0.04`. |
| `snapToEnd` | `bool` | `true` | Lands a Cupertino spring exactly on its target when it settles. |
| `customMotion` | `Motion?` | `null` | The motion passed to `BottomBarMotion.custom()`. |
| `transition` | `BottomBarTransition` | `slide` | Built-in transition when `transitionBuilder` is null. |
| `transitionBuilder` | `Widget Function(BuildContext, Animation<double>, Widget)?` | `null` | Overrides the enum. Must preserve layout footprint and stay paint-only. |
| `slideStart` | `Offset` | `Offset(0, 2)` | Hidden offset in bar sizes. For `slide`, measured from the owning `BottomBar` edge the bar slides toward, so `Offset(0, 1)` just hides the bar. For `slideAndFade`, measured from the bar's resting position. |
| `slideEnd` | `Offset` | `Offset.zero` | Visible offset for `slide` and `slideAndFade`, in bar sizes from the resting position. |
| `directionalSlide` | `bool` | `false` | When true, the `dx` of `slideStart` and `slideEnd` points to the end side, so the slide mirrors under RTL. |

Reduced-motion environments snap to the target shown/hidden state instead of
animating.

### `BottomBarScrollBehavior`

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `hideOnScroll` | `bool` | `true` | Disables scroll-driven hiding when false. |
| `reverse` | `bool` | `false` | Inverts the scroll direction that hides vs shows the bar. |
| `scrollOpposite` | `bool` | `false` | Changes only the built-in hidden action direction, tooltip, and glyph. It does not change `scrollToStart()` or `scrollToEnd()`. |
| `deltaThreshold` | `double` | `8` | Minimum absolute delta required before visibility can flip. |
| `showAtStart` | `bool` | `false` | Forces the bar visible as soon as a scrollable reaches its minimum extent. Without it, the bar still shows when scrolling comes to rest at the start (unless `reverse`). |
| `showOnScrollEnd` | `bool` | `false` | Forces the bar visible when scrolling settles. |
| `keepVisibleOnFocus` | `bool` | `true` | Skip scroll-hide while the floating child has focus. `BottomBarController.hide()` still hides it. |
| `predicate` | `bool Function(ScrollNotification)?` | `null` | Skip notifications entirely when it returns false. |
| `visibilityOnTabChange` | `BottomBarTabVisibility` | `show` | On a tab change, `show` shows the bar and `restore` gives the tab back the visibility it had when the user left it. See [Tabs and pages](#tabs-and-pages). |
| `minimizeBehavior` | `BottomBarMinimizeBehavior` | `never` | `onScrollDown` or `onScrollUp` shrinks the bar into a pill instead of hiding it. Takes precedence over `hideOnScroll` and `reverse`. See [Minimize on scroll](#minimize-on-scroll). |
| `followScroll` | `bool` | `false` | Hiding tracks the finger one to one instead of springing past `deltaThreshold`. See [Follow the finger](#follow-the-finger). |

### `BottomBarController`

| Member | Notes |
| --- | --- |
| `isVisible` | Tracks the currently attached bar's visibility. True while minimized. |
| `visibility` | `ValueListenable<BottomBarVisibility>`: `shown`, `minimized` or `hidden`. |
| `isAttached` | Whether the controller is attached to a live bar. |
| `show()` / `hide()` / `toggle()` | Imperative visibility controls. `show()` also expands a minimized bar. |
| `minimize()` / `expand()` | Shrink the bar into its pill, or expand it again. A bar with no pill hides instead. |
| `scrollToStart()` | Scrolls the newest eligible scrollable to its minimum extent, then shows the bar. |
| `scrollToEnd()` | Scrolls the newest eligible scrollable to its maximum extent, then shows the bar. |
| `reportScroll(delta: ...)` | Drives visibility from a source that doesn't emit `ScrollNotification`s (e.g. WebView). Visibility only; doesn't affect `scrollToStart`/`scrollToEnd`. |

Boundary actions choose the most recently scrolled list that still owns its
position, has laid out, and is mounted and on stage. Before any list scrolls,
they choose the list that laid out last. Disposed lists, scrollables hidden by
`Visibility` or disabled `TickerMode`, and pages of a `PageView` or
`TabBarView` that are not in view are skipped. See
[Tabs and pages](#tabs-and-pages). The controller methods do nothing,
including leaving bar visibility unchanged, when there is no such list. Only a
bar that a `followScroll` drag left midway settles as shown.

`hide()` does not lock visibility. Later accepted scroll notifications can show
the bar again, including when scrolling settles at the start unless `reverse`.

A controller can own only one live bar at a time. Double-attach fails in both
debug and release, and visibility updates are accepted only from the owning bar
binding.

### `BottomBarScope`

`BottomBarScope` exposes these listenables inside `BottomBar.body`:

- `barHeight`: the live measured bar footprint, including offset and bottom
  safe-area when enabled. It keeps the full bar's height while the bar is
  minimized or hidden.
- `isVisible`: the current shown/hidden target state. True while minimized.
- `visibility`: `shown`, `minimized` or `hidden`.
- `visibleHeight`: what the bar covers in its current state: `barHeight`
  when shown, the pill's footprint when minimized, 0 when hidden.

Its `bottomInset` is a plain number: the bottom safe-area inset that
`barHeight` includes. Read the scope with `BottomBarScope.of(context)`, or
`maybeOf` where there may be no bar.

Use `BottomBarBodyPadding` when you want the common "reserve the bottom
footprint for me" behavior without wiring your own `ValueListenableBuilder`.

## Examples and demos

- Recipes and API snippets: [EXAMPLES.md](./EXAMPLES.md#recipes)
- Runnable demo app: `example/`
- Demo entry point: `example/lib/main.dart`

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for setup, quality checks, and release
dry-run steps.

## Bugs or requests

Open an issue at
<https://github.com/codenameakshay/flutter-floating-bottom-bar/issues>.
