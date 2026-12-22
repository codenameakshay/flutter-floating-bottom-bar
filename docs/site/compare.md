# Flutter bottom bar packages compared

Seven bottom bar packages for Flutter, and when to pick each one. We checked every claim against the source of the versions below on 22 December 2026.

We make `flutter_floating_bottom_bar`, so read this page with that in mind. If you find a mistake, [open an issue](https://github.com/codenameakshay/flutter-floating-bottom-bar/issues).

## Pick another package when

- **You want the real iOS 26 tab bar.** Pick [`adaptive_platform_ui`](https://pub.dev/packages/adaptive_platform_ui). It shows Apple's own `UITabBar` with Liquid Glass on iOS 26, a `CupertinoTabBar` on older iOS and a `NavigationBar` on Android. Our glass is drawn by Flutter and is not Liquid Glass.
- **You want the package to run your tabs.** Pick [`persistent_bottom_nav_bar_v2`](https://pub.dev/packages/persistent_bottom_nav_bar_v2). It gives each tab its own navigator, handles Android back through the tab history, and pushes a page with or without the bar. With our package, you write that code or use go_router.
- **You want a bulge that moves to the selected tab.** Pick [`convex_bottom_bar`](https://pub.dev/packages/convex_bottom_bar). It is a Flutter Favorite and has seven built-in styles. Our bar has a fixed notch or a raised button in the centre only.
- **You want a dip that slides along the bar with a round button in it.** Pick [`curved_navigation_bar`](https://pub.dev/packages/curved_navigation_bar). We have no such style.
- **You want the selected tab to open its label beside the icon.** Pick [`google_nav_bar`](https://pub.dev/packages/google_nav_bar) or [`salomon_bottom_bar`](https://pub.dev/packages/salomon_bottom_bar). Both are small and depend on nothing but Flutter. Our bar can do this too, with `BottomBarLabelBehavior.onlySelected` and `BottomBarItemThemeData(sideLabelBreakpoint: 0)`, but every tab keeps the same width.
- **Your app is on a Flutter version before 3.44.** Version 3.3.0 of our package does not install there. `google_nav_bar`, `convex_bottom_bar`, `curved_navigation_bar` and `salomon_bottom_bar` accept older versions.
- **You want a plain Material 3 bar that stays in place.** Use Flutter's own `NavigationBar`. You do not need a package.

## Pick this package when

- The bar floats over the content, and hides, shrinks into a pill or follows the finger as the user scrolls.
- The bar holds more than tabs, such as a search field, a mini player or buttons beside the bar.
- You want a navigation rail on wide screens from the same items.
- You want each tab to tell a screen reader its role, its position and its badge with no setup.

## Versions and requirements

| Package | Version | Released | Needs at least | Other packages it needs | Licence |
| --- | --- | --- | --- | --- | --- |
| flutter_floating_bottom_bar | 3.3.0 | After this check. 3.2.0 is from 2026-11-26. | Flutter 3.44 | `material_ui`, `motor` | MIT |
| google_nav_bar | 5.0.7 | 2024-10-28 | Dart 2.12 | None | MIT |
| convex_bottom_bar | 3.2.0 | 2023-01-28 | Dart 2.12 | None | Apache 2.0 |
| persistent_bottom_nav_bar_v2 | 7.0.0 | 2026-11-22 | Flutter 3.47 | `material_ui`, `cupertino_ui`, `go_router` | BSD 3-Clause |
| curved_navigation_bar | 1.0.6 | 2024-06-13 | Flutter 3.10 | `meta` | BSD 2-Clause |
| salomon_bottom_bar | 3.3.2 | 2023-03-31 | Dart 2.12 | None | MIT |
| adaptive_platform_ui | 1.1.0 | 2026-12-12 | Flutter 3.47, iOS 15 | `material_ui`, `cupertino_ui`, `foldable` | MIT |

pub.dev lists `adaptive_platform_ui` for iOS and Android. It lists the other six for Android, iOS, web, macOS, Windows and Linux. An old release date does not mean that a package is broken. The five other packages that draw their bar with Flutter all run in a widget test on Flutter 3.50.4.

## Scroll and layout

"Not found" means that we read the source of that version and did not find it. You can often build it yourself around the package.

| Package | On scroll | Styles | Centre button | Rail on wide screens |
| --- | --- | --- | --- | --- |
| flutter_floating_bottom_bar | Hides, shrinks into a pill, or follows the finger | Six presets, five indicators or your own, or any widget | Inline, raised or notched. It is an action, not a tab. | Yes |
| google_nav_bar | Not found | Two: label beside the icon, or below it | Not found | Not found |
| convex_bottom_bar | Not found | Seven, or your own builder | Raised middle tab in fixed styles, with an odd number of tabs. A tab can run an action instead. | Not found |
| persistent_bottom_nav_bar_v2 | Hides in step with the scroll. Off by default. | 17, or your own widget | Raised or inline middle tab in some styles, with an odd number of tabs. A tab can run an action instead. | Not found |
| curved_navigation_bar | Not found | One | The selected tab is the raised button | Not found |
| salomon_bottom_bar | Not found | One, with your own item shape | Not found | Not found |
| adaptive_platform_ui | iOS 26: shrinks to 70% and fades to 50%. Other systems: not found. | The bar of each platform | Not found | Not found. On a foldable iPhone, the tabs move to a bar on the side. |

## Badges, tabs and routing

| Package | Badges | Pages and routing |
| --- | --- | --- |
| flutter_floating_bottom_bar | Dot, count or text | You own the pages. The bar follows the visible list in an `IndexedStack`, `PageView` or `TabBarView`. There is a [go_router recipe](go-router.md). |
| google_nav_bar | Not found. The `leading` widget of a tab can hold one. | You own the pages. |
| convex_bottom_bar | Text, icon, dot or widget, through `ConvexAppBar.badge` | You own the pages. It works with a `TabController`. A callback can block a tab change. |
| persistent_bottom_nav_bar_v2 | Not found. Its README wraps the icon with the `badges` package. | A navigator for each tab, Android back, scroll to top on a second tap, and a go_router constructor. |
| curved_navigation_bar | Not found. Each item is a widget, so it can hold one. | You own the pages. A callback can block a tab change. |
| salomon_bottom_bar | Not found. The icon is a widget, so it can hold one. | You own the pages. |
| adaptive_platform_ui | Count or text, with your own colours | You own the pages. |

## Accessibility and right to left

We ran the six Flutter-drawn bars in a widget test with three tabs, in both reading directions and at a text size of 200%. For `persistent_bottom_nav_bar_v2`, we tested styles 1, 7 and 13. We did not test `adaptive_platform_ui`, because its bar comes from iOS or from Flutter itself.

| Package | What a tab tells a screen reader | Text at 200% | Right to left |
| --- | --- | --- | --- |
| flutter_floating_bottom_bar | Button, selected state, and "Home, Tab 1 of 3" | Grows to 130%, then stops | Mirrors |
| google_nav_bar | Its label, read twice on the selected tab. No button role or selected state. `GButton` has `semanticLabel`, but `GNav` drops it. | Grows to 200% | Mirrors |
| convex_bottom_bar | Labels on inactive tabs in the default style. No button role or selected state. | The default style overflows its 50 px bar | Mirrors |
| persistent_bottom_nav_bar_v2 | Its label. No button role or selected state. | Grows to 200% | Mirrors |
| curved_navigation_bar | Unselected icon labels only if you add them. No button role or selected state. | It has no labels of its own | Mirrors |
| salomon_bottom_bar | Its label. No button role or selected state. | Grows to 200% in a slot 20 px high, which cuts it off | Mirrors |
| adaptive_platform_ui | Not tested | Not tested | Passes the direction to the iOS 26 bar. Flutter mirrors the rest. |

Where a package takes a widget for an item or its icon, a `Semantics` widget around it can add a missing role or state. In `curved_navigation_bar`, the selected tab fades its item in the bar to zero opacity, so that tap target stays unlabelled.

Our [presets](presets.md) keep a contrast of 4.5:1 for labels, see-through surfaces turn solid in high contrast, and animations snap when reduced motion is on. We did not find code for high contrast or reduced motion in the other five Flutter-drawn bars. There, contrast depends on their defaults or the colours that you pass.

## What this package does not do

- It has no native iOS views. The [glass](glass-surface.md) is a blur and a tint, drawn by Flutter.
- It needs Flutter 3.44 or later.
- It uses `package:material_ui/material_ui.dart`. If your app imports `package:flutter/material.dart`, the bar does not see the theme of your app and uses default colours. `persistent_bottom_nav_bar_v2` 7 and `adaptive_platform_ui` 1.1 also use `material_ui`.
- It depends on `motor` 1.x. An app that needs `motor` 2 cannot use it yet.
- It does not create pages, navigators or an Android back rule for you.
- The bar covers the page, so you add [body padding](body-padding.md) for the last row.
- It hides on scroll by default. Set `BottomBarScrollBehavior(hideOnScroll: false)` to keep it in place.

## Move from one of these packages

The [migration guides](../migrate/README.md) have code before and after for `google_nav_bar`, `convex_bottom_bar`, `salomon_bottom_bar` and `persistent_bottom_nav_bar_v2`.
