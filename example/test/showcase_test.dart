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

const _Mode _tightRtl = (
  name: 'dark RTL, 320 wide, 2x text',
  size: Size(320, 640),
  text: 2,
  dark: true,
  rtl: true,
);

const _modes = <_Mode>[
  (name: 'light', size: _phone, text: 1, dark: false, rtl: false),
  (name: 'dark', size: _phone, text: 1, dark: true, rtl: false),
  (name: 'RTL', size: _phone, text: 1, dark: false, rtl: true),
  (name: '320 wide', size: Size(320, 640), text: 1, dark: false, rtl: false),
  (name: '2x text', size: _phone, text: 2, dark: false, rtl: false),
  _tightRtl,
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
      find.descendant(
        of: find.descendant(
          of: find.byType(ShowcasePage),
          matching: find.byType(AppBar),
        ),
        matching: find.byType(Text),
      ),
    )
    .data!;

Finder get _panelBox =>
    find.byWidgetPredicate((w) => '${w.runtimeType}' == 'PanelBox');

Finder get _barControls => find.descendant(
  of: find.byType(BottomBar),
  matching: find.byWidgetPredicate(
    (w) => w is BottomBarItem || w is IconButton || w is FilledButton,
  ),
);

const _allowedImports = <String>[
  "import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';",
  "import 'package:material_ui/material_ui.dart';",
];

final _stateClassPattern = RegExp(
  r'^class _\w+ extends State<',
  multiLine: true,
);

/// The bar's own code: its State class, fields, callbacks and panels
/// included, without the imports and the StatefulWidget declaration.
List<String> _barCode(String source) {
  final normalized = source.replaceAll('\r\n', '\n');
  final match = _stateClassPattern.firstMatch(normalized)!;
  return normalized.substring(match.start).trimRight().split('\n');
}

bool _sameLines(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

List<String> _validateBarSource(String name, String source) {
  final normalized = source.replaceAll('\r\n', '\n');
  final errors = <String>[];

  final stateMatches = _stateClassPattern.allMatches(normalized).toList();
  if (stateMatches.length != 1) {
    return ['$name must declare exactly one private State class'];
  }
  final stateStart = stateMatches.single.start;
  final barCode = _barCode(normalized);
  if (barCode.length >= 40) {
    errors.add('$name State class has ${barCode.length} lines (limit < 40)');
  }

  final header = normalized.substring(0, stateStart);
  final headerLines = header.endsWith('\n')
      ? header.substring(0, header.length - 1).split('\n')
      : header.split('\n');
  if (headerLines.length > 12) {
    errors.add('$name header has ${headerLines.length} lines (limit <= 12)');
  }

  final imports = [
    for (final m in RegExp(
      r'^\s*import\b.*$',
      multiLine: true,
    ).allMatches(normalized))
      m[0]!,
  ];
  if (!_sameLines(imports, _allowedImports)) {
    errors.add('$name imports do not match the allowed showcase imports');
  }
  if (RegExp(
    r'^\s*(?:part(?:\s+of)?|export)\s',
    multiLine: true,
  ).hasMatch(normalized)) {
    errors.add('$name must not contain part or export directives');
  }

  final widgetMatches = RegExp(
    r'^class ([A-Z]\w*Bar) extends StatefulWidget \{$',
    multiLine: true,
  ).allMatches(normalized).toList();
  if (widgetMatches.length != 1) {
    errors.add('$name must declare exactly one StatefulWidget bar class');
    return errors;
  }
  final widgetMatch = widgetMatches.single;
  final widgetName = widgetMatch.group(1)!;
  if (widgetMatch.end > stateStart) {
    errors.add('$name StatefulWidget must precede its State class');
    return errors;
  }

  final preambleLines = [
    for (final line in normalized.substring(0, widgetMatch.start).split('\n'))
      if (line.trim().isNotEmpty) line,
  ];
  if (!_sameLines(preambleLines, _allowedImports)) {
    errors.add('$name preamble must contain only the two showcase imports');
  }

  final widgetBodyLines = [
    for (final line
        in normalized.substring(widgetMatch.end, stateStart).split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  final expectedWidgetBody = [
    'const $widgetName({required this.body, super.key});',
    'final Widget body;',
    '@override',
    'State<$widgetName> createState() => _${widgetName}State();',
    '}',
  ];
  if (!_sameLines(widgetBodyLines, expectedWidgetBody)) {
    errors.add('$name StatefulWidget contains unexpected code');
  }

  final stateHeader = 'class _${widgetName}State extends State<$widgetName> {';
  final lines = normalized.split('\n');
  for (final line in lines) {
    if (line.isEmpty || line.startsWith(' ') || line.startsWith('\t')) {
      continue;
    }
    final allowed =
        _allowedImports.contains(line) ||
        line == 'class $widgetName extends StatefulWidget {' ||
        line == stateHeader ||
        line == '}';
    if (!allowed) {
      errors.add('$name has unexpected top-level line: $line');
    }
  }

  final closingBraces = [
    for (var i = 0; i < lines.length; i++)
      if (lines[i] == '}') i,
  ];
  if (closingBraces.length != 2) {
    errors.add('$name must have exactly two top-level closing braces');
  } else if (lines
      .skip(closingBraces.last + 1)
      .any((line) => line.trim().isNotEmpty)) {
    errors.add('$name has code after its State class');
  }

  return errors;
}

void main() {
  final names = [for (final bar in showcaseBars) bar.name];

  test('shown code is the exact source, under 40 lines a bar', () {
    expect(names.toSet().length, names.length, reason: 'duplicate bar name');
    const nonBarFiles = {
      'showcase_page.dart',
      'sample_pages.dart',
      'showcase_sources.dart',
    };
    final diskNames = {
      for (final entity in Directory('lib/showcase').listSync())
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            !nonBarFiles.contains(entity.uri.pathSegments.last))
          entity.uri.pathSegments.last.replaceFirst(RegExp(r'\.dart$'), ''),
    };
    expect(
      diskNames,
      names.toSet(),
      reason: 'every bar file in lib/showcase/ must match showcaseBars',
    );

    final files = {
      for (final name in names)
        name: File(
          'lib/showcase/$name.dart',
        ).readAsStringSync().replaceAll('\r\n', '\n'),
    };
    if (autoUpdateGoldenFiles) {
      File('lib/showcase/showcase_sources.dart').writeAsStringSync(
        '// Generated from the bars in this folder. After an edit, run\n'
        '// `flutter test --update-goldens test/showcase_test.dart`.\n'
        'const showcaseSources = <String, String>{\n'
        '${files.entries.map((e) => "  '${e.key}': r'''\n${e.value}''',\n").join()}'
        '};\n',
      );
    } else {
      expect(showcaseSources, files);
    }
    for (final MapEntry(key: name, value: source) in files.entries) {
      expect(_validateBarSource(name, source), isEmpty, reason: name);
    }
  });

  test('line count and sync checks reject drift and hidden code', () {
    final valid = showcaseSources['music']!;
    expect(_validateBarSource('music', valid), isEmpty);
    expect(
      _validateBarSource('music', valid.replaceAll('\n', '\r\n')),
      isEmpty,
    );

    final drifted = Map<String, String>.from(showcaseSources)
      ..['music'] = '$valid\n';
    expect(drifted, isNot(equals(showcaseSources)));

    final stateStart = _stateClassPattern.firstMatch(valid)!.start;
    final stateLines = _barCode(valid);
    final padded = [
      ...stateLines.sublist(0, stateLines.length - 1),
      for (var i = stateLines.length; i < 40; i++) '  // pad $i',
      '}',
    ];
    final tooLong = '${valid.substring(0, stateStart)}${padded.join('\n')}\n';
    expect(_barCode(tooLong).length, 40);
    expect(_validateBarSource('music', tooLong), isNotEmpty);

    final hiddenInWidget = valid.replaceFirst(
      '  final Widget body;\n\n',
      "  final Widget body;\n  String _helper() => '';\n",
    );
    expect(hiddenInWidget, isNot(valid));
    expect(_validateBarSource('music', hiddenInWidget), isNotEmpty);

    final topLevelHelper = "$valid\nString _helper() => '';\n";
    expect(_validateBarSource('music', topLevelHelper), isNotEmpty);

    final withPart = valid.replaceFirst(
      '\n\nclass MusicBar',
      "\npart 'music_extra.dart';\nclass MusicBar",
    );
    expect(withPart, isNot(valid));
    expect(_validateBarSource('music', withPart), isNotEmpty);
  });

  test('every bar has a slug and a row in EXAMPLES.md', () {
    final slugs = [for (final demo in demos) demo.slug];
    final docs = File('../EXAMPLES.md').readAsStringSync();
    expect(slugs, contains('showcase'));
    final showcaseSlugs = {
      for (final slug in slugs)
        if (slug.startsWith('showcase-')) slug.substring('showcase-'.length),
    };
    expect(showcaseSlugs, names.toSet());
    final docBars = {
      for (final m in RegExp(r'#/showcase-([a-z0-9-]+)\)').allMatches(docs))
        m.group(1)!,
    };
    expect(docBars, names.toSet());
    for (final name in names) {
      expect(slugs, contains('showcase-$name'));
      expect(docs, contains('#/showcase-$name)'));
      expect(docs, contains('(example/lib/showcase/$name.dart)'));
    }
    final demoIndex = docs.split('## Demo index').last.split('\n## ').first;
    expect(demoIndex, contains('example/lib/showcase/'));
    expect(docs, isNot(contains('A search field')));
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

  testWidgets(
    'fitness selected label clears its pill edges at 320 wide RTL 2x text',
    (tester) async {
      await _pump(tester, 'fitness', _tightRtl);
      final label = find.text('Today').first;
      final slot = find.ancestor(
        of: label,
        matching: find.byType(BottomBarItem),
      );
      final labelRect = tester.getRect(label);
      final slotRect = tester.getRect(slot);
      expect(labelRect.left - slotRect.left, greaterThanOrEqualTo(9));
      expect(slotRect.right - labelRect.right, greaterThanOrEqualTo(9));
    },
  );

  testWidgets(
    'shop shows an empty bag state and morphs from the trailing bag piece',
    (tester) async {
      await _pump(tester, 'shop');
      final bag = find.byType(BottomBarItem);
      final bagRect = tester.getRect(bag);
      final ctaRect = tester.getRect(find.byType(FilledButton));

      await tester.tap(bag);
      await tester.pump();
      await tester.pump();
      final currentRect =
          (tester.renderObject(_panelBox) as dynamic).currentRect as Rect;
      expect(
        (currentRect.left - bagRect.left).abs(),
        lessThan((currentRect.left - ctaRect.left).abs()),
      );
      expect(currentRect.width, lessThanOrEqualTo(bagRect.width + 20));

      await tester.pumpAndSettle();
      expect(find.text('Your bag is empty'), findsOneWidget);
      expect(find.textContaining('× 0'), findsNothing);
    },
  );

  testWidgets('music accessory title uses ellipsis overflow', (tester) async {
    await _pump(tester, 'music');
    expect(
      tester.widget<Text>(find.text('Midnight Drive')).overflow,
      TextOverflow.ellipsis,
    );
  });

  testWidgets(
    'travel keeps horizontal item clearance at 320 wide 2x text and passes '
    'high contrast',
    (tester) async {
      await _pump(tester, 'travel', _tightRtl);
      final label = find.text('Explore');
      final slot = find.ancestor(
        of: label,
        matching: find.byType(BottomBarItem),
      );
      final labelRect = tester.getRect(label);
      final slotRect = tester.getRect(slot);
      expect(labelRect.left - slotRect.left, greaterThanOrEqualTo(4));
      expect(slotRect.right - labelRect.right, greaterThanOrEqualTo(4));

      await tester.pumpWidget(const SizedBox());
      tester.view.physicalSize = _phone * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(highContrast: true),
              child: child!,
            ),
            home: const ShowcasePage(initial: 'travel'),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets('reading disables arrows at chapter bounds and labels progress', (
    tester,
  ) async {
    await _pump(tester, 'reading');
    final indicator = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(indicator.semanticsLabel, isNotNull);
    expect(indicator.semanticsLabel, isNotEmpty);

    final previous = find.byWidgetPredicate(
      (w) => w is IconButton && w.tooltip == 'Previous chapter',
    );
    final next = find.byWidgetPredicate(
      (w) => w is IconButton && w.tooltip == 'Next chapter',
    );
    for (var i = 0; i < 2; i++) {
      await tester.tap(previous);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(previous).onPressed, isNull);

    for (var i = 0; i < 11; i++) {
      await tester.tap(next);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(next).onPressed, isNull);
  });

  testWidgets('social profile tab shows a selected icon', (tester) async {
    await _pump(tester, 'social');
    expect(find.byIcon(Icons.account_circle), findsNothing);
    final profile = find.byType(BottomBarItem).last;
    expect(tester.widget<BottomBarItem>(profile).tooltip, 'Profile');
    await tester.tap(profile);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.account_circle), findsOneWidget);
  });

  testWidgets('banking pay panel scrolls cleanly on a short viewport', (
    tester,
  ) async {
    await _pump(tester, 'banking', (
      name: 'short 2x',
      size: const Size(390, 260),
      text: 2,
      dark: false,
      rtl: false,
    ));
    await tester.tap(find.byType(BottomBarCenterAction));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final sendMoney = find.text('Send money');
    expect(sendMoney, findsOneWidget);
    expect(
      find.ancestor(of: sendMoney, matching: find.byType(Scrollable)),
      findsAtLeastNWidgets(1),
    );
  });

  testWidgets(
    'dark mode toggle keeps panels and show code readable inside ExampleApp',
    (tester) async {
      tester.view.physicalSize = _phone * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(const ExampleApp());
        await tester.pumpAndSettle();
        final navigator = tester.state<NavigatorState>(
          find.byType(Navigator).first,
        );

        navigator.pushNamed('/showcase-maps');
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Dark mode'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Search here'));
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.text('Fuel'))).brightness,
          Brightness.dark,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(find.text('Fuel'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Show code'));
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(SelectableText))).brightness,
          Brightness.dark,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        Navigator.of(tester.element(find.byType(SelectableText))).pop();
        await tester.pumpAndSettle();
        navigator.pop();
        await tester.pumpAndSettle();

        navigator.pushNamed('/showcase-shop');
        await tester.pumpAndSettle();
        if (find.byTooltip('Dark mode').evaluate().isNotEmpty) {
          await tester.tap(find.byTooltip('Dark mode'));
          await tester.pumpAndSettle();
        }
        expect(find.byTooltip('Light mode'), findsOneWidget);
        await tester.tap(find.byType(BottomBarItem));
        await tester.pumpAndSettle();
        final shopPanelText = find
            .descendant(of: _panelBox, matching: find.byType(Text))
            .first;
        expect(
          Theme.of(tester.element(shopPanelText)).brightness,
          Brightness.dark,
        );
        Navigator.of(tester.element(shopPanelText)).pop();
        await tester.pumpAndSettle();
        navigator.pop();
        await tester.pumpAndSettle();

        navigator.pushNamed('/showcase-banking');
        await tester.pumpAndSettle();
        if (find.byTooltip('Dark mode').evaluate().isNotEmpty) {
          await tester.tap(find.byTooltip('Dark mode'));
          await tester.pumpAndSettle();
        }
        expect(find.byTooltip('Light mode'), findsOneWidget);
        await tester.tap(find.byType(BottomBarCenterAction));
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.text('Send money'))).brightness,
          Brightness.dark,
        );
        await tester.tap(find.text('Send money'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets('swiping away and back preserves bar state', (tester) async {
    await _pump(tester, 'shop');
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text(r'Add for $48'));
      await tester.pumpAndSettle();
    }
    final badge = find.descendant(
      of: find.byType(BottomBarItem),
      matching: find.text('2'),
    );
    expect(badge, findsOneWidget);

    for (final (dx, title) in const [
      (-300.0, 'Maps'),
      (-300.0, 'Social'),
      (300.0, 'Maps'),
      (300.0, 'Shop'),
    ]) {
      await tester.flingFrom(const Offset(195, 400), Offset(dx, 0), 1200);
      await tester.pumpAndSettle();
      expect(_title(tester), title);
    }
    expect(badge, findsOneWidget);
  });

  testWidgets('gallery follows app theme changes', (tester) async {
    tester.view.physicalSize = _phone * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final brightness = ValueNotifier(Brightness.light);
    addTearDown(brightness.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<Brightness>(
        valueListenable: brightness,
        builder: (_, b, _) => MaterialApp(
          theme: ThemeData(brightness: b),
          home: const ShowcasePage(initial: 'music'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Dark mode'), findsOneWidget);

    brightness.value = Brightness.dark;
    await tester.pumpAndSettle();
    expect(find.byTooltip('Light mode'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(BottomBar))).brightness,
      Brightness.dark,
    );
  });

  testWidgets(
    'RTL keeps gallery counter, banking figures and show code readable',
    (tester) async {
      await _pump(tester, 'banking', _tightRtl);
      expect(
        tester.widget<Text>(find.textContaining('7 of 10')).textDirection,
        TextDirection.ltr,
      );
      final balance = tester.widget<Text>(find.text(r'$2,480.16'));
      expect(balance.maxLines, 1);
      expect(balance.textDirection, TextDirection.ltr);
      expect(
        tester.widget<Text>(find.text(r'-$42.10')).textDirection,
        TextDirection.ltr,
      );

      await tester.tap(find.byTooltip('Show code'));
      await tester.pumpAndSettle();
      expect(
        Directionality.of(tester.element(find.byType(SelectableText))),
        TextDirection.ltr,
      );
      expect(find.byType(Scrollbar), findsAtLeastNWidgets(1));
    },
  );

  testWidgets('unknown initial bar falls back to the first bar', (
    tester,
  ) async {
    await _pump(tester, 'unknown');
    expect(tester.takeException(), isNull);
    expect(_title(tester), 'Music');
  });

  testWidgets('rapid double tap on Next bar advances two bars', (tester) async {
    await _pump(tester, 'music');
    await tester.tap(find.byTooltip('Next bar'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byTooltip('Next bar'));
    await tester.pumpAndSettle();
    expect(_title(tester), 'Shop');
  });

  testWidgets(
    'arrows at both ends update immediately and reverse mid-animation',
    (tester) async {
      final previous = find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == 'Previous bar',
      );
      final next = find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == 'Next bar',
      );

      await _pump(tester, 'music');
      expect(tester.widget<IconButton>(previous).onPressed, isNull);
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.widget<IconButton>(previous).onPressed, isNotNull);
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(_title(tester), 'Music');
      expect(tester.widget<IconButton>(previous).onPressed, isNull);

      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 10));
      await tester.tap(previous);
      await tester.pump(const Duration(milliseconds: 10));
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 10));
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(_title(tester), 'Shop');

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, 'reading');
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.widget<IconButton>(next).onPressed, isNull);
      await tester.pumpAndSettle();
      expect(_title(tester), 'Travel');

      await tester.tap(previous);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.widget<IconButton>(next).onPressed, isNotNull);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(_title(tester), 'Travel');
      expect(tester.widget<IconButton>(next).onPressed, isNull);

      await tester.tap(previous);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(_title(tester), 'Fitness');
    },
  );

  testWidgets(
    'a finger drag interrupts an arrow animation and resets the next tap',
    (tester) async {
      final previous = find.widgetWithIcon(IconButton, Icons.chevron_left);
      final next = find.widgetWithIcon(IconButton, Icons.chevron_right);

      await _pump(tester, 'music');
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 50));

      await tester.dragFrom(const Offset(195, 400), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(_title(tester), 'Music');
      expect(tester.widget<IconButton>(previous).onPressed, isNull);

      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(_title(tester), 'Chat');
    },
  );

  testWidgets('going back during an arrow animation leaves cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = _phone * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed('/showcase-music');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Next bar'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Demos'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _pump(tester, 'music');
    await tester.tap(find.byTooltip('Next bar'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark mode toggle survives device-frame resize', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed('/showcase-maps');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Light mode'), findsOneWidget);

    tester.view.physicalSize = _phone;
    await tester.pumpAndSettle();
    expect(find.byTooltip('Light mode'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(BottomBar))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Fuel'))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('Fuel'));
    await tester.pumpAndSettle();
  });

  testWidgets('open panel and show code follow app theme changes', (
    tester,
  ) async {
    tester.view.physicalSize = _phone * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final brightness = ValueNotifier(Brightness.light);
    addTearDown(brightness.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<Brightness>(
        valueListenable: brightness,
        builder: (_, b, _) => MaterialApp(
          theme: ThemeData(brightness: b),
          home: const ShowcasePage(initial: 'maps'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Fuel'))).brightness,
      Brightness.light,
    );
    brightness.value = Brightness.dark;
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Fuel'))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('Fuel'));
    await tester.pumpAndSettle();

    brightness.value = Brightness.light;
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show code'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(SelectableText))).brightness,
      Brightness.light,
    );
    brightness.value = Brightness.dark;
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(SelectableText))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('bar state survives swiping away and toggling dark mode', (
    tester,
  ) async {
    await _pump(tester, 'shop');
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text(r'Add for $48'));
      await tester.pumpAndSettle();
    }
    for (final (dx, title) in const [(-300.0, 'Maps'), (-300.0, 'Social')]) {
      await tester.flingFrom(const Offset(195, 400), Offset(dx, 0), 1200);
      await tester.pumpAndSettle();
      expect(_title(tester), title);
    }
    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();
    for (final (dx, title) in const [(300.0, 'Maps'), (300.0, 'Shop')]) {
      await tester.flingFrom(const Offset(195, 400), Offset(dx, 0), 1200);
      await tester.pumpAndSettle();
      expect(_title(tester), title);
    }
    expect(
      find.descendant(of: find.byType(BottomBarItem), matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      Theme.of(tester.element(find.byType(BottomBar))).brightness,
      Brightness.dark,
    );
  });

  testWidgets(
    'deep link, resize across device frame, and browser back work together',
    (tester) async {
      tester.binding.platformDispatcher.defaultRouteNameTestValue =
          '/showcase-chat';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ExampleApp());
      await tester.pumpAndSettle();
      expect(_title(tester), 'Chat');
      expect(find.byKey(const Key('device-frame')), findsOneWidget);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('device-frame')), findsNothing);
      expect(_title(tester), 'Chat');

      tester.view.physicalSize = const Size(1200, 900);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('device-frame')), findsOneWidget);
      expect(_title(tester), 'Chat');

      await tester.tap(find.byTooltip('Show code'));
      await tester.pumpAndSettle();
      expect(find.text('chat.dart'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('chat.dart'), findsNothing);
      expect(_title(tester), 'Chat');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Demos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
