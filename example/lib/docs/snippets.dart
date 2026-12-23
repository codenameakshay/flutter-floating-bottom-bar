// The code on the docs site. tool/docs.dart copies each `#region` into the
// page that names it, so edit the code here and not in docs/site/.
import 'package:flutter/services.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// #region first-bar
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
// #endregion

// #region adaptive-rail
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
// #endregion

// #region accessory-placement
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
// #endregion

// #region translate
class GermanBottomBarLocalizations extends BottomBarLocalizations {
  const GermanBottomBarLocalizations();

  @override
  String get scrollToTop => 'Nach oben scrollen';
  @override
  String get scrollToBottom => 'Nach unten scrollen';
  @override
  String badgeCount(int count) => '$count neu';
  @override
  String badgeCountOverflow(int max) => 'Mehr als $max neu';
  @override
  String get badgeDot => 'Neu';
}

BottomBarLocalizations bottomBarStrings(Locale locale) =>
    locale.languageCode == 'de'
    ? const GermanBottomBarLocalizations()
    : const BottomBarLocalizations();
// #endregion

// #region edge-to-edge
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Color(0x00000000),
      systemNavigationBarDividerColor: Color(0x00000000),
      systemNavigationBarContrastEnforced: false,
      statusBarColor: Color(0x00000000),
    ),
  );
  runApp(const MyApp());
}
// #endregion

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(home: HomePage());
}

/// Stands in for the reader's own page.
class Feed extends StatelessWidget {
  const Feed({super.key});

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: 50,
    itemBuilder: (_, i) => ListTile(title: Text('Item $i')),
  );
}

enum Dock { nav, selection }

/// Shows the snippet called [name].
class Snippet extends StatefulWidget {
  const Snippet(this.name, {super.key});

  final String name;

  @override
  State<Snippet> createState() => SnippetState();
}

class SnippetState extends State<Snippet> {
  int index = 0;
  int unread = 3;
  bool hasUpdate = true;
  bool isNew = true;
  Dock dock = Dock.nav;
  final controller = BottomBarController();
  final navigatorKeys = List.generate(3, (_) => GlobalKey<NavigatorState>());

  static const items = [
    BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
    BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
    BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
    BottomBarItem(icon: Icon(Icons.person), label: Text('Profile')),
  ];

  late final Map<String, Widget Function()> all = {
    'accessory': accessory,
    'badges': () => _host(badges()),
    'badge-semantics': () => _row(badgeSemantics()),
    'badge-theme': () => _themed(badgeTheme()),
    'bar-height': barHeight,
    'body-padding': bodyPadding,
    'centre-action': centreAction,
    'centre-action-theme': () => _themed(centreActionTheme()),
    'controller': controllerButton,
    'curved-motion': curvedMotion,
    'custom-child': customChild,
    'custom-transition': customTransition,
    'docked': docked,
    'follow': follow,
    'gestures': () => _host(gestures()),
    'glass': glass,
    'glass-options': () => _themed(glassOptions()),
    'groups': groups,
    'haptics': () => _themed(haptics()),
    'indicators': () => _host(indicators()),
    'indicator-builder': () => _host(indicatorBuilder()),
    'item-selected': () => _host(itemSelected()),
    'item-theme': itemTheme,
    'keep-visible': keepVisible,
    'minimize': minimize,
    'custom-motion': customMotion,
    'nested-scroll': nestedScroll,
    'panel': panel,
    'preset': preset,
    'preset-app': () => _app(presetApp()),
    'preset-copy': () => _themed(presetCopy()),
    'preset-merge': () => _themed(presetMerge()),
    'rtl': () => _laidOut(rtl()),
    'scroll-edge': () => _themed(scrollEdge()),
    'switcher': switcher,
    'tabs': tabs,
    'toolbar-count': () => _themed(toolbarCount()),
    'translate-app': translateApp,
  };

  Widget _bar({
    BottomBarThemeData? theme,
    BottomBarLayout? layout,
    Widget? child,
  }) => BottomBar(
    theme: theme,
    layout: layout,
    body: const BottomBarBodyPadding(child: Feed()),
    child:
        child ??
        BottomBarItems(
          selectedIndex: index,
          onSelected: (i) => setState(() => index = i),
          children: items,
        ),
  );
  Widget _host(Widget child) => _bar(child: child);
  Widget _themed(BottomBarThemeData theme) => _bar(theme: theme);
  Widget _laidOut(BottomBarLayout layout) => _bar(layout: layout);
  Widget _row(Widget badge) => _host(
    BottomBarItems(
      selectedIndex: 0,
      children: [BottomBarItem(icon: const Icon(Icons.inbox), badge: badge)],
    ),
  );
  Widget _app(ThemeData theme) => MaterialApp(
    theme: theme,
    home: Scaffold(body: _bar()),
  );

  @override
  Widget build(BuildContext context) => Scaffold(body: all[widget.name]!());

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget customChild() {
    // #region custom-child
    return BottomBar(
      layout: const BottomBarLayout.adaptive(
        maxWidth: 420,
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      body: const BottomBarBodyPadding(child: Feed()),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.home_rounded),
            Text('Floating bar'),
            Icon(Icons.search_rounded),
          ],
        ),
      ),
    );
    // #endregion
  }

  Widget keepVisible() {
    // #region keep-visible
    return BottomBar(
      scrollBehavior: const BottomBarScrollBehavior(hideOnScroll: false),
      body: const BottomBarBodyPadding(child: Feed()),
      child: BottomBarItems(
        selectedIndex: index,
        onSelected: (i) => setState(() => index = i),
        children: items,
      ),
    );
    // #endregion
  }

  Widget controllerButton() {
    // #region controller
    return BottomBar(
      controller: controller,
      body: BottomBarBodyPadding(
        child: Center(
          child: TextButton(
            onPressed: controller.toggle,
            child: const Text('Hide or show the bar'),
          ),
        ),
      ),
      child: BottomBarItems(
        selectedIndex: index,
        onSelected: (i) => setState(() => index = i),
        children: items,
      ),
    );
    // #endregion
  }

  // #region webview
  void onWebViewScroll(double oldPixels, double newPixels) {
    controller.reportScroll(delta: newPixels - oldPixels);
  }
  // #endregion

  Widget bodyPadding() {
    // #region body-padding
    return BottomBar(
      layout: const BottomBarLayout.adaptive(maxWidth: 440),
      body: BottomBarBodyPadding(
        child: CustomScrollView(
          slivers: [
            const SliverAppBar(title: Text('Inbox')),
            SliverList.builder(
              itemCount: 30,
              itemBuilder: (_, i) => ListTile(title: Text('Message $i')),
            ),
          ],
        ),
      ),
      child: const SizedBox(height: 56, child: Center(child: Text('Compose'))),
    );
    // #endregion
  }

  Widget barHeight() {
    // #region bar-height
    return BottomBar(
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
    );
    // #endregion
  }

  Widget preset() {
    // #region preset
    return BottomBar(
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
    );
    // #endregion
  }

  BottomBarThemeData presetCopy() {
    // #region preset-copy
    return BottomBarThemeData.pill(
      accent: Colors.teal,
    ).copyWith(motion: const BottomBarMotion.curved());
    // #endregion
  }

  BottomBarThemeData presetMerge() {
    // #region preset-merge
    return BottomBarThemeData.glass().merge(
      const BottomBarThemeData(
        items: BottomBarItemThemeData(haptics: BottomBarHaptics.none),
      ),
    );
    // #endregion
  }

  ThemeData presetApp() {
    // #region preset-app
    return ThemeData(extensions: [BottomBarThemeData.material3()]);
    // #endregion
  }

  BottomBarThemeData toolbarCount() {
    // #region toolbar-count
    return BottomBarThemeData.material3Toolbar().copyWith(
      layout: const BottomBarLayout.adaptive(
        maxWidth: 12 + 52 * 4, // four items
        offset: 16,
        borderRadius: BorderRadius.all(Radius.circular(100)),
      ),
    );
    // #endregion
  }

  Widget indicators() {
    // #region indicators
    return BottomBarItems(
      selectedIndex: index,
      onSelected: (i) => setState(() => index = i),
      indicator: const BottomBarIndicator.pill(),
      children: const [
        BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
        BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
      ],
    );
    // #endregion
  }

  Widget indicatorBuilder() {
    // #region indicator-builder
    return BottomBarItems(
      selectedIndex: index,
      onSelected: (i) => setState(() => index = i),
      indicator: BottomBarIndicator.builder(
        (context, rect, settled) => DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.primary),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      children: items,
    );
    // #endregion
  }

  Widget itemTheme() {
    // #region item-theme
    return MaterialApp(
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
    );
    // #endregion
  }

  Widget itemSelected() {
    // #region item-selected
    return BottomBarItems(
      children: [
        BottomBarItem(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: const Text('Home'),
          semanticLabel: 'Home tab',
          selected: index == 0,
          onTap: () => setState(() => index = 0),
        ),
        BottomBarItem(
          icon: const Icon(Icons.inbox_outlined),
          selectedIcon: const Icon(Icons.inbox_rounded),
          label: const Text('Inbox'),
          tooltip: 'Inbox tab',
          selected: index == 1,
          onTap: () => setState(() => index = 1),
        ),
      ],
    );
    // #endregion
  }

  Widget badges() {
    // #region badges
    return BottomBarItems(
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
    );
    // #endregion
  }

  BottomBarThemeData badgeTheme() {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // #region badge-theme
    return BottomBarThemeData(
      items: BottomBarItemThemeData(
        badge: BottomBarBadgeThemeData(
          backgroundColor: colorScheme.primary,
          textColor: colorScheme.onPrimary,
          textStyle: textTheme.labelSmall,
          dotSize: 8,
          height: 18,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          offset: const Offset(-2, 0),
          outlineColor: colorScheme.surface,
          outlineWidth: 2,
          motion: Motion.snappySpring(),
        ),
      ),
    );
    // #endregion
  }

  Widget badgeSemantics() {
    // #region badge-semantics
    return BottomBarBadge.count(
      unread,
      semanticLabel: '$unread unread messages',
    );
    // #endregion
  }

  Widget gestures() {
    // #region gestures
    return BottomBarItems(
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
    );
    // #endregion
  }

  BottomBarThemeData haptics() {
    // #region haptics
    return const BottomBarThemeData(
      items: BottomBarItemThemeData(haptics: BottomBarHaptics.selectionClick),
    );
    // #endregion
  }

  Widget tabs() {
    // #region tabs
    return BottomBar(
      scrollBehavior: const BottomBarScrollBehavior(
        // The default, BottomBarTabVisibility.show, shows the bar on every
        // tab change.
        visibilityOnTabChange: BottomBarTabVisibility.restore,
      ),
      body: IndexedStack(
        index: index,
        children: const [Feed(), Feed(), Feed()],
      ),
      child: BottomBarItems(
        selectedIndex: index,
        onSelected: (i) => setState(() => index = i),
        children: const [
          BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
          BottomBarItem(icon: Icon(Icons.star), label: Text('Starred')),
          BottomBarItem(icon: Icon(Icons.archive), label: Text('Archive')),
        ],
      ),
    );
    // #endregion
  }

  Widget centreAction() {
    // #region centre-action
    return BottomBar(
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
    );
    // #endregion
  }

  BottomBarThemeData centreActionTheme() {
    final colorScheme = Theme.of(context).colorScheme;
    // #region centre-action-theme
    return BottomBarThemeData(
      items: BottomBarItemThemeData(
        centerAction: BottomBarCenterActionThemeData(
          backgroundColor: colorScheme.tertiary,
          foregroundColor: colorScheme.onTertiary,
          elevation: 4,
          raise: 20,
          notchMargin: 8,
        ),
      ),
    );
    // #endregion
  }

  Widget glass() {
    // #region glass
    return BottomBar(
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
    );
    // #endregion
  }

  BottomBarThemeData glassOptions() {
    // #region glass-options
    return const BottomBarThemeData(
      surface: BottomBarSurface.glass(
        blur: 24,
        fillOpacity: 0.7,
        edgeHighlight: null,
      ),
    );
    // #endregion
  }

  BottomBarThemeData scrollEdge() {
    // #region scroll-edge
    return const BottomBarThemeData(
      surface: BottomBarSurface.glass(),
      scrollEdgeSurface: BottomBarSurface(fillOpacity: 0),
    );
    // #endregion
  }

  Widget groups() {
    // #region groups
    return BottomBar(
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
    );
    // #endregion
  }

  BottomBarLayout rtl() {
    // #region rtl
    return const BottomBarLayout(
      width: 320,
      directionalAlignment: AlignmentDirectional.bottomStart,
    );
    // #endregion
  }

  Widget docked() {
    // #region docked
    return BottomBar(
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
    );
    // #endregion
  }

  Widget minimize() {
    // #region minimize
    return BottomBar(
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
    );
    // #endregion
  }

  Widget follow() {
    // #region follow
    return BottomBar(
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
    );
    // #endregion
  }

  Widget accessory() {
    // #region accessory
    return BottomBar(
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
    );
    // #endregion
  }

  Widget switcher() {
    // #region switcher
    return BottomBar(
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
    );
    // #endregion
  }

  Widget panel() {
    // #region panel
    return BottomBar(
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
    );
    // #endregion
  }

  Widget nestedScroll() {
    // #region nested-scroll
    return BottomBar(
      controller: controller,
      scrollBehavior: BottomBarScrollBehavior(
        predicate: (notification) => notification.depth <= 1,
        showAtStart: true,
        showOnScrollEnd: true,
      ),
      body: NestedScrollView(
        headerSliverBuilder: (_, _) => const [
          SliverAppBar(
            pinned: true,
            expandedHeight: 180,
            flexibleSpace: FlexibleSpaceBar(title: Text('Nested scroll')),
          ),
        ],
        body: ListView.builder(
          itemCount: 100,
          itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
        ),
      ),
      child: SizedBox(
        height: 56,
        child: TextButton(
          onPressed: controller.scrollToStart,
          child: const Text('Back to top'),
        ),
      ),
    );
    // #endregion
  }

  Widget customTransition() {
    // #region custom-transition
    return BottomBar(
      motion: BottomBarMotion(
        transitionBuilder: (context, animation, child) {
          final value = animation.value.clamp(0.0, 1.0);
          return Opacity(
            opacity: value,
            child: Transform.scale(scale: 0.92 + 0.08 * value, child: child),
          );
        },
      ),
      body: const BottomBarBodyPadding(child: Feed()),
      child: const SizedBox(
        height: 56,
        child: Center(child: Text('Paint-only transition')),
      ),
    );
    // #endregion
  }

  Widget curvedMotion() {
    // #region curved-motion
    return const BottomBar(
      motion: BottomBarMotion.curved(
        duration: Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        transition: BottomBarTransition.fade,
      ),
      body: BottomBarBodyPadding(child: Feed()),
      child: SizedBox(height: 56, child: Center(child: Text('Fades'))),
    );
    // #endregion
  }

  Widget customMotion() {
    // #region custom-motion
    return const BottomBar(
      motion: BottomBarMotion.custom(Motion.snappySpring()),
      body: BottomBarBodyPadding(child: Feed()),
      child: SizedBox(height: 56, child: Center(child: Text('Springs'))),
    );
    // #endregion
  }

  Widget translateApp() {
    // #region translate-app
    return MaterialApp(
      localizationsDelegates: const [
        BottomBarLocalizationsDelegate(bottomBarStrings),
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: const [Locale('en'), Locale('de')],
      home: const HomePage(),
    );
    // #endregion
  }
}

GoRouter goRouter() {
  // #region go-router
  return GoRouter(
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
  );
  // #endregion
}

GoRouter goRouterRail() {
  // #region go-router-rail
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Scaffold(
          body: BottomBarAdaptive(
            theme: BottomBarThemeData.glass(),
            items: BottomBarItems(
              selectedIndex: shell.currentIndex,
              onSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              children: const [
                BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
                BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
              ],
            ),
            body: shell,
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
  );
  // #endregion
}
