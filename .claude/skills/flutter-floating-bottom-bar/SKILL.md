---
name: flutter-floating-bottom-bar
description: Integrate, replace, migrate to, or debug the `flutter_floating_bottom_bar` Flutter package (4.x) — a floating bar above scrollable content that hides, minimizes or follows the finger on scroll. Use this skill whenever the user mentions floating bottom bars, hide-on-scroll bars, an iOS 26 or liquid-glass tab bar, a Material 3 Expressive navigation bar or toolbar, a mini player above the tabs, a notched or centre button, tab badges, a navigation rail that turns into a bottom bar, or replacing `BottomNavigationBar` / `NavigationBar` / `BottomAppBar` or a nav-bar package (salomon, google_nav_bar, convex, persistent_bottom_nav_bar_v2, animated_bottom_navigation_bar). Also use it to upgrade from v1.x, v2.x or v3.x, and to fix glitches (jumpy springs, content behind the bar, wrong colours, NestedScrollView, custom transitions, notch, double-attached controllers). Trigger even when the user does not say "flutter_floating_bottom_bar" by name — phrases like "I want a floating tab bar", "make my bottom bar hide on scroll", "iOS-style bottom navigation", or pasting a `BottomNavigationBar` and asking to "make it nicer" all qualify.
---

# flutter_floating_bottom_bar integration & migration

`flutter_floating_bottom_bar` (4.0) is a Flutter package that floats any widget — `TabBar`, search bar, custom `Row`, `BottomBarItems` — above scrollable content and reacts to scroll notifications automatically. No `ScrollController` plumbing required.

You're being invoked because the user wants to **integrate it into their app**, **replace an existing bottom bar**, **migrate from an older version**, **dial in motion that feels great**, or **fix a glitch**. Your job is to do the work end-to-end: read what they have, plan the change, apply it, and verify it analyses cleanly. Don't ask the user to write the code themselves — that's what they invoked you for.

## Three rules that prevent most failures

1. **Import Material from `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.** Since 3.0.0 the package reads its theme from `material_ui`. In an app that still uses `flutter/material.dart`, `MaterialApp.theme` and its `ColorScheme` are silently ignored (the bar shows default colours, and `showBottomBarPanel` throws for missing `MaterialLocalizations`), while passing `BottomBarThemeData` to `flutter/material.dart`'s `ThemeData(extensions: ...)` or passing `flutter/material.dart`'s `ColorScheme` to `material3Toolbar(vibrant:)` fails to compile. To migrate an app from `package:flutter/material.dart`, run `flutter pub add material_ui`, migrate its Material imports (`dart fix --apply --code=migrate_design_widgets`), and wrap `MaterialApp.builder` in `MaterialUiCompatibilityBridge` if remaining files or third-party packages still import `package:flutter/material.dart`. When editing a single pasted snippet, tell the user their `MaterialApp` must also use `material_ui`.
2. **`BottomBar` goes in `Scaffold.body`, with the page inside its `body`.** It does not go in `bottomNavigationBar`.
3. **Wrap the page in `BottomBarBodyPadding`.** It keeps the last row above the bar. Do not guess a padding such as 96. For a glass bar, pad the end of the list with `barHeight` instead, so that content shows behind the glass (see [Surfaces](references/features.md#surfaces)).

Pick a good default, name it, and say what the alternative is. If the request has no signal at all (no theme, no old bar), use a preset: `material3()` for an Android-first app, `glass()` for an iOS look, `pill()` for a neutral floating bar.

## Workflow

Follow this sequence. Don't skip the discover step — applying a transformation without reading the user's existing code leads to broken imports, mismatched `_currentIndex` state, and Material 2/3 style drift.

### 1. Discover

Read what's actually in the user's project before touching anything.

- **`pubspec.yaml`** — confirm `flutter_floating_bottom_bar` is (or isn't) listed; note any existing version. Also check Dart/Flutter SDK constraints — the package needs Dart `>=3.12.0` and Flutter `>=3.44.0`.
- **The file containing the bar they want to replace** — this is the load-bearing input. Identify the source pattern:
  - `BottomNavigationBar` (Material 2)
  - `NavigationBar` (Material 3)
  - `BottomAppBar` (often with FAB notch via `Scaffold.floatingActionButton` + `notchedShape`)
  - Hand-rolled `Container` + `Row` of icons / `GestureDetector`s
  - Third-party packages — `salomon_bottom_bar`, `google_nav_bar`, `convex_bottom_bar`, `persistent_bottom_nav_bar_v2`, `animated_bottom_navigation_bar`, etc. Full guides: [https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/).
  - `flutter_floating_bottom_bar` v1.x (look for `body: (context, controller) => ...`, `barColor:`, flat `width`/`offset`/`borderRadius` params, `BottomBarScrollControllerProvider`, etc.)
- **The page that hosts the bar** — find the scrollable (`ListView`, `CustomScrollView`, `NestedScrollView`, `TabBarView`, `PageView`+inner scrollables). The new `BottomBar` will wrap this scrollable as its `body`.
- **Theme signals** — `MaterialApp.theme`, `useMaterial3`, custom `ThemeData`. These drive your preset + theme choice.
- **The Material import** — `flutter/material.dart` or `material_ui`. See rule 1.
- **The package version in `pubspec.lock`** — 4.0.0 renamed `BottomBarMotion.motor`, `BottomBarMotionMode.motor` and `motorMotion` to `custom` / `customMotion`, and removed `BottomBarItems.spacing`, `Motion.needsSettle`, `Motion.unboundedWillSettle` and `package:motor`. On 3.x, keep the `motor` names (and override `needsSettle` and `unboundedWillSettle` in a custom `Motion`), or upgrade with the [3.x guide](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/from-v3/). Some APIs need 3.1.0, 3.2.0 or 3.3.0. Eight APIs are `3.3.0`-only (not in `3.2.0`): `BottomBarThemeData.material3Flexible()`, `BottomBarThemeData.material3Toolbar()`, `BottomBarItemThemeData.sideLabelBreakpoint`, `BottomBarItemThemeData.sideLabelPadding`, `BottomBarItems.mainAxisAlignment`, `BottomBarThemeData.copyWith(clearSurface:, clearScrollEdgeSurface:)`, and `BottomBarMotion.copyWith(clearTransitionBuilder:)`. Check `pubspec.lock` and do not emit those in an app pinned to `3.2.0` unless upgrading (run `flutter pub add flutter_floating_bottom_bar:^4.0.0`).

If the user pasted a snippet rather than pointing at a file, work from the snippet — but mention what you'd want to see (their `pubspec.yaml`, the surrounding scaffold) if it would change the answer.

### 2. Plan

State the plan in one short paragraph before editing. The plan should name:
- **Which file(s)** you're touching.
- **Source pattern** (e.g. "`BottomNavigationBar` with 4 items").
- **The look you're picking and why** (e.g. "`BottomBarThemeData.material3()` because the app uses Material 3 and had a `NavigationBar`"). A preset sets the layout, surface, motion, indicator and item theme together.
- **Anything you're deliberately not doing** (e.g. "I'm not adding a controller because you're not currently calling `.show()`/`.hide()` programmatically — pass one in if you need imperative control").

Keep it short. Don't write a design document; the user wants the change applied.

### 3. Implement

Apply the transformation. Stick to these principles:

- **Match the user's existing style.** If their nav items use `Icons.home_outlined` for unselected and `Icons.home` for selected, mirror that into `BottomBarItem.icon` / `selectedIcon`.
- **Preserve their state management.** If they had `int _currentIndex` and `setState`, keep that. If they had Riverpod / Bloc / Provider, route the selection through the same channel — don't accidentally rewrite their state layer.
- **Use the helper widgets when it fits.** `BottomBarItems` with `selectedIndex` + `onSelected` owns the selection, so do not also set `selected:` and `onTap:` on each `BottomBarItem`. Don't reach for them when the user has a `TabBar`, search field, or anything more custom — pass the raw widget as `child` instead.
- **Wrap, don't move.** The new `BottomBar` wraps the user's scrollable as its `body`. Don't push the scrollable into a new file or restructure the widget tree more than necessary.
- **Add the import.** `import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';` at the top of the file. Run `flutter pub add flutter_floating_bottom_bar material_ui` if they are not dependencies yet.
- **For migrations**, follow the v1→v2 mapping in [references/migration-v1-to-v2.md](references/migration-v1-to-v2.md) precisely. Don't half-migrate (mixing v1 `barColor` with v2 `BottomBarThemeData`).

### 4. Verify

After editing, **run `flutter analyze`** in the user's project root. Report any errors and fix them. Common post-edit issues:
- Stale imports (`import 'package:salomon_bottom_bar/...'` left behind after replacement).
- Stale state fields (`_selectedIndex` referenced but no longer set).
- `undefined_method` or a type error between two `Theme` or `Scaffold` classes: one file still imports `flutter/material.dart`.
- The last row behind the bar (see [references/common-glitches.md](references/common-glitches.md), "content clipped behind the bar").

Then pump the page in a widget test, or run the app. A bar can analyze cleanly and still throw at layout. In a test:

- Import Material from `material_ui` there too, or `find.byType(MaterialApp)` finds nothing.
- Tap an item with `tester.tap(find.byType(BottomBarItem).at(1))`. `find.text('Home')` can match twice, because a pill, tint or underline indicator draws a second copy of the label.
- Read the state with `BottomBarScope.of(tester.element(find.byType(ListView))).visibility.value`. It is `shown`, `minimized` or `hidden`.
- Scroll with `tester.drag(find.byType(ListView), const Offset(0, -300))`, then `pumpAndSettle()`. That hides the bar, so drag back up before you tap an item.

Don't claim the work is done until `flutter analyze` exits cleanly. If the user's environment doesn't have Flutter on PATH or the project doesn't analyze for unrelated reasons, say so explicitly rather than silently skipping.

## Decision tree — which reference to consult

Reference files live alongside this `SKILL.md` under `references/`. Read them only when the scenario calls for them; otherwise the body above plus the API reference is enough.

| Scenario | Reference |
|---|---|
| Any feature: presets, indicators, badges, glass, side buttons, mini player, minimize, switcher, panel, rail, follow the finger, go_router | [references/features.md](references/features.md) |
| Need full API surface (every parameter on `BottomBar`, `BottomBarLayout`, `BottomBarMotion`, etc.) | [references/api-reference.md](references/api-reference.md) |
| Replacing any existing bar (Material `BottomNavigationBar`/`NavigationBar`/`BottomAppBar`, hand-rolled, third-party) | [references/replacing-bars.md](references/replacing-bars.md) |
| Migrating from v1.x | [references/migration-v1-to-v2.md](references/migration-v1-to-v2.md) |
| Upgrading from 3.x to 4.0 | [3.x upgrade guide](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/migrate/from-v3/) |
| Picking motion (Cupertino preset, curved, any `Motion`) and transition (slide/fade/scale/slideAndFade/custom) | [references/motion-recipes.md](references/motion-recipes.md) |
| Debugging glitches (NestedScrollView, content clipping, FAB notch, custom transition overshoot, controller errors) | [references/common-glitches.md](references/common-glitches.md) |

## Defaults this skill prefers

When the user hasn't expressed a preference, lean toward these defaults — they're chosen because they look good in the broadest range of apps and avoid the package's known footguns.

| Decision | Default | Why |
|---|---|---|
| Look | A preset: `material3()`, `material3Flexible()` (3.3.0+), `glass()`, `pill()` | One line sets layout, surface, motion, indicator and item theme so that they fit together. |
| Selection | `BottomBarItems(selectedIndex:, onSelected:)` | Draws the indicator and gives screen readers "Tab 2 of 4". |
| Body | `BottomBarBodyPadding(child: page)` | Reserves the measured height, the offset and the safe area. |
| Width without a preset | `BottomBarLayout.adaptive(maxWidth: 420)` | Fills a phone and stops on a tablet. The default `BottomBarLayout()` is 300 wide. |
| Motion without a preset | leave it out | The default is a snappy Cupertino spring that turns with the scroll. |
| Border radius without a preset | leave it out (28), or 999 for a pill | 28 fits Material 3. |
| `hideOnScroll` | `true` (the default) | The whole point of the package. Disable only when the user is using `BottomBar` purely as a floating container without scroll reactivity. |
| `respectSafeArea` | `true` (the default) | Avoids the iOS home indicator. Don't disable unless the user has their own `SafeArea` wrapping. |

When you choose a non-default value, **say why in your plan**. Example: "I set `borderRadius` to 999 because your existing tab pills use that radius."

## Output format

Lead with a one-line summary of what changed. Then either:

- **A diff/edit** if you're modifying their code in-place. Use the `Edit` tool, not full-file rewrites.
- **A complete file** if they pasted a self-contained snippet and asked for a return.

After the code, add a short **"Notes"** block calling out:
- Anything non-obvious you did (e.g. "I added `predicate:` to filter out the SliverAppBar's own scroll notifications").
- Suggested follow-ups they didn't ask for but should know about (e.g. "`BottomBarAdaptive` would show a rail on tablets from the same items").

Don't pad with explanations they didn't ask for. The user wants the change to land.

## Things that look like they're worth doing but aren't

- **Don't** wrap `BottomBar` in another `BottomBar`. Just use one.
- **Don't** pass a `ScrollController` to `BottomBar` itself. It doesn't accept one. The bar listens to `ScrollNotification` from any descendant scrollable.
- **Don't** keep v1 `barColor` alongside `theme:` / `BottomBarThemeData`. The v1 fields are gone, with no shim.
- **Don't** wrap `BottomBarItems` in a `Padding` when the bar minimizes. The bar then has no pill and hides. Presets already pad their items.
- **Don't** add or import `package:motor` for bar motions. On 3.x this package re-exports them, and since 4.0.0 they are this package's own so a `Motion` from `motor` does not fit.
- **Don't** give a `BottomBar` with a `Positioned` body unbounded height. It needs a bounded host, such as `Scaffold.body`.
- **Don't** call `setState` inside `onVisibilityChanged` to drive the bar's visibility — that creates a feedback loop. Use a `BottomBarController` if you need imperative control.
- **Don't** reach for `BottomBarMotion.custom(...)` (`BottomBarMotion.motor(...)` on 3.x) unless the user explicitly wants a motion the built-in Cupertino presets or curved mode don't cover. Cupertino + curved cover ~95% of cases.
- **Don't** invent parameters that don't exist. The API reference is the source of truth — if a field isn't there, it isn't a thing.

## Quick reference: the smallest useful integration

This compiles as it is. Add these imports:

```dart
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';
```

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

For a finished look, add `theme: BottomBarThemeData.glass()` (or another preset) and remove `layout:` and `indicator:`, because the preset sets both. Most replacements end up as a variation of this.
