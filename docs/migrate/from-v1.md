# Migrate from version 1.x

Version 2.0.0 replaced the flat parameters of `BottomBar` with layout, motion,
scroll and theme objects. The table lists each old name and its new place.

| v1.x | v2.x | Migration |
| --- | --- | --- |
| `body: (context, controller) => Widget` | `body: Widget` | Drop the builder. The bar listens to `ScrollNotification`s from descendant scrollables. |
| `barColor` | removed | Use `BottomBarThemeData.barDecoration` or `theme:`. |
| `width`, `offset`, `borderRadius`, `barAlignment`, `fit`, `clip`, `respectSafeArea` | `BottomBarLayout` | Move these into `layout: BottomBarLayout(...)`. `barAlignment` became `alignment`. |
| `duration`, `curve`, `start`, `end` | `BottomBarMotion` | `BottomBarMotion()` now defaults to Cupertino spring motion. `start`/`end` became `slideStart`/`slideEnd`. |
| `hideOnScroll`, `reverse`, `scrollOpposite`, `scrollDeltaThreshold` | `BottomBarScrollBehavior` | Move these into `scrollBehavior: BottomBarScrollBehavior(...)`. `scrollDeltaThreshold` became `deltaThreshold`. |
| `iconWidth`, `iconHeight`, `iconDecoration`, `barDecoration` | `BottomBarThemeData` | Move these to the theme or the `theme:` override. |
| `BottomBarScrollControllerProvider` | `BottomBarScope` | The old controller provider was replaced by `BottomBarScope`, which exposes `barHeight` and `isVisible`. |

No backward-compatibility shim ships with v2.

Version 3.0.0 moved the package to `material_ui`. See the
[3.0.0 notes](../../CHANGELOG.md#300). Version 4.0.0 changed a few names. See
[Upgrade from version 3.x](from-v3.md).

[All migration guides](README.md)
