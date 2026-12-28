// Builds the static docs site from docs/site/, docs/migrate/ and the parts of
// README.md and EXAMPLES.md that those pages include.
//
//   dart run tool/docs.dart --check         # fail on a drifted quote or dead link
//   dart run tool/docs.dart --fix           # rewrite drifted quotes in place
//   dart run tool/docs.dart --out build/site/docs
//
// A page is Markdown with a `# Title` and a first paragraph, which becomes the
// search description. Four lines are special:
//
//   {{code name}}            the `#region name` of example/lib/docs/snippets.dart
//   {{golden case_id}}       a golden from test/goldens/gallery.json
//   {{demo slug}}            a link to a playground demo
//   {{include FILE.md#id}}   one section of another Markdown file
//
// ponytail: the Markdown reader knows only what these files use, and fails on
// block quotes and raw HTML. A package would have to join the golden lockfile.
import 'dart:convert';
import 'dart:io';

import 'gallery.dart' show pngSize, repoUrl, siteTokens;

const siteUrl = 'https://codenameakshay.github.io/flutter-floating-bottom-bar/';
const _package = 'flutter_floating_bottom_bar';
const _snippets = 'example/lib/docs/snippets.dart';

/// Every page in menu order, as its URL and its menu label.
const _menu = <String, List<(String, String)>>{
  'Start': [
    ('', 'All docs'),
    ('compare', 'Compare packages'),
    ('basic-usage', 'Install and first bar'),
    ('presets', 'Presets'),
    ('hide-on-scroll', 'Hide on scroll'),
    ('body-padding', 'Width and body padding'),
  ],
  'Look': [
    ('indicators', 'Indicators'),
    ('item-theme', 'Item theme'),
    ('badges', 'Badges'),
    ('glass-surface', 'Glass'),
    ('scroll-edge-surface', 'Scroll edge'),
    ('docked', 'Docked bar'),
  ],
  'Pieces': [
    ('items', 'Items'),
    ('centre-action', 'Centre action'),
    ('groups', 'Side buttons'),
    ('accessory', 'Mini player'),
    ('morph-between-bars', 'Morph between bars'),
    ('expand-into-a-panel', 'Panel'),
  ],
  'Scroll and motion': [
    ('minimize-on-scroll', 'Minimize on scroll'),
    ('follow-the-finger', 'Follow the finger'),
    ('nested-scroll', 'NestedScrollView'),
    ('webview', 'WebView'),
    ('custom-transitions', 'Motion and transitions'),
  ],
  'Navigation': [
    ('tabs-and-pages', 'Tabs and pages'),
    ('reselect-and-gestures', 'Reselect and gestures'),
    ('go-router', 'go_router'),
    ('adaptive-rail', 'Navigation rail'),
  ],
  'Platform': [
    ('accessibility', 'Accessibility'),
    ('rtl', 'Right to left'),
    ('edge-to-edge-and-safe-area', 'Edge-to-edge'),
  ],
  'Examples': [('recipes', 'Recipes'), ('showcase', 'Showcase')],
  'Migrate': [
    ('migrate', 'Overview'),
    ('migrate/bottom-navigation-bar', 'BottomNavigationBar'),
    ('migrate/navigation-bar', 'NavigationBar'),
    ('migrate/google-nav-bar', 'google_nav_bar'),
    ('migrate/convex-bottom-bar', 'convex_bottom_bar'),
    ('migrate/salomon-bottom-bar', 'salomon_bottom_bar'),
    ('migrate/persistent-bottom-nav-bar-v2', 'persistent_bottom_nav_bar_v2'),
    (
      'migrate/animated-bottom-navigation-bar',
      'animated_bottom_navigation_bar',
    ),
    ('migrate/from-v3', 'Version 3.x'),
    ('migrate/from-v1', 'Version 1.x'),
  ],
  'Reference': [('api', 'API tables'), ('claude-skill', 'Claude skill')],
};

/// Files that are not pages but link to the site, the demos or the repo.
const _linkedFiles = [
  'README.md',
  'EXAMPLES.md',
  'CONTRIBUTING.md',
  'CHANGELOG.md',
];
const _skill = '.claude/skills/flutter-floating-bottom-bar';

void main(List<String> args) {
  if (args.contains('--fix')) DocsSite().fixQuotes();
  final site = DocsSite();
  final pages = site.build();
  if (site.problems.isNotEmpty) {
    stderr
      ..writeln(site.problems.join('\n'))
      ..writeln('Docs: ${site.problems.length} problems.');
    exit(1);
  }
  if (args.contains('--check') ||
      (args.contains('--fix') && !args.contains('--out'))) {
    stdout.writeln('Docs: ${pages.length} pages, all quotes and links match.');
    return;
  }
  final i = args.indexOf('--out');
  final out = i >= 0 && i + 1 < args.length ? args[i + 1] : 'build/site/docs';
  for (final MapEntry(key: slug, value: html) in pages.entries) {
    File('$out/${_dir(slug)}index.html')
      ..createSync(recursive: true)
      ..writeAsStringSync(html);
  }
  File('$out/sitemap.xml').writeAsStringSync(
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
    '${pages.keys.map((s) => '<url><loc>${_attribute.convert('${siteUrl}docs/${_dir(s)}')}</loc></url>\n').join()}'
    '</urlset>\n',
  );
  stdout.writeln('Docs: ${pages.length} pages -> $out/index.html');
}

String _dir(String slug) => slug.isEmpty ? '' : '$slug/';

String _source(String slug) => switch (slug) {
  '' => 'docs/site/index.md',
  'migrate' => 'docs/migrate/README.md',
  _ when slug.startsWith('migrate/') => 'docs/$slug.md',
  _ => 'docs/site/$slug.md',
};

/// The anchor GitHub gives a heading.
String _anchor(String heading) => heading
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9 _-]'), '')
    .replaceAll(' ', '-');

const _text = HtmlEscape(HtmlEscapeMode.element);
const _attribute = HtmlEscape(HtmlEscapeMode.attribute);

/// The page being written: where it lives and what it holds so far.
class _Page {
  _Page(this.slug);

  final String slug;
  final ids = <String>{};
  String title = '';
  String description = '';
  String? image;
  bool explainedIndex = false;

  /// From this page to the docs root, and to the playground above it.
  String get docs => '../' * (slug.isEmpty ? 0 : slug.split('/').length);
  String get root => '$docs../';
}

class DocsSite {
  DocsSite({String root = '.'}) : root = _normalizeRoot(root);

  static const _rawRepoMainUrl =
      'https://raw.githubusercontent.com/codenameakshay/flutter-floating-bottom-bar/main/';

  static final _pageSlugs = {
    for (final group in _menu.values)
      for (final (slug, _) in group) slug,
  };

  static final _openFence = RegExp(r'^\s*(`{3,})[^`]*$');
  static final _closeFence = RegExp(r'^\s*(`{3,})\s*$');

  static String _normalizeRoot(String root) {
    final trimmed = root.replaceFirst(RegExp(r'/+$'), '');
    return trimmed.isEmpty ? (root.startsWith('/') ? '/' : '.') : trimmed;
  }

  static String _stripFences(String text) {
    final out = <String>[];
    var fence = 0;
    for (final line in const LineSplitter().convert(text)) {
      if (fence == 0) {
        if (_openFence.firstMatch(line) case final m?) {
          fence = m[1]!.length;
        } else {
          out.add(line);
        }
      } else if (_closeFence.firstMatch(line) case final m?
          when m[1]!.length >= fence) {
        fence = 0;
      }
    }
    return out.join('\n');
  }

  final String root;
  final problems = <String>[];

  /// Page URLs by Markdown source, and by `file#section` for included ones.
  final _urls = <String, String>{};
  final _links = <({String from, String slug, String id})>[];
  final _headings = <String, Set<String>>{};
  final _usedRegions = <String>{};
  late final _regions = _readRegions(_snippets);
  late final demoSlugs = _demoSlugs();
  late final _gallery = (jsonDecode(_read('test/goldens/gallery.json')) as List)
      .cast<Map<String, dynamic>>();
  late final _galleryFeatureSlugs = {
    for (final feature in _gallery)
      (feature['title'] as String).toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9]+'),
        '-',
      ),
  };
  late final _goldens = {
    for (final feature in _gallery)
      for (final c in (feature['cases'] as List).cast<Map<String, dynamic>>())
        c['id'] as String: c,
  };

  String _read(String path) => File('$root/$path').readAsStringSync();

  bool _exists(String path) =>
      path.isNotEmpty &&
      FileSystemEntity.typeSync('$root/$path') != FileSystemEntityType.notFound;

  bool _isFile(String path) =>
      path.isNotEmpty &&
      FileSystemEntity.typeSync('$root/$path') == FileSystemEntityType.file;

  bool _isDir(String path) =>
      path.isNotEmpty &&
      FileSystemEntity.typeSync('$root/$path') ==
          FileSystemEntityType.directory;

  Set<String> _fileAnchors(String file) => {
    for (final m in RegExp(
      r'^#+ (.+)$|<a (?:id|name)="([^"]+)">',
      multiLine: true,
    ).allMatches(_stripFences(_read(file))))
      m[2] ?? _anchor(m[1]!),
  };

  /// Renders every page, by slug, and fills [problems].
  Map<String, String> build() {
    final slugs = [
      for (final group in _menu.values)
        for (final (slug, _) in group) slug,
    ];
    final onDisk = {
      for (final dir in ['docs/site', 'docs/migrate'])
        for (final f in Directory('$root/$dir').listSync())
          if (f.path.endsWith('.md')) '$dir/${f.uri.pathSegments.last}',
    };
    final sources = slugs.map(_source).toSet();
    problems.addAll([
      for (final s in sources.difference(onDisk)) '$s: missing page',
      for (final s in onDisk.difference(sources)) '$s: not in the menu',
    ]);
    if (problems.isNotEmpty) return {};
    for (final slug in slugs) {
      final source = _source(slug);
      _urls[source] = slug;
      for (final m in RegExp(
        r'^\{\{include (\S+)#(\S+)\}\}$',
        multiLine: true,
      ).allMatches(_stripFences(_read(source)))) {
        _urls['${m[1]}#${m[2]}'] = slug;
        for (final line in const LineSplitter().convert(
          _stripFences(_section(m[1]!, m[2]!, source).$1.join('\n')),
        )) {
          if (RegExp(r'^#+ ').hasMatch(line)) {
            final id = _anchor(line.replaceFirst(RegExp('^#+ '), ''));
            _urls['${m[1]}#$id'] = '$slug#$id';
          }
        }
      }
    }
    for (final feature in _gallery) {
      final readme = feature['readme'];
      if (readme is! String || !_pageSlugs.contains(readme)) {
        problems.add('test/goldens/gallery.json: no docs page $readme');
      }
      final demo = feature['demo'];
      if (demo != null && (demo is! String || !demoSlugs.contains(demo))) {
        problems.add('test/goldens/gallery.json: no playground demo #/$demo');
      }
    }

    final pages = {for (final slug in slugs) _Page(slug): ''};
    for (final page in pages.keys) {
      final source = _source(page.slug);
      final body = _blocks(
        const LineSplitter().convert(_read(source)),
        source,
        page,
      );
      if (page.title.isEmpty) problems.add('$source: no # title');
      if (page.description.isEmpty) problems.add('$source: no first paragraph');
      pages[page] = _shell(page, source, body);
    }
    final titles = <String>{};
    for (final page in pages.keys) {
      if (!titles.add(page.title)) {
        problems.add('${_source(page.slug)}: title used twice');
      }
    }
    for (final file in _quotingFiles) {
      checkFile(file, _read(file));
    }
    _headings.addAll({for (final page in pages.keys) page.slug: page.ids});
    checkHeadings();
    problems.addAll([
      for (final name in _regions.keys)
        if (!_usedRegions.contains(name)) '$_snippets: unused region $name',
    ]);
    return {
      for (final MapEntry(:key, :value) in pages.entries) key.slug: value,
    };
  }

  Iterable<String> get _quotingFiles {
    final prefix = root == '/' ? '/' : '$root/';
    final skillDir = Directory('$root/$_skill');
    return [
      ..._linkedFiles,
      if (skillDir.existsSync())
        for (final f in skillDir.listSync(recursive: true))
          if (f.path.endsWith('.md')) f.path.substring(prefix.length),
    ];
  }

  static final _quote = RegExp(
    '<!-- ${RegExp.escape(_snippets)}#(\\S+) -->\\r?\\n```dart\\r?\\n((?:(?!^```)[^\\n]*\\n)*?)^```\\r?\$',
    multiLine: true,
  );

  /// Writes the current code into every quote outside the pages.
  void fixQuotes() {
    final regions = _regions;
    if (problems.isNotEmpty) return;
    for (final path in _quotingFiles) {
      final original = _read(path);
      final updated = original.replaceAllMapped(_quote, (m) {
        final name = m[1]!;
        final code = regions[name];
        if (code == null) return m[0]!;
        return '<!-- $_snippets#$name -->\n```dart\n$code\n```';
      });
      if (updated != original) {
        File('$root/$path').writeAsStringSync(updated);
      }
    }
  }

  /// Checks the headings that links seen so far point to.
  void checkHeadings() {
    for (final link in _links) {
      if (!(_headings[link.slug]?.contains(link.id) ?? false)) {
        problems.add('${link.from}: no heading #${link.id} on ${link.slug}/');
      }
    }
    _links.clear();
  }

  /// Checks the links and `<!-- snippets.dart#region -->` quotes of a Markdown
  /// file that is not a page.
  void checkFile(String path, String text) {
    for (final m in _quote.allMatches(text)) {
      final region = _region(m[1]!, path);
      if (region != null && region.trim() != m[2]!.trim()) {
        problems.add('$path: quote of $_snippets#${m[1]} drifted from it');
      }
    }
    final prose = _stripFences(text);
    for (final m in RegExp(
      r'''\]\(([^)\s]+)\)|(?:href|src)="([^"]+)"''',
    ).allMatches(prose)) {
      _resolve(m[1] ?? m[2]!, path, null);
    }
  }

  // Links -------------------------------------------------------------------

  /// The href for [target] as written in [source], or a problem.
  String _resolve(String target, String source, _Page? page) {
    final up = page?.root ?? '';
    final siteNoSlash = siteUrl.substring(0, siteUrl.length - 1);
    if (target == siteNoSlash || target.startsWith('$siteNoSlash#')) {
      final rest = target.substring(siteNoSlash.length);
      if (rest.startsWith('#/')) {
        final slug = rest.substring(2).split('?').first;
        if (!demoSlugs.contains(slug)) {
          problems.add('$source: no playground demo #/$slug');
        }
      }
      problems.add('$source: missing trailing / in $target');
      return '$up$rest';
    }
    if (target.startsWith(siteUrl)) {
      final rest = target.substring(siteUrl.length);
      if (rest.startsWith('#/')) {
        final slug = rest.substring(2).split('?').first;
        if (!demoSlugs.contains(slug)) {
          problems.add('$source: no playground demo #/$slug');
        }
      } else if (rest.startsWith('docs/')) {
        final [path, ...id] = rest.substring(5).split('#');
        if (path.isNotEmpty && !path.endsWith('/')) {
          problems.add('$source: missing trailing / in $target');
        }
        final slug = path.replaceFirst(RegExp(r'/$'), '');
        if (!_pageSlugs.contains(slug)) {
          problems.add('$source: no docs page $target');
        } else if (id.isNotEmpty) {
          _links.add((from: source, slug: slug, id: id.first));
        }
        if (page != null) {
          final href =
              '${page.docs}${_dir(slug)}${id.isEmpty ? '' : '#${id.first}'}';
          return href.isEmpty ? './' : href;
        }
      } else if (rest.startsWith('gallery/')) {
        final sub = rest.substring('gallery/'.length);
        if (sub.isEmpty) {
          // Gallery index.
        } else if (sub.startsWith('#')) {
          final id = sub.substring(1);
          if (!_goldens.containsKey(id) && !_galleryFeatureSlugs.contains(id)) {
            problems.add('$source: no gallery anchor #$id');
          }
        } else if (sub.startsWith('images/')) {
          final file = sub.substring('images/'.length);
          if (file.isEmpty ||
              file.contains('/') ||
              !_isFile('test/goldens/$file')) {
            problems.add('$source: no gallery image $file');
          }
        } else {
          problems.add('$source: nothing is published at $target');
        }
      } else if (rest.isNotEmpty) {
        problems.add('$source: nothing is published at $target');
      }
      return '$up$rest';
    }
    if (target.startsWith(_rawRepoMainUrl)) {
      final path = target
          .substring(_rawRepoMainUrl.length)
          .split('?')
          .first
          .split('#')
          .first;
      if (path.isEmpty || !_isFile(path)) {
        problems.add('$source: no file $path');
      }
      return target;
    }
    final inRepo = RegExp(
      '^${RegExp.escape(repoUrl)}/(blob|tree)/main/([^#]+)(?:#(.*))?\$',
    ).firstMatch(target);
    if (inRepo != null) {
      final kind = inRepo[1]!;
      final path = inRepo[2]!;
      final anchor = inRepo[3];
      if (kind == 'blob') {
        if (!_isFile(path)) {
          problems.add('$source: no file $path');
        } else if (anchor != null &&
            path.endsWith('.md') &&
            !_fileAnchors(path).contains(anchor)) {
          problems.add('$source: dead anchor $target');
        }
      } else if (!_exists(path)) {
        problems.add('$source: no file $path');
      }
      return target;
    }
    if (target.contains(':')) return target;

    final [path, ...id] = target.split('#');
    final file = path.isEmpty
        ? source
        : Uri.parse('repo:/$source').resolve(path).path.substring(1);
    final included = id.isEmpty ? null : _urls['$file#${id.first}'];
    final slug =
        included ??
        _urls[file] ??
        // The API tables link to feature sections the README used to have.
        (file == 'README.md' && id.isNotEmpty && _pageSlugs.contains(id.first)
            ? id.first
            : null);
    if (page != null && slug != null) {
      final [to, ...at] = slug.split('#');
      final anchor = included != null
          ? at.firstOrNull
          : file == 'README.md' && slug == id.firstOrNull
          ? null
          : id.firstOrNull;
      if (anchor != null) _links.add((from: source, slug: to, id: anchor));
      final href = '${page.docs}${_dir(to)}${anchor == null ? '' : '#$anchor'}';
      return href.isEmpty ? './' : href;
    }
    if (_isFile(file)) {
      if (id.isNotEmpty &&
          file.endsWith('.md') &&
          !_fileAnchors(file).contains(id.first)) {
        problems.add('$source: dead anchor $target');
      }
      return '$repoUrl/blob/main/$file${id.isEmpty ? '' : '#${id.first}'}';
    }
    if (id.isEmpty && file.isNotEmpty && !file.endsWith('/') && _isDir(file)) {
      return '$repoUrl/tree/main/$file';
    }
    problems.add('$source: dead link $target');
    return '$repoUrl/blob/main/$file${id.isEmpty ? '' : '#${id.first}'}';
  }

  Set<String> _demoSlugs() => {
    for (final file in [
      'example/lib/main.dart',
      'example/lib/recipes/recipes_page.dart',
    ])
      for (final m in RegExp(r"slug: '([\w-]+)',").allMatches(_read(file)))
        m[1]!,
    for (final m in RegExp(
      r"^        name: '([\w-]+)',",
      multiLine: true,
    ).allMatches(_read('example/lib/showcase/showcase_page.dart')))
      'showcase-${m[1]}',
  };

  // Code and sections -------------------------------------------------------

  /// The `// #region` blocks of a Dart file, without their indent. A region
  /// that is one `return x;` gives `x`.
  Map<String, String> _readRegions(String path) {
    final regions = <String, String>{};
    for (final m in RegExp(
      r'^ *// #region (\S+)\r?\n([\s\S]*?)^ *// #endregion',
      multiLine: true,
    ).allMatches(_read(path))) {
      final lines = const LineSplitter().convert(m[2]!.trimRight());
      final indents = [
        for (final l in lines)
          if (l.trim().isNotEmpty) l.length - l.trimLeft().length,
      ];
      final indent = indents.isEmpty
          ? 0
          : indents.reduce((a, b) => a < b ? a : b);
      var code = [
        for (final l in lines) l.trim().isEmpty ? '' : l.substring(indent),
      ].join('\n');
      if (code.startsWith('return ') && code.endsWith(';')) {
        code = code.substring(7, code.length - 1);
      }
      if (regions.containsKey(m[1])) problems.add('$path: two regions ${m[1]}');
      regions[m[1]!] = code;
    }
    return regions;
  }

  String? _region(String name, String source) {
    _usedRegions.add(name);
    final code = _regions[name];
    if (code == null) problems.add('$source: no region $name in $_snippets');
    return code;
  }

  /// The lines under the heading `#id` of [file] up to the next heading of
  /// its level, and that level.
  (List<String>, int) _section(String file, String id, String source) {
    if (!_isFile(file)) {
      problems.add('$source: no file $file');
      return (const [], 1);
    }
    final lines = const LineSplitter().convert(_read(file));
    var start = -1;
    var fence = 0;
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (fence == 0) {
        if (_openFence.firstMatch(line) case final m?) {
          fence = m[1]!.length;
        } else if (RegExp(r'^#+ ').hasMatch(line) &&
            _anchor(line.replaceFirst(RegExp('^#+ '), '')) == id) {
          start = i;
          break;
        }
      } else if (_closeFence.firstMatch(line) case final m?
          when m[1]!.length >= fence) {
        fence = 0;
      }
    }
    if (start < 0) {
      problems.add('$source: no section $file#$id');
      return (const [], 1);
    }
    final level = lines[start].indexOf(' ');
    final body = <String>[];
    fence = 0;
    for (final line in lines.skip(start + 1)) {
      if (fence == 0) {
        if (_openFence.firstMatch(line) case final m?) {
          fence = m[1]!.length;
        } else if (RegExp('^#{1,$level} ').hasMatch(line)) {
          break;
        }
      } else if (_closeFence.firstMatch(line) case final m?
          when m[1]!.length >= fence) {
        fence = 0;
      }
      body.add(line);
    }
    return (body, level);
  }

  // Markdown ----------------------------------------------------------------

  static final _item = RegExp(r'^(?:-|\d+\.) +');

  String _blocks(
    List<String> lines,
    String source,
    _Page page, {
    int shift = 0,
  }) {
    final html = StringBuffer();
    String inline(String s) => _inline(s, source, page);
    var i = 0;
    while (i < lines.length) {
      final line = lines[i];
      if (line.trim().isEmpty || RegExp(r'^<!--.*-->$').hasMatch(line)) {
        i++;
      } else if (RegExp(r'^(`{3,})[^`]*$').firstMatch(line) case final fence?) {
        final len = fence[1]!.length;
        final end = lines.indexWhere((l) {
          final m = _closeFence.firstMatch(l);
          return m != null && m[1]!.length >= len;
        }, i + 1);
        if (end < 0) {
          problems.add('$source: unclosed code fence');
          break;
        }
        html.write(_code(lines.sublist(i + 1, end).join('\n'), page));
        i = end + 1;
      } else if (RegExp(r'^\{\{(\w+) (\S+)\}\}$').firstMatch(line)
          case final m?) {
        html.write(_directive(m[1]!, m[2]!, source, page));
        i++;
      } else if (line == '{{pages}}') {
        html.write(_pageList(page));
        i++;
      } else if (RegExp(r'^(#+) (.+)$').firstMatch(line) case final m?) {
        final level = m[1]!.length - shift;
        final id = _anchor(m[2]!);
        if (!page.ids.add(id)) problems.add('$source: two headings #$id');
        if (level == 1) page.title = _plain(m[2]!);
        html.writeln('<h$level id="$id">${inline(m[2]!)}</h$level>');
        i++;
      } else if (line.startsWith('|')) {
        final end = lines.indexWhere((l) => !l.startsWith('|'), i);
        final rows = lines.sublist(i, end < 0 ? lines.length : end);
        i += rows.length;
        html.write(
          '<div class="table" tabindex="0" role="region" aria-label="Scrollable table"><table><thead>',
        );
        for (final (n, row) in rows.indexed) {
          if (n == 1) continue;
          final cells = row
              .substring(1, row.trimRight().length - 1)
              .split(RegExp(r'(?<!\\)\|'))
              .map((c) => inline(c.trim().replaceAll(r'\|', '|')));
          final tag = n == 0 ? 'th' : 'td';
          html.write('<tr><$tag>${cells.join('</$tag><$tag>')}</$tag></tr>');
          if (n == 0) html.write('</thead><tbody>');
        }
        html.writeln('</tbody></table></div>');
      } else if (_item.hasMatch(line)) {
        final tag = line.startsWith('-') ? 'ul' : 'ol';
        html.write('<$tag>');
        while (i < lines.length && _item.hasMatch(lines[i])) {
          final item = [lines[i].replaceFirst(_item, '')];
          for (i++; i < lines.length; i++) {
            final next = lines[i];
            if (next.startsWith('  ')) {
              item.add(next.trimLeft());
            } else if (next.trim().isEmpty &&
                i + 1 < lines.length &&
                (lines[i + 1].startsWith('  ') ||
                    _item.hasMatch(lines[i + 1]))) {
              item.add('');
            } else {
              break;
            }
          }
          final paragraphs = item.join('\n').trim().split(RegExp(r'\n\s*\n'));
          html.write(
            '<li>${paragraphs.map(inline).join('</li><li>')}</li>'.replaceAll(
              '</li><li>',
              '<br>',
            ),
          );
        }
        html.writeln('</$tag>');
      } else {
        if (RegExp(r'^\s*[<>]').hasMatch(line) || line.startsWith('{{')) {
          problems.add('$source: tool/docs.dart cannot read "$line"');
        }
        final paragraph = [line];
        for (i++; i < lines.length; i++) {
          final next = lines[i];
          if (next.trim().isEmpty ||
              RegExp(r'^(```|#|\||\{\{)').hasMatch(next) ||
              _item.hasMatch(next)) {
            break;
          }
          paragraph.add(next);
        }
        final text = paragraph.join('\n');
        if (page.description.isEmpty) page.description = _summary(text);
        html.writeln('<p>${inline(text)}</p>');
      }
    }
    return html.toString();
  }

  String _inline(String text, String source, _Page page) {
    final codes = <String>[];
    var s = text.replaceAllMapped(RegExp(r'`([^`]+)`'), (m) {
      codes.add('<code>${_text.convert(m[1]!)}</code>');
      return '\u0000${codes.length - 1}\u0000';
    });
    s = _text.convert(s);
    s = s.replaceAllMapped(RegExp(r'\[([^\]]+)\]\(([^)\s]+)\)'), (m) {
      final href = _resolve(m[2]!.replaceAll('&amp;', '&'), source, page);
      return '<a href="${_attribute.convert(href)}">${m[1]}</a>';
    });
    s = s
        .replaceAllMapped(
          RegExp(r'\*\*(.+?)\*\*', dotAll: true),
          (m) => '<strong>${m[1]}</strong>',
        )
        .replaceAllMapped(
          RegExp(r'(?<!\w)\*([^*\s][^*]*)\*'),
          (m) => '<em>${m[1]}</em>',
        );
    return s.replaceAllMapped(
      RegExp('\u0000(\\d+)\u0000'),
      (m) => codes[int.parse(m[1]!)],
    );
  }

  String _plain(String markdown) => markdown
      .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]+\)'), (m) => m[1]!)
      .replaceAll(RegExp(r'[`*]'), '')
      .replaceAll(RegExp(r'\s+'), ' ');

  /// Whole sentences up to the length search results show.
  String _summary(String paragraph) {
    final text = _plain(paragraph);
    if (text.length <= 160) return text;
    final end = text.lastIndexOf('. ', 158);
    if (end > 60) return text.substring(0, end + 1);
    final cut = text.lastIndexOf(' ', 157);
    return '${text.substring(0, cut > 0 ? cut : 157)}...';
  }

  String _code(String code, _Page page) {
    final explain =
        !page.explainedIndex &&
        code.contains('=> index = i') &&
        !code.contains('int index = 0;');
    if (explain) page.explainedIndex = true;
    return '<div class="code"><pre tabindex="0" aria-label="Code example"><code>${_text.convert(code)}</code></pre></div>\n'
        '${explain ? '<p class="note"><code>index</code> is an <code>int</code> field in your <code>State</code>. '
                  'See <a href="${page.docs}basic-usage/">a full page with a bar</a>.</p>\n' : ''}';
  }

  String _directive(String name, String argument, String source, _Page page) {
    switch (name) {
      case 'code':
        return _code(_region(argument, source) ?? '', page);
      case 'demo':
        final href = _resolve('$siteUrl#/$argument', source, page);
        return '<p><a class="demo" href="${_attribute.convert(href)}">Try it live in your browser</a></p>\n';
      case 'include':
        final parts = argument.split('#');
        if (parts.length != 2 || parts[0].isEmpty || parts[1].isEmpty) {
          problems.add('$source: bad include $argument');
          return '';
        }
        final (lines, level) = _section(parts[0], parts[1], source);
        return _blocks(lines, parts[0], page, shift: level - 1);
      case 'golden':
        final shots = _goldens[argument]?['shots'] as Map?;
        final light = shots?['light'] ?? shots?[''];
        if (light is! String) {
          problems.add('$source: no golden $argument in gallery.json');
          return '';
        }
        final dark = shots!['dark'] as String?;
        var missing = false;
        if (!_isFile('test/goldens/$light')) {
          problems.add('$source: missing golden test/goldens/$light');
          missing = true;
        }
        if (dark != null && !_isFile('test/goldens/$dark')) {
          problems.add('$source: missing golden test/goldens/$dark');
          missing = true;
        }
        if (missing) return '';
        final (w, h) = pngSize(File('$root/test/goldens/$light'));
        final images = '${page.root}gallery/images';
        page.image ??= '${siteUrl}gallery/images/$light';
        final rawCaption = (_goldens[argument]!['caption'] as String)
            .replaceFirst(
              RegExp(
                r' in light(?:, dark and right to left| and dark(?: themes)?)$',
              ),
              '',
            );
        final alt = _attribute.convert(rawCaption);
        final caption = _text.convert(rawCaption);
        final darkSrc = dark == null
            ? ''
            : '<source srcset="${_attribute.convert('$images/$dark')}" media="(prefers-color-scheme: dark)">';
        final lightSrc = _attribute.convert('$images/$light');
        final galleryHref = _attribute.convert(
          '${page.root}gallery/#$argument',
        );
        // The 800 x 600 goldens are a bar at the bottom of an empty page.
        return '<figure><picture${(w, h) == (800, 600) ? ' class="crop"' : ''}>'
            '$darkSrc'
            '<img src="$lightSrc" width="$w" height="$h" alt="$alt"></picture>'
            '<figcaption>$caption. <a href="$galleryHref">See it in the gallery</a></figcaption></figure>\n';
      default:
        problems.add('$source: unknown directive $name');
        return '';
    }
  }

  // Page --------------------------------------------------------------------

  String _pageList(_Page page) {
    final out = <String>[];
    for (final MapEntry(key: group, value: entries) in _menu.entries) {
      final id = _anchor(group);
      if (!page.ids.add(id)) {
        problems.add('${_source(page.slug)}: two headings #$id');
      }
      out.add('<h2 id="$id">${_text.convert(group)}</h2>\n<ul>');
      for (final (slug, label) in entries) {
        if (slug.isNotEmpty) {
          out.add(
            '<li><a href="${_attribute.convert('${page.docs}${_dir(slug)}')}">${_text.convert(label)}</a>: ${_text.convert(_lead(slug))}</li>',
          );
        }
      }
      out.add('</ul>\n');
    }
    return out.join('\n');
  }

  String _lead(String slug) {
    final lines = _read(_source(slug)).split('\n').skip(1);
    final text = lines
        .skipWhile((l) => l.trim().isEmpty)
        .takeWhile((l) => l.trim().isNotEmpty)
        .join(' ');
    return _plain(text).split(RegExp(r'(?<=\.) ')).first;
  }

  String _shell(_Page page, String source, String body) {
    final title = _attribute.convert(
      page.slug.isEmpty ? page.title : '${page.title} | $_package',
    );
    final description = _attribute.convert(page.description);
    final url = _attribute.convert('${siteUrl}docs/${_dir(page.slug)}');
    final ogImage = page.image == null
        ? ''
        : '<meta property="og:image" content="${_attribute.convert(page.image!)}">\n';
    final menu = StringBuffer();
    for (final MapEntry(key: group, value: entries) in _menu.entries) {
      menu.write('<h2>${_text.convert(group)}</h2><ul>');
      for (final (slug, label) in entries) {
        final href = '${page.docs}${_dir(slug)}';
        menu.write(
          '<li><a href="${_attribute.convert(href.isEmpty ? './' : href)}"'
          '${slug == page.slug ? ' aria-current="page"' : ''}>${_text.convert(label)}</a></li>',
        );
      }
      menu.writeln('</ul>');
    }
    return '''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$title</title>
<meta name="description" content="$description">
<link rel="canonical" href="$url">
<meta property="og:type" content="article">
<meta property="og:title" content="$title">
<meta property="og:description" content="$description">
<meta property="og:url" content="$url">
$ogImage<link rel="icon" type="image/png" href="${page.root}favicon.png">
<style>
$siteTokens$_css</style>
</head>
<body>
<a class="skip" href="#main">Skip to content</a>
<header>
<a class="home" href="${page.docs.isEmpty ? './' : page.docs}">$_package</a>
<nav aria-label="Site"><a class="menu-link" href="#menu">All pages</a><a href="${page.root}">Playground</a><a href="${page.root}gallery/">Gallery</a><a href="$repoUrl">GitHub</a></nav>
</header>
<div class="columns">
<main id="main" tabindex="-1">
$body</main>
<nav id="menu" tabindex="-1" aria-label="Docs pages">
$menu<h2>Elsewhere</h2><ul><li><a href="${page.root}#/configurator">Build a bar in the browser</a></li><li><a href="https://pub.dev/packages/$_package">pub.dev</a></li></ul>
</nav>
</div>
<footer>
<p class="edit"><a href="${_attribute.convert('$repoUrl/edit/main/$source')}">Edit this page</a></p>
</footer>
<script>
// Adds a copy button to each code block. The page works without it.
if (navigator.clipboard) document.querySelectorAll('.code').forEach((block) => {
  const button = document.createElement('button');
  button.type = 'button';
  button.textContent = 'Copy';
  const status = document.createElement('span');
  status.className = 'sr-only';
  status.setAttribute('aria-live', 'polite');
  let timer;
  button.onclick = async () => {
    clearTimeout(timer);
    try {
      await navigator.clipboard.writeText(block.querySelector('code').textContent);
      button.textContent = 'Copied';
      status.textContent = 'Copied';
    } catch (_) {
      button.textContent = 'Failed';
      status.textContent = 'Copy failed';
    }
    timer = setTimeout(() => {
      button.textContent = 'Copy';
      status.textContent = '';
    }, 2000);
  };
  block.classList.add('has-copy');
  block.append(button, status);
});
</script>
</body>
</html>
''';
  }
}

const _css = '''
html { -webkit-text-size-adjust: 100%; text-size-adjust: 100%; }
body { margin: 0; background: var(--bg); color: var(--fg); font: 16px/1.6 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; }
a { color: var(--accent); text-underline-offset: 2px; }
:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
.skip { position: absolute; left: -9999px; }
.skip:focus { left: 8px; top: 8px; padding: 8px 12px; background: var(--card); border: 1px solid var(--accent); z-index: 1; }
header { display: flex; flex-wrap: wrap; align-items: center; gap: 0 20px; padding: 8px 16px; border-bottom: 1px solid var(--line); }
header a { display: inline-block; padding: 6px 0; }
.home { font-weight: 600; color: var(--fg); text-decoration: none; }
header nav { display: flex; flex-wrap: wrap; gap: 0 16px; font-size: 15px; }
.columns { max-width: 1080px; margin: 0 auto; }
main { padding: 0 16px 32px; min-width: 0; max-width: 760px; outline: none; }
h1 { font-size: 28px; line-height: 1.2; letter-spacing: -0.01em; margin: 24px 0 12px; text-wrap: balance; }
main h2 { font-size: 21px; line-height: 1.3; margin: 36px 0 8px; }
main h3 { font-size: 17px; margin: 28px 0 6px; }
p, main ul, main ol { margin: 0 0 14px; }
main ul, main ol { padding-left: 22px; }
main li { margin-bottom: 6px; }
main p, main li { overflow-wrap: break-word; }
code { font: 0.875em/1.5 ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; overflow-wrap: anywhere; }
.code { position: relative; margin: 0 0 14px; }
pre { margin: 0; padding: 14px; overflow-x: auto; background: var(--card); border: 1px solid var(--line); border-radius: 10px; }
.code.has-copy pre { padding-top: 44px; }
pre code { font-size: 13.5px; line-height: 1.5; overflow-wrap: normal; }
.code button { position: absolute; top: 6px; right: 6px; min-width: 56px; min-height: 32px; font: inherit; font-size: 13px; color: var(--fg); background: var(--bg); border: 1px solid var(--muted); border-radius: 6px; cursor: pointer; }
.sr-only { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); white-space: nowrap; }
.note { font-size: 14px; color: var(--muted); }
.demo { display: inline-block; padding: 9px 16px; border-radius: 999px; background: var(--accent); color: var(--bg); text-decoration: none; font-weight: 600; }
figure { margin: 0 0 14px; max-width: 480px; }
picture { display: block; border: 1px solid var(--line); border-radius: 10px; overflow: hidden; }
img { display: block; width: 100%; height: auto; }
.crop { position: relative; aspect-ratio: 5 / 2; }
.crop img { position: absolute; bottom: 0; left: -50%; width: 200%; max-width: none; }
figcaption { font-size: 14px; color: var(--muted); padding-top: 6px; }
.table { overflow-x: auto; margin: 0 0 14px; }
table { border-collapse: collapse; width: 100%; font-size: 15px; }
th, td { text-align: left; vertical-align: top; padding: 8px 12px 8px 0; border-bottom: 1px solid var(--line); min-width: 7em; }
footer { max-width: 1080px; margin: 0 auto; padding: 0 16px 32px; font-size: 14px; }
.edit { margin: 0; }
#menu { padding: 8px 16px 40px; border-top: 1px solid var(--line); }
#menu:focus { outline: none; }
#menu h2 { font-size: 13px; color: var(--muted); margin: 18px 0 2px; }
#menu ul { list-style: none; margin: 0; padding: 0; }
#menu a { display: block; padding: 5px 0; font-size: 15px; text-decoration: none; overflow-wrap: anywhere; }
#menu a:hover { text-decoration: underline; }
#menu [aria-current] { color: var(--fg); font-weight: 600; }
@media (min-width: 900px) {
  .menu-link { display: none !important; }
  .columns { display: grid; grid-template-columns: 230px minmax(0, 1fr); }
  #menu { grid-column: 1; grid-row: 1; border: 0; }
  main { grid-column: 2; grid-row: 1; }
  footer { padding-left: 246px; }
}
''';
