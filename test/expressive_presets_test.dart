import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar/src/internal/bar_surface.dart';
import 'package:flutter_floating_bottom_bar/src/widgets/bottom_bar_indicator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = <(IconData, String)>[
  (Icons.home, 'Home'),
  (Icons.search, 'Search'),
  (Icons.inbox, 'Inbox'),
  (Icons.person, 'Profile'),
  (Icons.settings, 'Settings'),
];

Future<void> _pump(
  WidgetTester tester, {
  required BottomBarThemeData theme,
  double width = 390,
  int count = 4,
  int selected = 1,
  double textScale = 1,
  bool rtl = false,
  ValueChanged<int>? onSelected,
  BottomBarIndicator? indicator,
  BottomBarLabelBehavior? labelBehavior,
  BottomBarCenterAction? centerAction,
  Axis direction = Axis.horizontal,
}) async {
  tester.view
    ..physicalSize = Size(width, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
      ),
      home: Scaffold(
        body: BottomBar(
          theme: theme,
          showIcon: false,
          body: const SizedBox.expand(),
          child: BottomBarItems(
            selectedIndex: selected,
            onSelected: onSelected ?? (_) {},
            indicator: indicator,
            labelBehavior: labelBehavior,
            centerAction: centerAction,
            direction: direction,
            children: [
              for (final (icon, label) in _tabs.take(count))
                BottomBarItem(icon: Icon(icon), label: Text(label)),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Rect _bar(WidgetTester tester) => tester.getRect(find.byType(BarSurface));
Rect _icon(WidgetTester tester, IconData icon) =>
    tester.getRect(find.byIcon(icon).first);
Rect _label(WidgetTester tester, String label) =>
    tester.getRect(find.text(label).first);
Rect _slot(WidgetTester tester, int index) =>
    tester.getRect(find.byType(BottomBarItem).at(index));

ColorScheme _colors(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(BottomBar))).colorScheme;

Color _labelColor(WidgetTester tester, String label) => tester
    .widget<RichText>(
      find
          .descendant(of: find.text(label), matching: find.byType(RichText))
          .first,
    )
    .text
    .style!
    .color!;

/// Expects the container indicator to paint exactly [rect], in screen
/// coordinates.
void _expectIndicator(WidgetTester tester, Rect rect) {
  final track = find.byType(IndicatorTrack);
  expect(
    tester.renderObject(track),
    paints..rrect(
      rrect: RRect.fromRectAndRadius(
        rect.shift(-tester.getTopLeft(track)),
        Radius.circular(rect.height / 2),
      ),
    ),
  );
}

void main() {
  group('material3Flexible', () {
    testWidgets('matches the vertical item sizes below 600', (tester) async {
      await _pump(tester, theme: BottomBarThemeData.material3Flexible());
      final bar = _bar(tester);
      final icon = _icon(tester, Icons.search);
      final label = _label(tester, 'Search');

      expect(bar.height, 64);
      expect(bar.width, 390);
      expect(icon.size, const Size.square(24));
      expect(label.height, 16);
      final indicator = Rect.fromCenter(
        center: icon.center,
        width: 56,
        height: 32,
      );
      expect(indicator.top - bar.top, 6);
      expect(label.top - indicator.bottom, 4);
      expect(bar.bottom - label.bottom, 6);
      _expectIndicator(tester, indicator);
      expect(_labelColor(tester, 'Search'), _colors(tester).secondary);
      expect(_labelColor(tester, 'Home'), _colors(tester).onSurfaceVariant);
    });

    testWidgets('matches the horizontal item sizes from 600', (tester) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible(),
        width: 600,
      );
      final bar = _bar(tester);
      final icon = _icon(tester, Icons.search);
      final label = _label(tester, 'Search');

      expect(bar.height, 64);
      expect(label.left - icon.right, 4);
      expect(label.center.dy, icon.center.dy);
      final indicator = Rect.fromLTRB(
        icon.left - 16,
        bar.top + 12,
        label.right + 16,
        bar.bottom - 12,
      );
      expect(indicator.height, 40);
      _expectIndicator(tester, indicator);
      expect(
        _labelColor(tester, 'Search'),
        _colors(tester).onSecondaryContainer,
      );
    });

    testWidgets('keeps the item width and centres the items when wide', (
      tester,
    ) async {
      for (final width in [840.0, 1200.0]) {
        await _pump(
          tester,
          theme: BottomBarThemeData.material3Flexible(),
          width: width,
          count: 3,
        );
        expect(_slot(tester, 0).width, 140);
        expect(_slot(tester, 0).left, (width - 3 * 140) / 2);
        expect(_slot(tester, 2).right, (width + 3 * 140) / 2);
      }
    });

    testWidgets('switches at exactly 600 and keeps its height', (tester) async {
      final theme = BottomBarThemeData.material3Flexible();
      for (final (width, side) in [(599.0, false), (600.0, true)]) {
        await _pump(tester, theme: theme, width: width);
        final icon = _icon(tester, Icons.search);
        expect(_label(tester, 'Search').left > icon.right, side);
        expect(_bar(tester).height, 64);
      }
      await _pump(tester, theme: theme, width: 599);
      expect(
        _label(tester, 'Search').top,
        greaterThan(_icon(tester, Icons.search).bottom),
      );
    });

    testWidgets('five items share a 600 bar', (tester) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible(),
        width: 600,
        count: 5,
      );
      expect(_slot(tester, 0).left, 0);
      expect(_slot(tester, 0).width, 120);
      expect(_slot(tester, 4).right, 600);
    });

    testWidgets('mirrors side labels in RTL', (tester) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible(),
        width: 700,
        rtl: true,
      );
      final icon = _icon(tester, Icons.search);
      final label = _label(tester, 'Search');
      expect(icon.left - label.right, 4);
      expect(_slot(tester, 0).left, greaterThan(_slot(tester, 1).left));
      _expectIndicator(
        tester,
        Rect.fromLTRB(
          label.left - 16,
          icon.center.dy - 20,
          icon.right + 16,
          icon.center.dy + 20,
        ),
      );
    });

    testWidgets('grows with 2x text and keeps the padding', (tester) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible(),
        textScale: 2,
      );
      final bar = _bar(tester);
      expect(bar.height, greaterThan(64));
      expect(bar.bottom - _label(tester, 'Search').bottom, closeTo(6, 0.01));
      expect(_icon(tester, Icons.search).top - bar.top, 10);
    });
  });

  group('material3Toolbar', () {
    testWidgets('matches the floating toolbar sizes', (tester) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Toolbar(),
        count: 5,
      );
      final bar = _bar(tester);
      expect(bar.size, const Size(272, 64));
      expect(800 - bar.bottom, 16);
      expect(find.text('Search'), findsNothing);
      final icon = _icon(tester, Icons.search);
      expect(icon.size, const Size.square(24));
      _expectIndicator(
        tester,
        Rect.fromCenter(center: icon.center, width: 40, height: 40),
      );
      for (var i = 0; i < 5; i++) {
        expect(_slot(tester, i).width, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('keeps a 16 margin on a narrow screen', (tester) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Toolbar(),
        width: 240,
      );
      expect(_bar(tester).left, 16);
      expect(_bar(tester).right, 224);
    });

    testWidgets('hidden labels still name the items', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, theme: BottomBarThemeData.material3Toolbar());
      expect(find.bySemanticsLabel(RegExp('Search')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a shown label sits beside the icon inside the container', (
      tester,
    ) async {
      final toolbar = BottomBarThemeData.material3Toolbar();
      await _pump(
        tester,
        theme: toolbar.copyWith(
          layout: toolbar.layout!.copyWith(maxWidth: 440),
        ),
        width: 500,
        labelBehavior: BottomBarLabelBehavior.onlySelected,
      );
      final icon = _icon(tester, Icons.search);
      final label = _label(tester, 'Search');
      expect(_bar(tester).height, 64);
      _expectIndicator(
        tester,
        Rect.fromLTRB(
          icon.left - 8,
          icon.center.dy - 20,
          label.right + 8,
          icon.center.dy + 20,
        ),
      );
    });
  });

  group('sideLabelBreakpoint', () {
    BottomBarThemeData side(double? width) => BottomBarThemeData(
      layout: const BottomBarLayout.adaptive(maxWidth: 560),
      items: BottomBarItemThemeData(sideLabelBreakpoint: width),
    );

    testWidgets('null keeps labels below at any width', (tester) async {
      await _pump(tester, theme: side(null), width: 1200);
      expect(
        _label(tester, 'Search').top,
        greaterThanOrEqualTo(_icon(tester, Icons.search).bottom),
      );
    });

    testWidgets('measures the row, not the window', (tester) async {
      await _pump(tester, theme: side(600), width: 1200);
      expect(
        _label(tester, 'Search').top,
        greaterThanOrEqualTo(_icon(tester, Icons.search).bottom),
      );
    });

    testWidgets('works with every indicator and label behaviour', (
      tester,
    ) async {
      for (final indicator in const [
        BottomBarIndicator.pill(),
        BottomBarIndicator.tint(),
        BottomBarIndicator.underline(),
        BottomBarIndicator.dot(),
        BottomBarIndicator.container(),
        BottomBarIndicator.none(),
      ]) {
        for (final behavior in BottomBarLabelBehavior.values) {
          await _pump(
            tester,
            theme: side(0),
            width: 600,
            textScale: 2,
            indicator: indicator,
            labelBehavior: behavior,
          );
          if (behavior == BottomBarLabelBehavior.alwaysHide) continue;
          expect(
            _label(tester, 'Search').left,
            greaterThan(_icon(tester, Icons.search).right),
          );
        }
      }
    });

    testWidgets('a column keeps labels below', (tester) async {
      await _pump(tester, theme: side(0), width: 600, direction: Axis.vertical);
      expect(
        _label(tester, 'Search').top,
        greaterThanOrEqualTo(_icon(tester, Icons.search).bottom),
      );
    });

    testWidgets('taps select, also with a centre action', (tester) async {
      int? tapped;
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible(),
        width: 900,
        onSelected: (i) => tapped = i,
        centerAction: BottomBarCenterAction(
          icon: const Icon(Icons.add),
          tooltip: 'Create',
          onPressed: () {},
        ),
      );
      await tester.tap(find.text('Profile'));
      expect(tapped, 3);
      expect(_slot(tester, 0).width, closeTo(140, 0.01));
      expect(_slot(tester, 0).left, closeTo(900 - _slot(tester, 3).right, 0.1));
    });

    testWidgets('a row too narrow for its items still scrolls', (tester) async {
      await _pump(tester, theme: side(0), width: 200, count: 5);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    test('copyWith, merge, equality and lerp cover both fields', () {
      const a = BottomBarItemThemeData(
        sideLabelBreakpoint: 600,
        sideLabelPadding: EdgeInsets.all(4),
      );
      const b = BottomBarItemThemeData(
        sideLabelBreakpoint: 840,
        sideLabelPadding: EdgeInsets.all(8),
      );
      const empty = BottomBarItemThemeData();
      expect(empty.copyWith(sideLabelBreakpoint: 600), isNot(empty));
      expect(
        empty.copyWith(
          sideLabelBreakpoint: 600,
          sideLabelPadding: const EdgeInsets.all(4),
        ),
        a,
      );
      expect(a.copyWith(), a);
      expect(a.copyWith().hashCode, a.hashCode);
      expect(a.merge(b), b);
      expect(a.merge(empty), a);
      expect(empty.merge(a), a);
      expect(a.copyWith(sideLabelPadding: EdgeInsets.zero), isNot(a));
      final early = BottomBarItemThemeData.lerp(a, b, 0.25)!;
      expect(early.sideLabelBreakpoint, 600);
      expect(early.sideLabelPadding, const EdgeInsets.all(5));
      final late = BottomBarItemThemeData.lerp(a, b, 0.75)!;
      expect(late.sideLabelBreakpoint, 840);
      expect(late.sideLabelPadding, const EdgeInsets.all(7));
    });
  });
}
