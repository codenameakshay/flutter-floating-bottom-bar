import 'package:flutter/gestures.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar/src/internal/motion_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _duration = Duration(milliseconds: 400);
const _frame = Duration(milliseconds: 50);

// Not const, so that every rebuild makes a new, equal motion.
Motion _curve() => CurvedMotion(_duration, Curves.easeInOut);

/// Rebuilds the bar on every frame for a little longer than the motion takes.
/// A motion that starts again on each rebuild is still running after that.
Future<void> _rebuildThroughMotion(
  WidgetTester tester,
  VoidCallback rebuild,
) async {
  await tester.pump();
  expect(tester.hasRunningAnimations, isTrue);
  for (var elapsed = Duration.zero; elapsed <= _duration; elapsed += _frame) {
    rebuild();
    await tester.pump(_frame);
  }
  await tester.pump(_frame);
  expect(tester.hasRunningAnimations, isFalse);
}

void main() {
  late StateSetter setState;
  void rebuild() => setState(() {});

  Widget app(WidgetBuilder bar) => MaterialApp(
    theme: ThemeData(splashFactory: NoSplash.splashFactory),
    home: Scaffold(
      body: StatefulBuilder(
        builder: (context, set) {
          setState = set;
          return bar(context);
        },
      ),
    ),
  );

  BottomBarThemeData theme() => BottomBarThemeData(
    items: BottomBarItemThemeData(
      motion: _curve(),
      pressedScale: 0.9,
      badge: BottomBarBadgeThemeData(motion: _curve()),
    ),
  );

  testWidgets('a rebuild with an inline transitionBuilder does not restart a '
      'hiding bar', (tester) async {
    final controller = BottomBarController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          controller: controller,
          motion: BottomBarMotion.curved(
            duration: _duration,
            transitionBuilder: (_, animation, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
          body: const SizedBox.expand(),
          child: const SizedBox(height: 56),
        ),
      ),
    );
    await tester.pumpAndSettle();

    controller.hide();
    await _rebuildThroughMotion(tester, rebuild);
  });

  testWidgets('a rebuild does not restart an item that is being selected', (
    tester,
  ) async {
    var selected = false;
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          theme: theme(),
          body: const SizedBox.expand(),
          child: BottomBarItem(
            icon: const Icon(Icons.home),
            label: const Text('Home'),
            selected: selected,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    setState(() => selected = true);
    await _rebuildThroughMotion(tester, rebuild);
  });

  testWidgets('a rebuild does not restart a pressed item', (tester) async {
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          theme: theme(),
          body: const SizedBox.expand(),
          child: BottomBarItem(
            icon: const Icon(Icons.home),
            label: const Text('Home'),
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final press = await tester.press(find.byIcon(Icons.home));
    await tester.pump(kPressTimeout);
    await _rebuildThroughMotion(tester, rebuild);
    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a rebuild does not restart a pressed centre action', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          theme: theme(),
          body: const SizedBox.expand(),
          child: BottomBarCenterAction(
            icon: const Icon(Icons.add),
            semanticLabel: 'Add',
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final press = await tester.press(find.byIcon(Icons.add));
    await tester.pump(kPressTimeout);
    await _rebuildThroughMotion(tester, rebuild);
    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a rebuild does not restart a badge that rolls and grows', (
    tester,
  ) async {
    var count = 9;
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          theme: theme(),
          body: const SizedBox.expand(),
          child: BottomBarItem(
            icon: const Icon(Icons.inbox),
            label: const Text('Inbox'),
            badge: BottomBarBadge.count(count),
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    setState(() => count = 10);
    await _rebuildThroughMotion(tester, rebuild);
  });

  testWidgets('a spring that only starts to snap still replaces the old one', (
    tester,
  ) async {
    final controller = MotionController(
      motion: const CupertinoMotion.smooth(),
      vsync: tester,
    );
    addTearDown(controller.dispose);

    controller.moveTo(1);
    controller.motion = const CupertinoMotion.smooth(snapToEnd: true);
    controller.stop(canceled: true);

    expect((controller.motion as SpringMotion).snapToEnd, isTrue);
  });

  testWidgets('a rebuild does not restart a badge that appears', (
    tester,
  ) async {
    var count = 0;
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          theme: theme(),
          body: const SizedBox.expand(),
          child: BottomBarItem(
            icon: const Icon(Icons.inbox),
            label: const Text('Inbox'),
            badge: BottomBarBadge.count(count),
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    setState(() => count = 1);
    await _rebuildThroughMotion(tester, rebuild);
  });

  testWidgets('a rebuild does not restart a bar that minimizes', (
    tester,
  ) async {
    final controller = BottomBarController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          controller: controller,
          motion: BottomBarMotion.curved(
            duration: _duration,
            transitionBuilder: (_, _, child) => child,
          ),
          compactChild: const SizedBox.square(dimension: 48),
          body: const SizedBox.expand(),
          child: const SizedBox(height: 56),
        ),
      ),
    );
    await tester.pumpAndSettle();

    controller.minimize();
    await _rebuildThroughMotion(tester, rebuild);
  });

  testWidgets('a rebuild does not restart the scroll edge surface', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          motion: BottomBarMotion.curved(
            duration: _duration,
            transitionBuilder: (_, _, child) => child,
          ),
          scrollBehavior: const BottomBarScrollBehavior(hideOnScroll: false),
          theme: const BottomBarThemeData(
            surface: BottomBarSurface.solid(color: Colors.red),
            scrollEdgeSurface: BottomBarSurface.solid(color: Colors.blue),
          ),
          body: ListView(
            controller: scroll,
            children: const [SizedBox(height: 3000)],
          ),
          child: const SizedBox(height: 56),
        ),
      ),
    );
    await tester.pumpAndSettle();

    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump();
    await _rebuildThroughMotion(tester, rebuild);
  });

  testWidgets('a rebuild does not turn the status of a hide to forward', (
    tester,
  ) async {
    final controller = BottomBarController();
    addTearDown(controller.dispose);
    late Animation<double> visibility;
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          controller: controller,
          motion: BottomBarMotion(
            transitionBuilder: (_, animation, child) {
              visibility = animation;
              return child;
            },
          ),
          body: const SizedBox.expand(),
          child: const SizedBox(height: 56),
        ),
      ),
    );
    await tester.pumpAndSettle();

    controller.hide();
    await tester.pump();
    rebuild();
    await tester.pump(_frame);
    expect(visibility.status, AnimationStatus.reverse);
    await tester.pumpAndSettle();
    expect(visibility.status, AnimationStatus.dismissed);
  });

  testWidgets('a spring with no duration builds while nothing moves', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          theme: const BottomBarThemeData(
            items: BottomBarItemThemeData(
              motion: CupertinoMotion(duration: Duration.zero),
            ),
          ),
          body: const SizedBox.expand(),
          child: BottomBarItem(
            icon: const Icon(Icons.home),
            label: const Text('Home'),
            onTap: () {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('a controller at rest takes a motion that only compares equal', (
    tester,
  ) async {
    const motion = CupertinoMotion.smooth();
    final controller = MotionController(motion: motion, vsync: tester);
    addTearDown(controller.dispose);

    controller.motion = const _OwnMotion();

    expect(motion == const _OwnMotion(), isTrue);
    expect(controller.motion, isA<_OwnMotion>());
  });

  testWidgets('a zero-duration spring rebuilds in a non-const item theme', (
    tester,
  ) async {
    const zero = CupertinoMotion(duration: Duration.zero);
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          theme: BottomBarThemeData(
            items: BottomBarItemThemeData(motion: zero),
          ),
          body: const SizedBox.expand(),
          child: BottomBarItem(
            icon: const Icon(Icons.home),
            label: const Text('Home'),
            onTap: () {},
          ),
        ),
      ),
    );
    rebuild();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a zero-duration spring builds on an indicator while at rest', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          body: const SizedBox.expand(),
          child: BottomBarItems(
            selectedIndex: 0,
            onSelected: (_) {},
            indicatorMotion: const CupertinoMotion(duration: Duration.zero),
            children: const [
              BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
              BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
            ],
          ),
        ),
      ),
    );
    rebuild();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'an indicator at rest takes a motion subclass that compares equal',
    (tester) async {
      var index = 0;
      var calls = 0;
      Motion motion = const CupertinoMotion.smooth();

      await tester.pumpWidget(
        app(
          (_) => BottomBar(
            body: const SizedBox.expand(),
            child: BottomBarItems(
              selectedIndex: index,
              onSelected: (_) {},
              indicator: const BottomBarIndicator.pill(),
              indicatorMotion: motion,
              children: const [
                BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
                BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      setState(() => motion = _CountingMotion(() => calls++));
      await tester.pump();

      setState(() => index = 1);
      await tester.pumpAndSettle();

      expect(calls, greaterThan(0));
    },
  );

  testWidgets('a rebuild does not restart a moving indicator', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          body: const SizedBox.expand(),
          child: BottomBarItems(
            selectedIndex: index,
            onSelected: (_) {},
            indicator: const BottomBarIndicator.pill(),
            indicatorMotion: _curve(),
            children: const [
              BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
              BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    setState(() => index = 1);
    await _rebuildThroughMotion(tester, rebuild);
  });

  testWidgets('a zero-duration spring rebuilds on a switcher while at rest', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          body: const SizedBox.expand(),
          child: BottomBarSwitcher(
            motion: CupertinoMotion(duration: Duration.zero),
            child: const SizedBox(height: 56),
          ),
        ),
      ),
    );
    rebuild();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a switcher at rest takes a motion subclass that compares equal',
    (tester) async {
      var wide = false;
      var calls = 0;
      Motion motion = const CupertinoMotion.smooth();

      await tester.pumpWidget(
        app(
          (_) => BottomBar(
            body: const SizedBox.expand(),
            child: BottomBarSwitcher(
              motion: motion,
              child: wide
                  ? const SizedBox(key: ValueKey('b'), height: 80)
                  : const SizedBox(key: ValueKey('a'), height: 48),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      setState(() => motion = _CountingMotion(() => calls++));
      await tester.pump();

      setState(() => wide = true);
      await tester.pumpAndSettle();

      // Outgoing presence, incoming presence, and height morph.
      expect(calls, 3);
    },
  );

  testWidgets('a rebuild does not restart a switcher morph', (tester) async {
    var tall = false;
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          body: const SizedBox.expand(),
          child: BottomBarSwitcher(
            motion: _curve(),
            child: tall
                ? const SizedBox(key: ValueKey('b'), height: 80)
                : const SizedBox(key: ValueKey('a'), height: 48),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    setState(() => tall = true);
    await _rebuildThroughMotion(tester, rebuild);
  });

  testWidgets('a zero-duration custom spring rebuilds on a bar while at rest', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        (_) => BottomBar(
          motion: BottomBarMotion.custom(
            CupertinoMotion(duration: Duration.zero),
          ),
          body: const SizedBox.expand(),
          child: const SizedBox(height: 56),
        ),
      ),
    );
    rebuild();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a bar at rest takes a custom motion subclass that compares equal',
    (tester) async {
      final controller = BottomBarController();
      addTearDown(controller.dispose);
      var calls = 0;
      BottomBarMotion motion = const BottomBarMotion.custom(
        CupertinoMotion.smooth(),
      );

      await tester.pumpWidget(
        app(
          (_) => BottomBar(
            controller: controller,
            motion: motion,
            body: const SizedBox.expand(),
            child: const SizedBox(height: 56),
          ),
        ),
      );
      await tester.pumpAndSettle();

      setState(
        () => motion = BottomBarMotion.custom(_CountingMotion(() => calls++)),
      );
      await tester.pump();

      controller.hide();
      await tester.pumpAndSettle();

      expect(calls, 1);
    },
  );
}

/// An app's own motion that inherits the spring equality.
class _OwnMotion extends CupertinoMotion {
  const _OwnMotion() : super.smooth();
}

/// A motion subclass that inherits spring equality and counts simulations.
class _CountingMotion extends CupertinoMotion {
  const _CountingMotion(this.onSimulate) : super.smooth();

  final VoidCallback onSimulate;

  @override
  Simulation createSimulation({
    double start = 0,
    double end = 1,
    double velocity = 0,
  }) {
    onSimulate();
    return super.createSimulation(start: start, end: end, velocity: velocity);
  }
}
