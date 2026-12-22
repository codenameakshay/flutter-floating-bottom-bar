import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar/src/internal/bar_group.dart';
import 'package:flutter_floating_bottom_bar/src/internal/bottom_bar_action.dart';
import 'package:flutter_floating_bottom_bar/src/internal/visibility_animator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Counts its own paints, so it shows when an ancestor repaints it.
class _PaintCounter extends SingleChildRenderObjectWidget {
  const _PaintCounter({required this.onPaint, super.child});

  final VoidCallback onPaint;

  @override
  _RenderPaintCounter createRenderObject(BuildContext context) =>
      _RenderPaintCounter(onPaint);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPaintCounter renderObject,
  ) {
    renderObject.onPaint = onPaint;
  }
}

class _RenderPaintCounter extends RenderProxyBox {
  _RenderPaintCounter(this.onPaint);

  VoidCallback onPaint;

  @override
  void paint(PaintingContext context, Offset offset) {
    onPaint();
    super.paint(context, offset);
  }
}

Future<void> _pumpUntilIdle(WidgetTester tester) async {
  const maxFrames = 300;
  for (var i = 0; i < maxFrames && tester.binding.hasScheduledFrame; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(tester.binding.hasScheduledFrame, isFalse);
}

void main() {
  group('while the bar moves', () {
    late BottomBarController controller;
    var pagePaints = 0;
    var barPaints = 0;
    var barBuilds = 0;
    var pageBuilds = 0;

    setUp(() {
      controller = BottomBarController();
      addTearDown(controller.dispose);
    });

    Future<void> pumpBar(
      WidgetTester tester, {
      BottomBarScrollBehavior? scroll,
      BottomBarMotion? motion,
    }) async {
      pagePaints = barPaints = barBuilds = pageBuilds = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: BottomBar(
            controller: controller,
            scrollBehavior: scroll,
            motion: motion,
            body: _PaintCounter(
              onPaint: () => pagePaints++,
              child: Builder(
                builder: (context) {
                  pageBuilds++;
                  return ListView(
                    children: [
                      for (var i = 0; i < 100; i++)
                        SizedBox(height: 50, child: Text('Row $i')),
                    ],
                  );
                },
              ),
            ),
            child: _PaintCounter(
              onPaint: () => barPaints++,
              child: Builder(
                builder: (context) {
                  barBuilds++;
                  return const SizedBox(height: 56);
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(pagePaints, greaterThan(0));
      expect(barPaints, greaterThan(0));
      pagePaints = barPaints = barBuilds = pageBuilds = 0;
    }

    for (final transition in BottomBarTransition.values) {
      testWidgets('a ${transition.name} hide and show paints no page or bar '
          'content again', (tester) async {
        await pumpBar(tester, motion: BottomBarMotion(transition: transition));

        controller.hide();
        await _pumpUntilIdle(tester);
        controller.show();
        await _pumpUntilIdle(tester);

        expect(pagePaints, 0);
        switch (transition) {
          case BottomBarTransition.slide:
          case BottomBarTransition.scale:
            expect(barPaints, 0);
          case BottomBarTransition.fade:
          case BottomBarTransition.slideAndFade:
            // FadeTransition toggles its composited layer across zero opacity.
            expect(barPaints, lessThanOrEqualTo(2));
        }
        expect(pageBuilds, 0);
        expect(barBuilds, 0);
      });
    }

    testWidgets('a followed drag rebuilds no part of the bar per frame', (
      tester,
    ) async {
      await pumpBar(
        tester,
        scroll: const BottomBarScrollBehavior(followScroll: true),
      );
      final gesture = await tester.startGesture(const Offset(400, 300));
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();

      final rebuilt = <Type>[];
      debugOnRebuildDirtyWidget = (element, _) {
        var inPage = false;
        element.visitAncestorElements((ancestor) {
          inPage = inPage || ancestor.widget is ListView;
          return !inPage;
        });
        if (!inPage) rebuilt.add(element.widget.runtimeType);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      final top = tester.getTopLeft(find.byType(_PaintCounter).last).dy;
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, -2));
        await tester.pump(const Duration(milliseconds: 16));
      }
      debugOnRebuildDirtyWidget = null;

      expect(
        tester.getTopLeft(find.byType(_PaintCounter).last).dy,
        closeTo(top + 20, 0.01),
        reason: 'the bar follows the finger',
      );
      expect(rebuilt, isNot(contains(BottomBarAction)));
      expect(rebuilt, isNot(contains(VisibilityAnimator)));
      expect(barBuilds, 0);
      expect(barPaints, 0);

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  testWidgets('the body can still be a Positioned', (tester) async {
    const positioned = Positioned(
      top: 20,
      left: 0,
      right: 0,
      bottom: 0,
      child: Placeholder(),
    );
    for (final body in [positioned, Builder(builder: (_) => positioned)]) {
      await tester.pumpWidget(
        MaterialApp(
          home: BottomBar(body: body, child: const SizedBox(height: 56)),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(Placeholder)),
        const Rect.fromLTRB(0, 20, 800, 600),
      );
    }
  });

  testWidgets('overflowing Positioned body respects BottomBarLayout.clip', (
    tester,
  ) async {
    Future<bool> hasBodyClip(Clip clip) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 300,
              height: 400,
              child: BottomBar(
                layout: BottomBarLayout(clip: clip),
                body: const Positioned(
                  top: -20,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ColoredBox(key: Key('body'), color: Color(0xFFFF0000)),
                ),
                child: const SizedBox(height: 56),
              ),
            ),
          ),
        ),
      );
      final body = tester.renderObject(find.byKey(const Key('body')));
      final stack = tester.renderObject<RenderStack>(
        find
            .ancestor(
              of: find.byKey(const Key('body')),
              matching: find.byType(Stack),
            )
            .first,
      );
      return stack.describeApproximatePaintClip(body) != null;
    }

    expect(await hasBodyClip(Clip.hardEdge), isTrue);
    expect(await hasBodyClip(Clip.none), isFalse);
  });

  group('a bar whose height follows its width settles in one layout', () {
    Future<List<double>> heights(
      WidgetTester tester,
      double Function(double width) itemHeight,
    ) async {
      final heights = <double>[];
      await tester.pumpWidget(
        MaterialApp(
          home: BottomBar(
            layout: const BottomBarLayout(width: 300),
            leading: const SizedBox(key: Key('first piece')),
            trailing: const SizedBox(key: Key('last piece')),
            body: Builder(
              builder: (context) {
                final height = BottomBarScope.of(context).barHeight;
                return ListenableBuilder(
                  listenable: height,
                  builder: (context, _) {
                    if (height.value > 0) heights.add(height.value);
                    return const SizedBox.expand();
                  },
                );
              },
            ),
            child: BottomBarItems(
              selectedIndex: 0,
              onSelected: (_) {},
              indicator: const BottomBarIndicator.pill(),
              children: [
                LayoutBuilder(
                  builder: (context, constraints) =>
                      SizedBox(height: itemHeight(constraints.maxWidth)),
                ),
              ],
            ),
          ),
        ),
      );
      for (var i = 0; i < 60 && tester.binding.hasScheduledFrame; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      return heights;
    }

    testWidgets('when it gets there step by step', (tester) async {
      expect(await heights(tester, (width) => 48 + width * 0.12), hasLength(1));
      expect(tester.binding.hasScheduledFrame, isFalse);
      final leading = tester.getRect(find.byKey(const Key('first piece')));
      final trailing = tester.getRect(find.byKey(const Key('last piece')));
      expect(leading.width, leading.height);
      expect(trailing.right - leading.left, closeTo(300, 0.01));
    });

    testWidgets('when two sizes alternate', (tester) async {
      final recorded = await heights(tester, (width) => width > 150 ? 100 : 50);
      expect(recorded, hasLength(1));
      expect(tester.binding.hasScheduledFrame, isFalse);
      final leading = tester.getRect(find.byKey(const Key('first piece')));
      final trailing = tester.getRect(find.byKey(const Key('last piece')));
      final barHeight = tester
          .widget<BottomBarScope>(find.byType(BottomBarScope))
          .barHeight;
      final settledHeight = barHeight.value;
      expect(trailing.right - leading.left, lessThanOrEqualTo(300));
      expect(settledHeight, recorded.single);

      tester
          .renderObject<RenderBarGroup>(find.byType(BarGroup))
          .markNeedsLayout();
      await tester.pump();

      expect(tester.getRect(find.byKey(const Key('first piece'))), leading);
      expect(tester.getRect(find.byKey(const Key('last piece'))), trailing);
      expect(barHeight.value, settledHeight);
      expect(recorded, hasLength(1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}
