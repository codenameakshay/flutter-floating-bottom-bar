import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _builtKey = Key('built indicator');
const _iconKey = Key('first icon');
const _captureKey = Key('capture');
const _firstItemKey = Key('first item');
const _secondItemKey = Key('second item');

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

Future<Color> _pixelAt(WidgetTester tester, Offset position) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_captureKey),
  );
  final local = boundary.globalToLocal(position);
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = (await image.toByteData())!;
    final i = (local.dy.floor() * image.width + local.dx.floor()) * 4;
    final color = Color.fromARGB(
      data.getUint8(i + 3),
      data.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
    image.dispose();
    return color;
  }))!;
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
      'switching pill to container then changing tab smoothly animates colour '
      'and icon',
      (tester) async {
        const plain = Color(0xFF000000);
        const active = Color(0xFFFFFFFF);
        Widget app({
          required int selectedIndex,
          required BottomBarIndicator indicator,
        }) => MaterialApp(
          theme: ThemeData(
            extensions: const [
              BottomBarThemeData(
                items: BottomBarItemThemeData(
                  color: plain,
                  selectedColor: active,
                  motion: CurvedMotion(Duration(milliseconds: 200)),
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
                  children: const [
                    BottomBarItem(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                      color: plain,
                      selectedColor: active,
                    ),
                    BottomBarItem(
                      icon: Icon(Icons.search),
                      selectedIcon: Icon(Icons.saved_search),
                      label: Text('Find'),
                      color: plain,
                      selectedColor: active,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pumpWidget(
          app(selectedIndex: 0, indicator: const BottomBarIndicator.pill()),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          app(selectedIndex: 1, indicator: const BottomBarIndicator.pill()),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          app(
            selectedIndex: 1,
            indicator: const BottomBarIndicator.container(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.saved_search), findsOneWidget);
        expect(find.byIcon(Icons.search), findsNothing);
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.saved_search))).color,
          active,
        );
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.home_outlined))).color,
          plain,
        );

        await tester.pumpWidget(
          app(
            selectedIndex: 0,
            indicator: const BottomBarIndicator.container(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final midIconColor = IconTheme.of(
          tester.element(find.byIcon(Icons.home)),
        ).color!;
        expect(midIconColor.r, allOf(greaterThan(0.1), lessThan(0.9)));
        final midLabelColor = DefaultTextStyle.of(
          tester.element(find.text('Home')),
        ).style.color!;
        expect(midLabelColor.r, allOf(greaterThan(0.1), lessThan(0.9)));

        double iconOpacity(IconData icon) => tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byIcon(icon),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        final outgoing = iconOpacity(Icons.home_outlined);
        final incoming = iconOpacity(Icons.home);
        expect(outgoing, allOf(greaterThan(0), lessThan(1)));
        expect(incoming, allOf(greaterThan(0), lessThan(1)));
        expect(outgoing + incoming, closeTo(1, 1e-9));

        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.home), findsOneWidget);
        expect(find.byIcon(Icons.home_outlined), findsNothing);
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.home))).color,
          active,
        );
        expect(find.byIcon(Icons.search), findsOneWidget);
        expect(find.byIcon(Icons.saved_search), findsNothing);
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.search))).color,
          plain,
        );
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

    for (final (name, theme, indicator) in [
      ('glass preset tint', BottomBarThemeData.glass(), null),
      (
        'underline',
        const BottomBarThemeData(),
        const BottomBarIndicator.underline(),
      ),
    ]) {
      testWidgets('$name rebuilds zero items during a tab change', (
        tester,
      ) async {
        Widget app(int selectedIndex) => MaterialApp(
          theme: ThemeData(extensions: [theme]),
          home: Material(
            child: Center(
              child: SizedBox(
                width: 300,
                child: BottomBarItems(
                  selectedIndex: selectedIndex,
                  indicator: indicator,
                  children: const [
                    BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
                    BottomBarItem(
                      icon: Icon(Icons.search),
                      label: Text('Find'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pumpWidget(app(0));
        await tester.pumpAndSettle();

        await tester.pumpWidget(app(1));
        var builds = 0;
        debugOnRebuildDirtyWidget = (_, _) => builds++;
        addTearDown(() => debugOnRebuildDirtyWidget = null);
        final frames = await tester.pumpAndSettle();
        debugOnRebuildDirtyWidget = null;

        expect(frames, greaterThan(3));
        expect(builds, 0);
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    }

    testWidgets(
      'pill handles custom item colours, non-Text label, different-size '
      'selectedIcon and count badge',
      (tester) async {
        const plain = Color(0xFF455A64);
        const active = Color(0xFFFFA000);
        Widget app(int selectedIndex) => MaterialApp(
          home: Material(
            child: Center(
              child: SizedBox(
                width: 300,
                child: BottomBarItems(
                  selectedIndex: selectedIndex,
                  indicator: const BottomBarIndicator.pill(),
                  children: const [
                    BottomBarItem(
                      icon: Icon(Icons.home_outlined, size: 20),
                      selectedIcon: Icon(Icons.home, size: 30),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, size: 10),
                          SizedBox(width: 2),
                          Text('Home'),
                        ],
                      ),
                      badge: BottomBarBadge.count(3),
                      color: plain,
                      selectedColor: active,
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
        );

        await tester.pumpWidget(app(0));
        await tester.pumpAndSettle();

        expect(find.text('3'), findsOneWidget);
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.home_outlined))).color,
          plain,
        );
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.home))).color,
          active,
        );
        final labelColors = tester
            .elementList(find.text('Home'))
            .map((e) => DefaultTextStyle.of(e).style.color)
            .toSet();
        expect(labelColors, {plain, active});

        await tester.pumpWidget(app(1));
        await tester.pumpAndSettle();
        await tester.pumpWidget(app(0));
        await tester.pumpAndSettle();

        expect(find.text('3'), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);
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

    testWidgets(
      'pill indicator tracks new item geometry when rebuilt offstage and shown',
      (tester) async {
        const plain = Color(0xFF1565C0);
        const active = Color(0xFFD32F2F);
        const pill = Color(0xFF2E7D32);

        Widget solidIcon() => Builder(
          builder: (context) => SizedBox.square(
            dimension: 24,
            child: ColoredBox(color: IconTheme.of(context).color!),
          ),
        );

        Widget app({
          required bool offstage,
          required double width,
          required int selectedIndex,
        }) => MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: _captureKey,
              child: Material(
                color: Colors.white,
                child: Offstage(
                  offstage: offstage,
                  child: SizedBox(
                    width: width,
                    height: 64,
                    child: BottomBarItems(
                      selectedIndex: selectedIndex,
                      indicator: const BottomBarIndicator.pill(
                        color: pill,
                        foregroundColor: active,
                      ),
                      children: [
                        BottomBarItem(
                          key: _firstItemKey,
                          icon: solidIcon(),
                          color: plain,
                        ),
                        BottomBarItem(
                          key: _secondItemKey,
                          icon: solidIcon(),
                          color: plain,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        Future<void> expectSelectedSecond(double slotWidth) async {
          final origin = tester.getTopLeft(find.byType(BottomBarItems));
          final first = tester.getRect(find.byKey(_firstItemKey));
          final second = tester.getRect(find.byKey(_secondItemKey));
          expect(second.width, slotWidth);

          final expectedPill = const EdgeInsets.all(
            2,
          ).deflateRect(second.shift(-origin));
          expect(
            find.byType(BottomBarItems),
            paints..rrect(
              rrect: RRect.fromRectAndRadius(
                expectedPill,
                Radius.circular(expectedPill.shortestSide / 2),
              ),
              color: pill,
            ),
          );
          expect(await _pixelAt(tester, second.center), isSameColorAs(active));
          expect(await _pixelAt(tester, first.center), isSameColorAs(plain));
          expect(
            await _pixelAt(tester, Offset(second.left + 16, second.center.dy)),
            isSameColorAs(pill),
          );
          expect(
            await _pixelAt(tester, Offset(first.left + 16, first.center.dy)),
            isNot(isSameColorAs(pill)),
          );
          expect(tester.binding.hasScheduledFrame, isFalse);
          expect(tester.takeException(), isNull);
        }

        await tester.pumpWidget(
          app(offstage: false, width: 300, selectedIndex: 0),
        );
        await tester.pumpAndSettle();
        final firstBefore = tester.getRect(find.byKey(_firstItemKey));
        final secondBefore = tester.getRect(find.byKey(_secondItemKey));
        expect(firstBefore.width, 150);
        expect(
          await _pixelAt(tester, firstBefore.center),
          isSameColorAs(active),
        );
        expect(
          await _pixelAt(tester, secondBefore.center),
          isSameColorAs(plain),
        );

        await tester.pumpWidget(
          app(offstage: true, width: 400, selectedIndex: 1),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          app(offstage: false, width: 400, selectedIndex: 1),
        );
        await expectSelectedSecond(200);

        await tester.pumpWidget(
          app(offstage: true, width: 240, selectedIndex: 1),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          app(offstage: false, width: 240, selectedIndex: 1),
        );
        await expectSelectedSecond(120);
      },
    );
  });
}
