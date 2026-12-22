import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar/src/internal/bar_group.dart';
import 'package:flutter_floating_bottom_bar/src/internal/bar_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'bar_group_test.dart' show pumpBar;

void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'raised group leaves gaps and space above sides clear $direction',
      (tester) async {
        var bodyTaps = 0;
        var actionTaps = 0;
        await pumpBar(
          tester,
          direction: direction,
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => bodyTaps++,
            child: const SizedBox.expand(),
          ),
          child: BottomBarItems(
            selectedIndex: 0,
            onSelected: (_) {},
            centerAction: BottomBarCenterAction(
              icon: const Icon(Icons.add),
              tooltip: 'Create',
              style: BottomBarCenterActionStyle.raised,
              onPressed: () => actionTaps++,
            ),
            children: const [
              BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
              BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
            ],
          ),
        );
        final leading = tester.getRect(find.byKey(const ValueKey('leading')));
        final pill = tester.getRect(find.byKey(const ValueKey('pill')));
        final trailing = tester.getRect(find.byKey(const ValueKey('trailing')));
        for (final side in [leading, trailing]) {
          await tester.tapAt(Offset(side.center.dx, pill.top + 1));
          final gapX = side.center.dx < pill.center.dx
              ? (side.right + pill.left) / 2
              : (pill.right + side.left) / 2;
          await tester.tapAt(Offset(gapX, side.center.dy));
        }
        await tester.pump();
        expect(bodyTaps, 4);
        await tester.tap(find.byIcon(Icons.add));
        await tester.pump();
        expect(actionTaps, 1);
      },
    );
  }

  testWidgets('ungrouped pill preserves incoming minimum height', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox.expand(
          child: BarGroup(
            pillIndex: 0,
            spacing: 8,
            children: [SizedBox(key: Key('pill'), height: 50)],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('pill'))), const Size(800, 600));
  });

  testWidgets('group supports dry layout and intrinsic measurement', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 300,
            child: BarGroup(
              pillIndex: 1,
              spacing: 8,
              children: [
                SizedBox(width: 40, height: 30),
                SizedBox(width: 200, height: 50),
                SizedBox(width: 60, height: 30),
              ],
            ),
          ),
        ),
      ),
    );
    final group = tester.renderObject<RenderBarGroup>(find.byType(BarGroup));
    expect(group.getDryLayout(const BoxConstraints(maxWidth: 300)), group.size);
    expect(group.getMinIntrinsicHeight(300), 50);
    expect(group.getMaxIntrinsicHeight(300), 50);
    expect(group.getMinIntrinsicHeight(double.infinity), 50);
    expect(group.getMaxIntrinsicHeight(double.infinity), 50);
    expect(group.getDryLayout(const BoxConstraints()), const Size(326, 50));
    expect(group.getMinIntrinsicWidth(50), 326);
    expect(group.getMaxIntrinsicWidth(50), 326);
  });
  testWidgets('side pieces follow runtime pill height including zero', (
    tester,
  ) async {
    for (final height in [50.0, 80.0, 0.0]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 300,
              child: BarGroup(
                pillIndex: 1,
                spacing: 8,
                children: [
                  const SizedBox(key: Key('side'), width: 40),
                  SizedBox(key: const Key('main'), height: height),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const Key('side'))).height, height);
      expect(tester.getSize(find.byKey(const Key('main'))).height, height);
      expect(tester.takeException(), isNull);
    }
  });
  for (final height in [100.0, 10.0, 0.0]) {
    testWidgets('raised surface has nonnegative side height at $height', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 300,
              height: height,
              child: BarGroup(
                pillIndex: 1,
                spacing: 8,
                children: [
                  const BarSurface(
                    key: Key('side'),
                    child: SizedBox(width: 40),
                  ),
                  BarSurface(
                    key: const Key('main'),
                    child: BottomBarCenterAction(
                      tooltip: 'Create',
                      icon: const Icon(Icons.add),
                      style: BottomBarCenterActionStyle.raised,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final group = tester.renderObject<RenderBarGroup>(find.byType(BarGroup));
      final pill = tester.renderObject<RenderBarSurface>(
        find.byKey(const Key('main')),
      );
      expect(pill.barHeight, greaterThanOrEqualTo(0));
      expect(
        tester.getSize(find.byKey(const Key('side'))).height,
        pill.barHeight,
      );
      expect(
        group.getDryLayout(BoxConstraints.tightFor(width: 300, height: height)),
        group.size,
      );
    });
  }
  testWidgets('an empty group occupies only its minimum constraints', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 300,
            child: BarGroup(pillIndex: 0, spacing: 8, children: []),
          ),
        ),
      ),
    );
    final group = tester.renderObject<RenderBarGroup>(find.byType(BarGroup));
    expect(group.size, const Size(300, 0));
    expect(group.getDryLayout(const BoxConstraints()), Size.zero);
    expect(group.getMinIntrinsicWidth(0), 0);
    expect(group.getMaxIntrinsicWidth(0), 0);
    expect(group.getMinIntrinsicHeight(0), 0);
    expect(group.getMaxIntrinsicHeight(0), 0);
  });

  testWidgets(
    '2-cycle oscillating row detects the cycle quickly instead of running 21 passes',
    (tester) async {
      var layoutCount = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 300,
              child: BarGroup(
                pillIndex: 1,
                spacing: 8,
                children: [
                  const SizedBox(key: Key('leading')),
                  _WidthDependentPill(
                    heightForWidth: (maxWidth) => maxWidth > 150 ? 100.0 : 50.0,
                    onLayout: () => layoutCount++,
                  ),
                  const SizedBox(key: Key('trailing')),
                ],
              ),
            ),
          ),
        ),
      );
      final group = tester.renderObject<RenderBarGroup>(find.byType(BarGroup));
      final leading = tester.getRect(find.byKey(const Key('leading')));
      final trailing = tester.getRect(find.byKey(const Key('trailing')));

      expect(layoutCount, lessThanOrEqualTo(4));
      expect(trailing.right - leading.left, lessThanOrEqualTo(300));
      final initialSize = group.size;
      expect(initialSize.height, 50);

      layoutCount = 0;
      group.markNeedsLayout();
      await tester.pump();

      expect(layoutCount, lessThanOrEqualTo(3));
      expect(group.size, initialSize);
    },
  );

  testWidgets(
    '3-cycle oscillating row never overflows and never oscillates across frames',
    (tester) async {
      var layoutCount = 0;
      double heightForWidth(double maxWidth) => maxWidth <= 100
          ? 50.0
          : maxWidth <= 150
          ? 100.0
          : maxWidth <= 200
          ? 75.0
          : 50.0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 300,
              child: BarGroup(
                pillIndex: 1,
                spacing: 8,
                children: [
                  const SizedBox(key: Key('leading')),
                  _WidthDependentPill(
                    heightForWidth: heightForWidth,
                    onLayout: () => layoutCount++,
                  ),
                  const SizedBox(key: Key('trailing')),
                ],
              ),
            ),
          ),
        ),
      );
      final group = tester.renderObject<RenderBarGroup>(find.byType(BarGroup));
      final leading = tester.getRect(find.byKey(const Key('leading')));
      final trailing = tester.getRect(find.byKey(const Key('trailing')));

      expect(layoutCount, lessThanOrEqualTo(5));
      expect(trailing.right - leading.left, lessThanOrEqualTo(300));
      final firstHeight = group.size.height;
      expect(firstHeight, 50);

      layoutCount = 0;
      group.markNeedsLayout();
      await tester.pump();

      expect(group.size.height, firstHeight);
      expect(layoutCount, lessThanOrEqualTo(4));
    },
  );

  testWidgets(
    'computeDryLayout is pure and resizing back does not trap a 2-fixed-point row',
    (tester) async {
      double heightForWidth(double maxWidth) => maxWidth < 180 ? 80.0 : 50.0;

      Widget buildGroup(double width) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: width,
            child: BarGroup(
              pillIndex: 1,
              spacing: 8,
              children: [
                const SizedBox(),
                _WidthDependentPill(heightForWidth: heightForWidth),
                const SizedBox(),
              ],
            ),
          ),
        ),
      );

      await tester.pumpWidget(buildGroup(300));
      final group = tester.renderObject<RenderBarGroup>(find.byType(BarGroup));
      final dry300Before = group.getDryLayout(
        const BoxConstraints(maxWidth: 300),
      );
      expect(dry300Before.height, 50);
      expect(dry300Before, group.size);

      await tester.pumpWidget(buildGroup(250));
      expect(group.size.height, 80);
      expect(
        group.getDryLayout(const BoxConstraints(maxWidth: 300)),
        dry300Before,
      );

      await tester.pumpWidget(buildGroup(300));
      expect(group.size, dry300Before);
    },
  );

  testWidgets(
    'computeDryLayout matches performLayout with hasAccessory when minHeight exceeds row height',
    (tester) async {
      const constraints = BoxConstraints(
        minWidth: 300,
        maxWidth: 300,
        minHeight: 120,
        maxHeight: 200,
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: ConstrainedBox(
              constraints: constraints,
              child: const BarGroup(
                pillIndex: 1,
                spacing: 8,
                hasAccessory: true,
                children: [
                  SizedBox(width: 40),
                  SizedBox(height: 50),
                  SizedBox(width: 40),
                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      );
      final group = tester.renderObject<RenderBarGroup>(find.byType(BarGroup));
      expect(group.size, const Size(300, 120));
      expect(group.getDryLayout(constraints), group.size);
    },
  );
}

class _WidthDependentPill extends SingleChildRenderObjectWidget {
  const _WidthDependentPill({required this.heightForWidth, this.onLayout});

  final double Function(double maxWidth) heightForWidth;
  final VoidCallback? onLayout;

  @override
  _RenderWidthDependentPill createRenderObject(BuildContext context) =>
      _RenderWidthDependentPill(
        heightForWidth: heightForWidth,
        onLayout: onLayout,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWidthDependentPill renderObject,
  ) {
    renderObject
      ..heightForWidth = heightForWidth
      ..onLayout = onLayout;
  }
}

class _RenderWidthDependentPill extends RenderProxyBox {
  _RenderWidthDependentPill({required this._heightForWidth, this.onLayout});

  double Function(double maxWidth) _heightForWidth;
  set heightForWidth(double Function(double maxWidth) value) {
    if (_heightForWidth == value) return;
    _heightForWidth = value;
    markNeedsLayout();
  }

  VoidCallback? onLayout;

  Size _sizeFor(BoxConstraints constraints) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : constraints.minWidth;
    return constraints.constrain(Size(width, _heightForWidth(width)));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeFor(constraints);

  @override
  void performLayout() {
    onLayout?.call();
    size = _sizeFor(constraints);
    child?.layout(BoxConstraints.tight(size));
  }
}
