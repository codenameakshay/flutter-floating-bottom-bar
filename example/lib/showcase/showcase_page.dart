import 'package:flutter/foundation.dart' show kIsWeb;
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

/// A swipeable gallery of [showcaseBars], opened at [initial].
class ShowcasePage extends StatefulWidget {
  const ShowcasePage({this.initial = 'music', super.key});

  final String initial;

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  late int _index = showcaseBars
      .indexWhere((b) => b.name == widget.initial)
      .clamp(0, showcaseBars.length - 1);
  late final _pages = PageController(initialPage: _index);
  Brightness? _appBrightness;
  late Brightness _brightness;

  /// Where a running arrow animation will land, so a second tap counts on.
  int? _target;
  int _stepId = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = Theme.of(context).brightness;
    if (_appBrightness != app) {
      _appBrightness = app;
      _brightness = app;
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _step(int delta) async {
    final target = (_target ?? _index) + delta;
    if (target < 0 || target >= showcaseBars.length) return;
    final id = ++_stepId;
    setState(() => _target = target);
    await _pages.animateToPage(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
    if (mounted && _stepId == id) {
      setState(() => _target = null);
    }
  }

  void _pageChanged(int index) {
    setState(() => _index = index);
    if (kIsWeb && (ModalRoute.of(context)?.isCurrent ?? true)) {
      SystemNavigator.routeInformationUpdated(
        uri: Uri.parse('/showcase-${showcaseBars[index].name}'),
        replace: true,
      );
    }
  }

  ThemeData _themeOf(int index) => ThemeData(
    colorSchemeSeed: showcaseBars[index].seed,
    brightness: _brightness,
  );

  @override
  Widget build(BuildContext context) {
    final current = showcaseBars[_index];
    final active = _target ?? _index;
    final dark = _brightness == Brightness.dark;
    return Theme(
      data: _themeOf(_index),
      child: Scaffold(
        appBar: AppBar(
          title: Text(current.title),
          actions: [
            IconButton(
              tooltip: dark ? 'Light mode' : 'Dark mode',
              onPressed: () => setState(
                () => _brightness = dark ? Brightness.light : Brightness.dark,
              ),
              icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
            IconButton(
              tooltip: 'Show code',
              onPressed: () {
                final seed = current.seed;
                final override = _brightness == _appBrightness
                    ? null
                    : _brightness;
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => Theme(
                      data: ThemeData(
                        colorSchemeSeed: seed,
                        brightness: override ?? Theme.of(context).brightness,
                      ),
                      child: ShowcaseCodePage(name: current.name),
                    ),
                  ),
                );
              },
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
                  onPressed: active == 0 ? null : () => _step(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    '${_index + 1} of ${showcaseBars.length} · '
                    '${current.features}',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Next bar',
                  onPressed: active == showcaseBars.length - 1
                      ? null
                      : () => _step(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                onPageChanged: _pageChanged,
                itemCount: showcaseBars.length,
                itemBuilder: (_, i) => _KeepAlive(
                  child: Theme(data: _themeOf(i), child: showcaseBars[i].bar),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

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
    final code = showcaseSources[widget.name]!;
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
