# Features of 3.x and 4.x, with code that compiles

Each sample is copied from a file that CI compiles. `index` is an `int` field in the page's `State`. `Feed` is the user's own page. `items` is a list of `BottomBarItem`s. Every section links a docs page with the details.

| The user asks for | Section |
|---|---|
| "iOS glass", "Material 3", "make it look finished" | [Presets](#presets) |
| A sliding pill, underline or dot | [Indicators](#indicators) |
| Colours, sizes, label behaviour | [Item theme](#item-theme) |
| Unread counts, dots | [Badges](#badges) |
| Frosted glass, solid fill | [Surfaces](#surfaces) |
| A middle "create" button, a FAB notch | [Centre action](#centre-action) |
| A search circle or an avatar beside the bar | [Groups](#groups) |
| A mini player above the bar | [Accessory](#accessory) |
| The bar shrinks on scroll, iOS 26 | [Minimize](#minimize) |
| The bar moves with the finger, Safari | [Follow the finger](#follow-the-finger) |
| A selection mode, tabs that turn into a composer | [Switcher](#switcher) |
| A menu or sheet that grows from the bar | [Panel](#panel) |
| A rail on tablets and desktop | [Rail](#rail) |
| Tap again to scroll to the top, drag, haptics | [Reselect and gestures](#reselect-and-gestures) |
| go_router | [go_router](#go_router) |
| A bar on the bottom edge, full width | [Docked](#docked) |
| Arabic, Hebrew | [Right to left](#right-to-left) |

## Presets

A finished bar in one line. Start here when the user has no design. Presets: `glass()`, `material3()`, `pill()`, `minimal()` (since 3.2.0); `material3Flexible()` (since 3.3.0 — 64 tall, labels move beside the icons from 600 wide) and `material3Toolbar()` (since 3.3.0 — floating capsule, icons only).

<!-- example/lib/docs/snippets.dart#preset -->
```dart
BottomBar(
  theme: BottomBarThemeData.glass(),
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
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
      BottomBarItem(icon: Icon(Icons.person), label: Text('Profile')),
    ],
  ),
)
```

- `accent:` recolours `glass()`, `pill()` and `minimal()`. `backgroundColor:` and `indicatorColor:` recolour `material3()` and `material3Flexible()`. `vibrant: Theme.of(context).colorScheme` recolours `material3Toolbar()`.
- Do not also pass `layout:` or `motion:` to the `BottomBar`. They replace the whole value of the preset. Use `copyWith` or `merge` on the preset.
- To change a preset's `surface`, pass `clearScrollEdgeSurface: true` to `copyWith` (3.3.0+) or set `scrollEdgeSurface` too. Otherwise the old look comes back at the end of the list. Pass `clearSurface: true` to `copyWith` (3.3.0+) to drop a preset's surface back to `barDecoration`.
- `maxWidth` is the width of the bar **and** its `leading` and `trailing` pieces. A piece takes the bar's height plus 8 from it. With a piece beside `material3Toolbar()`, add 72 to `maxWidth`.
- **`glass()` is 98% opaque**, so that labels stay readable over any content. If the user wants to see the page through the bar, use `BottomBarThemeData.glass().copyWith(surface: const BottomBarSurface.glass())`, which is 80% opaque.
- **`material3Toolbar()` with any count other than five items needs its own `maxWidth`.** The preset is up to 272 wide and does not shrink for fewer. Use 12 plus 52 for each item:

<!-- example/lib/docs/snippets.dart#toolbar-count -->
```dart
BottomBarThemeData.material3Toolbar().copyWith(
  layout: const BottomBarLayout.adaptive(
    maxWidth: 12 + 52 * 4, // four items
    offset: 16,
    borderRadius: BorderRadius.all(Radius.circular(100)),
  ),
)
```

App-wide: `ThemeData(extensions: [BottomBarThemeData.material3()])`. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/presets/).

## Indicators

Needs `selectedIndex`. Styles: `pill`, `tint`, `underline`, `dot`, `container` (Material 3), `builder`, `none`.

<!-- example/lib/docs/snippets.dart#indicators -->
```dart
BottomBarItems(
  selectedIndex: index,
  onSelected: (i) => setState(() => index = i),
  indicator: const BottomBarIndicator.pill(),
  children: const [
    BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
    BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
  ],
)
```

The foreground colour of a `pill`, `tint`, `container` or `underline` indicator wins over `BottomBarItemThemeData.selectedColor`. Set `foregroundColor:` on `pill`, `tint` or `container`, `color:` on `underline`, or `selectedColor:` on the `BottomBarItem` (`BottomBarItem.selectedColor` also wins for the label). [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/indicators/).

## Item theme

<!-- example/lib/docs/snippets.dart#item-theme -->
```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [
      BottomBarThemeData(
        items: BottomBarItemThemeData(
          selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700),
          pressedScale: 0.92,
          indicator: BottomBarIndicator.pill(),
        ),
      ),
    ],
  ),
  home: const HomePage(),
)
```

Fields: `color`, `selectedColor`, `labelBehavior`, `iconSize`, `selectedIconSize`, `labelStyle`, `selectedLabelStyle`, `padding`, `iconLabelGap`, `sideLabelBreakpoint`, `sideLabelPadding`, `inkBorderRadius`, `overlayColor`, `splashFactory`, `pressedScale`, `motion`, `indicator`, `indicatorMotion`, `badge`, `haptics`, `centerAction`.

`sideLabelBreakpoint` and `sideLabelPadding` (since 3.3.0) control side-by-side labels: `sideLabelBreakpoint` is the row width from which labels sit beside the icons (`0` means always), and `sideLabelPadding` overrides `padding` while they do. A custom `StatefulWidget` label loses its state when the row crosses the breakpoint. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/item-theme/).

## Badges

<!-- example/lib/docs/snippets.dart#badges -->
```dart
BottomBarItems(
  selectedIndex: index,
  onSelected: (i) => setState(() => index = i),
  children: [
    BottomBarItem(
      icon: const Icon(Icons.home_outlined),
      label: const Text('Home'),
      badge: BottomBarBadge.dot(show: hasUpdate),
    ),
    BottomBarItem(
      icon: const Icon(Icons.inbox_outlined),
      label: const Text('Inbox'),
      badge: BottomBarBadge.count(unread),
    ),
    BottomBarItem(
      icon: const Icon(Icons.person_outline),
      label: const Text('Profile'),
      badge: BottomBarBadge.label('New', show: isNew),
    ),
  ],
)
```

Hide a badge with `show: false` or a count of 0, not with `badge: null`, so that it can animate out. Screen readers read it. The Material `Badge` widget is not read. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/badges/).

## Surfaces

`BottomBarSurface.glass()` or `BottomBarSurface.solid(color: ...)`. A surface replaces the fill, border and shadows of `barDecoration`. A glass surface with a dark `tint` also needs a dark `fallbackColor`, or high contrast turns it light.

<!-- example/lib/docs/snippets.dart#glass -->
```dart
BottomBar(
  theme: const BottomBarThemeData(surface: BottomBarSurface.glass()),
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
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
    ],
  ),
)
```

Glass shows only when content is behind the bar. `BottomBarBodyPadding` stops the list above the bar. To scroll under it, pad the end of the list:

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

`scrollEdgeSurface` is the look when no content is under the bar. [Glass](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/glass-surface/), [scroll edge](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/scroll-edge-surface/).

## Centre action

<!-- example/lib/docs/snippets.dart#centre-action -->
```dart
BottomBar(
  body: const BottomBarBodyPadding(child: Feed()),
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    indicator: const BottomBarIndicator.pill(),
    centerAction: BottomBarCenterAction(
      icon: const Icon(Icons.add),
      semanticLabel: 'Create',
      style: BottomBarCenterActionStyle.notched,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (_) => const Center(child: Text('Create')),
      ),
    ),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
      BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
      BottomBarItem(icon: Icon(Icons.person), label: Text('Profile')),
    ],
  ),
)
```

Styles: `inline`, `raised`, `notched`. It is a button, not a tab, so `selectedIndex` does not count it. Use an even number of items to centre it. It needs a `semanticLabel` or a `tooltip`. Remove `Scaffold.floatingActionButton`. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/centre-action/).

## Groups

<!-- example/lib/docs/snippets.dart#groups -->
```dart
BottomBar(
  layout: const BottomBarLayout.adaptive(
    maxWidth: 420,
    borderRadius: BorderRadius.all(Radius.circular(999)),
  ),
  body: const BottomBarBodyPadding(child: Feed()),
  leading: IconButton(
    tooltip: 'Profile',
    icon: const CircleAvatar(radius: 16, child: Text('JD')),
    onPressed: () {},
  ),
  trailing: IconButton(
    tooltip: 'Search',
    icon: const Icon(Icons.search),
    onPressed: () {},
  ),
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
    ],
  ),
)
```

Each piece stands apart from the bar, 8 away, and is painted like it. The pieces take their width out of the layout's `maxWidth`, so raise it if the items get too narrow. A docked bar ignores them. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/groups/).

## Accessory

<!-- example/lib/docs/snippets.dart#accessory -->
```dart
BottomBar(
  accessory: const NowPlaying(),
  body: const BottomBarBodyPadding(child: Feed()),
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.library_music), label: Text('Music')),
    ],
  ),
)
```

It changes shape when the bar minimizes. Read the placement inside it:

<!-- example/lib/docs/snippets.dart#accessory-placement -->
```dart
class NowPlaying extends StatelessWidget {
  const NowPlaying({super.key});

  @override
  Widget build(BuildContext context) {
    return switch (BottomBarAccessoryPlacement.of(context)) {
      BottomBarAccessoryPlacement.expanded => const ListTile(
        leading: Icon(Icons.album),
        title: Text('Midnight Drive'),
        trailing: Icon(Icons.play_arrow),
      ),
      BottomBarAccessoryPlacement.inline => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Midnight Drive',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.play_arrow),
          ],
        ),
      ),
    };
  }
}
```

It moves beside the pill only when `minimizeBehavior` is on. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/accessory/).

## Minimize

<!-- example/lib/docs/snippets.dart#minimize -->
```dart
BottomBar(
  scrollBehavior: const BottomBarScrollBehavior(
    minimizeBehavior: BottomBarMinimizeBehavior.onScrollDown,
  ),
  body: const BottomBarBodyPadding(child: Feed()),
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
    ],
  ),
)
```

`child` must be a `BottomBarItems` with a `selectedIndex`, with **no `Padding` or other widget around it**. Otherwise set `compactChild`, or the bar hides. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/minimize-on-scroll/).

## Follow the finger

<!-- example/lib/docs/snippets.dart#follow -->
```dart
BottomBar(
  scrollBehavior: const BottomBarScrollBehavior(followScroll: true),
  body: const BottomBarBodyPadding(child: Feed()),
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
    ],
  ),
)
```

Only hiding follows the finger. Minimizing does not. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/follow-the-finger/).

## Switcher

<!-- example/lib/docs/snippets.dart#switcher -->
```dart
BottomBar(
  body: BottomBarBodyPadding(
    child: Center(
      child: TextButton(
        onPressed: () => setState(() => dock = Dock.selection),
        child: const Text('Select'),
      ),
    ),
  ),
  child: BottomBarSwitcher(
    child: switch (dock) {
      Dock.nav => BottomBarItems(
        key: const ValueKey('nav'),
        selectedIndex: index,
        onSelected: (i) => setState(() => index = i),
        children: const [
          BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
          BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
        ],
      ),
      Dock.selection => ListTile(
        key: const ValueKey('selection'),
        title: const Text('3 selected'),
        trailing: IconButton(
          tooltip: 'Clear selection',
          icon: const Icon(Icons.close),
          onPressed: () => setState(() => dock = Dock.nav),
        ),
      ),
    },
  ),
)
```

Give each child its own key. Keep text controllers in the page, because a child that leaves is disposed. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/morph-between-bars/).

## Panel

<!-- example/lib/docs/snippets.dart#panel -->
```dart
BottomBar(
  trailing: Builder(
    builder: (context) => IconButton(
      tooltip: 'More',
      icon: const Icon(Icons.more_horiz),
      onPressed: () => showBottomBarPanel<String>(
        context,
        semanticLabel: 'More',
        builder: (context) => ListTile(
          title: const Text('Share'),
          onTap: () => Navigator.pop(context, 'share'),
        ),
      ),
    ),
  ),
  body: const BottomBarBodyPadding(child: Feed()),
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
    ],
  ),
)
```

The panel grows from the part of the bar that holds the `context`, so wrap the button in a `Builder`. It returns the value passed to `Navigator.pop`. To open it from an item in the row, call it in `onSelected` with the page's own `context`, and return without `setState`. It then grows from the whole bar. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/expand-into-a-panel/).

## Rail

<!-- example/lib/docs/snippets.dart#adaptive-rail -->
```dart
class AdaptiveHome extends StatefulWidget {
  const AdaptiveHome({super.key});

  @override
  State<AdaptiveHome> createState() => _AdaptiveHomeState();
}

class _AdaptiveHomeState extends State<AdaptiveHome> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BottomBarAdaptive(
        theme: BottomBarThemeData.glass(),
        items: BottomBarItems(
          selectedIndex: index,
          onSelected: (i) => setState(() => index = i),
          children: const [
            BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
            BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
            BottomBarItem(icon: Icon(Icons.person), label: Text('Profile')),
          ],
        ),
        body: BottomBarBodyPadding(
          child: const [Feed(), Feed(), Feed()][index],
        ),
      ),
    );
  }
}
```

`BottomBarAdaptive` replaces `BottomBar`. It takes `items:`, not `child:`, and it has no `leading`, `trailing` or `compactChild`. The rail shows from 600 wide (`breakpoint:`). Wrap the body in `BottomBarBodyPadding` as usual. The centre action moves to the top of the rail. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/adaptive-rail/).

## Reselect and gestures

<!-- example/lib/docs/snippets.dart#gestures -->
```dart
BottomBarItems(
  selectedIndex: index,
  onSelected: (i) => setState(() => index = i),
  onReselected: (i) =>
      navigatorKeys[i].currentState?.popUntil((r) => r.isFirst),
  scrollToStartOnReselect: true,
  onLongPressed: (i) => debugPrint('Long-pressed tab $i'),
  dragToSelect: true,
  indicator: const BottomBarIndicator.pill(),
  children: const [
    BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
    BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
  ],
)
```

`onSelected` also runs on a reselect, after `onReselected`. `dragToSelect` needs an indicator. Haptics: `BottomBarItemThemeData(haptics: BottomBarHaptics.selectionClick)`. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/reselect-and-gestures/).

## go_router

<!-- example/lib/docs/snippets.dart#go-router -->
```dart
GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: BottomBar(
          body: shell,
          child: BottomBarItems(
            selectedIndex: shell.currentIndex,
            onSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            children: const [
              BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
              BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
            ],
          ),
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/home', builder: (_, _) => const Feed())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/search', builder: (_, _) => const Feed())],
        ),
      ],
    ),
  ],
)
```

Use `StatefulShellRoute.indexedStack`, not `ShellRoute`. The [docs page](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/go-router/) has the full recipe with Android back.

## Docked

<!-- example/lib/docs/snippets.dart#docked -->
```dart
BottomBar(
  layout: const BottomBarLayout.docked(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  ),
  body: const BottomBarBodyPadding(child: Feed()),
  child: BottomBarItems(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    indicator: const BottomBarIndicator.pill(),
    children: const [
      BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
      BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
    ],
  ),
)
```

No side margin and no `offset`. It covers the bottom inset. [Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/docked/).

## Right to left

Items, indicators, badges and groups mirror with no setup. If the bar is not centred, use the directional field:

<!-- example/lib/docs/snippets.dart#rtl -->
```dart
const BottomBarLayout(
  width: 320,
  directionalAlignment: AlignmentDirectional.bottomStart,
)
```

[Docs](https://codenameakshay.github.io/flutter-floating-bottom-bar/docs/rtl/).
