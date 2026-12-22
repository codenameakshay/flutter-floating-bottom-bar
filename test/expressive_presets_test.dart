import 'dart:math' as math;

import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar/src/internal/bar_surface.dart';
import 'package:flutter_floating_bottom_bar/src/internal/minimize.dart'
    show DefaultCompactPill;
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
  Key? barKey,
  double width = 390,
  int count = 4,
  int selected = 1,
  double textScale = 1,
  bool rtl = false,
  bool highContrast = false,
  ColorScheme? colorScheme,
  BottomBarController? controller,
  ValueChanged<int>? onSelected,
  BottomBarIndicator? indicator,
  BottomBarLabelBehavior? labelBehavior,
  BottomBarCenterAction? centerAction,
  Axis direction = Axis.horizontal,
  List<Widget>? children,
}) async {
  tester.view
    ..physicalSize = Size(width, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: colorScheme == null
          ? ThemeData(colorSchemeSeed: Colors.indigo)
          : ThemeData(colorScheme: colorScheme),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          highContrast: highContrast,
        ),
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
      ),
      home: Scaffold(
        body: BottomBar(
          key: barKey,
          theme: theme,
          controller: controller,
          showIcon: false,
          body: const SizedBox.expand(),
          child: BottomBarItems(
            selectedIndex: selected,
            onSelected: onSelected ?? (_) {},
            indicator: indicator,
            labelBehavior: labelBehavior,
            centerAction: centerAction,
            direction: direction,
            children:
                children ??
                [
                  for (var i = 0; i < count; i++)
                    BottomBarItem(
                      icon: Icon(_tabs[i % _tabs.length].$1),
                      label: Text(
                        i < _tabs.length
                            ? _tabs[i].$2
                            : '${_tabs[i % _tabs.length].$2} ${i + 1}',
                      ),
                    ),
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

Color _iconColor(WidgetTester tester, Finder icon) => tester
    .widget<RichText>(
      find.descendant(of: icon, matching: find.byType(RichText)).first,
    )
    .text
    .style!
    .color!;

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Rect _indicatorRect(WidgetTester tester) {
  final track = find.byType(IndicatorTrack);
  late Rect rect;
  expect(
    tester.renderObject(track),
    paints..something((method, arguments) {
      if (method != #drawRRect) return false;
      rect = (arguments.first as RRect).outerRect;
      return true;
    }),
  );
  return rect.shift(tester.getTopLeft(track));
}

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

    testWidgets('merging material3Toolbar lays out 5 items without overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible().merge(
          BottomBarThemeData.material3Toolbar(),
        ),
        width: 390,
        count: 5,
      );
      expect(_bar(tester).height, 64);
    });

    testWidgets('keeps custom backgroundColor under high contrast', (
      tester,
    ) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible(
          backgroundColor: Colors.black,
        ),
        highContrast: true,
      );
      final surface = tester
          .renderObject<RenderBarSurface>(find.byType(BarSurface))
          .paintedSurface;
      expect(surface.tint, Colors.black);
    });

    testWidgets('scrolls crowded side-label rows instead of overflowing', (
      tester,
    ) async {
      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible(),
        width: 600,
        count: 11,
      );
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      await _pump(
        tester,
        theme: BottomBarThemeData.material3Flexible().merge(
          const BottomBarThemeData(
            items: BottomBarItemThemeData(sideLabelBreakpoint: 0),
          ),
        ),
        width: 390,
        count: 7,
      );
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('resizing across 599 and 600 mid-selection settles cleanly', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(599, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorSchemeSeed: Colors.indigo),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => BottomBar(
                theme: BottomBarThemeData.material3Flexible(),
                showIcon: false,
                body: const SizedBox.expand(),
                child: BottomBarItems(
                  selectedIndex: selected,
                  onSelected: (i) => setState(() => selected = i),
                  children: [
                    for (final (icon, label) in _tabs.take(4))
                      BottomBarItem(icon: Icon(icon), label: Text(label)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final searchElement = tester.element(find.byType(BottomBarItem).at(1));
      await tester.tap(find.text('Search'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester
            .widget<IndicatorTrack>(find.byType(IndicatorTrack))
            .motion
            .settled,
        isFalse,
      );

      tester.view.physicalSize = const Size(600, 800);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(
        identical(
          tester.element(find.byType(BottomBarItem).at(1)),
          searchElement,
        ),
        isTrue,
      );
      expect(
        _label(tester, 'Search').left,
        greaterThan(_icon(tester, Icons.search).right),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final bar = _bar(tester);
      final searchIcon = _icon(tester, Icons.search);
      final searchLabel = _label(tester, 'Search');
      _expectIndicator(
        tester,
        Rect.fromLTRB(
          searchIcon.left - 16,
          bar.top + 12,
          searchLabel.right + 16,
          bar.bottom - 12,
        ),
      );

      final inboxElement = tester.element(find.byType(BottomBarItem).at(2));
      await tester.tap(find.text('Inbox'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester
            .widget<IndicatorTrack>(find.byType(IndicatorTrack))
            .motion
            .settled,
        isFalse,
      );

      tester.view.physicalSize = const Size(599, 800);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(
        identical(
          tester.element(find.byType(BottomBarItem).at(2)),
          inboxElement,
        ),
        isTrue,
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final inboxIcon = _icon(tester, Icons.inbox);
      expect(_label(tester, 'Inbox').top, greaterThan(inboxIcon.bottom));
      _expectIndicator(
        tester,
        Rect.fromCenter(center: inboxIcon.center, width: 56, height: 32),
      );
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

    testWidgets(
      'vibrant keeps selected icon contrast without indicator and when minimized',
      (tester) async {
        for (final brightness in Brightness.values) {
          final scheme = ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: brightness,
            contrastLevel: 1.0,
          );
          final theme = BottomBarThemeData.material3Toolbar(vibrant: scheme);
          expect(theme.items!.selectedColor, scheme.onPrimaryContainer);

          final controller = BottomBarController();
          addTearDown(controller.dispose);
          await _pump(
            tester,
            barKey: ValueKey(brightness),
            theme: theme,
            colorScheme: scheme,
            controller: controller,
            indicator: const BottomBarIndicator.none(),
          );
          final iconColor = _iconColor(tester, find.byIcon(Icons.search));
          expect(iconColor, scheme.onPrimaryContainer);
          expect(
            _contrastRatio(iconColor, scheme.primaryContainer),
            greaterThanOrEqualTo(4.5),
          );

          controller.minimize();
          await tester.pumpAndSettle();
          expect(find.byType(DefaultCompactPill), findsOneWidget);
          final pillIcon = find.descendant(
            of: find.byType(DefaultCompactPill),
            matching: find.byIcon(Icons.search),
          );
          final pillColor = _iconColor(tester, pillIcon);
          expect(pillColor, scheme.onPrimaryContainer);
          expect(
            _contrastRatio(pillColor, scheme.primaryContainer),
            greaterThanOrEqualTo(4.5),
          );
        }
      },
    );

    testWidgets('lays out 1, 2, 3, 4 and 6 items cleanly', (tester) async {
      for (final count in [1, 2, 3, 4, 6]) {
        await _pump(
          tester,
          theme: BottomBarThemeData.material3Toolbar(),
          count: count,
          selected: 0,
        );
        expect(_bar(tester).height, 64);
        expect(
          find.byType(SingleChildScrollView),
          count == 6 ? findsOneWidget : findsNothing,
        );
      }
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

    test('asserts sideLabelBreakpoint is non-negative and not NaN', () {
      for (final invalid in [-1.0, double.nan]) {
        expect(
          () => BottomBarItemThemeData(sideLabelBreakpoint: invalid),
          throwsAssertionError,
        );
      }
      expect(
        const BottomBarItemThemeData(
          sideLabelBreakpoint: 0,
        ).sideLabelBreakpoint,
        0,
      );
      expect(
        const BottomBarItemThemeData(
          sideLabelBreakpoint: double.infinity,
        ).sideLabelBreakpoint,
        double.infinity,
      );
    });

    test('lerp does not collapse sideLabelPadding toward zero', () {
      final a = BottomBarThemeData.material3Flexible().items;
      final b = BottomBarThemeData.material3().items;
      final mid = BottomBarItemThemeData.lerp(a, b, 0.4)!;
      expect(mid.sideLabelPadding, isNotNull);
      expect(
        mid.sideLabelPadding!.resolve(TextDirection.ltr).vertical,
        inInclusiveRange(32, 40),
      );
      expect(
        BottomBarItemThemeData.lerp(a, b, 0)!.sideLabelPadding,
        a!.sideLabelPadding,
      );
      expect(BottomBarItemThemeData.lerp(a, b, 1)!.sideLabelPadding, isNull);
    });

    testWidgets('a badge stays clear of the label beside its icon', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        for (final count in [3, 42, 120]) {
          await tester.pumpWidget(
            MaterialApp(
              builder: (_, child) =>
                  Directionality(textDirection: direction, child: child!),
              home: BottomBar(
                theme: const BottomBarThemeData(
                  items: BottomBarItemThemeData(sideLabelBreakpoint: 0),
                ),
                body: const SizedBox.expand(),
                child: BottomBarItems(
                  children: [
                    BottomBarItem(
                      icon: const Icon(Icons.bookmark),
                      label: const Text('Saved'),
                      badge: BottomBarBadge.count(count),
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final badge = tester.getRect(
            find
                .descendant(
                  of: find.byType(BottomBarBadge),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          final label = tester.getRect(find.text('Saved'));
          final gap = direction == TextDirection.ltr
              ? label.left - badge.right
              : badge.left - label.right;
          expect(gap, closeTo(2, 0.1), reason: '$direction $count');
        }
      }
    });

    testWidgets('onlySelected keeps the container height while it moves', (
      tester,
    ) async {
      Widget app(int selected) => MaterialApp(
        home: BottomBar(
          theme: const BottomBarThemeData(
            layout: BottomBarLayout.docked(),
            items: BottomBarItemThemeData(
              sideLabelBreakpoint: 0,
              labelBehavior: BottomBarLabelBehavior.onlySelected,
            ),
          ),
          body: const SizedBox.expand(),
          child: BottomBarItems(
            selectedIndex: selected,
            onSelected: (_) {},
            indicator: const BottomBarIndicator.container(),
            children: [
              for (final (icon, label) in _tabs.take(4))
                BottomBarItem(icon: Icon(icon), label: Text(label)),
            ],
          ),
        ),
      );
      await tester.pumpWidget(app(0));
      await tester.pumpAndSettle();
      await tester.pumpWidget(app(2));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(_indicatorRect(tester).height, closeTo(40, 0.01));
      }
    });

    testWidgets('container indicator stays within its slot on a long label', (
      tester,
    ) async {
      await _pump(
        tester,
        theme: const BottomBarThemeData(
          layout: BottomBarLayout.docked(),
          items: BottomBarItemThemeData(sideLabelBreakpoint: 600),
        ),
        indicator: const BottomBarIndicator.container(),
        width: 600,
        selected: 1,
        children: const [
          BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
          BottomBarItem(
            icon: Icon(Icons.subscriptions),
            label: Text('Subscriptions & Billing'),
          ),
          BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
          BottomBarItem(icon: Icon(Icons.person), label: Text('Profile')),
        ],
      );
      final slot = _slot(tester, 1);
      final rect = _indicatorRect(tester);
      expect(rect.left, greaterThanOrEqualTo(slot.left - 0.01));
      expect(rect.right, lessThanOrEqualTo(slot.right + 0.01));
    });

    testWidgets(
      'container indicator covers content when icon is wider than size',
      (tester) async {
        await _pump(
          tester,
          theme: const BottomBarThemeData(
            layout: BottomBarLayout.docked(),
            items: BottomBarItemThemeData(sideLabelBreakpoint: 0, iconSize: 48),
          ),
          indicator: const BottomBarIndicator.container(size: Size.square(40)),
          width: 600,
          count: 2,
          selected: 1,
        );
        final content = _icon(
          tester,
          Icons.search,
        ).expandToInclude(_label(tester, 'Search'));
        final rect = _indicatorRect(tester);
        expect(rect.width, greaterThanOrEqualTo(content.width - 0.01));
        expect(rect.height, greaterThanOrEqualTo(content.height - 0.01));
        expect(rect.left, lessThanOrEqualTo(content.left + 0.01));
        expect(rect.right, greaterThanOrEqualTo(content.right - 0.01));
        expect(rect.top, lessThanOrEqualTo(content.top + 0.01));
        expect(rect.bottom, greaterThanOrEqualTo(content.bottom - 0.01));
      },
    );

    testWidgets(
      'zero-height custom label uses side-label indicator in LTR and RTL',
      (tester) async {
        const labelKey = Key('zero-height-label');
        for (final rtl in [false, true]) {
          await _pump(
            tester,
            barKey: ValueKey(rtl),
            theme: BottomBarThemeData.material3Flexible(),
            width: 700,
            rtl: rtl,
            selected: 1,
            children: const [
              BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
              BottomBarItem(
                icon: Icon(Icons.search),
                label: SizedBox(key: labelKey, width: 40, height: 0),
              ),
              BottomBarItem(icon: Icon(Icons.inbox), label: Text('Inbox')),
              BottomBarItem(icon: Icon(Icons.person), label: Text('Profile')),
            ],
          );
          final icon = _icon(tester, Icons.search);
          final label = tester.getRect(find.byKey(labelKey));
          final content = icon.expandToInclude(label);
          final rect = _indicatorRect(tester);
          expect(rect.height, greaterThanOrEqualTo(40 - 0.01));
          expect(rect.width, greaterThanOrEqualTo(24 + 4 + 40 - 0.01));
          expect(rect.left, lessThanOrEqualTo(content.left + 0.01));
          expect(rect.right, greaterThanOrEqualTo(content.right - 0.01));
          expect(rect.top, lessThanOrEqualTo(content.top + 0.01));
          expect(rect.bottom, greaterThanOrEqualTo(content.bottom - 0.01));
        }
      },
    );
  });
}
