import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar_example/main.dart';
import 'package:flutter_floating_bottom_bar_example/showcase/showcase_page.dart';
import 'package:flutter_floating_bottom_bar_example/showcase/showcase_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _phone = Size(390, 844);

typedef _Mode = ({String name, Size size, double text, bool dark, bool rtl});

const _modes = <_Mode>[
  (name: 'light', size: _phone, text: 1, dark: false, rtl: false),
  (name: 'dark', size: _phone, text: 1, dark: true, rtl: false),
  (name: 'RTL', size: _phone, text: 1, dark: false, rtl: true),
  (name: '320 wide', size: Size(320, 640), text: 1, dark: false, rtl: false),
  (name: '2x text', size: _phone, text: 2, dark: false, rtl: false),
  (
    name: 'dark RTL, 320 wide, 2x text',
    size: Size(320, 640),
    text: 2,
    dark: true,
    rtl: true,
  ),
];

Future<void> _pump(
  WidgetTester tester,
  String name, [
  _Mode mode = (name: '', size: _phone, text: 1, dark: false, rtl: false),
]) async {
  tester.view.physicalSize = mode.size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = mode.text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        brightness: mode.dark ? Brightness.dark : Brightness.light,
      ),
      builder: (_, child) => Directionality(
        textDirection: mode.rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: ShowcasePage(initial: name),
    ),
  );
  await tester.pumpAndSettle();
}

BottomBarItems _items(WidgetTester tester) =>
    tester.widget(find.byType(BottomBarItems));

String _title(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(of: find.byType(AppBar), matching: find.byType(Text)),
    )
    .data!;

Finder get _barControls => find.descendant(
  of: find.byType(BottomBar),
  matching: find.byWidgetPredicate(
    (w) => w is BottomBarItem || w is IconButton || w is FilledButton,
  ),
);

/// The bar's own code: its State class, fields, callbacks and panels
/// included, without the imports and the StatefulWidget declaration.
List<String> _barCode(String source) =>
    source.substring(source.indexOf('class _')).trimRight().split('\n');

void main() {
  final names = [for (final bar in showcaseBars) bar.name];

  test('shown code is the exact source, under 40 lines a bar', () {
    final files = {
      for (final name in names)
        name: File('lib/showcase/$name.dart').readAsStringSync(),
    };
    if (autoUpdateGoldenFiles) {
      File('lib/showcase/showcase_sources.dart').writeAsStringSync(
        '// Generated from the bars in this folder. After an edit, run\n'
        '// `flutter test --update-goldens test/showcase_test.dart`.\n'
        'const showcaseSources = <String, String>{\n'
        '${files.entries.map((e) => "  '${e.key}': r'''\n${e.value}''',\n").join()}'
        '};\n',
      );
      return;
    }
    expect(showcaseSources, files);
    for (final MapEntry(key: name, value: source) in files.entries) {
      expect(_barCode(source).length, lessThan(40), reason: name);
      expect(
        RegExp(
          r'^(class|Widget|void|final|const) ',
          multiLine: true,
        ).allMatches(source).length,
        2,
        reason: '$name keeps all its code in one widget and its State',
      );
      final imports = RegExp('^import .*', multiLine: true).allMatches(source);
      expect(imports.map((m) => m[0]), [
        "import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';",
        "import 'package:material_ui/material_ui.dart';",
      ], reason: '$name needs nothing else from this app');
    }
  });

  test('every bar has a slug and a row in EXAMPLES.md', () {
    final slugs = [for (final demo in demos) demo.slug];
    final docs = File('../EXAMPLES.md').readAsStringSync();
    expect(slugs, contains('showcase'));
    for (final name in names) {
      expect(slugs, contains('showcase-$name'));
      expect(docs, contains('#/showcase-$name)'));
      expect(docs, contains('(example/lib/showcase/$name.dart)'));
    }
  });

  for (final name in names) {
    for (final mode in _modes) {
      testWidgets('$name works in ${mode.name}', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, name, mode);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        final screen = Offset.zero & mode.size;
        for (final control in _barControls.evaluate().toList()) {
          final finder = find.byElementPredicate((e) => e == control);
          final rect = tester.getRect(finder);
          expect(screen.contains(rect.topLeft), isTrue, reason: '$rect');
          expect(
            screen.contains(rect.bottomRight - const Offset(1, 1)),
            isTrue,
            reason: '$rect',
          );
          expect(finder.hitTestable(), findsOneWidget);
        }
        handle.dispose();
      });
    }
  }

  testWidgets('every tab bar selects each of its tabs', (tester) async {
    for (final mode in _modes) {
      for (final name in names) {
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, name, mode);
        final items = find.byType(BottomBarItems);
        if (items.evaluate().isEmpty) continue;
        final tabs = find.descendant(
          of: items,
          matching: find.byType(BottomBarItem),
        );
        for (var i = _items(tester).children.length - 1; i >= 0; i--) {
          await tester.tap(tabs.at(i));
          await tester.pumpAndSettle();
          expect(_items(tester).selectedIndex, i, reason: '$name ${mode.name}');
        }
        expect(tester.takeException(), isNull, reason: '$name ${mode.name}');
      }
    }
  });

  for (final rtl in [false, true]) {
    testWidgets('swiping walks all ten bars${rtl ? ' in RTL' : ''}', (
      tester,
    ) async {
      await _pump(tester, 'music', (
        name: '',
        size: _phone,
        text: 1,
        dark: false,
        rtl: rtl,
      ));
      for (final bar in showcaseBars) {
        expect(_title(tester), bar.title);
        expect(
          find.byWidgetPredicate((w) => w.runtimeType == bar.bar.runtimeType),
          findsOneWidget,
        );
        expect(find.byType(BottomBar), findsOneWidget);
        await tester.flingFrom(
          const Offset(195, 400),
          Offset(rtl ? 300 : -300, 0),
          1200,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('arrows move one bar and stop at the ends', (tester) async {
    await _pump(tester, 'reading');
    await tester.tap(find.byTooltip('Next bar'));
    await tester.pumpAndSettle();
    expect(_title(tester), 'Travel');
    final next = find.widgetWithIcon(IconButton, Icons.chevron_right);
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    await tester.tap(find.byTooltip('Previous bar'));
    await tester.pumpAndSettle();
    expect(_title(tester), 'Reading');
  });

  for (final name in ['fitness', 'travel']) {
    testWidgets('$name drags to a tab without turning the page', (
      tester,
    ) async {
      await _pump(tester, name);
      final title = _title(tester);
      final tabs = find.byType(BottomBarItem);
      final from = tester.getCenter(tabs.first);
      final to = tester.getCenter(tabs.last);
      final gesture = await tester.startGesture(from);
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(from, to, i / 10)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_items(tester).selectedIndex, _items(tester).children.length - 1);
      expect(_title(tester), title);
    });
  }

  testWidgets('the video slider seeks without turning the page', (
    tester,
  ) async {
    await _pump(tester, 'video');
    double minute() => tester.widget<Slider>(find.byType(Slider)).value;
    final before = minute();
    await tester.drag(find.byType(Slider), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(minute(), lessThan(before));
    expect(_title(tester), 'Video');
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.byTooltip('Play'), findsOneWidget);
  });

  testWidgets('an open panel keeps sideways drags from turning the page', (
    tester,
  ) async {
    await _pump(tester, 'maps');
    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Fuel'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(_title(tester), 'Maps');
    await tester.tap(find.text('Fuel'));
    await tester.pumpAndSettle();
    expect(find.text('Search here'), findsNothing);
    expect(find.text('Fuel').hitTestable(), findsOneWidget);
  });

  testWidgets('banking pays from a panel', (tester) async {
    await _pump(tester, 'banking');
    await tester.tap(find.byType(BottomBarCenterAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send money'));
    await tester.pumpAndSettle();
    expect(find.text('Send money'), findsNothing);
  });

  testWidgets('music minimizes and reading follows a vertical scroll', (
    tester,
  ) async {
    await _pump(tester, 'music');
    final play = find.byTooltip('Play');
    final expanded = tester.getCenter(play).dy;
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getCenter(play).dy, greaterThan(expanded));
    expect(_title(tester), 'Music');

    await tester.pumpWidget(const SizedBox());
    await _pump(tester, 'reading');
    final next = find.byTooltip('Next chapter');
    final shown = tester.getCenter(next).dy;
    final gesture = await tester.startGesture(const Offset(195, 400));
    for (var i = 0; i < 4; i++) {
      await gesture.moveBy(const Offset(0, -15));
      await tester.pump();
    }
    final part = tester.getCenter(next).dy;
    expect(part, greaterThan(shown));
    await gesture.moveBy(const Offset(0, 15));
    await tester.pump();
    expect(tester.getCenter(next).dy, lessThan(part));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('chat morphs into a field and back', (tester) async {
    await _pump(tester, 'chat');
    await tester.tap(find.byTooltip('New message'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'On my way');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(BottomBarItems), findsOneWidget);
  });

  testWidgets('shop counts the bag and opens it', (tester) async {
    await _pump(tester, 'shop');
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text(r'Add for $48'));
      await tester.pumpAndSettle();
    }
    expect(
      find.descendant(of: find.byType(BottomBarItem), matching: find.text('2')),
      findsOneWidget,
    );
    await tester.tap(find.byType(BottomBarItem));
    await tester.pumpAndSettle();
    expect(find.text('Reading chair × 2'), findsOneWidget);
    expect(find.text(r'$96'), findsOneWidget);
  });

  testWidgets('show code shows the bar in view and copies it', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, 'music');
    await tester.tap(find.byTooltip('Next bar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show code'));
    await tester.pumpAndSettle();
    expect(find.text('chat.dart'), findsOneWidget);
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      showcaseSources['chat'],
    );
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await tester.tap(find.byTooltip('Copy code'));
    await tester.pumpAndSettle();
    expect(copied, showcaseSources['chat']);
    expect(find.text('Code copied'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
