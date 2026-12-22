import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_floating_bottom_bar_example/main.dart';

Future<void> _openPresets(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.binding.platformDispatcher.defaultRouteNameTestValue = '/presets';
  addTearDown(tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);

  await tester.pumpWidget(const ExampleApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('presets page switches presets, dark mode and scrolls', (
    tester,
  ) async {
    expect(demos.map((d) => d.slug), contains('presets'));

    await _openPresets(tester);
    expect(find.text('BottomBarThemeData.glass()'), findsOneWidget);

    await tester.ensureVisible(find.text('M3'));
    await tester.tap(find.text('M3'));
    await tester.pumpAndSettle();
    expect(find.text('BottomBarThemeData.material3()'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    final selectedColor = Theme.of(
      tester.element(find.byType(BottomBar)),
    ).colorScheme.onSecondaryContainer;
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.explore_rounded))).color,
      selectedColor,
    );

    for (final (label, code) in [
      ('M3 flexible', 'BottomBarThemeData.material3Flexible()'),
      ('M3 toolbar', 'BottomBarThemeData.material3Toolbar()'),
      (
        'M3 toolbar vibrant',
        'BottomBarThemeData.material3Toolbar(vibrant: colorScheme)',
      ),
    ]) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text(code), findsOneWidget);
      expect(find.byIcon(Icons.explore_rounded), findsOneWidget);
    }
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.home_outlined))).color,
      Theme.of(
        tester.element(find.byType(BottomBar)),
      ).colorScheme.onPrimaryContainer,
    );

    await tester.ensureVisible(find.text('Pill'));
    await tester.tap(find.text('Pill'));
    await tester.pumpAndSettle();
    expect(find.text('BottomBarThemeData.pill()'), findsOneWidget);
    expect(find.byIcon(Icons.explore_rounded), findsOneWidget);

    await tester.ensureVisible(find.text('Minimal'));
    await tester.tap(find.text('Minimal'));
    await tester.pumpAndSettle();
    expect(find.text('BottomBarThemeData.minimal()'), findsOneWidget);

    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(BottomBar))).brightness,
      Brightness.dark,
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wide window shows the flexible bar with side labels', (
    tester,
  ) async {
    await _openPresets(tester, size: const Size(900, 700));
    await tester.ensureVisible(find.text('M3 flexible'));
    await tester.tap(find.text('M3 flexible'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Explore')).left,
      greaterThan(tester.getRect(find.byIcon(Icons.explore_outlined)).right),
    );
    expect(tester.takeException(), isNull);
  });

  for (final textScale in const [1.0, 2.0]) {
    testWidgets('vibrant toolbar keeps the app bar toolbar at full height '
        '(textScale: $textScale)', (tester) async {
      await _openPresets(
        tester,
        size: const Size(900, 700),
        textScale: textScale,
      );
      await tester.ensureVisible(find.text('M3 toolbar vibrant'));
      await tester.tap(find.text('M3 toolbar vibrant'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(NavigationToolbar)).height,
        kToolbarHeight,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
