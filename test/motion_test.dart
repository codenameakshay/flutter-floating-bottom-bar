import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar/src/internal/motion_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A user's own motion: only [createSimulation] is required.
class _Constant extends Motion {
  const _Constant();

  @override
  Simulation createSimulation({
    double start = 0,
    double end = 1,
    double velocity = 0,
  }) => const LinearMotion(
    Duration(milliseconds: 100),
  ).createSimulation(start: start, end: end);
}

void main() {
  test('a curve reports its real speed', () {
    final simulation = const LinearMotion(
      Duration(milliseconds: 500),
    ).createSimulation(start: 0, end: 10);
    expect(simulation.dx(0.25), moreOrLessEquals(20, epsilon: 1e-6));
  });

  test('a curve with no duration is at its end from the start', () {
    final simulation = const CurvedMotion(Duration.zero).createSimulation();
    expect(simulation.x(0), 1);
  });

  test('Motion.none stays where it is', () {
    final simulation = const Motion.none().createSimulation(start: 3, end: 8);
    expect(simulation.x(0), 3);
    expect(simulation.x(1), 3);
    expect(simulation.isDone(0.1), isTrue);
  });

  test('springs that end differently are not equal', () {
    const loose = CupertinoMotion.snappy();
    const exact = CupertinoMotion.snappy(snapToEnd: true);
    expect(loose, isNot(exact));
    expect(loose, const CupertinoMotion.snappy());
    expect(loose.copyWith(snapToEnd: true), exact);
    expect(loose.copyWith(bounce: 0).duration, loose.duration);
  });

  testWidgets('a spring overshoots, reports its status and can turn around', (
    tester,
  ) async {
    final controller = MotionController(
      motion: const CupertinoMotion.bouncy(snapToEnd: true),
      vsync: tester,
    );
    addTearDown(controller.dispose);
    final statuses = <AnimationStatus>[];
    controller.addStatusListener(statuses.add);
    var highest = 0.0;
    controller.addListener(() {
      if (controller.value > highest) highest = controller.value;
    });

    controller.moveTo(1);
    await tester.pumpAndSettle(const Duration(milliseconds: 10));
    expect(highest, greaterThan(1));
    expect(controller.value, 1);

    controller.moveTo(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final speed = controller.velocity;
    expect(speed, isNegative);
    controller.moveTo(1);
    expect(controller.velocity, moreOrLessEquals(speed, epsilon: 1e-6));
    controller.moveTo(0);
    await tester.pumpAndSettle();

    expect(statuses, [
      AnimationStatus.forward,
      AnimationStatus.completed,
      AnimationStatus.reverse,
      AnimationStatus.forward,
      AnimationStatus.reverse,
      AnimationStatus.dismissed,
    ]);
  });

  testWidgets('a value set at either end reports that end', (tester) async {
    final controller = MotionController(
      motion: const CupertinoMotion.snappy(),
      vsync: tester,
      value: 1,
    );
    addTearDown(controller.dispose);
    expect(controller.status, AnimationStatus.completed);
    controller.value = 0;
    expect(controller.status, AnimationStatus.dismissed);
    controller.value = 1;
    expect(controller.status, AnimationStatus.completed);
  });

  testWidgets('a new motion mid-flight keeps the target and the speed', (
    tester,
  ) async {
    final controller = MotionController(
      motion: const CupertinoMotion.smooth(),
      vsync: tester,
    );
    addTearDown(controller.dispose);
    controller.moveTo(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final value = controller.value;
    final speed = controller.velocity;
    controller.motion = const CupertinoMotion.smooth(
      duration: Duration(milliseconds: 900),
      snapToEnd: true,
    );
    expect(controller.value, moreOrLessEquals(value, epsilon: 1e-9));
    expect(controller.velocity, moreOrLessEquals(speed, epsilon: 1e-6));
    await tester.pumpAndSettle();
    expect(controller.value, 1);
  });

  testWidgets('a bar moves on a motion of your own', (tester) async {
    final controller = BottomBarController();
    await tester.pumpWidget(
      MaterialApp(
        home: BottomBar(
          controller: controller,
          motion: const BottomBarMotion.motor(_Constant()),
          body: const SizedBox.expand(),
          child: const SizedBox(height: 40, key: Key('bar')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final shown = tester.getTopLeft(find.byKey(const Key('bar'))).dy;
    controller.hide();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final half = tester.getTopLeft(find.byKey(const Key('bar'))).dy;
    await tester.pumpAndSettle();
    final hidden = tester.getTopLeft(find.byKey(const Key('bar'))).dy;
    expect(half - shown, moreOrLessEquals((hidden - shown) / 2, epsilon: 0.5));
  });
}
