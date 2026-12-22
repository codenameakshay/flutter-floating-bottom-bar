import 'package:material_ui/material_ui.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import '../golden_case.dart';

const _tabs = <(IconData, IconData, String)>[
  (Icons.home_outlined, Icons.home, 'Home'),
  (Icons.explore_outlined, Icons.explore, 'Explore'),
  (Icons.bookmark_outline, Icons.bookmark, 'Saved'),
  (Icons.person_outline, Icons.person, 'Profile'),
];

const _backdropColors = <Color>[
  Colors.pink,
  Colors.orange,
  Colors.teal,
  Colors.indigo,
  Colors.purple,
];

const _expressive = [Shot.light, Shot.dark, Shot.rtl, Shot.text2x];

final presetsFeature = GoldenFeature(
  'Presets',
  readme: 'presets',
  demo: 'presets',
  cases: [
    _presetCase(
      'preset_glass',
      'Glass preset in light and dark',
      (_) => BottomBarThemeData.glass(),
    ),
    _presetCase(
      'preset_material3',
      'Material 3 preset in light and dark',
      (_) => BottomBarThemeData.material3(),
    ),
    _presetCase(
      'preset_material3_flexible',
      'Material 3 flexible navigation bar, labels below the icons',
      (_) => BottomBarThemeData.material3Flexible(),
      shots: _expressive,
    ),
    _presetCase(
      'preset_material3_flexible_wide',
      'Material 3 flexible navigation bar from 600, labels beside the icons',
      (_) => BottomBarThemeData.material3Flexible(),
      shots: _expressive,
      width: 700,
    ),
    _presetCase(
      'preset_material3_toolbar',
      'Material 3 floating toolbar in its standard colours',
      (_) => BottomBarThemeData.material3Toolbar(),
      shots: _expressive,
    ),
    _presetCase(
      'preset_material3_toolbar_vibrant',
      'Material 3 floating toolbar in its vibrant colours',
      (colors) => BottomBarThemeData.material3Toolbar(vibrant: colors),
      shots: _expressive,
    ),
    _presetCase(
      'preset_pill',
      'Pill preset in light, dark and right to left',
      (_) => BottomBarThemeData.pill(),
      shots: themedRtl,
    ),
    _presetCase(
      'preset_minimal',
      'Minimal preset in light and dark',
      (_) => BottomBarThemeData.minimal(),
    ),
    _presetCase(
      'preset_glass_notched_badges',
      'Glass preset with a notched centre action and badges',
      (_) => BottomBarThemeData.glass(),
      shots: const [Shot.light],
      notched: true,
      badged: true,
    ),
    GoldenCase(
      'preset_material3_vs_navigation_bar',
      caption: 'Material 3 preset beside the Material navigation bar',
      shots: const [Shot.light],
      size: const Size(390, 220),
      build: (shot) => goldenApp(
        shot,
        Scaffold(
          body: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              NavigationBar(
                selectedIndex: 1,
                destinations: [
                  for (final tab in _tabs)
                    NavigationDestination(
                      icon: Icon(tab.$1),
                      selectedIcon: Icon(tab.$2),
                      label: tab.$3,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 80,
                child: BottomBar(
                  theme: BottomBarThemeData.material3(),
                  showIcon: false,
                  body: const SizedBox.shrink(),
                  child: BottomBarItems(
                    selectedIndex: 1,
                    onSelected: (_) {},
                    children: _items(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      target: () => find.byType(Scaffold),
    ),
  ],
);

GoldenCase _presetCase(
  String id,
  String caption,
  BottomBarThemeData Function(ColorScheme colors) preset, {
  List<Shot> shots = themed,
  double width = 390,
  bool notched = false,
  bool badged = false,
}) {
  return GoldenCase(
    id,
    caption: caption,
    shots: shots,
    size: Size(width, notched ? 260 : 220),
    build: (shot) => goldenApp(
      shot,
      Builder(
        builder: (context) => BottomBar(
          theme: preset(Theme.of(context).colorScheme),
          showIcon: false,
          body: _backdrop(),
          child: BottomBarItems(
            selectedIndex: 1,
            onSelected: (_) {},
            centerAction: notched
                ? BottomBarCenterAction(
                    icon: const Icon(Icons.add),
                    tooltip: 'Create',
                    style: BottomBarCenterActionStyle.notched,
                    onPressed: () {},
                  )
                : null,
            children: _items(badged: badged),
          ),
        ),
      ),
    ),
  );
}

Widget _backdrop() => SizedBox.expand(
  child: Row(
    children: [
      for (final c in _backdropColors)
        Expanded(
          child: ColoredBox(color: c, child: const SizedBox.expand()),
        ),
    ],
  ),
);

List<Widget> _items({bool badged = false}) => [
  for (var i = 0; i < _tabs.length; i++)
    BottomBarItem(
      icon: Icon(_tabs[i].$1),
      selectedIcon: Icon(_tabs[i].$2),
      label: Text(_tabs[i].$3),
      badge: badged ? _badgeAt(i) : null,
    ),
];

BottomBarBadge? _badgeAt(int index) => switch (index) {
  1 => const BottomBarBadge.count(3),
  3 => const BottomBarBadge.dot(),
  _ => null,
};
