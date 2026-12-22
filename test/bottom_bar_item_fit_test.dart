import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _screen = Size(390, 844);

Future<void> _pump(
  WidgetTester tester, {
  required Widget child,
  Widget? leading,
  Widget? trailing,
  BottomBarLayout? layout,
  EdgeInsets inset = EdgeInsets.zero,
  double textScale = 1,
  Size size = _screen,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, home) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: inset,
          viewPadding: inset,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Directionality(textDirection: direction, child: home!),
      ),
      home: BottomBar(
        layout: layout,
        leading: leading,
        trailing: trailing,
        body: const SizedBox.expand(),
        child: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _row({
  BottomBarIndicator? indicator,
  int selectedIndex = 0,
  BottomBarLabelBehavior? labelBehavior,
}) => BottomBarItems(
  selectedIndex: selectedIndex,
  onSelected: (_) {},
  indicator: indicator,
  labelBehavior: labelBehavior,
  children: const [
    BottomBarItem(icon: Icon(Icons.explore), label: Text('Explore')),
    BottomBarItem(icon: Icon(Icons.luggage), label: Text('Trips')),
    BottomBarItem(icon: Icon(Icons.favorite), label: Text('Saved')),
  ],
);

/// The painted rect of the row's underline or dot, on screen.
Rect _indicatorRect(WidgetTester tester) {
  final track = tester.allRenderObjects.firstWhere(
    (o) => o.runtimeType.toString() == 'RenderIndicatorTrack',
  );
  final shapes = <RRect>[];
  expect(
    track,
    paints..everything((method, arguments) {
      if (method == #drawRRect) shapes.add(arguments.first as RRect);
      return true;
    }),
  );
  return shapes.first.outerRect.shift(
    (track as RenderBox).localToGlobal(Offset.zero),
  );
}

void main() {
  group('an item beside the pill', () {
    const bag = Icon(Icons.shopping_bag);
    const items = {
      'icon only': BottomBarItem(icon: bag, tooltip: 'Bag'),
      'labelled': BottomBarItem(icon: bag, label: Text('Bag')),
      'custom label': BottomBarItem(
        icon: bag,
        label: SizedBox.square(dimension: 9),
      ),
      'padded': Padding(
        padding: EdgeInsets.all(4),
        child: BottomBarItem(icon: bag, label: Text('Bag')),
      ),
    };
    for (final MapEntry(key: name, value: item) in items.entries) {
      for (final leading in [false, true]) {
        testWidgets('$name keeps its own width, leading=$leading', (
          tester,
        ) async {
          await _pump(
            tester,
            leading: leading ? item : null,
            trailing: leading ? null : item,
            child: _row(),
          );

          final piece = tester.getSize(
            leading
                ? find.byType(BottomBarItem).first
                : find.byType(BottomBarItem).last,
          );
          expect(piece.width, lessThan(80));
          expect(piece.width, greaterThanOrEqualTo(48));
          expect(
            tester.getSize(find.byType(BottomBarItems)).width,
            greaterThan(200),
          );
        });
      }
    }

    testWidgets('still fills a width it is given', (tester) async {
      for (final (piece, width) in [
        (const SizedBox(width: 90, child: BottomBarItem(icon: bag)), 90.0),
        (
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 80),
            child: const BottomBarItem(icon: bag, label: Text('Bag')),
          ),
          80.0,
        ),
      ]) {
        await _pump(tester, trailing: piece, child: _row());
        expect(tester.getSize(find.byType(BottomBarItem).last).width, width);
      }
    });
  });

  testWidgets('an item outside a row still fills the width it gets', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              child: Column(
                children: [
                  BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(BottomBarItem)).width, 200);
  });

  for (final indicator in const [
    BottomBarIndicator.tint(color: Color(0x33FFFFFF)),
    BottomBarIndicator.pill(),
    BottomBarIndicator.underline(),
  ]) {
    testWidgets('both label copies line up in a tight slot at 2x text: '
        '${indicator.runtimeType}', (tester) async {
      await _pump(
        tester,
        size: const Size(320, 640),
        textScale: 2,
        leading: const SizedBox(width: 48),
        trailing: const SizedBox(width: 48),
        child: _row(indicator: indicator),
      );

      final copies = [
        for (final element in find.text('Explore').evaluate())
          () {
            RenderObject text = element.renderObject!;
            while (text is! RenderParagraph) {
              text = (text as RenderObjectWithChildMixin).child!;
            }
            return MatrixUtils.transformRect(
              text.getTransformTo(null),
              Offset.zero & text.size,
            );
          }(),
      ];
      expect(copies, hasLength(2));
      expect(copies[1].left, closeTo(copies[0].left, 0.01));
      expect(copies[1].top, closeTo(copies[0].top, 0.01));
      expect(copies[1].right, closeTo(copies[0].right, 0.01));
      expect(copies[1].bottom, closeTo(copies[0].bottom, 0.01));
    });
  }

  group('a short bar', () {
    for (final height in [16.0, 24.0, 40.0]) {
      for (final selected in [null, 0]) {
        testWidgets('of $height fits an item, selectedIndex=$selected', (
          tester,
        ) async {
          await _pump(
            tester,
            child: SizedBox(
              height: height,
              child: BottomBarItems(
                selectedIndex: selected,
                indicator: const BottomBarIndicator.pill(),
                children: const [
                  BottomBarItem(
                    icon: Icon(Icons.inbox),
                    badge: BottomBarBadge.count(3),
                  ),
                  BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
                ],
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final bar = tester.getRect(find.byType(BottomBarItems));
          expect(bar.height, height);
          final icon = tester.getRect(find.byIcon(Icons.inbox).first);
          expect(icon.size, const Size.square(24));
          expect(icon.center.dy, closeTo(bar.center.dy, 0.01));
        });
      }
    }
  });

  group('underline and dot', () {
    const indicators = {
      'underline': BottomBarIndicator.underline(),
      'dot': BottomBarIndicator.dot(),
      'thick underline': BottomBarIndicator.underline(thickness: 5),
    };
    for (final MapEntry(key: name, value: indicator) in indicators.entries) {
      for (final direction in TextDirection.values) {
        testWidgets(
          '$name stays on screen in a docked bar with no bottom inset, '
          '${direction.name}',
          (tester) async {
            await _pump(
              tester,
              layout: const BottomBarLayout.docked(),
              direction: direction,
              child: _row(indicator: indicator),
            );
            final rect = _indicatorRect(tester);
            expect(rect.bottom, lessThanOrEqualTo(_screen.height));
            expect(rect.height, greaterThan(0));
          },
        );
      }
    }

    testWidgets('move up when the bottom inset goes away', (tester) async {
      final row = _row(indicator: const BottomBarIndicator.dot());
      for (final inset in [34.0, 0.0, 34.0]) {
        await _pump(
          tester,
          layout: const BottomBarLayout.docked(),
          inset: EdgeInsets.only(bottom: inset),
          child: row,
        );
        final item = tester.getRect(find.byType(BottomBarItem).first);
        expect(
          _indicatorRect(tester).top,
          closeTo(item.bottom - (inset == 0 ? 6 : 0), 0.01),
        );
      }
    });

    testWidgets('keep their gap where there is room below', (tester) async {
      for (final (layout, inset) in const [
        (BottomBarLayout.docked(), EdgeInsets.only(bottom: 34)),
        (BottomBarLayout(), EdgeInsets.zero),
        (BottomBarLayout(alignment: Alignment.topCenter), EdgeInsets.zero),
      ]) {
        for (final indicator in indicators.values) {
          await _pump(
            tester,
            layout: layout,
            inset: inset,
            child: _row(indicator: indicator),
          );
          final item = tester.getRect(find.byType(BottomBarItem).first);
          // The item's own padding below its label is 4, the same as the gap.
          expect(_indicatorRect(tester).top, closeTo(item.bottom, 0.01));
        }
      }
    });
  });
}
