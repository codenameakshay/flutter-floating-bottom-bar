import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'configurator/configurator_page.dart';
import 'demos/accessibility_demo.dart';
import 'demos/accessory_demo.dart';
import 'demos/adaptive_rail_demo.dart';
import 'demos/ai_prompt_dock_demo.dart';
import 'demos/badges_demo.dart';
import 'demos/basic_demo.dart';
import 'demos/basic_tab_bar_demo.dart';
import 'demos/center_action_demo.dart';
import 'demos/custom_transition_demo.dart';
import 'demos/docked_demo.dart';
import 'demos/glass_surface_demo.dart';
import 'demos/go_router_shell_demo.dart';
import 'demos/groups_demo.dart';
import 'demos/indicators_demo.dart';
import 'demos/issues_dock_demo.dart';
import 'demos/item_theme_demo.dart';
import 'demos/minimize_demo.dart';
import 'demos/nested_scroll_demo.dart';
import 'demos/panel_demo.dart';
import 'demos/presets_demo.dart';
import 'demos/switcher_demo.dart';
import 'demos/tabs_demo.dart';
import 'recipes/recipes_page.dart';
import 'showcase/showcase_page.dart';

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
  runApp(const ExampleApp());
}

/// Every demo, keyed by the slug used in its deep link (`/#/<slug>` on web).
final demos = <({String slug, String title, WidgetBuilder builder})>[
  (
    slug: 'indicators',
    title: 'Indicators',
    builder: (_) => const IndicatorsDemoPage(),
  ),
  (
    slug: 'item-theme',
    title: 'Item theme',
    builder: (_) => const ItemThemeDemoPage(),
  ),
  (
    slug: 'issues-dock',
    title: 'Issues dock',
    builder: (_) => const IssuesDockDemoPage(),
  ),
  (
    slug: 'ai-prompt-dock',
    title: 'AI prompt dock',
    builder: (_) => const AiPromptDockDemoPage(),
  ),
  (
    slug: 'basic-tab-bar',
    title: 'Basic TabBar',
    builder: (_) => const BasicTabBarDemoPage(),
  ),
  (
    slug: 'minimal-api',
    title: 'Minimal API',
    builder: (_) => const BasicDemoPage(),
  ),
  (
    slug: 'nested-scroll',
    title: 'Nested scroll',
    builder: (_) => const NestedScrollDemoPage(),
  ),
  (
    slug: 'badged-nav',
    title: 'Badged nav',
    builder: (_) => const BadgesDemoPage(),
  ),
  (
    slug: 'custom-transition',
    title: 'Custom transition',
    builder: (_) => const CustomTransitionDemoPage(),
  ),
  (
    slug: 'go-router-shell',
    title: 'go_router shell',
    builder: (_) => const GoRouterShellDemoPage(),
  ),
  (
    slug: 'center-action',
    title: 'Centre action',
    builder: (_) => const CenterActionDemoPage(),
  ),
  (
    slug: 'glass-surface',
    title: 'Glass surface',
    builder: (_) => const GlassSurfaceDemoPage(),
  ),
  (slug: 'groups', title: 'Groups', builder: (_) => const GroupsDemoPage()),
  (slug: 'docked', title: 'Docked', builder: (_) => const DockedDemoPage()),
  (slug: 'tabs', title: 'Tabs and pages', builder: (_) => const TabsDemoPage()),
  (slug: 'presets', title: 'Presets', builder: (_) => const PresetsDemoPage()),
  (
    slug: 'minimize',
    title: 'Minimize on scroll',
    builder: (_) => const MinimizeDemoPage(),
  ),
  (
    slug: 'adaptive-rail',
    title: 'Adaptive rail',
    builder: (_) => const AdaptiveRailDemoPage(),
  ),
  (
    slug: 'accessory',
    title: 'Accessory',
    builder: (_) => const AccessoryDemoPage(),
  ),
  (
    slug: 'switcher',
    title: 'Morph between bars',
    builder: (_) => const SwitcherDemoPage(),
  ),
  (
    slug: 'panel',
    title: 'Expand into a panel',
    builder: (_) => const PanelDemoPage(),
  ),
  (
    slug: 'accessibility',
    title: 'Accessibility',
    builder: (_) => const AccessibilityDemoPage(),
  ),
  (
    slug: 'showcase',
    title: 'Bar showcase',
    builder: (_) => const ShowcasePage(),
  ),
  ...showcaseBars.map(
    (b) => (
      slug: 'showcase-${b.name}',
      title: b.title,
      builder: (_) => ShowcasePage(initial: b.name),
    ),
  ),
  (slug: 'recipes', title: 'Recipes', builder: (_) => const RecipesPage()),
  ...recipes.map((r) => (slug: r.slug, title: r.title, builder: r.builder)),
  (
    slug: 'configurator',
    title: 'Configurator',
    builder: (_) => const ConfiguratorPage(),
  ),
];

final _currentRoute = ValueNotifier<String?>(null);

class _RouteTracker extends NavigatorObserver {
  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    _setRoute(topRoute.settings.name);
  }

  /// Routes are reported while the Navigator builds, so the notifier is set
  /// after the frame to avoid marking listeners dirty mid-build.
  void _setRoute(String? name) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _currentRoute.value = name;
    });
  }
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_floating_bottom_bar example',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF111111),
        scaffoldBackgroundColor: const Color(0xFFFAFAF8),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      navigatorObservers: [_RouteTracker()],
      routes: {
        '/': (_) => const _DemoPicker(),
        for (final demo in demos) '/${demo.slug}': demo.builder,
      },
      onGenerateRoute: configuratorRoute,
      onUnknownRoute: (_) => MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/'),
        builder: (_) => const _DemoPicker(),
      ),
      builder: (context, child) => _DeviceFrame(child: child!),
    );
  }
}

/// Shows the app inside a phone-sized frame when the window is wider than a
/// phone, so desktop visitors see the demos at the size they were designed for.
/// Routes in [_framelessRoutes] fill the window, so they can show their wide
/// layouts.
class _DeviceFrame extends StatelessWidget {
  const _DeviceFrame({required this.child});

  static const _phoneBreakpoint = 600.0;
  static const _framelessRoutes = {
    '/adaptive-rail',
    '/configurator',
    '/presets',
  };
  static const _frameSize = Size(430, 932);
  static const _radius = BorderRadius.all(Radius.circular(44));

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: _currentRoute,
      builder: (context, route, _) =>
          _framelessRoutes.contains(Uri.tryParse(route ?? '')?.path)
          ? child
          : LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.maxWidth < _phoneBreakpoint
                  ? child
                  : _framed(context, constraints.biggest),
            ),
    );
  }

  Widget _framed(BuildContext context, Size outerSize) {
    final media = MediaQuery.of(context);
    return ColoredBox(
      color: const Color(0xFFE9E9E4),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints.loose(_frameSize),
            child: DecoratedBox(
              key: const Key('device-frame'),
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: _radius,
                border: Border.all(color: const Color(0xFF111111), width: 6),
              ),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: _radius,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 48,
                      offset: Offset(0, 24),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: _radius,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final frameSize = constraints.biggest;
                      final hostInsets = media.viewInsets;
                      final viewInsets = _insetsWithinFrame(
                        hostInsets,
                        outerSize,
                        frameSize,
                      );
                      const viewPadding = EdgeInsets.symmetric(vertical: 12);
                      final padding = EdgeInsets.only(
                        top: (viewPadding.top - viewInsets.top).clamp(
                          0.0,
                          viewPadding.top,
                        ),
                        bottom: (viewPadding.bottom - viewInsets.bottom).clamp(
                          0.0,
                          viewPadding.bottom,
                        ),
                      );
                      return MediaQuery(
                        data: media.copyWith(
                          size: frameSize,
                          padding: padding,
                          viewPadding: viewPadding,
                          viewInsets: viewInsets,
                        ),
                        child: child,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  EdgeInsets _insetsWithinFrame(
    EdgeInsets hostInsets,
    Size outerSize,
    Size frameSize,
  ) {
    final horizontalGap = (outerSize.width - frameSize.width) / 2;
    final verticalGap = (outerSize.height - frameSize.height) / 2;
    return EdgeInsets.fromLTRB(
      (hostInsets.left - horizontalGap).clamp(0.0, frameSize.width),
      (hostInsets.top - verticalGap).clamp(0.0, frameSize.height),
      (hostInsets.right - horizontalGap).clamp(0.0, frameSize.width),
      (hostInsets.bottom - verticalGap).clamp(0.0, frameSize.height),
    );
  }
}

class _DemoPicker extends StatelessWidget {
  const _DemoPicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demos')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.tune_rounded),
            title: const Text('Build your bar'),
            subtitle: const Text('Tune the knobs, copy the code'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).pushNamed('/configurator'),
          ),
          const Divider(height: 1),
          for (final demo in demos)
            if (!demo.slug.startsWith('recipe-') &&
                !demo.slug.startsWith('showcase-'))
              ListTile(
                title: Text(demo.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pushNamed('/${demo.slug}'),
              ),
        ],
      ),
    );
  }
}
