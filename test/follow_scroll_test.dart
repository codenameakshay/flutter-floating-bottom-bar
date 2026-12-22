import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/src/internal/scroll_notification_dispatcher.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/tooltip_finder.dart';

const _barKey = Key('bar');
const _follow = BottomBarScrollBehavior(followScroll: true);

void main() {
  Widget harness({
    BottomBarController? controller,
    BottomBarScrollBehavior scrollBehavior = _follow,
    BottomBarLayout? layout,
    Widget? body,
    Widget? child,
    bool showIcon = true,
    ScrollController? scrollController,
    ScrollPhysics? physics,
    int itemCount = 200,
    bool reverse = false,
    double barHeight = 56,
    bool reducedMotion = false,
  }) {
    return MaterialApp(
      builder: (context, appChild) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
        child: appChild!,
      ),
      home: Scaffold(
        body: BottomBar(
          controller: controller,
          layout: layout,
          scrollBehavior: scrollBehavior,
          showIcon: showIcon,
          body:
              body ??
              ListView.builder(
                controller: scrollController,
                physics: physics,
                reverse: reverse,
                itemCount: itemCount,
                itemBuilder: (context, index) =>
                    SizedBox(height: 50, child: Text('Item $index')),
              ),
          child: child ?? SizedBox(key: _barKey, height: barHeight),
        ),
      ),
    );
  }

  double barTop(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(_barKey)).dy;

  double pixelsOf(WidgetTester tester) => tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .pixels;

  List<bool> ignoringAncestors(WidgetTester tester, Finder target) => [
    for (final element
        in find
            .ancestor(of: target, matching: find.byType(IgnorePointer))
            .evaluate())
      (element.widget as IgnorePointer).ignoring,
  ];

  testWidgets('bounce handoff uses unclamped velocity on its first frame', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    final velocities = <double>[];
    final dispatcher = ScrollNotificationDispatcher(
      followScroll: true,
      onShouldHide: (_) {},
      onFollowEnd: velocities.add,
    );
    FixedScrollMetrics metrics(double pixels) => FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: 100,
      pixels: pixels,
      viewportDimension: 50,
      axisDirection: AxisDirection.down,
      devicePixelRatio: 1,
    );
    dispatcher.handle(
      ScrollStartNotification(metrics: metrics(99), context: context),
    );
    tester.binding.scheduleFrameCallback((_) {
      dispatcher.handle(
        ScrollUpdateNotification(
          metrics: metrics(109),
          context: context,
          scrollDelta: 10,
        ),
      );
    });
    await tester.pump(const Duration(milliseconds: 16));
    expect(velocities, [625.0]);
  });

  testWidgets('bounce handoff includes all updates in the boundary frame', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    final velocities = <double>[];
    final dispatcher = ScrollNotificationDispatcher(
      followScroll: true,
      onShouldHide: (_) {},
      onFollowEnd: velocities.add,
    );
    FixedScrollMetrics metrics(double pixels) => FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: 100,
      pixels: pixels,
      viewportDimension: 50,
      axisDirection: AxisDirection.down,
      devicePixelRatio: 1,
    );
    dispatcher.handle(
      ScrollStartNotification(metrics: metrics(85), context: context),
    );
    tester.binding.scheduleFrameCallback((_) {
      for (final pixels in [95.0, 105.0]) {
        dispatcher.handle(
          ScrollUpdateNotification(
            metrics: metrics(pixels),
            context: context,
            scrollDelta: 10,
          ),
        );
      }
    });
    await tester.pump(const Duration(milliseconds: 16));
    expect(velocities, [1250.0]);
  });

  testWidgets('bounce handoff discards samples older than 100ms', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    final velocities = <double>[];
    final dispatcher = ScrollNotificationDispatcher(
      followScroll: true,
      onShouldHide: (_) {},
      onFollowEnd: velocities.add,
    );
    FixedScrollMetrics metrics(double pixels) => FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: 100,
      pixels: pixels,
      viewportDimension: 50,
      axisDirection: AxisDirection.down,
      devicePixelRatio: 1,
    );
    dispatcher.handle(
      ScrollStartNotification(metrics: metrics(85), context: context),
    );
    tester.binding.scheduleFrameCallback((_) {
      dispatcher.handle(
        ScrollUpdateNotification(
          metrics: metrics(95),
          context: context,
          scrollDelta: 10,
        ),
      );
    });
    await tester.pump(const Duration(milliseconds: 16));
    tester.binding.scheduleFrameCallback((_) {
      dispatcher.handle(
        ScrollUpdateNotification(
          metrics: metrics(105),
          context: context,
          scrollDelta: 10,
        ),
      );
    });
    await tester.pump(const Duration(milliseconds: 101));
    expect(velocities, [0.0]);
  });

  testWidgets('moves the bar one pixel per pixel of scroll', (tester) async {
    await tester.pumpWidget(harness());
    final shownTop = barTop(tester);
    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, -30));
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump();
    final scrolled = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .pixels;
    expect(scrolled, greaterThan(0));
    expect(barTop(tester) - shownTop, moreOrLessEquals(scrolled));

    await gesture.moveBy(const Offset(0, 10));
    await tester.pump();
    final back = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .pixels;
    expect(barTop(tester) - shownTop, moreOrLessEquals(back));
    await gesture.moveBy(const Offset(0, 20));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
  });

  testWidgets('clamps at the bar footprint and ignores drags at the start', (
    tester,
  ) async {
    await tester.pumpWidget(harness());
    final shownTop = barTop(tester);

    final start = await tester.startGesture(const Offset(200, 300));
    await start.moveBy(const Offset(0, 50));
    await tester.pump();
    expect(pixelsOf(tester), 0.0);
    expect(barTop(tester), shownTop);
    await start.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);

    final far = await tester.startGesture(const Offset(200, 300));
    await far.moveBy(const Offset(0, -300));
    await tester.pump();
    expect(pixelsOf(tester), greaterThan(76));
    expect(barTop(tester), shownTop + 76);
    await far.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop + 76);
  });

  testWidgets('a direction change mid-drag keeps the bar on the list', (
    tester,
  ) async {
    await tester.pumpWidget(harness());
    final shownTop = barTop(tester);
    final gesture = await tester.startGesture(const Offset(200, 300));

    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    final first = pixelsOf(tester);
    final firstOffset = barTop(tester) - shownTop;
    expect(first, greaterThan(0));
    expect(firstOffset, moreOrLessEquals(first));

    await gesture.moveBy(const Offset(0, 15));
    await tester.pump();
    final second = pixelsOf(tester);
    final secondOffset = barTop(tester) - shownTop;
    expect(second, lessThan(first));
    expect(second, greaterThan(0));
    expect(secondOffset, moreOrLessEquals(second));
    expect(firstOffset - secondOffset, moreOrLessEquals(first - second));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
  });

  testWidgets('a release settles to the nearer state', (tester) async {
    final controller = BottomBarController();
    final scroll = ScrollController();
    await tester.pumpWidget(
      harness(controller: controller, scrollController: scroll),
    );
    final shownTop = barTop(tester);

    final near = await tester.startGesture(const Offset(200, 300));
    await near.moveBy(const Offset(0, -20));
    await tester.pump();
    expect(pixelsOf(tester), moreOrLessEquals(20));
    await near.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
    expect(controller.isVisible, isTrue);

    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    controller.show();
    await tester.pumpAndSettle();

    final far = await tester.startGesture(const Offset(200, 300));
    await far.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(pixelsOf(tester), moreOrLessEquals(60));
    await far.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop + 76);
    expect(controller.isVisible, isFalse);
  });

  testWidgets('a fling tracks 1:1 and then hides the bar', (tester) async {
    final controller = BottomBarController();
    await tester.pumpWidget(harness(controller: controller));
    final shownTop = barTop(tester);

    await tester.fling(find.byType(Scrollable), const Offset(0, -400), 2000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    expect(position.isScrollingNotifier.value, isTrue);
    expect(pixelsOf(tester), greaterThan(0));
    expect(
      barTop(tester) - shownTop,
      moreOrLessEquals(pixelsOf(tester) < 76 ? pixelsOf(tester) : 76),
    );

    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop + 76);
    expect(controller.isVisible, isFalse);
  });

  testWidgets('a fling into the end settles the way it was going', (
    tester,
  ) async {
    final controller = BottomBarController();
    final scroll = ScrollController();
    await tester.pumpWidget(
      harness(
        controller: controller,
        scrollController: scroll,
        physics: const ClampingScrollPhysics(),
        itemCount: 40,
      ),
    );
    final shownTop = barTop(tester);

    scroll.jumpTo(scroll.position.maxScrollExtent - 36);
    await tester.pumpAndSettle();
    controller.show();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);

    // The bar can move 36px at most, short of the 38px that would hide it by
    // itself, so only the fling's velocity can hide it.
    final gesture = await tester.createGesture();
    await gesture.down(const Offset(200, 300));
    for (var step = 1; step <= 6; step++) {
      await gesture.moveBy(
        const Offset(0, -5),
        timeStamp: Duration(milliseconds: 8 * step),
      );
      await tester.pump(const Duration(milliseconds: 8));
    }
    await gesture.up(timeStamp: const Duration(milliseconds: 56));
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(controller.isVisible, isFalse);
    expect(barTop(tester), shownTop + 76);
  });

  testWidgets(
    'a first ballistic frame into a nearby end keeps fling velocity',
    (tester) async {
      final controller = BottomBarController();
      final scroll = ScrollController();
      await tester.pumpWidget(
        harness(
          controller: controller,
          scrollController: scroll,
          physics: const ClampingScrollPhysics(),
          itemCount: 40,
        ),
      );
      scroll.jumpTo(scroll.position.maxScrollExtent - 21);
      await tester.pumpAndSettle();
      controller.show();
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);
      final gesture = await tester.createGesture();
      await gesture.down(const Offset(200, 300));
      for (var step = 1; step <= 4; step++) {
        await gesture.moveBy(
          const Offset(0, -5),
          timeStamp: Duration(milliseconds: 8 * step),
        );
        await tester.pump(const Duration(milliseconds: 8));
      }
      expect(scroll.offset, lessThan(scroll.position.maxScrollExtent));
      await gesture.up(timeStamp: const Duration(milliseconds: 40));
      await tester.pumpAndSettle();
      expect(controller.isVisible, isFalse);
      expect(barTop(tester), shownTop + 76);
    },
  );

  testWidgets('overscroll at either end does not move the bar', (tester) async {
    final controller = BottomBarController();
    final scroll = ScrollController();
    await tester.pumpWidget(
      harness(
        controller: controller,
        scrollController: scroll,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
      ),
    );
    final shownTop = barTop(tester);

    final top = await tester.startGesture(const Offset(200, 300));
    await top.moveBy(const Offset(0, 120));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(barTop(tester), shownTop);
    await top.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);

    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    controller.show();
    await tester.pumpAndSettle();
    expect(controller.isVisible, isTrue);
    expect(barTop(tester), shownTop);

    final bottom = await tester.startGesture(const Offset(200, 300));
    await bottom.moveBy(const Offset(0, -120));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(barTop(tester), shownTop);
    await bottom.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
  });

  testWidgets('showAtStart shows the bar as the list reaches its start', (
    tester,
  ) async {
    final controller = BottomBarController();
    await tester.pumpWidget(
      harness(
        controller: controller,
        scrollBehavior: const BottomBarScrollBehavior(
          followScroll: true,
          showAtStart: true,
        ),
      ),
    );
    final shownTop = barTop(tester);

    await tester.drag(find.byType(Scrollable), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop + 76);
    expect(controller.isVisible, isFalse);

    final back = await tester.startGesture(const Offset(200, 300));
    await back.moveBy(const Offset(0, 400));
    await tester.pump();
    expect(pixelsOf(tester), 0.0);
    expect(controller.isVisible, isTrue);

    await back.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
  });

  testWidgets('a list shorter than the viewport never moves the bar', (
    tester,
  ) async {
    final controller = BottomBarController();
    await tester.pumpWidget(
      harness(
        controller: controller,
        itemCount: 3,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
      ),
    );
    final shownTop = barTop(tester);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, -100));
    await tester.pump();
    expect(barTop(tester), shownTop);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
    expect(controller.isVisible, isTrue);
  });

  testWidgets('a reverse list moves the bar with its pixels', (tester) async {
    final controller = BottomBarController();
    await tester.pumpWidget(harness(controller: controller, reverse: true));
    final shownTop = barTop(tester);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, 50));
    await tester.pump();
    final pixels = pixelsOf(tester);
    expect(pixels, greaterThan(0));
    expect(barTop(tester) - shownTop, moreOrLessEquals(pixels));

    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(pixelsOf(tester), moreOrLessEquals(20));
    expect(barTop(tester) - shownTop, moreOrLessEquals(20));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
    expect(controller.isVisible, isTrue);
  });

  testWidgets('a NestedScrollView moves the bar with outer plus inner offset', (
    tester,
  ) async {
    final nestedKey = GlobalKey<NestedScrollViewState>();
    await tester.pumpWidget(
      harness(
        body: NestedScrollView(
          key: nestedKey,
          headerSliverBuilder: (_, _) => const [
            SliverAppBar(expandedHeight: 200, pinned: false),
          ],
          body: ListView.builder(
            itemCount: 200,
            itemBuilder: (_, index) =>
                SizedBox(height: 50, child: Text('Item $index')),
          ),
        ),
      ),
    );
    final shownTop = barTop(tester);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, -60));
    await tester.pump();
    final nested = nestedKey.currentState!;
    final outer = nested.outerController.offset;
    final inner = nested.innerController.offset;
    expect(outer + inner, greaterThan(0));
    expect(barTop(tester) - shownTop, moreOrLessEquals(outer + inner));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a nested fling settles after its outer position stops', (
    tester,
  ) async {
    final nestedKey = GlobalKey<NestedScrollViewState>();
    final controller = BottomBarController();
    await tester.pumpWidget(
      harness(
        controller: controller,
        barHeight: 400,
        body: NestedScrollView(
          key: nestedKey,
          headerSliverBuilder: (_, _) => const [
            SliverAppBar(expandedHeight: 200, pinned: false),
          ],
          body: ListView.builder(
            itemCount: 200,
            itemBuilder: (_, index) =>
                SizedBox(height: 50, child: Text('Item $index')),
          ),
        ),
      ),
    );
    nestedKey.currentState!.outerController.jumpTo(100);
    await tester.pumpAndSettle();
    controller.show();
    await tester.pumpAndSettle();
    final shownTop = barTop(tester);
    await tester.flingFrom(const Offset(200, 150), const Offset(0, -80), 600);
    await tester.pumpAndSettle();
    expect(nestedKey.currentState!.outerController.offset, 200);
    expect(barTop(tester), anyOf(shownTop, shownTop + 420));
  });

  testWidgets(
    'a programmatic show holds while only the nested inner list flings',
    (tester) async {
      final nestedKey = GlobalKey<NestedScrollViewState>();
      final controller = BottomBarController();
      await tester.pumpWidget(
        harness(
          controller: controller,
          barHeight: 400,
          reducedMotion: true,
          body: NestedScrollView(
            key: nestedKey,
            headerSliverBuilder: (_, _) => const [
              SliverAppBar(expandedHeight: 200, pinned: false),
            ],
            body: ListView.builder(
              itemCount: 200,
              itemBuilder: (_, index) =>
                  SizedBox(height: 50, child: Text('Item $index')),
            ),
          ),
        ),
      );
      nestedKey.currentState!.outerController.jumpTo(100);
      await tester.pumpAndSettle();
      controller.show();
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);
      await tester.flingFrom(const Offset(200, 150), const Offset(0, -80), 600);
      final nested = nestedKey.currentState!;
      for (var frame = 0; frame < 100; frame++) {
        if (!nested.outerController.position.isScrollingNotifier.value &&
            nested.innerController.position.isScrollingNotifier.value) {
          break;
        }
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(
        nested.outerController.position.isScrollingNotifier.value,
        isFalse,
      );
      expect(nested.innerController.position.isScrollingNotifier.value, isTrue);
      controller.show();
      await tester.pump();
      expect(barTop(tester), shownTop);
      await tester.pump(const Duration(milliseconds: 16));
      expect(barTop(tester), shownTop);
      await tester.pumpAndSettle();
      expect(barTop(tester), shownTop);
      expect(controller.isVisible, isTrue);
    },
  );

  testWidgets('a tab switch mid-track shows the bar', (tester) async {
    final controller = BottomBarController();
    final tab = ValueNotifier<int>(0);
    Widget list(String label) => ListView.builder(
      itemCount: 200,
      itemBuilder: (_, index) =>
          SizedBox(height: 50, child: Text('$label $index')),
    );
    await tester.pumpWidget(
      harness(
        controller: controller,
        body: ValueListenableBuilder<int>(
          valueListenable: tab,
          builder: (_, index, _) => IndexedStack(
            index: index,
            children: [list('First'), list('Second')],
          ),
        ),
      ),
    );
    final shownTop = barTop(tester);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(barTop(tester) - shownTop, greaterThan(0));
    expect(controller.isVisible, isTrue);

    tab.value = 1;
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
    expect(controller.isVisible, isTrue);
  });

  testWidgets('a programmatic hide mid-drag wins over the scroll', (
    tester,
  ) async {
    final controller = BottomBarController();
    await tester.pumpWidget(harness(controller: controller));
    final shownTop = barTop(tester);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump();
    controller.hide();
    await tester.pump();

    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    expect(controller.isVisible, isFalse);
    await gesture.moveBy(const Offset(0, -10));
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop + 76);
    expect(controller.isVisible, isFalse);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop + 76);
    expect(controller.isVisible, isFalse);
  });

  testWidgets('a programmatic show mid-drag wins over the scroll', (
    tester,
  ) async {
    final controller = BottomBarController();
    await tester.pumpWidget(harness(controller: controller));
    final shownTop = barTop(tester);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(barTop(tester) - shownTop, moreOrLessEquals(60));

    controller.show();
    await tester.pump();
    await gesture.moveBy(const Offset(0, -100));
    await tester.pump();

    await gesture.up();
    await tester.pumpAndSettle();
    expect(barTop(tester), shownTop);
    expect(controller.isVisible, isTrue);
  });

  testWidgets('a held programmatic hide ignores showAtStart updates', (
    tester,
  ) async {
    final controller = BottomBarController();
    final scroll = ScrollController();
    await tester.pumpWidget(
      harness(
        controller: controller,
        scrollController: scroll,
        scrollBehavior: const BottomBarScrollBehavior(
          followScroll: true,
          showAtStart: true,
        ),
      ),
    );
    scroll.jumpTo(40);
    await tester.pumpAndSettle();
    controller.show();
    await tester.pumpAndSettle();
    final shownTop = barTop(tester);
    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, 20));
    await tester.pump();
    controller.hide();
    await tester.pump();
    await gesture.moveBy(const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
    expect(controller.isVisible, isFalse);
    expect(barTop(tester), shownTop + 76);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(controller.isVisible, isFalse);
    expect(barTop(tester), shownTop + 76);
  });

  testWidgets('scrollToStart mid-drag ends at the start with the bar shown', (
    tester,
  ) async {
    final controller = BottomBarController();
    await tester.pumpWidget(harness(controller: controller));
    final shownTop = barTop(tester);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, -60));
    await tester.pump();

    controller.scrollToStart();
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(pixelsOf(tester), 0.0);
    expect(barTop(tester), shownTop);
    expect(controller.isVisible, isTrue);
  });

  testWidgets(
    'layout-phase ScrollEndNotification with showOnScrollEnd settles shown without throwing',
    (tester) async {
      final controller = BottomBarController();
      final contentHeight = ValueNotifier<double>(10000);
      addTearDown(controller.dispose);
      addTearDown(contentHeight.dispose);
      var barTaps = 0;

      await tester.pumpWidget(
        harness(
          controller: controller,
          showIcon: true,
          scrollBehavior: const BottomBarScrollBehavior(
            followScroll: true,
            showOnScrollEnd: true,
          ),
          body: ValueListenableBuilder<double>(
            valueListenable: contentHeight,
            builder: (_, height, _) => SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: SizedBox(height: height, width: double.infinity),
            ),
          ),
          child: GestureDetector(
            key: _barKey,
            behavior: HitTestBehavior.opaque,
            onTap: () => barTaps++,
            child: const SizedBox(height: 56),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);

      await tester.fling(find.byType(Scrollable), const Offset(0, -150), 500);
      await tester.pump();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      final toleranceVelocity = position.physics
          .toleranceFor(position)
          .velocity;
      expect(position.activity!.velocity.abs(), greaterThan(toleranceVelocity));
      var hitTail = false;
      for (var frame = 0; frame < 300; frame++) {
        if (!position.isScrollingNotifier.value) break;
        if (position.activity!.velocity.abs() < toleranceVelocity) {
          hitTail = true;
          break;
        }
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(hitTail, isTrue);
      expect(position.isScrollingNotifier.value, isTrue);
      expect(barTop(tester), shownTop + 76);

      final maxExtentBefore = position.maxScrollExtent;
      contentHeight.value += 500;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(position.maxScrollExtent, greaterThan(maxExtentBefore));
      expect(position.isScrollingNotifier.value, isFalse);

      await tester.pumpAndSettle();
      expect(controller.isVisible, isTrue);
      expect(barTop(tester), shownTop);

      await tester.tap(find.byKey(_barKey));
      await tester.pump();
      expect(barTaps, 1);

      expect(
        ignoringAncestors(tester, findByTooltip('Scroll to top')),
        contains(true),
      );
      final pixelsBefore = pixelsOf(tester);
      expect(pixelsBefore, greaterThan(0));
      await tester.tap(findByTooltip('Scroll to top'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(pixelsOf(tester), pixelsBefore);
    },
  );

  testWidgets(
    'layout-phase ScrollEndNotification without showOnScrollEnd settles hidden without throwing',
    (tester) async {
      final controller = BottomBarController();
      final contentHeight = ValueNotifier<double>(10000);
      addTearDown(controller.dispose);
      addTearDown(contentHeight.dispose);
      var barTaps = 0;

      await tester.pumpWidget(
        harness(
          controller: controller,
          showIcon: true,
          scrollBehavior: const BottomBarScrollBehavior(
            followScroll: true,
            showOnScrollEnd: false,
          ),
          body: ValueListenableBuilder<double>(
            valueListenable: contentHeight,
            builder: (_, height, _) => SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: SizedBox(height: height, width: double.infinity),
            ),
          ),
          child: GestureDetector(
            key: _barKey,
            behavior: HitTestBehavior.opaque,
            onTap: () => barTaps++,
            child: const SizedBox(height: 56),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);

      await tester.fling(find.byType(Scrollable), const Offset(0, -150), 500);
      await tester.pump();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      final toleranceVelocity = position.physics
          .toleranceFor(position)
          .velocity;
      expect(position.activity!.velocity.abs(), greaterThan(toleranceVelocity));
      var hitTail = false;
      for (var frame = 0; frame < 300; frame++) {
        if (!position.isScrollingNotifier.value) break;
        if (position.activity!.velocity.abs() < toleranceVelocity) {
          hitTail = true;
          break;
        }
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(hitTail, isTrue);
      expect(position.isScrollingNotifier.value, isTrue);
      expect(controller.isVisible, isTrue);
      expect(barTop(tester), shownTop + 76);

      final maxExtentBefore = position.maxScrollExtent;
      contentHeight.value += 500;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(position.maxScrollExtent, greaterThan(maxExtentBefore));
      expect(position.isScrollingNotifier.value, isFalse);

      await tester.pumpAndSettle();
      expect(controller.isVisible, isFalse);
      expect(barTop(tester), shownTop + 76);

      expect(ignoringAncestors(tester, find.byKey(_barKey)), contains(true));
      await tester.tap(find.byKey(_barKey), warnIfMissed: false);
      await tester.pump();
      expect(barTaps, 0);

      expect(
        ignoringAncestors(tester, findByTooltip('Scroll to top')),
        isNot(contains(true)),
      );
      await tester.tap(findByTooltip('Scroll to top'));
      await tester.pumpAndSettle();
      expect(pixelsOf(tester), 0.0);
      expect(controller.isVisible, isTrue);
      expect(barTop(tester), shownTop);
    },
  );

  testWidgets(
    'same-frame followScroll true-false-true mid-drag keeps tracking the finger',
    (tester) async {
      final controller = BottomBarController();
      final passes = ValueNotifier<List<double>>(const [800]);
      addTearDown(controller.dispose);
      addTearDown(passes.dispose);
      final seenFollow = <bool>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<List<double>>(
              valueListenable: passes,
              builder: (_, widths, child) =>
                  _DoubleLayout(passWidths: widths, child: child!),
              child: LayoutBuilder(
                builder: (_, constraints) {
                  final followScroll = constraints.maxWidth >= 800;
                  seenFollow.add(followScroll);
                  return BottomBar(
                    controller: controller,
                    scrollBehavior: BottomBarScrollBehavior(
                      followScroll: followScroll,
                    ),
                    body: ListView.builder(
                      itemCount: 200,
                      itemBuilder: (_, index) =>
                          SizedBox(height: 50, child: Text('Item $index')),
                    ),
                    child: const SizedBox(key: _barKey, height: 56),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);

      final gesture = await tester.startGesture(const Offset(200, 300));
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      final draggedPixels = pixelsOf(tester);
      expect(draggedPixels, greaterThan(0));
      expect(draggedPixels, lessThan(38));
      expect(barTop(tester) - shownTop, moreOrLessEquals(draggedPixels));

      seenFollow.clear();
      passes.value = const [799, 800];
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(seenFollow, [false, true]);

      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 200));
      expect(barTop(tester) - shownTop, moreOrLessEquals(draggedPixels));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(barTop(tester), shownTop);
      expect(controller.isVisible, isTrue);
    },
  );

  testWidgets(
    'turning followScroll off mid-drag while hidden settles interactive off',
    (tester) async {
      final controller = BottomBarController();
      final scroll = ScrollController(initialScrollOffset: 200);
      final follow = ValueNotifier<bool>(true);
      addTearDown(controller.dispose);
      addTearDown(scroll.dispose);
      addTearDown(follow.dispose);
      var barTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: follow,
              builder: (_, followScroll, _) => BottomBar(
                controller: controller,
                showIcon: true,
                scrollBehavior: BottomBarScrollBehavior(
                  followScroll: followScroll,
                ),
                body: ListView.builder(
                  controller: scroll,
                  itemCount: 200,
                  itemBuilder: (_, index) =>
                      SizedBox(height: 50, child: Text('Item $index')),
                ),
                child: GestureDetector(
                  key: _barKey,
                  behavior: HitTestBehavior.opaque,
                  onTap: () => barTaps++,
                  child: const SizedBox(height: 56),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);

      controller.hide();
      await tester.pumpAndSettle();
      final hiddenTop = barTop(tester);
      expect(hiddenTop, shownTop + 76);
      expect(controller.isVisible, isFalse);

      final gesture = await tester.startGesture(const Offset(200, 300));
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      expect(barTop(tester), lessThan(hiddenTop));
      expect(barTop(tester), greaterThan(shownTop + 38));
      expect(
        ignoringAncestors(tester, find.byKey(_barKey)),
        isNot(contains(true)),
      );

      follow.value = false;
      await tester.pumpAndSettle();
      expect(controller.isVisible, isFalse);
      expect(barTop(tester), greaterThanOrEqualTo(hiddenTop));
      expect(ignoringAncestors(tester, find.byKey(_barKey)), contains(true));
      expect(
        ignoringAncestors(tester, findByTooltip('Scroll to top')),
        isNot(contains(true)),
      );

      await gesture.up();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_barKey), warnIfMissed: false);
      await tester.pump();
      expect(barTaps, 0);

      await tester.tap(findByTooltip('Scroll to top'));
      await tester.pumpAndSettle();
      expect(pixelsOf(tester), 0.0);
      expect(controller.isVisible, isTrue);
      expect(barTop(tester), shownTop);
    },
  );

  testWidgets(
    'unmounting in the same frame after turning followScroll off mid-drag does not throw',
    (tester) async {
      final passes = ValueNotifier<List<double>>(const [800]);
      addTearDown(passes.dispose);
      final events = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<List<double>>(
              valueListenable: passes,
              builder: (_, widths, child) =>
                  _DoubleLayout(passWidths: widths, child: child!),
              child: LayoutBuilder(
                builder: (_, constraints) {
                  if (constraints.maxWidth < 600) {
                    events.add('unmount');
                    return const SizedBox.shrink();
                  }
                  final followScroll = constraints.maxWidth >= 800;
                  events.add('$followScroll');
                  return BottomBar(
                    scrollBehavior: BottomBarScrollBehavior(
                      followScroll: followScroll,
                    ),
                    body: ListView.builder(
                      itemCount: 200,
                      itemBuilder: (_, index) =>
                          SizedBox(height: 50, child: Text('Item $index')),
                    ),
                    child: const SizedBox(key: _barKey, height: 56),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);

      final gesture = await tester.startGesture(const Offset(200, 300));
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      expect(barTop(tester) - shownTop, moreOrLessEquals(pixelsOf(tester)));
      expect(barTop(tester), greaterThan(shownTop));

      events.clear();
      passes.value = const [700, 400];
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(events, ['false', 'unmount']);
      expect(find.byType(BottomBar), findsNothing);

      await gesture.up();
    },
  );

  testWidgets(
    'waiting layout-phase _go does not undo a direct show() in the same frame',
    (tester) async {
      final controller = BottomBarController();
      final contentHeight = ValueNotifier<double>(10000);
      addTearDown(controller.dispose);
      addTearDown(contentHeight.dispose);

      await tester.pumpWidget(
        harness(
          controller: controller,
          scrollBehavior: const BottomBarScrollBehavior(
            followScroll: true,
            showOnScrollEnd: false,
          ),
          body: ValueListenableBuilder<double>(
            valueListenable: contentHeight,
            builder: (_, height, _) => SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: SizedBox(height: height, width: double.infinity),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);

      await tester.fling(find.byType(Scrollable), const Offset(0, -150), 500);
      await tester.pump();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      final toleranceVelocity = position.physics
          .toleranceFor(position)
          .velocity;
      for (var frame = 0; frame < 300; frame++) {
        if (!position.isScrollingNotifier.value) break;
        if (position.activity!.velocity.abs() < toleranceVelocity) break;
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.isScrollingNotifier.value, isTrue);

      // Register a post-frame show() before layout queues its deferred hide().
      WidgetsBinding.instance.addPostFrameCallback((_) => controller.show());
      contentHeight.value += 500;
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(controller.isVisible, isTrue);
      expect(barTop(tester), shownTop);
    },
  );

  testWidgets(
    'layout-phase ScrollEndNotification with showOnScrollEnd does not fire hidden callbacks',
    (tester) async {
      final controller = BottomBarController();
      final contentHeight = ValueNotifier<double>(10000);
      addTearDown(controller.dispose);
      addTearDown(contentHeight.dispose);
      final visibilityEvents = <bool>[];
      var hiddenCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BottomBar(
              controller: controller,
              scrollBehavior: const BottomBarScrollBehavior(
                followScroll: true,
                showOnScrollEnd: true,
              ),
              onVisibilityChanged: visibilityEvents.add,
              onBottomBarHidden: () => hiddenCalls++,
              body: ValueListenableBuilder<double>(
                valueListenable: contentHeight,
                builder: (_, height, _) => SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: SizedBox(height: height, width: double.infinity),
                ),
              ),
              child: const SizedBox(key: _barKey, height: 56),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shownTop = barTop(tester);

      await tester.fling(find.byType(Scrollable), const Offset(0, -150), 500);
      await tester.pump();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      final toleranceVelocity = position.physics
          .toleranceFor(position)
          .velocity;
      for (var frame = 0; frame < 300; frame++) {
        if (!position.isScrollingNotifier.value) break;
        if (position.activity!.velocity.abs() < toleranceVelocity) break;
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.isScrollingNotifier.value, isTrue);

      contentHeight.value += 500;
      await tester.pump();
      await tester.pumpAndSettle();

      expect(controller.isVisible, isTrue);
      expect(barTop(tester), shownTop);
      expect(hiddenCalls, 0);
      expect(visibilityEvents, isEmpty);
    },
  );
}

class _DoubleLayout extends SingleChildRenderObjectWidget {
  const _DoubleLayout({required this.passWidths, required Widget super.child});

  final List<double> passWidths;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderDoubleLayout(passWidths);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderDoubleLayout renderObject,
  ) {
    renderObject.passWidths = passWidths;
  }
}

class _RenderDoubleLayout extends RenderProxyBox {
  _RenderDoubleLayout(this._passWidths);

  List<double> _passWidths;
  bool _pendingPasses = false;

  set passWidths(List<double> value) {
    if (identical(_passWidths, value)) return;
    _passWidths = value;
    _pendingPasses = true;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final widths = _pendingPasses ? _passWidths : [_passWidths.last];
    _pendingPasses = false;
    for (final width in widths) {
      child!.layout(
        BoxConstraints.tightFor(width: width, height: constraints.maxHeight),
      );
    }
  }
}
