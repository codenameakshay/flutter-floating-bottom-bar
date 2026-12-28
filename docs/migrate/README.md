# Migration guides

The seven guides for other bars move one bottom bar to
`flutter_floating_bottom_bar`, with before and after code, a property map and
a list of behaviour differences. The last two are for older versions of this
package: [from-v3.md](from-v3.md) lists what changed in 4.0, and
[from-v1.md](from-v1.md) maps the v1.x parameters to v2.x.

| From | Guide | Live demo |
| --- | --- | --- |
| Flutter `BottomNavigationBar` | [bottom-navigation-bar.md](bottom-navigation-bar.md) | [item-theme](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/item-theme) |
| Flutter `NavigationBar` (Material 3) | [navigation-bar.md](navigation-bar.md) | [indicators](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/indicators) |
| `google_nav_bar` | [google-nav-bar.md](google-nav-bar.md) | [indicators](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/indicators) |
| `convex_bottom_bar` | [convex-bottom-bar.md](convex-bottom-bar.md) | [center-action](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/center-action) |
| `salomon_bottom_bar` | [salomon-bottom-bar.md](salomon-bottom-bar.md) | [item-theme](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/item-theme) |
| `persistent_bottom_nav_bar_v2` | [persistent-bottom-nav-bar-v2.md](persistent-bottom-nav-bar-v2.md) | [go-router-shell](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/go-router-shell) |
| `animated_bottom_navigation_bar` | [animated-bottom-navigation-bar.md](animated-bottom-navigation-bar.md) | [center-action](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/center-action) |
| `flutter_floating_bottom_bar` 3.x | [from-v3.md](from-v3.md) | [presets](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/presets) |
| `flutter_floating_bottom_bar` 1.x | [from-v1.md](from-v1.md) | [minimal-api](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/minimal-api) |

## Before you start

- Add the package with `flutter pub add flutter_floating_bottom_bar`.
- Since 3.0.0 the package uses `package:material_ui/material_ui.dart` for
  Material. The after snippets import it in place of
  `package:flutter/material.dart`. See the
  [3.0.0 notes](../../CHANGELOG.md#300).
- For the seven guides for other bars, every after snippet is a file in
  [`example/lib/migrate`](../../example/lib/migrate) that compiles and runs in
  the example app's tests.
- APIs marked "since 3.1.0", "since 3.2.0" or "since 3.3.0" need that version
  or later. Each of those seven guides says what to use on 3.0.1.

## The common steps

1. Put a `BottomBar` in `Scaffold.body`. Remove `bottomNavigationBar`.
2. Put your pages in `BottomBar.body`, wrapped in `BottomBarBodyPadding`.
3. Put a `BottomBarItems` row of `BottomBarItem`s in `BottomBar.child`.
4. Remove the old package with `flutter pub remove <package>`.

The bar hides when the body scrolls down and shows when it scrolls up. Set
`scrollBehavior: const BottomBarScrollBehavior(hideOnScroll: false)` to keep
it on screen.

For a bar this list does not cover, such as `BottomAppBar` or a hand-rolled
`Container`, see the
[replacing bars notes](../../.claude/skills/flutter-floating-bottom-bar/references/replacing-bars.md).
