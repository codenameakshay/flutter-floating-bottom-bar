import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar_example/docs/snippets.dart'
    hide main;
import 'package:flutter_floating_bottom_bar_example/main.dart' show demos;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../tool/docs.dart' hide main;

const _site = 'https://codenameakshay.github.io/flutter-floating-bottom-bar';

DocsSite _build() => DocsSite(root: '..')..build();

void main() {
  test('the docs build with no drifted quote and no dead link', () {
    final site = DocsSite(root: '..');
    final pages = site.build();
    expect(site.problems, isEmpty);
    expect(pages, isNotEmpty);
    expect(site.demoSlugs, demos.map((demo) => demo.slug).toSet());
  });

  test('a drifted quote and each kind of dead link is a problem', () {
    final cases = {
      '<!-- example/lib/docs/snippets.dart#rtl -->\n```dart\nBottomBar()\n```':
          'drifted',
      '<!-- example/lib/docs/snippets.dart#nope -->\n```dart\nx\n```':
          'no region nope',
      '[a]($_site/#/not-a-demo)': 'no playground demo',
      '[a]($_site/docs/not-a-page/)': 'no docs page',
      '[a]($_site/docs/badges/#not-a-heading)': 'no heading',
      '[a]($_site/not-published/)': 'nothing is published',
      '[a](https://github.com/codenameakshay/flutter-floating-bottom-bar/blob/main/nope.md)':
          'no file nope.md',
      '[a](nope.md)': 'dead link',
      '[a](README.md#nope)': 'dead anchor',
      '[a](#nope)': 'dead anchor',
    };
    for (final MapEntry(key: text, value: problem) in cases.entries) {
      final site = _build()
        ..checkFile('CHANGELOG.md', text)
        ..checkHeadings();
      expect(site.problems, [contains(problem)], reason: text);
    }
  });

  for (final name in SnippetState().all.keys) {
    for (final size in const [Size(320, 640), Size(800, 600)]) {
      testWidgets('snippet $name works at ${size.width}', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(home: Snippet(name)));
        await tester.pumpAndSettle();
        expect(find.byType(BottomBar), findsOneWidget);
        final items = find.byType(BottomBarItem);
        if (items.evaluate().length > 1) {
          await tester.tap(items.at(1));
          await tester.pumpAndSettle();
        }
        final list = find.byType(Scrollable).hitTestable();
        if (list.evaluate().isNotEmpty) {
          await tester.drag(
            list.first,
            const Offset(0, -300),
            warnIfMissed: false,
          );
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the first bar and the rail switch tabs', (tester) async {
    for (final page in const [HomePage(), AdaptiveHome()]) {
      await tester.pumpWidget(MaterialApp(home: page));
      await tester.tap(find.byType(BottomBarItem).at(2));
      await tester.pumpAndSettle();
      final items = tester.widget<BottomBarItems>(find.byType(BottomBarItems));
      expect(items.selectedIndex, 2);
    }
  });

  testWidgets('the switcher and the panel open and close', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Snippet('switcher')));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(find.text('3 selected'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear selection'));
    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: Snippet('panel')));
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Share'), findsNothing);
  });

  testWidgets('the mini player moves beside the pill', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BottomBar(
          scrollBehavior: const BottomBarScrollBehavior(
            minimizeBehavior: BottomBarMinimizeBehavior.onScrollDown,
          ),
          accessory: const NowPlaying(),
          body: const Scaffold(body: Feed()),
          child: const BottomBarItems(
            selectedIndex: 0,
            children: SnippetState.items,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.album), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.album), findsNothing);
    expect(find.text('Midnight Drive'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final MapEntry(key: name, value: build) in {
    'go_router': goRouter,
    'go_router rail': goRouterRail,
  }.entries) {
    testWidgets('$name keeps each tab', (tester) async {
      final GoRouter router = build();
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BottomBarItem).at(1));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/search');
      expect(tester.takeException(), isNull);
    });
  }
}
