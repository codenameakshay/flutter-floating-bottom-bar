import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _builtKey = Key('built indicator');
const _iconKey = Key('first icon');
const _barKey = Key('bar');

class _Probe extends SingleChildRenderObjectWidget {
  const _Probe({required this.onLayout, required this.onPaint, super.child});

  final VoidCallback onLayout;
  final VoidCallback onPaint;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderProbe(onLayout, onPaint);
}

class _RenderProbe extends RenderProxyBox {
  _RenderProbe(this.onLayout, this.onPaint);

  final VoidCallback onLayout;
  final VoidCallback onPaint;

  @override
  void performLayout() {
    onLayout();
    super.performLayout();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    onPaint();
    super.paint(context, offset);
  }
}

final _indicators = <String, BottomBarIndicator>{
  'pill': const BottomBarIndicator.pill(),
  'tint': const BottomBarIndicator.tint(),
  'underline': const BottomBarIndicator.underline(),
  'container': const BottomBarIndicator.container(),
  'builder': BottomBarIndicator.builder(
    (_, rect, settled) => const ColoredBox(key: _builtKey, color: Colors.red),
  ),
};

Future<Color> _pixelAt(WidgetTester tester, Offset position) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_barKey),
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
  for (final MapEntry(key: name, value: indicator) in _indicators.entries) {
    testWidgets(
      'a scroll, a hide and a show lay out and paint no part of a bar '
      'with a $name indicator',
      (tester) async {
        var layouts = 0;
        var paints = 0;
        final scroll = ScrollController();
        final bar = BottomBarController();
        addTearDown(scroll.dispose);
        addTearDown(bar.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: BottomBar(
              controller: bar,
              scrollBehavior: const BottomBarScrollBehavior(
                hideOnScroll: false,
              ),
              body: ListView(
                controller: scroll,
                children: [
                  for (var i = 0; i < 100; i++)
                    SizedBox(height: 50, child: Text('Row $i')),
                ],
              ),
              child: _Probe(
                onLayout: () => layouts++,
                onPaint: () => paints++,
                child: BottomBarItems(
                  selectedIndex: 0,
                  onSelected: (_) {},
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
        await tester.pumpAndSettle();
        expect(layouts, greaterThan(0));
        expect(paints, greaterThan(0));
        layouts = paints = 0;

        for (var i = 1; i <= 10; i++) {
          scroll.jumpTo(i * 20);
          await tester.pump(const Duration(milliseconds: 16));
        }

        expect(scroll.offset, 200);
        expect((layouts, paints), (0, 0));

        bar.hide();
        expect(await tester.pumpAndSettle(), greaterThan(3));
        bar.show();
        expect(await tester.pumpAndSettle(), greaterThan(3));
        expect((layouts, paints), (0, 0));
      },
    );
  }

  group('a tab change with ink', () {
    Future<void> pumpBar(
      WidgetTester tester,
      int selected, {
      BottomBarItemThemeData theme = const BottomBarItemThemeData(),
      BottomBarLabelBehavior? labels,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [BottomBarThemeData(items: theme)]),
        home: Material(
          child: Center(
            child: SizedBox(
              width: 300,
              child: BottomBarItems(
                selectedIndex: selected,
                indicator: const BottomBarIndicator.pill(),
                labelBehavior: labels,
                children: const [
                  BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
                  BottomBarItem(icon: Icon(Icons.search), label: Text('Find')),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    for (final (name, theme) in [
      ('no theme', const BottomBarItemThemeData()),
      ('the glass preset', BottomBarThemeData.glass().items!),
      ('the pill preset', BottomBarThemeData.pill().items!),
    ]) {
      testWidgets(
        'builds no item again while the indicator moves, with $name',
        (tester) async {
          await pumpBar(tester, 0, theme: theme);
          await tester.pumpAndSettle();
          await pumpBar(tester, 1, theme: theme);
          var builds = 0;
          debugOnRebuildDirtyWidget = (element, _) => builds++;
          addTearDown(() => debugOnRebuildDirtyWidget = null);
          final frames = await tester.pumpAndSettle();
          debugOnRebuildDirtyWidget = null;
          expect(frames, greaterThan(3));
          expect(builds, 0);
        },
      );
    }

    testWidgets('still animates what the theme and the label behavior ask '
        'for', (tester) async {
      Future<(double, double)> midAndEnd(
        double Function() measure, {
        BottomBarItemThemeData theme = const BottomBarItemThemeData(),
        BottomBarLabelBehavior? labels,
      }) async {
        await pumpBar(tester, 0, theme: theme, labels: labels);
        await tester.pumpAndSettle();
        await pumpBar(tester, 1, theme: theme, labels: labels);
        await tester.pump(const Duration(milliseconds: 80));
        final mid = measure();
        await tester.pumpAndSettle();
        return (mid, measure());
      }

      double icon() => tester.getSize(find.byIcon(Icons.search).first).width;
      double label() => tester.getSize(find.text('Find').first).height;

      final (midIcon, endIcon) = await midAndEnd(
        icon,
        theme: const BottomBarItemThemeData(iconSize: 20, selectedIconSize: 32),
      );
      expect(midIcon, allOf(greaterThan(20), lessThan(32)));
      expect(endIcon, 32);

      final (midLabel, endLabel) = await midAndEnd(
        label,
        theme: const BottomBarItemThemeData(
          labelStyle: TextStyle(fontSize: 10, height: 1),
          selectedLabelStyle: TextStyle(fontSize: 14, height: 1),
        ),
      );
      expect(midLabel, allOf(greaterThan(10), lessThan(14)));
      expect(endLabel, 14);

      double shown() => tester
          .widgetList<Opacity>(
            find.ancestor(
              of: find.text('Find').first,
              matching: find.byType(Opacity),
            ),
          )
          .first
          .opacity;
      final (midShown, endShown) = await midAndEnd(
        shown,
        labels: BottomBarLabelBehavior.onlySelected,
      );
      expect(midShown, allOf(greaterThan(0), lessThan(1)));
      expect(endShown, 1);
    });
  });

  group('an item moved out of sight of the row', () {
    Future<void> pumpBar(
      WidgetTester tester,
      BottomBarIndicator indicator,
      Widget Function(Widget item) wrap,
    ) => tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Center(
            child: RepaintBoundary(
              key: _barKey,
              child: SizedBox(
                width: 300,
                height: 80,
                child: BottomBarItems(
                  selectedIndex: 0,
                  indicator: indicator,
                  children: [
                    wrap(
                      const BottomBarItem(
                        icon: SizedBox(key: _iconKey, width: 24, height: 24),
                      ),
                    ),
                    const BottomBarItem(icon: Icon(Icons.search)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> expectUnderlined(WidgetTester tester, Rect icon) async {
      expect(
        await _pixelAt(tester, icon.bottomCenter + const Offset(0, 5.5)),
        isSameColorAs(Colors.red),
      );
    }

    testWidgets('by a transform between two repaint boundaries takes the '
        'indicator along in the same frame', (tester) async {
      final offset = ValueNotifier(Offset.zero);
      addTearDown(offset.dispose);
      Widget wrap(Widget item) => RepaintBoundary(
        child: ValueListenableBuilder(
          valueListenable: offset,
          builder: (_, offset, child) =>
              Transform.translate(offset: offset, child: child),
          child: RepaintBoundary(child: item),
        ),
      );
      const underline = BottomBarIndicator.underline(color: Colors.red);

      await pumpBar(tester, underline, wrap);
      final start = tester.getRect(find.byKey(_iconKey).first);
      await expectUnderlined(tester, start);
      offset.value = const Offset(30, 6);
      await tester.pump();
      final moved = tester.getRect(find.byKey(_iconKey).first);
      expect(moved, start.shift(const Offset(30, 6)));
      await expectUnderlined(tester, moved);

      await pumpBar(tester, _indicators['builder']!, wrap);
      offset.value = const Offset(-20, 3);
      await tester.pump();
      expect(
        tester.getRect(find.byKey(_builtKey)),
        tester.getRect(find.byKey(_iconKey)),
      );
    });

    testWidgets('by its own layout takes the underline along in the same '
        'frame', (tester) async {
      final alignment = ValueNotifier(Alignment.topLeft);
      addTearDown(alignment.dispose);
      await pumpBar(
        tester,
        const BottomBarIndicator.underline(color: Colors.red),
        (item) => RepaintBoundary(
          child: SizedBox(
            width: 140,
            height: 70,
            child: ValueListenableBuilder(
              valueListenable: alignment,
              builder: (_, alignment, child) =>
                  Align(alignment: alignment, child: child),
              child: SizedBox(width: 60, height: 50, child: item),
            ),
          ),
        ),
      );
      final start = tester.getRect(find.byKey(_iconKey).first);
      await expectUnderlined(tester, start);
      alignment.value = Alignment.topRight;
      await tester.pump();
      final moved = tester.getRect(find.byKey(_iconKey).first);
      expect(moved.left, greaterThan(start.left + 20));
      await expectUnderlined(tester, moved);
    });
  });
}
