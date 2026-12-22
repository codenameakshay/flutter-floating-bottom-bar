import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _builtKey = Key('built indicator');
const _iconKey = Key('first icon');
const _captureKey = Key('capture');

class _RepaintOnlyPainter extends CustomPainter {
  _RepaintOnlyPainter(Listenable repaint, this.onPaint)
    : super(repaint: repaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_RepaintOnlyPainter oldDelegate) => false;
}

class _SemanticsBoundaryProbe extends SingleChildRenderObjectWidget {
  const _SemanticsBoundaryProbe({required this.onAssemble, super.child});

  final VoidCallback onAssemble;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSemanticsBoundaryProbe(onAssemble);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSemanticsBoundaryProbe renderObject,
  ) {
    renderObject.onAssemble = onAssemble;
  }
}

class _RenderSemanticsBoundaryProbe extends RenderProxyBox {
  _RenderSemanticsBoundaryProbe(this.onAssemble);

  VoidCallback onAssemble;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    onAssemble();
    super.assembleSemanticsNode(node, config, children);
  }
}

void main() {
  group('ink item selection tickers', () {
    Widget timedRow({
      required int selectedIndex,
      required BottomBarIndicator indicator,
      Motion indicatorMotion = const CurvedMotion(Duration(milliseconds: 50)),
    }) => MaterialApp(
      theme: ThemeData(
        extensions: const [
          BottomBarThemeData(
            items: BottomBarItemThemeData(
              motion: CurvedMotion(Duration(milliseconds: 400)),
            ),
          ),
        ],
      ),
      home: Material(
        child: Center(
          child: SizedBox(
            width: 300,
            child: BottomBarItems(
              selectedIndex: selectedIndex,
              indicator: indicator,
              indicatorMotion: indicatorMotion,
              children: const [
                BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
                BottomBarItem(icon: Icon(Icons.search), label: Text('Find')),
              ],
            ),
          ),
        ),
      ),
    );

    testWidgets('pill tab change stops ticking once the indicator settles', (
      tester,
    ) async {
      await tester.pumpWidget(
        timedRow(selectedIndex: 0, indicator: const BottomBarIndicator.pill()),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        timedRow(selectedIndex: 1, indicator: const BottomBarIndicator.pill()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 40));

      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets(
      'switching dot to pill mid-flight stops item selection tickers',
      (tester) async {
        await tester.pumpWidget(
          timedRow(selectedIndex: 0, indicator: const BottomBarIndicator.dot()),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          timedRow(selectedIndex: 1, indicator: const BottomBarIndicator.dot()),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.binding.transientCallbackCount, greaterThan(0));

        await tester.pumpWidget(
          timedRow(
            selectedIndex: 1,
            indicator: const BottomBarIndicator.pill(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        await tester.pump(const Duration(milliseconds: 20));

        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);
      },
    );

    testWidgets(
      'interrupted 0 -> 1 -> 0 tab change with pill settles with zero tickers',
      (tester) async {
        const indicator = BottomBarIndicator.pill();
        const motion = CurvedMotion(Duration(milliseconds: 100));

        await tester.pumpWidget(
          timedRow(
            selectedIndex: 0,
            indicator: indicator,
            indicatorMotion: motion,
          ),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          timedRow(
            selectedIndex: 1,
            indicator: indicator,
            indicatorMotion: motion,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));

        await tester.pumpWidget(
          timedRow(
            selectedIndex: 0,
            indicator: indicator,
            indicatorMotion: motion,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));

        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  });

  testWidgets(
    'builder indicator does not dirty semantics on sibling repaint frames',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final repaint = ValueNotifier<int>(0);
        addTearDown(repaint.dispose);
        var builderCalls = 0;
        var semanticsAssemblies = 0;
        var siblingPaints = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  _SemanticsBoundaryProbe(
                    onAssemble: () => semanticsAssemblies++,
                    child: SizedBox(
                      width: 300,
                      height: 64,
                      child: BottomBarItems(
                        selectedIndex: 0,
                        indicator: BottomBarIndicator.builder((
                          _,
                          rect,
                          settled,
                        ) {
                          builderCalls++;
                          return const ColoredBox(
                            key: _builtKey,
                            color: Colors.red,
                          );
                        }),
                        children: const [
                          BottomBarItem(
                            icon: Icon(Icons.home),
                            label: Text('Home'),
                          ),
                          BottomBarItem(
                            icon: Icon(Icons.search),
                            label: Text('Find'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: CustomPaint(
                      size: const Size(40, 40),
                      painter: _RepaintOnlyPainter(
                        repaint,
                        () => siblingPaints++,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(builderCalls, greaterThan(0));
        expect(semanticsAssemblies, greaterThan(0));

        builderCalls = 0;
        semanticsAssemblies = 0;
        siblingPaints = 0;
        var semanticsUpdates = 0;
        final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
        void onSemanticsUpdate() => semanticsUpdates++;
        owner.addListener(onSemanticsUpdate);
        addTearDown(() => owner.removeListener(onSemanticsUpdate));

        for (var i = 1; i <= 10; i++) {
          repaint.value = i;
          await tester.pump(const Duration(milliseconds: 16));
        }

        expect(siblingPaints, 10);
        expect(semanticsAssemblies, 0);
        expect(semanticsUpdates, 0);
        expect(builderCalls, 0);
      } finally {
        semantics.dispose();
      }
    },
  );

  group('builder indicator inside relayout boundaries', () {
    testWidgets(
      'follows labelBehavior and padding changes inside a tight box',
      (tester) async {
        final indicator = BottomBarIndicator.builder(
          (_, rect, settled) =>
              const ColoredBox(key: _builtKey, color: Colors.red),
        );
        Widget app({
          required BottomBarLabelBehavior labelBehavior,
          BottomBarItemThemeData itemTheme = const BottomBarItemThemeData(),
        }) => MaterialApp(
          home: Theme(
            data: ThemeData(extensions: [BottomBarThemeData(items: itemTheme)]),
            child: Material(
              child: Center(
                child: SizedBox(
                  width: 300,
                  height: 64,
                  child: BottomBarItems(
                    selectedIndex: 0,
                    indicator: indicator,
                    labelBehavior: labelBehavior,
                    children: const [
                      BottomBarItem(
                        icon: SizedBox(key: _iconKey, width: 24, height: 24),
                        label: Text('Home'),
                      ),
                      BottomBarItem(
                        icon: Icon(Icons.search),
                        label: Text('Find'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pumpWidget(
          app(labelBehavior: BottomBarLabelBehavior.alwaysShow),
        );
        await tester.pumpAndSettle();
        final shownIcon = tester.getRect(find.byKey(_iconKey));

        await tester.pumpWidget(
          app(labelBehavior: BottomBarLabelBehavior.alwaysHide),
        );
        await tester.pumpAndSettle();
        final hiddenIcon = tester.getRect(find.byKey(_iconKey));
        expect(hiddenIcon.top, greaterThan(shownIcon.top));
        expect(tester.getRect(find.byKey(_builtKey)), hiddenIcon);
        expect(tester.binding.hasScheduledFrame, isFalse);

        await tester.pumpWidget(
          app(
            labelBehavior: BottomBarLabelBehavior.alwaysHide,
            itemTheme: const BottomBarItemThemeData(
              padding: EdgeInsets.only(right: 20),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final leftIcon = tester.getRect(find.byKey(_iconKey));
        expect(tester.getRect(find.byKey(_builtKey)), leftIcon);
        expect(tester.binding.hasScheduledFrame, isFalse);

        await tester.pumpWidget(
          app(
            labelBehavior: BottomBarLabelBehavior.alwaysHide,
            itemTheme: const BottomBarItemThemeData(
              padding: EdgeInsets.only(left: 20),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final rightIcon = tester.getRect(find.byKey(_iconKey));
        expect(rightIcon.left, closeTo(leftIcon.left + 20, 1e-6));
        expect(tester.getRect(find.byKey(_builtKey)), rightIcon);
        expect(tester.binding.hasScheduledFrame, isFalse);
      },
    );

    testWidgets('follows a relayout inside a nested relayout boundary', (
      tester,
    ) async {
      final alignment = ValueNotifier(Alignment.topLeft);
      addTearDown(alignment.dispose);
      final indicator = BottomBarIndicator.builder(
        (_, rect, settled) =>
            const ColoredBox(key: _builtKey, color: Colors.red),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: Center(
              child: SizedBox(
                width: 300,
                height: 80,
                child: BottomBarItems(
                  selectedIndex: 0,
                  indicator: indicator,
                  children: [
                    RepaintBoundary(
                      child: SizedBox(
                        width: 140,
                        height: 70,
                        child: ValueListenableBuilder(
                          valueListenable: alignment,
                          builder: (_, value, child) =>
                              Align(alignment: value, child: child),
                          child: const SizedBox(
                            width: 60,
                            height: 50,
                            child: BottomBarItem(
                              icon: SizedBox(
                                key: _iconKey,
                                width: 24,
                                height: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const BottomBarItem(icon: Icon(Icons.search)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final start = tester.getRect(find.byKey(_iconKey));
      expect(tester.getRect(find.byKey(_builtKey)), start);

      alignment.value = Alignment.topRight;
      await tester.pumpAndSettle();

      final moved = tester.getRect(find.byKey(_iconKey));
      expect(moved.left, greaterThan(start.left + 20));
      expect(tester.getRect(find.byKey(_builtKey)), moved);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('layout observer lifecycle', () {
    for (final (name, indicator) in [
      ('pill', const BottomBarIndicator.pill()),
      (
        'builder',
        BottomBarIndicator.builder(
          (_, rect, settled) =>
              const ColoredBox(key: _builtKey, color: Colors.red),
        ),
      ),
    ]) {
      testWidgets(
        '$name survives width switches, reparenting, reassemble, offstage '
        'route scroll and unmount with semantics',
        (tester) async {
          final semantics = tester.ensureSemantics();
          try {
            final navigatorKey = GlobalKey<NavigatorState>();
            final barKey = GlobalKey();
            final routeScroll = ScrollController();
            addTearDown(routeScroll.dispose);

            Widget app({
              required double width,
              required bool reparented,
              required int selectedIndex,
            }) {
              final bar = SizedBox(
                width: width,
                height: 64,
                child: BottomBarItems(
                  key: barKey,
                  selectedIndex: selectedIndex,
                  indicator: indicator,
                  children: const [
                    BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
                    BottomBarItem(
                      icon: Icon(Icons.search),
                      label: Text('Find'),
                    ),
                    BottomBarItem(icon: Icon(Icons.person), label: Text('Me')),
                  ],
                ),
              );
              return MaterialApp(
                navigatorKey: navigatorKey,
                home: Scaffold(
                  body: Center(
                    child: reparented
                        ? DecoratedBox(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: bar,
                            ),
                          )
                        : bar,
                  ),
                ),
              );
            }

            await tester.pumpWidget(
              app(width: 300, reparented: false, selectedIndex: 0),
            );
            await tester.pumpAndSettle();
            expect(find.byType(SingleChildScrollView), findsNothing);

            await tester.pumpWidget(
              app(width: 100, reparented: false, selectedIndex: 0),
            );
            await tester.pumpAndSettle();
            expect(find.byType(SingleChildScrollView), findsOneWidget);

            await tester.pumpWidget(
              app(width: 300, reparented: false, selectedIndex: 0),
            );
            await tester.pumpAndSettle();
            expect(find.byType(SingleChildScrollView), findsNothing);

            await tester.pumpWidget(
              app(width: 300, reparented: true, selectedIndex: 1),
            );
            await tester.pumpAndSettle();
            expect(find.byKey(barKey), findsOneWidget);

            final reassemble = tester.binding.reassembleApplication();
            await tester.pumpAndSettle();
            await reassemble;

            navigatorKey.currentState!.push<void>(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: ListView.builder(
                    controller: routeScroll,
                    itemCount: 50,
                    itemBuilder: (_, index) =>
                        SizedBox(height: 50, child: Text('Row $index')),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            for (var i = 1; i <= 5; i++) {
              routeScroll.jumpTo(i * 40.0);
              await tester.pump(const Duration(milliseconds: 16));
            }
            expect(routeScroll.offset, 200);

            navigatorKey.currentState!.pop();
            await tester.pumpAndSettle();
            expect(find.byKey(barKey), findsOneWidget);

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(tester.binding.transientCallbackCount, 0);
            expect(tester.binding.hasScheduledFrame, isFalse);
          } finally {
            semantics.dispose();
          }
        },
      );
    }
  });
}
