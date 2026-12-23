import 'package:flutter/gestures.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar/src/internal/update_motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart' show SingleMotionController;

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
    final controller = SingleMotionController(
      motion: const CupertinoMotion.smooth(),
      vsync: tester,
    );
    addTearDown(controller.dispose);

    controller.animateTo(1);
    controller.updateMotion(const CupertinoMotion.smooth(snapToEnd: true));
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
    final controller = SingleMotionController(motion: motion, vsync: tester);
    addTearDown(controller.dispose);

    controller.updateMotion(const _OwnMotion());

    expect(motion == const _OwnMotion(), isTrue);
    expect(controller.motion, isA<_OwnMotion>());
  });
}

/// An app's own motion that inherits the spring equality.
class _OwnMotion extends CupertinoMotion {
  const _OwnMotion() : super.smooth();
}
