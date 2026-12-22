import 'dart:convert';
import 'dart:io';

import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar_example/docs/snippets.dart'
    hide main;
import 'package:flutter_floating_bottom_bar_example/main.dart' show demos;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../tool/docs.dart' hide main;
import '../../tool/gallery.dart' show galleryPage;

const _site = 'https://codenameakshay.github.io/flutter-floating-bottom-bar';
const _raw =
    'https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar';

DocsSite _build() => DocsSite(root: '..')..build();

void _writeFile(Directory root, String path, String content) {
  File('${root.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
}

Directory _cloneSite({
  Map<String, String> overrides = const {},
  Set<String> delete = const {},
}) {
  final tmp = Directory.systemTemp.createTempSync('docs_site_test_');
  addTearDown(() => tmp.deleteSync(recursive: true));
  for (final name in const [
    'README.md',
    'EXAMPLES.md',
    'CONTRIBUTING.md',
    'CHANGELOG.md',
    'CODE_OF_CONDUCT.md',
  ]) {
    if (delete.contains(name)) continue;
    File('../$name').copySync('${tmp.path}/$name');
  }
  for (final dir in const [
    'docs',
    '.claude/skills/flutter-floating-bottom-bar',
    'example/lib',
  ]) {
    for (final entity in Directory('../$dir').listSync(recursive: true)) {
      if (entity is! File) continue;
      final rel = entity.path.replaceFirst(RegExp(r'^\.\./'), '');
      if (delete.contains(rel)) continue;
      final dst = File('${tmp.path}/$rel')..createSync(recursive: true);
      entity.copySync(dst.path);
    }
  }
  Directory('${tmp.path}/test/goldens').createSync(recursive: true);
  if (!delete.contains('test/goldens/gallery.json')) {
    File(
      '../test/goldens/gallery.json',
    ).copySync('${tmp.path}/test/goldens/gallery.json');
  }
  for (final entity in Directory('../test/goldens').listSync()) {
    if (entity is! File || !entity.path.endsWith('.png')) continue;
    final rel = entity.path.replaceFirst(RegExp(r'^\.\./'), '');
    if (delete.contains(rel)) continue;
    Link('${tmp.path}/$rel').createSync(entity.absolute.path);
  }
  for (final MapEntry(key: rel, value: content) in overrides.entries) {
    _writeFile(tmp, rel, content);
  }
  return tmp;
}

void main() {
  test('the docs build with no drifted quote and no dead link', () {
    final site = DocsSite(root: '..');
    final pages = site.build();
    expect(site.problems, isEmpty);
    expect(pages, isNotEmpty);
    expect(site.demoSlugs, demos.map((demo) => demo.slug).toSet());
    expect(DocsSite(root: '../').root, '..');
  });

  test('a drifted quote and each kind of dead link is a problem', () {
    final cases = {
      '<!-- example/lib/docs/snippets.dart#rtl -->\n```dart\nBottomBar()\n```':
          'drifted',
      '<!-- example/lib/docs/snippets.dart#nope -->\n```dart\nx\n```':
          'no region nope',
      '[a]($_site/#/not-a-demo)': 'no playground demo',
      '[a]($_site/docs/not-a-page/)': 'no docs page',
      '[a]($_site/docs/badges)': 'missing trailing /',
      '[a]($_site/docs/badges/#not-a-heading)': 'no heading',
      '[a]($_site/gallery/#nope)': 'no gallery anchor',
      '[a]($_site/gallery/images/nope.png)': 'no gallery image',
      '[a]($_site/not-published/)': 'nothing is published',
      '![]($_raw/main/test/goldens/nope.png)': 'no file test/goldens/nope.png',
      '[a](https://github.com/codenameakshay/flutter-floating-bottom-bar/blob/main/nope.md)':
          'no file nope.md',
      '[a](https://github.com/codenameakshay/flutter-floating-bottom-bar/blob/main/README.md#nope)':
          'dead anchor',
      '[a](../#/not-a-demo)': 'dead link',
      '[a](/#/not-a-demo)': 'dead link',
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

    final missingSlashDemo = _build()
      ..checkFile('CHANGELOG.md', '[a]($_site#/not-a-demo)')
      ..checkHeadings();
    expect(
      missingSlashDemo.problems,
      containsAll([
        contains('no playground demo'),
        contains('missing trailing /'),
      ]),
    );

    final valid = _build()
      ..checkFile(
        'CHANGELOG.md',
        '[a]($_site/docs/#start)\n'
            '[b]($_site/gallery/#bottom_bar_default)\n'
            '[c]($_site/gallery/#default-bar)\n'
            '[d]($_site/gallery/images/preset_glass_light.png)\n'
            '![]($_raw/main/test/goldens/preset_glass_light.png)\n'
            '[e](https://github.com/codenameakshay/flutter-floating-bottom-bar/blob/main/README.md#basic-usage)\n'
            '  ```md\n'
            '  [ignored](nope.md)\n'
            '  ```\n',
      )
      ..checkHeadings();
    expect(valid.problems, isEmpty);
  });

  test('fixQuotes rewrites drifted quotes safely and idempotently', () {
    final tmp = Directory.systemTemp.createTempSync('docs_fix_quotes_');
    addTearDown(() => tmp.deleteSync(recursive: true));

    _writeFile(tmp, 'example/lib/docs/snippets.dart', '''
void f() {
  // #region rtl
  return const BottomBarLayout(width: 320);
  // #endregion

  // #region min-indent
      final a = 1;
    final b = 2;
  // #endregion

  // #region return-comment
  return foo // keep return and comment
  // #endregion
}
''');
    _writeFile(tmp, 'README.md', '''
<!-- example/lib/docs/snippets.dart#rtl -->
```dart
OldCode()
```

<!-- example/lib/docs/snippets.dart#missing -->
```dart
KeepMe()
```

<!-- example/lib/docs/snippets.dart#min-indent -->
```dart
OldIndent()
```

<!-- example/lib/docs/snippets.dart#return-comment -->
```dart
OldReturn()
```
''');
    const unclosed = '''
<!-- example/lib/docs/snippets.dart#rtl -->
```dart
OldCode()

Prose that must not be eaten.

```bash
echo keep
```
''';
    _writeFile(tmp, 'EXAMPLES.md', unclosed);
    _writeFile(tmp, 'CONTRIBUTING.md', '# Contributing\n\nNo quotes here.\n');
    _writeFile(
      tmp,
      'CHANGELOG.md',
      '<!-- example/lib/docs/snippets.dart#rtl -->\n'
          '```dart\nconst BottomBarLayout(width: 320)\n```\n',
    );
    _writeFile(
      tmp,
      '.claude/skills/flutter-floating-bottom-bar/SKILL.md',
      '<!-- example/lib/docs/snippets.dart#rtl -->\n```dart\nStale()\n```\n',
    );

    final oldTime = DateTime.utc(2000, 1, 1);
    final contributing = File('${tmp.path}/CONTRIBUTING.md')
      ..setLastModifiedSync(oldTime);
    final changelog = File('${tmp.path}/CHANGELOG.md')
      ..setLastModifiedSync(oldTime);
    final examples = File('${tmp.path}/EXAMPLES.md')
      ..setLastModifiedSync(oldTime);

    // Trailing slash on root must still resolve skill files cleanly.
    DocsSite(root: '${tmp.path}/').fixQuotes();

    final readme = File('${tmp.path}/README.md');
    final expectedReadme = '''
<!-- example/lib/docs/snippets.dart#rtl -->
```dart
const BottomBarLayout(width: 320)
```

<!-- example/lib/docs/snippets.dart#missing -->
```dart
KeepMe()
```

<!-- example/lib/docs/snippets.dart#min-indent -->
```dart
  final a = 1;
final b = 2;
```

<!-- example/lib/docs/snippets.dart#return-comment -->
```dart
return foo // keep return and comment
```
''';
    expect(readme.readAsStringSync(), expectedReadme);
    expect(readme.readAsStringSync(), isNot(contains('null')));
    expect(
      File(
        '${tmp.path}/.claude/skills/flutter-floating-bottom-bar/SKILL.md',
      ).readAsStringSync(),
      '<!-- example/lib/docs/snippets.dart#rtl -->\n'
      '```dart\nconst BottomBarLayout(width: 320)\n```\n',
    );
    expect(examples.readAsStringSync(), unclosed);
    expect(examples.lastModifiedSync().toUtc(), oldTime);
    expect(contributing.lastModifiedSync().toUtc(), oldTime);
    expect(changelog.lastModifiedSync().toUtc(), oldTime);

    // Second call is idempotent and does not rewrite already-matching files.
    readme.setLastModifiedSync(oldTime);
    DocsSite(root: tmp.path).fixQuotes();
    expect(readme.readAsStringSync(), expectedReadme);
    expect(readme.lastModifiedSync().toUtc(), oldTime);
  });

  test(
    'fixQuotes aborts without writing when snippets has duplicate regions',
    () {
      final tmp = Directory.systemTemp.createTempSync('docs_dup_regions_');
      addTearDown(() => tmp.deleteSync(recursive: true));

      _writeFile(tmp, 'example/lib/docs/snippets.dart', '''
// #region dup
const a = 1;
// #endregion
// #region dup
const b = 2;
// #endregion
''');
      const original =
          '<!-- example/lib/docs/snippets.dart#dup -->\n```dart\nOld()\n```\n';
      _writeFile(tmp, 'README.md', original);
      _writeFile(tmp, 'EXAMPLES.md', '');
      _writeFile(tmp, 'CONTRIBUTING.md', '');
      _writeFile(tmp, 'CHANGELOG.md', '');

      final site = DocsSite(root: tmp.path)..fixQuotes();
      expect(site.problems, [contains('two regions dup')]);
      expect(File('${tmp.path}/README.md').readAsStringSync(), original);
    },
  );

  test(
    'docs checker catches directive, fence, summary, and snippet errors',
    () {
      final longWord = 'a' * 180;
      final snippets =
          '${File('../example/lib/docs/snippets.dart').readAsStringSync()}\n'
          '// #region unused_test_region\n'
          'const unusedTestValue = 1;\n'
          '// #endregion\n';
      final tmp = _cloneSite(
        overrides: {
          'example/lib/docs/snippets.dart': snippets,
          'docs/site/rtl.md':
              '# Right to left\n\n'
              '$longWord\n\n'
              '{{code nope}}\n\n'
              '{{golden nope}}\n\n'
              '{{include README.md}}\n\n'
              '```dart\n'
              'BottomBar()\n',
        },
      );
      final site = DocsSite(root: tmp.path);
      final pages = site.build();
      expect(
        site.problems,
        containsAll([
          contains('no region nope'),
          contains('no golden nope'),
          contains('bad include README.md'),
          contains('unclosed code fence'),
          contains('unused region unused_test_region'),
        ]),
      );
      expect(
        pages['rtl'],
        contains('<meta name="description" content="${'a' * 157}...">'),
      );
    },
  );

  test(
    'missing light or dark golden image records a problem without throwing',
    () {
      final bothMissing = _cloneSite(
        delete: {
          'test/goldens/preset_glass_light.png',
          'test/goldens/preset_glass_dark.png',
        },
      );
      final bothSite = DocsSite(root: bothMissing.path)..build();
      expect(
        bothSite.problems,
        containsAll([
          contains('missing golden test/goldens/preset_glass_light.png'),
          contains('missing golden test/goldens/preset_glass_dark.png'),
        ]),
      );

      final darkMissing = _cloneSite(
        delete: {'test/goldens/preset_glass_dark.png'},
      );
      final darkSite = DocsSite(root: darkMissing.path)..build();
      expect(
        darkSite.problems,
        contains(contains('missing golden test/goldens/preset_glass_dark.png')),
      );
    },
  );

  test('fenced comments are not anchors and <a name> anchors validate', () {
    final readme =
        '${File('../README.md').readAsStringSync()}\n\n'
        '<a name="pub-safe-anchor"></a>\n\n'
        '```bash\n'
        '# fenced-bash-comment\n'
        '```\n\n'
        '- Indented example:\n'
        '  ```bash\n'
        '  # indented-bash-comment\n'
        '  ```\n';
    final tmp = _cloneSite(overrides: {'README.md': readme});

    final ok = DocsSite(root: tmp.path)
      ..checkFile(
        'CHANGELOG.md',
        '[a](README.md#pub-safe-anchor)\n'
            '[b](https://github.com/codenameakshay/flutter-floating-bottom-bar/blob/main/README.md#pub-safe-anchor)\n',
      );
    expect(ok.problems, isEmpty);

    for (final link in const [
      '[a](README.md#fenced-bash-comment)',
      '[a](README.md#indented-bash-comment)',
      '[a](https://github.com/codenameakshay/flutter-floating-bottom-bar/blob/main/README.md#fenced-bash-comment)',
    ]) {
      final bad = DocsSite(root: tmp.path)..checkFile('CHANGELOG.md', link);
      expect(bad.problems, [contains('dead anchor')], reason: link);
    }
  });

  test('invalid gallery.json readme and demo slugs fail docs build', () {
    final manifest =
        (jsonDecode(File('../test/goldens/gallery.json').readAsStringSync())
                as List)
            .cast<Map<String, dynamic>>();
    manifest.first['readme'] = 'no-such-page';
    manifest.first['demo'] = 'no-such-demo';
    final tmp = _cloneSite(
      overrides: {'test/goldens/gallery.json': jsonEncode(manifest)},
    );
    final site = DocsSite(root: tmp.path)..build();
    expect(
      site.problems,
      containsAll([
        contains('gallery.json: no docs page no-such-page'),
        contains('gallery.json: no playground demo #/no-such-demo'),
      ]),
    );
  });

  test(
    'rendered HTML escapes attributes, trims golden suffixes, and includes landmarks',
    () {
      final manifest =
          (jsonDecode(File('../test/goldens/gallery.json').readAsStringSync())
                  as List)
              .cast<Map<String, dynamic>>();
      for (final feature in manifest) {
        for (final c
            in (feature['cases'] as List).cast<Map<String, dynamic>>()) {
          if (c['id'] == 'preset_glass') {
            c['caption'] = 'Glass "quoted" preset in light and dark';
          }
        }
      }
      final tmp = _cloneSite(
        overrides: {
          'test/goldens/gallery.json': jsonEncode(manifest),
          'docs/site/rtl.md':
              '# Right to left\n\n'
              'RTL layout support.\n\n'
              '{{demo minimal-api?a=1&b=2}}\n',
        },
      );
      final pages = DocsSite(root: tmp.path).build();

      expect(pages[''], contains('alt="Glass &quot;quoted&quot; preset"'));
      expect(pages[''], contains('<figcaption>Glass "quoted" preset. '));
      expect(pages['rtl'], contains('href="../../#/minimal-api?a=1&amp;b=2"'));
      expect(pages['go-router'], contains('href="../tabs-and-pages/"'));
      expect(pages['go-router'], isNot(contains('../../docs/tabs-and-pages/')));
      expect(
        pages['migrate'],
        allOf([
          contains('<footer>'),
          contains(':focus-visible'),
          contains('role="region" aria-label="Scrollable table"'),
          contains('.code.has-copy pre'),
          contains('<nav id="menu" tabindex="-1"'),
          contains('aria-live'),
        ]),
      );
      expect(pages['basic-usage'], contains('aria-label="Code example"'));

      final galleryHtml = galleryPage(
        [
          {
            'title': 'Glass & <Solid>',
            'readme': 'docs"bad',
            'demo': 'demo&x=1"bad',
            'cases': [
              {
                'id': 'case"id',
                'caption': 'Caption "q"',
                'shots': {'<dark>': 'shot"&.png'},
              },
            ],
          },
        ],
        '3.41.0<x>',
        (_) => (800, 600),
      );
      expect(galleryHtml, contains('href="../docs/docs&quot;bad/"'));
      expect(galleryHtml, contains('href="../#/demo&amp;x=1&quot;bad"'));
      expect(galleryHtml, contains('id="case&quot;id"'));
      expect(galleryHtml, contains('<span>&lt;dark&gt;</span>'));
      expect(galleryHtml, contains('src="images/shot&quot;&amp;.png"'));
      expect(galleryHtml, contains('Flutter 3.41.0&lt;x&gt;'));
    },
  );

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
