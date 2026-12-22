import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _screen = Size(390, 844);

void _setViewport(WidgetTester tester, [Size size = _screen]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app({
  required Widget child,
  Widget? leading,
  Widget? trailing,
  Widget? accessory,
  Widget body = const SizedBox.expand(),
  BottomBarController? controller,
  BottomBarLayout? layout,
  BottomBarThemeData? theme,
  ThemeData? appTheme,
  EdgeInsets inset = EdgeInsets.zero,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  Widget home = BottomBar(
    controller: controller,
    layout: layout,
    theme: theme,
    leading: leading,
    trailing: trailing,
    accessory: accessory,
    body: body,
    child: child,
  );
  if (appTheme != null) {
    home = Theme(data: appTheme, child: home);
  }
  return MaterialApp(
    builder: (context, home) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: inset,
        viewPadding: inset,
        textScaler: TextScaler.linear(textScale),
      ),
      child: Directionality(textDirection: direction, child: home!),
    ),
    home: home,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required Widget child,
  Widget? leading,
  Widget? trailing,
  Widget? accessory,
  Widget body = const SizedBox.expand(),
  BottomBarController? controller,
  BottomBarLayout? layout,
  BottomBarThemeData? theme,
  EdgeInsets inset = EdgeInsets.zero,
  double textScale = 1,
  Size size = _screen,
  TextDirection direction = TextDirection.ltr,
}) async {
  _setViewport(tester, size);
  await tester.pumpWidget(
    _app(
      controller: controller,
      layout: layout,
      theme: theme,
      leading: leading,
      trailing: trailing,
      accessory: accessory,
      body: body,
      inset: inset,
      textScale: textScale,
      direction: direction,
      child: child,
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

RenderBox _indicatorTrack(WidgetTester tester, {Finder? of}) {
  if (of != null) {
    RenderBox? found;
    void visit(RenderObject node) {
      if (found != null) return;
      if (node.runtimeType.toString() == 'RenderIndicatorTrack') {
        found = node as RenderBox;
        return;
      }
      node.visitChildren(visit);
    }

    visit(tester.renderObject(of));
    return found!;
  }
  return tester.allRenderObjects.firstWhere(
        (o) => o.runtimeType.toString() == 'RenderIndicatorTrack',
      )
      as RenderBox;
}

/// The painted rect of the row's underline or dot, in track coordinates.
Rect _localIndicatorRect(WidgetTester tester, {Finder? of}) {
  final track = _indicatorTrack(tester, of: of);
  final shapes = <RRect>[];
  expect(
    track,
    paints..everything((method, arguments) {
      if (method == #drawRRect) shapes.add(arguments.first as RRect);
      return true;
    }),
  );
  return shapes.first.outerRect;
}

/// The painted rect of the row's underline or dot, on screen.
Rect _indicatorRect(WidgetTester tester, {Finder? of}) => _localIndicatorRect(
  tester,
  of: of,
).shift(_indicatorTrack(tester, of: of).localToGlobal(Offset.zero));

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
        (
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 120, maxWidth: 120),
            child: const Align(child: BottomBarItem(icon: bag)),
          ),
          120.0,
        ),
        (
          const SizedBox(
            width: 120,
            child: Align(child: BottomBarItem(icon: bag)),
          ),
          120.0,
        ),
      ]) {
        await _pump(tester, trailing: piece, child: _row());
        expect(tester.getSize(find.byType(BottomBarItem).last).width, width);
      }
    });

    for (final direction in TextDirection.values) {
      testWidgets(
        'aligns label within a fixed SizedBox width like ConstrainedBox, '
        '${direction.name}',
        (tester) async {
          for (final label in const <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('Bag'),
            ),
            Text('Bag', textAlign: TextAlign.start),
          ]) {
            final item = BottomBarItem(icon: bag, label: label);
            await _pump(
              tester,
              direction: direction,
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 120, maxWidth: 120),
                child: item,
              ),
              child: _row(),
            );
            final reference = tester.getRect(find.text('Bag'));
            final refItem = tester.getRect(find.byType(BottomBarItem).last);

            await _pump(
              tester,
              direction: direction,
              trailing: SizedBox(width: 120, child: item),
              child: _row(),
            );
            final actual = tester.getRect(find.text('Bag'));
            final actualItem = tester.getRect(find.byType(BottomBarItem).last);

            expect(actual.width, closeTo(reference.width, 0.01));
            if (direction == TextDirection.ltr) {
              expect(actual.left, closeTo(actualItem.left + 8, 0.01));
              expect(reference.left, closeTo(refItem.left + 8, 0.01));
            } else {
              expect(actual.right, closeTo(actualItem.right - 8, 0.01));
              expect(reference.right, closeTo(refItem.right - 8, 0.01));
            }
          }
        },
      );
    }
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

    const toggleIndicators = {
      'underline': BottomBarIndicator.underline(),
      'dot': BottomBarIndicator.dot(),
    };

    for (final MapEntry(key: name, value: indicator)
        in toggleIndicators.entries) {
      testWidgets(
        '$name updates immediately when BottomBar.layout toggles docked',
        (tester) async {
          _setViewport(tester);
          const docked = BottomBarLayout.docked();
          final pairs = [
            (
              const BottomBarLayout(width: double.infinity, offset: 0),
              docked,
              null,
            ),
            (
              docked.copyWith(docked: false),
              docked,
              const BottomBarThemeData(
                barDecoration: BoxDecoration(color: Color(0xFFFFFFFF)),
              ),
            ),
          ];
          for (final (floating, dockedLayout, barTheme) in pairs) {
            final row = _row(indicator: indicator);
            for (final layout in [floating, dockedLayout, floating]) {
              await tester.pumpWidget(
                _app(layout: layout, theme: barTheme, child: row),
              );
              final item = tester.getRect(find.byType(BottomBarItem).first);
              final rect = _indicatorRect(tester);
              if (layout.docked) {
                expect(rect.bottom, lessThanOrEqualTo(_screen.height));
              } else {
                expect(rect.top, closeTo(item.bottom, 0.01));
              }
            }
          }
        },
      );

      testWidgets(
        '$name updates immediately when BottomBar.theme toggles docked',
        (tester) async {
          _setViewport(tester);
          const floating = BottomBarThemeData(
            layout: BottomBarLayout(width: double.infinity, offset: 0),
          );
          const docked = BottomBarThemeData(layout: BottomBarLayout.docked());
          final row = _row(indicator: indicator);
          for (final barTheme in [floating, docked, floating]) {
            await tester.pumpWidget(_app(theme: barTheme, child: row));
            final item = tester.getRect(find.byType(BottomBarItem).first);
            final rect = _indicatorRect(tester);
            if (barTheme.layout!.docked) {
              expect(rect.bottom, lessThanOrEqualTo(_screen.height));
            } else {
              expect(rect.top, closeTo(item.bottom, 0.01));
            }
          }
        },
      );

      testWidgets(
        '$name updates from ThemeData extension and across a nested Theme',
        (tester) async {
          _setViewport(tester);
          const floating = BottomBarLayout(width: double.infinity, offset: 0);
          const docked = BottomBarLayout.docked();
          final row = _row(indicator: indicator);
          for (final layout in [floating, docked, floating]) {
            await tester.pumpWidget(
              _app(
                appTheme: ThemeData(
                  extensions: [BottomBarThemeData(layout: layout)],
                ),
                child: row,
              ),
            );
            final item = tester.getRect(find.byType(BottomBarItem).first);
            final rect = _indicatorRect(tester);
            if (layout.docked) {
              expect(rect.bottom, lessThanOrEqualTo(_screen.height));
            } else {
              expect(rect.top, closeTo(item.bottom, 0.01));
            }
          }

          final nested = Theme(
            data: ThemeData(),
            child: _row(indicator: indicator),
          );
          for (final layout in [docked, floating, docked]) {
            await tester.pumpWidget(
              _app(
                appTheme: ThemeData(
                  extensions: [BottomBarThemeData(layout: layout)],
                ),
                child: nested,
              ),
            );
            final item = tester.getRect(find.byType(BottomBarItem).first);
            final rect = _indicatorRect(tester);
            if (layout.docked) {
              expect(rect.bottom, lessThanOrEqualTo(_screen.height));
            } else {
              expect(rect.top, closeTo(item.bottom, 0.01));
            }
          }
        },
      );
    }

    for (final MapEntry(key: name, value: indicator)
        in toggleIndicators.entries) {
      testWidgets('$name keeps its local floor while minimizing', (
        tester,
      ) async {
        final controller = BottomBarController();
        addTearDown(controller.dispose);
        await _pump(
          tester,
          controller: controller,
          layout: const BottomBarLayout.docked(),
          child: _row(indicator: indicator),
        );
        final restingTop = _localIndicatorRect(tester).top;

        controller.minimize();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));

        expect(_localIndicatorRect(tester).top, closeTo(restingTop, 0.01));
      });

      testWidgets(
        '$name keeps its local floor during BottomBarSwitcher morph',
        (tester) async {
          await _pump(
            tester,
            layout: const BottomBarLayout.docked(),
            child: BottomBarSwitcher(child: _row(indicator: indicator)),
          );
          final restingTop = _localIndicatorRect(tester).top;

          await tester.pumpWidget(
            _app(
              layout: const BottomBarLayout.docked(),
              child: const BottomBarSwitcher(
                child: SizedBox(height: 32, width: 390),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 80));
          expect(_localIndicatorRect(tester).top, closeTo(restingTop, 0.01));

          await tester.pump(const Duration(milliseconds: 40));
          expect(_localIndicatorRect(tester).top, closeTo(restingTop, 0.01));
        },
      );

      testWidgets('$name floor survives a singular transform', (tester) async {
        await _pump(
          tester,
          layout: const BottomBarLayout.docked(),
          child: Transform.scale(scale: 0, child: _row(indicator: indicator)),
        );
        expect(_localIndicatorRect(tester).top, greaterThanOrEqualTo(0));
      });
    }

    testWidgets(
      'dot in a vertical BottomBarItems is not clamped in a docked bar',
      (tester) async {
        await _pump(
          tester,
          layout: const BottomBarLayout.docked(),
          child: SizedBox(
            height: 120,
            child: BottomBarItems(
              direction: Axis.vertical,
              selectedIndex: 4,
              onSelected: (_) {},
              indicator: const BottomBarIndicator.dot(),
              children: [
                for (var i = 0; i < 5; i++)
                  BottomBarItem(
                    icon: const Icon(Icons.circle),
                    label: Text('Tab $i'),
                  ),
              ],
            ),
          ),
        );
        final track = _indicatorTrack(tester);
        final item = tester.renderObject<RenderBox>(
          find.byType(BottomBarItem).at(4),
        );
        final itemRect = MatrixUtils.transformRect(
          item.getTransformTo(track),
          Offset.zero & item.size,
        );
        expect(_localIndicatorRect(tester).top, closeTo(itemRect.bottom, 0.01));
      },
    );

    testWidgets(
      'underline and dot stay below the item in a vertical scroll view or '
      'FittedBox inside a docked bar',
      (tester) async {
        for (final indicator in toggleIndicators.values) {
          final controller = ScrollController(initialScrollOffset: 200);
          addTearDown(controller.dispose);
          await _pump(
            tester,
            layout: const BottomBarLayout.docked(),
            child: SizedBox(
              height: 60,
              child: SingleChildScrollView(
                controller: controller,
                child: Column(
                  children: [
                    const SizedBox(height: 200),
                    _row(indicator: indicator),
                  ],
                ),
              ),
            ),
          );
          var track = _indicatorTrack(tester);
          var item = tester.renderObject<RenderBox>(
            find.byType(BottomBarItem).first,
          );
          var itemRect = MatrixUtils.transformRect(
            item.getTransformTo(track),
            Offset.zero & item.size,
          );
          expect(
            _localIndicatorRect(tester).top,
            closeTo(itemRect.bottom, 0.01),
          );

          await _pump(
            tester,
            layout: const BottomBarLayout.docked(),
            child: SizedBox(
              height: 40,
              child: FittedBox(
                child: SizedBox(width: 390, child: _row(indicator: indicator)),
              ),
            ),
          );
          track = _indicatorTrack(tester);
          item = tester.renderObject<RenderBox>(
            find.byType(BottomBarItem).first,
          );
          itemRect = MatrixUtils.transformRect(
            item.getTransformTo(track),
            Offset.zero & item.size,
          );
          expect(
            _localIndicatorRect(tester).top,
            closeTo(itemRect.bottom, 0.01),
          );
        }
      },
    );

    testWidgets(
      'underline and dot stay on screen in a scrolling horizontal row inside '
      'a docked bar',
      (tester) async {
        for (final indicator in toggleIndicators.values) {
          await _pump(
            tester,
            layout: const BottomBarLayout.docked(),
            child: BottomBarItems(
              selectedIndex: 0,
              onSelected: (_) {},
              indicator: indicator,
              children: [
                for (var i = 0; i < 12; i++)
                  BottomBarItem(
                    icon: const Icon(Icons.circle),
                    label: Text('Tab $i'),
                  ),
              ],
            ),
          );
          expect(
            _indicatorRect(tester).bottom,
            lessThanOrEqualTo(_screen.height),
          );
        }
      },
    );

    testWidgets(
      'underline and dot stay on screen under a parent that shifts its child '
      'without BoxParentData',
      (tester) async {
        for (final indicator in toggleIndicators.values) {
          await _pump(
            tester,
            layout: const BottomBarLayout.docked(),
            child: _BottomShiftWithoutBoxParentData(
              extraTop: 24,
              child: _row(indicator: indicator),
            ),
          );
          final rect = _indicatorRect(tester);
          expect(rect.bottom, lessThanOrEqualTo(_screen.height));
        }
      },
    );
  });
}

/// Shifts its child down by [extraTop] without storing the offset in
/// [BoxParentData].
class _BottomShiftWithoutBoxParentData extends SingleChildRenderObjectWidget {
  const _BottomShiftWithoutBoxParentData({
    required this.extraTop,
    required super.child,
  });

  final double extraTop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBottomShiftWithoutBoxParentData(extraTop);
}

class _RenderBottomShiftWithoutBoxParentData extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  _RenderBottomShiftWithoutBoxParentData(this.extraTop);

  final double extraTop;

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! ParentData) child.parentData = ParentData();
  }

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(
      Size(child!.size.width, child!.size.height + extraTop),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(0, extraTop, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.paintChild(child!, offset + Offset(0, extraTop));
  }
}
