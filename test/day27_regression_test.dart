import 'package:flutter/services.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_floating_bottom_bar/src/internal/bar_surface.dart';
import 'package:flutter_floating_bottom_bar/src/internal/minimize.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _dark = Color(0xFF101014);

Widget _app(
  Widget home, {
  bool highContrast = false,
  EdgeInsets padding = EdgeInsets.zero,
}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      highContrast: highContrast,
      padding: padding,
      viewPadding: padding,
    ),
    child: child!,
  ),
  home: Scaffold(body: home),
);

BottomBarItems _items({Widget? label, Widget? badge, String? tooltip}) =>
    BottomBarItems(
      selectedIndex: 0,
      onSelected: (_) {},
      children: [
        BottomBarItem(
          icon: const Icon(Icons.inbox),
          label: label ?? const Text('Inbox'),
          badge: badge,
          tooltip: tooltip,
        ),
        const BottomBarItem(icon: Icon(Icons.person), label: Text('Me')),
      ],
    );

class _OldItems extends BottomBarItems {
  const _OldItems({required super.children, super.centerAction});

  @override
  MainAxisAlignment get spacing => MainAxisAlignment.end;
}

void main() {
  group('high contrast', () {
    Future<BarSurface> pump(
      WidgetTester tester,
      BottomBarThemeData theme, {
      bool rail = false,
    }) async {
      await tester.pumpWidget(
        _app(
          rail
              ? BottomBarAdaptive(
                  breakpoint: 0,
                  theme: theme,
                  items: _items(),
                  body: const SizedBox.expand(),
                )
              : BottomBar(
                  theme: theme,
                  body: const SizedBox.expand(),
                  child: _items(),
                ),
          highContrast: true,
        ),
      );
      await tester.pumpAndSettle();
      return tester.widget<BarSurface>(find.byType(BarSurface));
    }

    Color surfaceContainer(WidgetTester tester) => Theme.of(
      tester.element(find.byType(BarSurface)),
    ).colorScheme.surfaceContainer;

    for (final rail in [false, true]) {
      testWidgets('keeps an opaque surface colour, rail=$rail', (tester) async {
        const gradient = LinearGradient(colors: [_dark, Colors.black]);
        final bar = await pump(
          tester,
          const BottomBarThemeData(
            surface: BottomBarSurface.solid(color: _dark, gradient: gradient),
          ),
          rail: rail,
        );
        expect(bar.surface!.tint, _dark);
        expect(bar.surface!.gradient, gradient);
      });

      testWidgets('replaces see-through colours, rail=$rail', (tester) async {
        for (final surface in const [
          BottomBarSurface.glass(tint: _dark),
          BottomBarSurface.solid(color: Color(0x80101014)),
        ]) {
          final bar = await pump(
            tester,
            BottomBarThemeData(surface: surface),
            rail: rail,
          );
          expect(bar.surface!.tint, surfaceContainer(tester));
        }
      });

      testWidgets('fallbackColor beats an opaque colour, rail=$rail', (
        tester,
      ) async {
        final bar = await pump(
          tester,
          const BottomBarThemeData(
            surface: BottomBarSurface.solid(
              color: _dark,
              gradient: LinearGradient(colors: [_dark, Colors.black]),
              fallbackColor: Color(0xFFFF0000),
            ),
          ),
          rail: rail,
        );
        expect(bar.surface!.tint, const Color(0xFFFF0000));
        expect(bar.surface!.gradient, isNull);
      });
    }

    testWidgets('fills a see-through surfaceContainer', (tester) async {
      for (final surface in const [
        BottomBarSurface.solid(),
        BottomBarSurface.glass(),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: const ColorScheme.light(
                surfaceContainer: Color(0x80FFFFFF),
              ),
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(highContrast: true),
              child: child!,
            ),
            home: BottomBar(
              theme: BottomBarThemeData(surface: surface),
              body: const SizedBox.expand(),
              child: _items(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bar = tester.widget<BarSurface>(find.byType(BarSurface));
        expect(bar.surface!.tint, const Color(0xFFFFFFFF));
      }
    });

    testWidgets('keeps an opaque barDecoration that blends to an edge', (
      tester,
    ) async {
      final bar = await pump(
        tester,
        const BottomBarThemeData(
          barDecoration: BoxDecoration(color: _dark),
          scrollEdgeSurface: BottomBarSurface(fillOpacity: 0),
        ),
      );
      expect(bar.surface!.tint, _dark);
      expect(bar.edgeSurface!.tint, _dark);
    });

    testWidgets('a clear edge fills like the surface it replaces', (
      tester,
    ) async {
      const clear = BottomBarSurface(fillOpacity: 0);
      var bar = await pump(
        tester,
        const BottomBarThemeData(
          surface: BottomBarSurface.glass(fallbackColor: _dark),
          scrollEdgeSurface: clear,
        ),
      );
      expect(bar.edgeSurface!.tint, _dark);
      expect(bar.edgeSurface!.fillOpacity, 1);

      bar = await pump(
        tester,
        const BottomBarThemeData(
          surface: BottomBarSurface.glass(),
          scrollEdgeSurface: clear,
        ),
      );
      expect(bar.edgeSurface!.tint, surfaceContainer(tester));
    });
  });

  group('switcher autofocus', () {
    Future<FocusNode> pump(WidgetTester tester, {required bool inBody}) async {
      final button = FocusNode();
      addTearDown(button.dispose);
      var writing = false;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) {
              final open = IconButton(
                focusNode: button,
                tooltip: 'Write',
                onPressed: () => setState(() => writing = true),
                icon: const Icon(Icons.edit),
              );
              return BottomBar(
                trailing: inBody ? null : open,
                body: inBody ? Center(child: open) : const SizedBox.expand(),
                child: BottomBarSwitcher(
                  child: writing
                      ? const TextField(autofocus: true)
                      : const SizedBox(height: 56),
                ),
              );
            },
          ),
        ),
      );
      button.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      return button;
    }

    bool fieldFocused(WidgetTester tester) => tester
        .widget<EditableText>(find.byType(EditableText))
        .focusNode
        .hasPrimaryFocus;

    testWidgets('moves on from a button in the same bar', (tester) async {
      await pump(tester, inBody: false);
      expect(fieldFocused(tester), isTrue);
    });

    testWidgets('leaves focus in the body alone', (tester) async {
      final button = await pump(tester, inBody: true);
      expect(fieldFocused(tester), isFalse);
      expect(button.hasPrimaryFocus, isTrue);
    });
  });

  testWidgets('switcher autofocus leaves a dialog its focus', (tester) async {
    final button = FocusNode();
    final field = FocusNode();
    addTearDown(button.dispose);
    addTearDown(field.dispose);
    late StateSetter setState;
    var writing = false;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, set) {
            setState = set;
            return BottomBar(
              trailing: IconButton(
                focusNode: button,
                tooltip: 'Write',
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(
                    child: TextField(focusNode: field, autofocus: true),
                  ),
                ),
                icon: const Icon(Icons.edit),
              ),
              body: const SizedBox.expand(),
              child: BottomBarSwitcher(
                child: writing
                    ? const TextField(autofocus: true)
                    : const SizedBox(height: 56),
              ),
            );
          },
        ),
      ),
    );
    button.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(field.hasPrimaryFocus, isTrue);

    setState(() => writing = true);
    await tester.pumpAndSettle();
    expect(field.hasPrimaryFocus, isTrue);
  });

  group('minimized pill name', () {
    Future<String> pillLabel(WidgetTester tester, Widget items) async {
      final handle = tester.ensureSemantics();
      final controller = BottomBarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          BottomBar(
            controller: controller,
            body: const SizedBox.expand(),
            child: items,
          ),
        ),
      );
      controller.minimize();
      await tester.pumpAndSettle();
      final label = tester.getSemantics(find.byType(CompactPillButton)).label;
      expect(tester.takeException(), isNull);
      handle.dispose();
      return label.replaceAll('\n', ', ');
    }

    const custom = Row(
      mainAxisSize: MainAxisSize.min,
      children: [Text('Post'), Text('box')],
    );

    testWidgets('reads a custom label before its badge', (tester) async {
      expect(
        await pillLabel(
          tester,
          _items(label: custom, badge: const BottomBarBadge.count(3)),
        ),
        'Post, box, 3 new',
      );
      expect(await pillLabel(tester, _items(label: custom)), 'Post, box');
    });

    testWidgets('skips empty names', (tester) async {
      const badge = BottomBarBadge.count(3);
      expect(
        await pillLabel(tester, _items(tooltip: '', badge: badge)),
        'Inbox, 3 new',
      );
      expect(
        await pillLabel(
          tester,
          BottomBarItems(
            selectedIndex: 0,
            children: const [
              BottomBarItem(
                icon: Icon(Icons.inbox),
                semanticLabel: '',
                badge: badge,
              ),
            ],
          ),
        ),
        '3 new',
      );
    });

    testWidgets('reads a label with a GlobalKey without mounting it twice', (
      tester,
    ) async {
      const badge = BottomBarBadge.count(3);
      for (final label in [
        SizedBox(key: GlobalKey(), child: custom),
        Padding(
          padding: EdgeInsets.zero,
          child: SizedBox(key: GlobalKey(), child: custom),
        ),
      ]) {
        expect(
          await pillLabel(tester, _items(label: label, badge: badge)),
          'Post, box, 3 new',
        );
      }
    });

    testWidgets('reads only what a screen reader reads in the label', (
      tester,
    ) async {
      expect(
        await pillLabel(
          tester,
          _items(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(label: 'Mail', child: const SizedBox()),
                const ExcludeSemantics(child: Text('beta')),
              ],
            ),
          ),
        ),
        'Mail',
      );
      expect(
        await pillLabel(
          tester,
          _items(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(label: 'Mail', child: const Text('Inbox')),
                Semantics(
                  label: 'Drafts',
                  excludeSemantics: true,
                  child: const Text('hidden'),
                ),
                Semantics(excludeSemantics: true, child: const Text('secret')),
                Semantics(label: '', child: const Text('Sent')),
                const ExcludeSemantics(excluding: false, child: Text('All')),
                const Offstage(child: Text('off')),
                const Opacity(opacity: 0, child: Text('gone')),
              ],
            ),
          ),
        ),
        'Mail, Inbox, Drafts, Sent, All',
      );
    });

    testWidgets('reads RichText, WidgetSpan, Icon and Visibility labels', (
      tester,
    ) async {
      expect(
        await pillLabel(
          tester,
          _items(
            label: RichText(
              text: const TextSpan(
                text: 'Post',
                children: [WidgetSpan(child: Text('box'))],
              ),
            ),
          ),
        ),
        'Post, box',
      );
      expect(
        await pillLabel(
          tester,
          _items(
            label: const Text.rich(
              TextSpan(children: [WidgetSpan(child: Text('Inbox'))]),
            ),
          ),
        ),
        'Inbox',
      );
      expect(
        await pillLabel(
          tester,
          _items(
            label: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'Post',
                    children: [WidgetSpan(child: Text('box'))],
                  ),
                ),
                Icon(Icons.star, semanticLabel: 'Star'),
                Visibility(child: Text('Shown')),
                Visibility(
                  visible: false,
                  replacement: Text('Alt'),
                  child: Text('Hidden'),
                ),
                Visibility(
                  visible: false,
                  maintainState: true,
                  child: Text('Off'),
                ),
                Visibility(
                  visible: false,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  maintainSemantics: true,
                  child: Text('Kept'),
                ),
              ],
            ),
          ),
        ),
        'Post, box, Star, Shown, Alt, Kept',
      );
    });
  });

  group('docked safe area', () {
    Future<(Rect, double)> pump(
      WidgetTester tester,
      BottomBarLayout layout,
    ) async {
      late BuildContext body;
      await tester.pumpWidget(
        _app(
          BottomBar(
            layout: layout,
            showIcon: false,
            body: Builder(
              builder: (context) {
                body = context;
                return const SizedBox.expand();
              },
            ),
            child: const SizedBox(key: Key('child'), height: 64),
          ),
          padding: const EdgeInsets.only(top: 47, bottom: 34),
        ),
      );
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.byKey(const Key('child'))),
        BottomBarScope.of(body).barHeight.value,
      );
    }

    testWidgets('a top bar clears the top inset only', (tester) async {
      final (child, height) = await pump(
        tester,
        const BottomBarLayout.docked().copyWith(alignment: Alignment.topCenter),
      );
      expect(child.top, 47);
      expect(child.height, 64);
      expect(height, 64 + 47);
      expect(tester.getRect(find.byType(BarSurface)).top, 0);
    });

    testWidgets('a top bar without respectSafeArea takes no inset', (
      tester,
    ) async {
      final (child, height) = await pump(
        tester,
        const BottomBarLayout.docked(
          respectSafeArea: false,
        ).copyWith(alignment: Alignment.topCenter),
      );
      expect(child.top, 0);
      expect(height, 64);
    });
  });

  testWidgets('mainAxisAlignment and the old spacing align the row', (
    tester,
  ) async {
    Future<double> actionX(
      BottomBarItems Function(BottomBarCenterAction action) items,
    ) async {
      await tester.pumpWidget(
        _app(
          BottomBar(
            body: const SizedBox.expand(),
            child: items(
              BottomBarCenterAction(
                icon: const Icon(Icons.add),
                tooltip: 'Add',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getCenter(find.byIcon(Icons.add)).dx;
    }

    final middle = await actionX(
      (action) => BottomBarItems(centerAction: action, children: const []),
    );
    final end = await actionX(
      (action) => BottomBarItems(
        mainAxisAlignment: MainAxisAlignment.end,
        centerAction: action,
        children: const [],
      ),
    );
    final oldEnd = await actionX(
      (action) => BottomBarItems(
        spacing: MainAxisAlignment.end,
        centerAction: action,
        children: const [],
      ),
    );
    final overridden = await actionX(
      (action) => _OldItems(centerAction: action, children: const []),
    );
    expect(middle, 400);
    expect(end, greaterThan(middle));
    expect(oldEnd, end);
    expect(overridden, end);

    const both = BottomBarItems(
      spacing: MainAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [],
    );
    expect(both.mainAxisAlignment, MainAxisAlignment.end);
    expect(both.spacing, MainAxisAlignment.end);
  });

  group('copyWith clears', () {
    test('the surfaces of a preset', () {
      final glass = BottomBarThemeData.glass();
      final noEdge = glass.copyWith(clearScrollEdgeSurface: true);
      expect(noEdge.surface, glass.surface);
      expect(noEdge.scrollEdgeSurface, isNull);
      final decorated = glass.copyWith(clearSurface: true);
      expect(decorated.surface, isNull);
      expect(decorated.scrollEdgeSurface, glass.scrollEdgeSurface);
      expect(glass.copyWith(), glass);
      expect(
        () => glass.copyWith(
          surface: const BottomBarSurface(),
          clearSurface: true,
        ),
        throwsAssertionError,
      );
    });

    test('the transition builder, in every mode', () {
      Widget builder(BuildContext _, Animation<double> _, Widget child) =>
          child;
      for (final motion in [
        BottomBarMotion.cupertino(transitionBuilder: builder),
        BottomBarMotion.curved(transitionBuilder: builder),
        BottomBarMotion.motor(
          const LinearMotion(Duration(seconds: 1)),
          transitionBuilder: builder,
        ),
      ]) {
        final kept = motion.copyWith(transition: BottomBarTransition.fade);
        expect(kept.transitionBuilder, builder);
        final cleared = kept.copyWith(clearTransitionBuilder: true);
        expect(cleared.transitionBuilder, isNull);
        expect(cleared.transition, BottomBarTransition.fade);
        expect(cleared.mode, motion.mode);
      }
    });
  });

  group('an item takes its content width', () {
    const item = BottomBarItem(icon: Icon(Icons.search), tooltip: 'Search');

    testWidgets('as compactChild', (tester) async {
      final controller = BottomBarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          BottomBar(
            controller: controller,
            compactChild: item,
            body: const SizedBox.expand(),
            child: _items(),
          ),
        ),
      );
      controller.minimize();
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(CompactPillButton)).width, 48);
    });

    testWidgets('as a side piece in Center(widthFactor: 1)', (tester) async {
      await tester.pumpWidget(
        _app(
          BottomBar(
            trailing: const Center(widthFactor: 1, child: item),
            body: const SizedBox.expand(),
            child: _items(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Size piece(String slot) => tester.getSize(find.byKey(ValueKey(slot)));
      expect(piece('trailing').width, piece('pill').height);
      expect(piece('pill').width, 300 - 8 - piece('trailing').width);
    });
  });
}
