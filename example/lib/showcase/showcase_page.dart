import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'banking.dart';
import 'chat.dart';
import 'fitness.dart';
import 'maps.dart';
import 'music.dart';
import 'reading.dart';
import 'sample_pages.dart';
import 'shop.dart';
import 'showcase_sources.dart';
import 'social.dart';
import 'travel.dart';
import 'video.dart';

/// Every showcase bar. [name] is its file in this folder, its key in
/// [showcaseSources] and its playground slug (`/#/showcase-<name>` on web).
final showcaseBars =
    <({String name, String title, String features, Color seed, Widget bar})>[
      (
        name: 'music',
        title: 'Music',
        features: 'Glass, accessory, minimize',
        seed: const Color(0xFFD81B60),
        bar: const MusicBar(body: MusicPage()),
      ),
      (
        name: 'chat',
        title: 'Chat',
        features: 'Switcher, group, count badge',
        seed: const Color(0xFF00796B),
        bar: const ChatBar(body: ChatPage()),
      ),
      (
        name: 'shop',
        title: 'Shop',
        features: 'Any widget, live badge, panel',
        seed: const Color(0xFFBF5B00),
        bar: const ShopBar(body: ShopPage()),
      ),
      (
        name: 'maps',
        title: 'Maps',
        features: 'Search bar, panel',
        seed: const Color(0xFF1A66D9),
        bar: const MapsBar(body: MapsPage()),
      ),
      (
        name: 'social',
        title: 'Social',
        features: 'Docked, centre action, dot badge',
        seed: const Color(0xFF8E24AA),
        bar: const SocialBar(body: SocialPage()),
      ),
      (
        name: 'video',
        title: 'Video',
        features: 'Dark glass, any widget',
        seed: const Color(0xFFC62828),
        bar: const VideoBar(body: VideoPage()),
      ),
      (
        name: 'banking',
        title: 'Banking',
        features: 'Docked, notched action, panel',
        seed: const Color(0xFF283593),
        bar: const BankingBar(body: BankingPage()),
      ),
      (
        name: 'fitness',
        title: 'Fitness',
        features: 'Raised action, drag to select',
        seed: const Color(0xFF558B2F),
        bar: const FitnessBar(body: FitnessPage()),
      ),
      (
        name: 'reading',
        title: 'Reading',
        features: 'Follows the finger',
        seed: const Color(0xFF795548),
        bar: const ReadingBar(body: ReadingPage()),
      ),
      (
        name: 'travel',
        title: 'Travel',
        features: 'Two groups, drag to select',
        seed: const Color(0xFF0B7285),
        bar: const TravelBar(body: TravelPage()),
      ),
    ];

int _indexFor(String name) {
  final index = showcaseBars.indexWhere((b) => b.name == name);
  return index < 0 ? 0 : index;
}

/// A swipeable gallery of [showcaseBars], opened at [initial].
class ShowcasePage extends StatefulWidget {
  const ShowcasePage({this.initial = 'music', super.key});

  final String initial;

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  final _navigator = GlobalKey<NavigatorState>();
  late final _observer = _InnerRouteObserver(_syncInnerRoute);
  late int _index = _indexFor(widget.initial);
  late int _target = _index;
  late final _pages = PageController(initialPage: _index);
  Brightness? _brightnessOverride;
  Brightness? _parentBrightness;
  bool _hasInnerRoute = false;
  bool _animatingToTarget = false;
  int _animationToken = 0;

  Brightness get _brightness =>
      _brightnessOverride ?? _parentBrightness ?? Brightness.light;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final parent = Theme.of(context).brightness;
    if (_parentBrightness != null && _parentBrightness != parent) {
      _brightnessOverride = null;
    }
    _parentBrightness = parent;
  }

  @override
  void didUpdateWidget(ShowcasePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != oldWidget.initial) {
      final next = _indexFor(widget.initial);
      _animationToken++;
      _animatingToTarget = false;
      _index = next;
      _target = next;
      if (_pages.hasClients) {
        _pages.jumpToPage(next);
      }
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _syncInnerRoute() {
    final hasInner = _observer.hasInner;
    if (hasInner == _hasInnerRoute) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _hasInnerRoute != _observer.hasInner) {
          setState(() => _hasInnerRoute = _observer.hasInner);
        }
      });
    } else if (mounted) {
      setState(() => _hasInnerRoute = hasInner);
    }
  }

  void _toggleDark() {
    final dark = _brightness == Brightness.dark;
    final next = dark ? Brightness.light : Brightness.dark;
    setState(
      () => _brightnessOverride = next == _parentBrightness ? null : next,
    );
  }

  void _step(int delta) {
    final next = (_target + delta).clamp(0, showcaseBars.length - 1);
    if (next == _target) return;
    final token = ++_animationToken;
    setState(() {
      _target = next;
      _animatingToTarget = true;
    });
    _pages
        .animateToPage(
          next,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
          if (mounted && _animationToken == token) {
            _animatingToTarget = false;
          }
        });
  }

  void _onUserScrollStart() {
    _animationToken++;
    _animatingToTarget = false;
    if (_target != _index) {
      setState(() => _target = _index);
    }
  }

  void _onPageChanged(int i) {
    if (_index != i || (!_animatingToTarget && _target != i)) {
      setState(() {
        _index = i;
        if (!_animatingToTarget) _target = i;
      });
    }
    if (kIsWeb) {
      SystemNavigator.routeInformationUpdated(
        uri: Uri.parse('/showcase-${showcaseBars[i].name}'),
        replace: true,
      );
    }
  }

  void _popOuter() => Navigator.of(context).maybePop();

  ThemeData _themeOf(int index) => ThemeData(
    colorSchemeSeed: showcaseBars[index].seed,
    brightness: _brightness,
  );

  @override
  Widget build(BuildContext context) {
    final brightness = _brightnessOverride ?? Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final canPopOuter =
        ModalRoute.of(context)?.impliesAppBarDismissal ??
        Navigator.maybeOf(context)?.canPop() ??
        false;
    return Theme(
      data: _themeOf(_index),
      child: ScaffoldMessenger(
        child: _ShowcaseScope(
          index: _index,
          target: _target,
          dark: dark,
          pages: _pages,
          canPopOuter: canPopOuter,
          onPopOuter: _popOuter,
          onToggleDark: _toggleDark,
          onStep: _step,
          onPageChanged: _onPageChanged,
          onUserScrollStart: _onUserScrollStart,
          themeOf: _themeOf,
          child: PopScope(
            canPop: !_hasInnerRoute,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _navigator.currentState?.maybePop();
            },
            child: Navigator(
              key: _navigator,
              observers: [_observer],
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const _ShowcaseScaffold(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InnerRouteObserver extends NavigatorObserver {
  _InnerRouteObserver(this.onChanged);

  final VoidCallback onChanged;
  int _depth = 0;

  bool get hasInner => _depth > 1;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _depth++;
    onChanged();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_depth > 0) _depth--;
    onChanged();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_depth > 0) _depth--;
    onChanged();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute == null && newRoute != null) _depth++;
    if (oldRoute != null && newRoute == null && _depth > 0) _depth--;
    onChanged();
  }
}

class _ShowcaseScope extends InheritedWidget {
  const _ShowcaseScope({
    required this.index,
    required this.target,
    required this.dark,
    required this.pages,
    required this.canPopOuter,
    required this.onPopOuter,
    required this.onToggleDark,
    required this.onStep,
    required this.onPageChanged,
    required this.onUserScrollStart,
    required this.themeOf,
    required super.child,
  });

  final int index;
  final int target;
  final bool dark;
  final PageController pages;
  final bool canPopOuter;
  final VoidCallback onPopOuter;
  final VoidCallback onToggleDark;
  final ValueChanged<int> onStep;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onUserScrollStart;
  final ThemeData Function(int index) themeOf;

  static _ShowcaseScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShowcaseScope>()!;

  @override
  bool updateShouldNotify(_ShowcaseScope oldWidget) =>
      index != oldWidget.index ||
      target != oldWidget.target ||
      dark != oldWidget.dark ||
      pages != oldWidget.pages ||
      canPopOuter != oldWidget.canPopOuter;
}

class _ShowcaseScaffold extends StatelessWidget {
  const _ShowcaseScaffold();

  @override
  Widget build(BuildContext context) {
    final scope = _ShowcaseScope.of(context);
    final current = showcaseBars[scope.index];
    return Scaffold(
      appBar: AppBar(
        leading: scope.canPopOuter
            ? BackButton(onPressed: scope.onPopOuter)
            : null,
        title: Text(current.title),
        actions: [
          IconButton(
            tooltip: scope.dark ? 'Light mode' : 'Dark mode',
            onPressed: scope.onToggleDark,
            icon: Icon(
              scope.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Show code',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ShowcaseCodePage(name: current.name),
              ),
            ),
            icon: const Icon(Icons.code),
          ),
        ],
      ),
      body: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous bar',
                onPressed: scope.target == 0 ? null : () => scope.onStep(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  '${scope.index + 1} of ${showcaseBars.length} · '
                  '${current.features}',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                tooltip: 'Next bar',
                onPressed: scope.target == showcaseBars.length - 1
                    ? null
                    : () => scope.onStep(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            child: NotificationListener<ScrollStartNotification>(
              onNotification: (notification) {
                if (notification.depth == 0 &&
                    notification.dragDetails != null) {
                  scope.onUserScrollStart();
                }
                return false;
              },
              child: PageView.builder(
                controller: scope.pages,
                onPageChanged: scope.onPageChanged,
                itemCount: showcaseBars.length,
                itemBuilder: (_, i) {
                  final bar = showcaseBars[i];
                  return _KeepAlive(
                    key: ValueKey(bar.name),
                    child: Theme(data: scope.themeOf(i), child: bar.bar),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child, super.key});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// The exact source of one showcase bar.
class ShowcaseCodePage extends StatefulWidget {
  const ShowcaseCodePage({required this.name, super.key});

  final String name;

  @override
  State<ShowcaseCodePage> createState() => _ShowcaseCodePageState();
}

class _ShowcaseCodePageState extends State<ShowcaseCodePage> {
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = showcaseSources[widget.name] ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.name}.dart'),
        actions: [
          IconButton(
            tooltip: 'Copy code',
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: code));
              if (!context.mounted) return;
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(const SnackBar(content: Text('Code copied')));
            },
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: Scrollbar(
            controller: _horizontal,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              child: SelectableText(
                code,
                style: const TextStyle(
                  fontFamily: 'Menlo',
                  fontFamilyFallback: ['Courier', 'monospace'],
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
