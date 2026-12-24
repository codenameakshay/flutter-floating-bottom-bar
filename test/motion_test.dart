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
  test('all exported motion factories and const constructors compile', () {
    const spring = SpringDescription(mass: 1, stiffness: 400, damping: 20);
    const motions = <Motion>[
      Motion.curved(Duration(milliseconds: 200)),
      Motion.curved(Duration(milliseconds: 200), Curves.easeOut),
      Motion.linear(Duration(milliseconds: 200)),
      Motion.none(),
      Motion.none(Duration(milliseconds: 50)),
      Motion.customSpring(spring),
      Motion.cupertino(),
      Motion.cupertino(
        duration: Duration(milliseconds: 400),
        bounce: 0.2,
        snapToEnd: true,
      ),
      Motion.bouncySpring(snapToEnd: true),
      Motion.snappySpring(extraBounce: 0.05, snapToEnd: true),
      Motion.smoothSpring(duration: Duration(milliseconds: 300)),
      Motion.interactiveSpring(),
      CurvedMotion(Duration(milliseconds: 200)),
      LinearMotion(Duration(milliseconds: 200)),
      SpringMotion(spring, snapToEnd: true),
      CupertinoMotion(),
      CupertinoMotion.bouncy(),
      CupertinoMotion.snappy(),
      CupertinoMotion.smooth(),
      CupertinoMotion.interactive(),
      MaterialSpringMotion.standardSpatialFast(),
      MaterialSpringMotion.standardSpatialDefault(),
      MaterialSpringMotion.standardSpatialSlow(),
      MaterialSpringMotion.standardEffectsFast(),
      MaterialSpringMotion.standardEffectsDefault(),
      MaterialSpringMotion.standardEffectsSlow(),
      MaterialSpringMotion.expressiveSpatialFast(),
      MaterialSpringMotion.expressiveSpatialDefault(),
      MaterialSpringMotion.expressiveSpatialSlow(),
      MaterialSpringMotion.expressiveEffectsFast(),
      MaterialSpringMotion.expressiveEffectsDefault(),
      MaterialSpringMotion.expressiveEffectsSlow(),
    ];
    expect(motions, hasLength(32));
  });

  test('a curve reports its real speed', () {
    final simulation = const LinearMotion(
      Duration(milliseconds: 500),
    ).createSimulation(start: 0, end: 10);
    expect(simulation.dx(0.25), moreOrLessEquals(20, epsilon: 1e-6));
  });

  test('a curve with no duration is at its end from the start', () {
    final simulation = const CurvedMotion(Duration.zero).createSimulation();
    expect(simulation.x(0), 1);
    expect(simulation.dx(0), 0);

    final negative = const CurvedMotion(
      Duration(milliseconds: -50),
    ).createSimulation(start: 2, end: 5);
    expect(negative.x(-0.02), 5);
    expect(negative.dx(0), 0);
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

  test('an identical zero-duration spring equals itself', () {
    const zero = CupertinoMotion(duration: Duration.zero);
    expect(zero == zero, isTrue);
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
    final statuses = <AnimationStatus>[];
    controller.addStatusListener(statuses.add);
    expect(controller.status, AnimationStatus.completed);
    controller.value = 1;
    expect(statuses, isEmpty);
    controller.value = 0;
    expect(controller.status, AnimationStatus.dismissed);
    controller.value = 1;
    expect(controller.status, AnimationStatus.completed);
    expect(statuses, [AnimationStatus.dismissed, AnimationStatus.completed]);
  });

  testWidgets('setting an equal motion mid-flight does not restart', (
    tester,
  ) async {
    final controller = MotionController(
      motion: const LinearMotion(Duration(milliseconds: 400)),
      vsync: tester,
    );
    addTearDown(controller.dispose);
    controller.moveTo(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.value, moreOrLessEquals(0.5, epsilon: 1e-6));

    controller.motion = const LinearMotion(Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.value, moreOrLessEquals(1.0, epsilon: 1e-6));
    await tester.pumpAndSettle();
  });

  testWidgets('moves across pixel and scale ranges through zero', (
    tester,
  ) async {
    final controller = MotionController(
      motion: const LinearMotion(Duration(milliseconds: 200)),
      vsync: tester,
      value: 28,
    );
    addTearDown(controller.dispose);

    controller.moveTo(16);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.value, moreOrLessEquals(22, epsilon: 1e-6));
    await tester.pumpAndSettle();
    expect(controller.value, 16);

    controller.moveTo(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.value, moreOrLessEquals(8, epsilon: 1e-6));
    await tester.pumpAndSettle();
    expect(controller.value, 0);

    controller.moveTo(0.92);
    await tester.pumpAndSettle();
    expect(controller.value, moreOrLessEquals(0.92, epsilon: 1e-6));
  });

  testWidgets(
    'transitionBuilder and ReverseAnimation notify on reduced-motion hide',
    (tester) async {
      final controller = BottomBarController();
      addTearDown(controller.dispose);
      Animation<double>? animation;
      ReverseAnimation? reversed;
      final statuses = <AnimationStatus>[];
      final reverseStatuses = <AnimationStatus>[];

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: BottomBar(
            controller: controller,
            motion: BottomBarMotion(
              transitionBuilder: (context, anim, child) {
                if (animation == null) {
                  animation = anim..addStatusListener(statuses.add);
                  reversed = ReverseAnimation(anim)
                    ..addStatusListener(reverseStatuses.add);
                }
                return child;
              },
            ),
            body: const SizedBox.expand(),
            child: const SizedBox(height: 48),
          ),
        ),
      );

      expect(animation!.status, AnimationStatus.completed);
      expect(reversed!.status, AnimationStatus.dismissed);

      controller.hide();
      await tester.pump();

      expect(animation!.status, AnimationStatus.dismissed);
      expect(statuses, [AnimationStatus.dismissed]);
      expect(reversed!.status, AnimationStatus.completed);
      expect(reverseStatuses, [AnimationStatus.completed]);
    },
  );

  testWidgets(
    'an inline transitionBuilder rebuild does not restart a curved hide',
    (tester) async {
      final controller = BottomBarController();
      addTearDown(controller.dispose);
      var counter = 0;
      var lastValue = 1.0;
      late StateSetter setOuter;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return Scaffold(
                body: BottomBar(
                  controller: controller,
                  motion: BottomBarMotion.curved(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.linear,
                    transitionBuilder: (context, animation, child) {
                      lastValue = animation.value;
                      return Opacity(
                        opacity: animation.value.clamp(0.0, 1.0),
                        child: child,
                      );
                    },
                  ),
                  body: Text('Count $counter'),
                  child: const SizedBox(height: 56),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      controller.hide();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(lastValue, moreOrLessEquals(0.5, epsilon: 0.05));

      setOuter(() => counter++);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(lastValue, moreOrLessEquals(0.0, epsilon: 0.05));
      await tester.pumpAndSettle();
    },
  );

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
          motion: const BottomBarMotion.custom(_Constant()),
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
