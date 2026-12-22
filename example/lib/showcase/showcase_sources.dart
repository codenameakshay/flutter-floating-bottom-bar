// Generated from the bars in this folder. After an edit, run
// `flutter test --update-goldens test/showcase_test.dart`.
const showcaseSources = <String, String>{
  'music': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class MusicBar extends StatefulWidget {
  const MusicBar({required this.body, super.key});

  final Widget body;

  @override
  State<MusicBar> createState() => _MusicBarState();
}

class _MusicBarState extends State<MusicBar> {
  int _tab = 0;
  bool _playing = false;

  @override
  Widget build(BuildContext context) => BottomBar(
    theme: BottomBarThemeData.glass(),
    scrollBehavior: const BottomBarScrollBehavior(
      minimizeBehavior: BottomBarMinimizeBehavior.onScrollDown,
    ),
    accessory: Row(
      children: [
        const SizedBox(width: 48, child: Icon(Icons.album)),
        const Expanded(
          child: Text(
            'Midnight Drive',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          tooltip: _playing ? 'Pause' : 'Play',
          onPressed: () => setState(() => _playing = !_playing),
          icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
        ),
      ],
    ),
    body: widget.body,
    child: BottomBarItems(
      selectedIndex: _tab,
      onSelected: (i) => setState(() => _tab = i),
      children: const [
        BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
        BottomBarItem(icon: Icon(Icons.radio), label: Text('Radio')),
        BottomBarItem(icon: Icon(Icons.library_music), label: Text('Library')),
      ],
    ),
  );
}
''',
  'chat': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class ChatBar extends StatefulWidget {
  const ChatBar({required this.body, super.key});

  final Widget body;

  @override
  State<ChatBar> createState() => _ChatBarState();
}

class _ChatBarState extends State<ChatBar> {
  int _tab = 0;
  bool _writing = false;

  @override
  Widget build(BuildContext context) => BottomBar(
    theme: BottomBarThemeData.pill(),
    trailing: IconButton(
      tooltip: _writing ? 'Send' : 'New message',
      onPressed: () => setState(() => _writing = !_writing),
      icon: Icon(_writing ? Icons.send : Icons.edit_outlined),
    ),
    body: widget.body,
    child: BottomBarSwitcher(
      child: _writing
          ? const TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Message',
                contentPadding: EdgeInsets.all(20),
                border: InputBorder.none,
              ),
            )
          : BottomBarItems(
              selectedIndex: _tab,
              onSelected: (i) => setState(() => _tab = i),
              children: const [
                BottomBarItem(
                  icon: Icon(Icons.chat),
                  badge: BottomBarBadge.count(3),
                  label: Text('Chats'),
                ),
                BottomBarItem(icon: Icon(Icons.call), label: Text('Calls')),
                BottomBarItem(icon: Icon(Icons.groups), label: Text('Groups')),
              ],
            ),
    ),
  );
}
''',
  'shop': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class ShopBar extends StatefulWidget {
  const ShopBar({required this.body, super.key});

  final Widget body;

  @override
  State<ShopBar> createState() => _ShopBarState();
}

class _ShopBarState extends State<ShopBar> {
  int _inBag = 0;

  @override
  Widget build(BuildContext context) => BottomBar(
    layout: const BottomBarLayout.adaptive(maxWidth: 440),
    trailing: SizedBox(
      width: 64,
      child: Builder(
        builder: (context) => BottomBarItem(
          icon: const Icon(Icons.shopping_bag_outlined),
          badge: BottomBarBadge.count(_inBag),
          tooltip: 'Bag',
          onTap: () => showBottomBarPanel<void>(
            context,
            semanticLabel: 'Bag',
            builder: (context) => _inBag == 0
                ? const ListTile(title: Text('Your bag is empty'))
                : ListTile(
                    title: Text('Reading chair × $_inBag'),
                    trailing: Text('\$${48 * _inBag}'),
                  ),
          ),
        ),
      ),
    ),
    body: widget.body,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: FilledButton.icon(
        onPressed: () => setState(() => _inBag++),
        icon: const Icon(Icons.add),
        label: const Text('Add for \$48', maxLines: 1),
      ),
    ),
  );
}
''',
  'maps': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class MapsBar extends StatefulWidget {
  const MapsBar({required this.body, super.key});

  final Widget body;

  @override
  State<MapsBar> createState() => _MapsBarState();
}

class _MapsBarState extends State<MapsBar> {
  String _place = 'Search here';

  Future<void> _search() async {
    final place = await showBottomBarPanel<String>(
      context,
      semanticLabel: 'Nearby',
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          for (final (name, icon) in const [
            ('Coffee', Icons.local_cafe_outlined),
            ('Fuel', Icons.local_gas_station_outlined),
            ('Parks', Icons.park_outlined),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(name),
              onTap: () => Navigator.pop(context, name),
            ),
        ],
      ),
    );
    if (place != null && mounted) setState(() => _place = place);
  }

  @override
  Widget build(BuildContext context) => BottomBar(
    layout: const BottomBarLayout.adaptive(maxWidth: 440),
    body: widget.body,
    child: ListTile(
      leading: const Icon(Icons.search),
      title: Text(_place, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const CircleAvatar(child: Icon(Icons.person)),
      onTap: _search,
    ),
  );
}
''',
  'social': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class SocialBar extends StatefulWidget {
  const SocialBar({required this.body, super.key});

  final Widget body;

  @override
  State<SocialBar> createState() => _SocialBarState();
}

class _SocialBarState extends State<SocialBar> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => BottomBar(
    layout: const BottomBarLayout.docked(),
    theme: const BottomBarThemeData(
      surface: BottomBarSurface.glass(fillOpacity: 0.9),
      items: BottomBarItemThemeData(padding: EdgeInsets.all(18)),
    ),
    body: widget.body,
    child: BottomBarItems(
      labelBehavior: BottomBarLabelBehavior.alwaysHide,
      scrollToStartOnReselect: true,
      selectedIndex: _tab,
      onSelected: (i) => setState(() => _tab = i),
      centerAction: BottomBarCenterAction(
        icon: const Icon(Icons.add),
        tooltip: 'New post',
        onPressed: () {},
      ),
      children: const [
        BottomBarItem(icon: Icon(Icons.home), tooltip: 'Home'),
        BottomBarItem(icon: Icon(Icons.search), tooltip: 'Search'),
        BottomBarItem(
          icon: Icon(Icons.favorite_border),
          badge: BottomBarBadge.dot(),
          tooltip: 'Activity',
        ),
        BottomBarItem(
          icon: CircleAvatar(radius: 14, child: Icon(Icons.person, size: 18)),
          selectedIcon: Icon(Icons.account_circle, size: 28),
          tooltip: 'Profile',
        ),
      ],
    ),
  );
}
''',
  'video': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class VideoBar extends StatefulWidget {
  const VideoBar({required this.body, super.key});

  final Widget body;

  @override
  State<VideoBar> createState() => _VideoBarState();
}

class _VideoBarState extends State<VideoBar> {
  double _minute = 4;
  bool _playing = true;

  void _seek(double to) => setState(() => _minute = to.clamp(0, 12));

  Widget _button(String name, IconData icon, VoidCallback onPressed) =>
      IconButton(tooltip: name, onPressed: onPressed, icon: Icon(icon));

  @override
  Widget build(BuildContext context) => BottomBar(
    layout: const BottomBarLayout.adaptive(maxWidth: 440),
    theme: const BottomBarThemeData(
      surface: BottomBarSurface.glass(tint: Color(0xFF16161A)),
    ),
    body: widget.body,
    child: Theme(
      data: ThemeData.dark(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Slider(max: 12, value: _minute, onChanged: _seek),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _button('Back', Icons.replay_10, () => _seek(_minute - 1)),
              _button(
                _playing ? 'Pause' : 'Play',
                _playing ? Icons.pause : Icons.play_arrow,
                () => setState(() => _playing = !_playing),
              ),
              _button('Forward', Icons.forward_10, () => _seek(_minute + 1)),
            ],
          ),
        ],
      ),
    ),
  );
}
''',
  'banking': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class BankingBar extends StatefulWidget {
  const BankingBar({required this.body, super.key});

  final Widget body;

  @override
  State<BankingBar> createState() => _BankingBarState();
}

class _BankingBarState extends State<BankingBar> {
  int _tab = 0;

  void _pay() => showBottomBarPanel<void>(
    context,
    semanticLabel: 'Pay',
    builder: (context) => ListView(
      shrinkWrap: true,
      children: [
        for (final name in const ['Send money', 'Request money', 'Scan a code'])
          ListTile(title: Text(name), onTap: () => Navigator.pop(context)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => BottomBar(
    layout: const BottomBarLayout.docked(),
    body: widget.body,
    child: BottomBarItems(
      selectedIndex: _tab,
      onSelected: (i) => setState(() => _tab = i),
      indicator: const BottomBarIndicator.underline(),
      centerAction: BottomBarCenterAction(
        icon: const Icon(Icons.qr_code_scanner),
        tooltip: 'Pay',
        style: BottomBarCenterActionStyle.notched,
        onPressed: _pay,
      ),
      children: const [
        BottomBarItem(icon: Icon(Icons.account_balance), label: Text('Home')),
        BottomBarItem(icon: Icon(Icons.credit_card), label: Text('Cards')),
        BottomBarItem(icon: Icon(Icons.insights), label: Text('Budget')),
        BottomBarItem(icon: Icon(Icons.savings), label: Text('Savings')),
      ],
    ),
  );
}
''',
  'fitness': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class FitnessBar extends StatefulWidget {
  const FitnessBar({required this.body, super.key});

  final Widget body;

  @override
  State<FitnessBar> createState() => _FitnessBarState();
}

class _FitnessBarState extends State<FitnessBar> {
  int _tab = 0;
  bool _active = false;

  @override
  Widget build(BuildContext context) => BottomBar(
    theme: BottomBarThemeData.pill().merge(
      const BottomBarThemeData(
        items: BottomBarItemThemeData(
          padding: EdgeInsets.symmetric(horizontal: 9, vertical: 10),
          indicator: BottomBarIndicator.pill(
            inset: EdgeInsets.all(3),
            stretch: true,
          ),
        ),
      ),
    ),
    body: widget.body,
    child: BottomBarItems(
      labelBehavior: BottomBarLabelBehavior.onlySelected,
      dragToSelect: true,
      selectedIndex: _tab,
      onSelected: (i) => setState(() => _tab = i),
      centerAction: BottomBarCenterAction(
        icon: Icon(_active ? Icons.stop : Icons.play_arrow),
        tooltip: _active ? 'Stop workout' : 'Start workout',
        style: BottomBarCenterActionStyle.raised,
        onPressed: () => setState(() => _active = !_active),
      ),
      children: const [
        BottomBarItem(icon: Icon(Icons.donut_large), label: Text('Today')),
        BottomBarItem(icon: Icon(Icons.directions_run), label: Text('Runs')),
        BottomBarItem(icon: Icon(Icons.bar_chart), label: Text('Trends')),
        BottomBarItem(icon: Icon(Icons.emoji_events), label: Text('Goals')),
      ],
    ),
  );
}
''',
  'reading': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class ReadingBar extends StatefulWidget {
  const ReadingBar({required this.body, super.key});

  final Widget body;

  @override
  State<ReadingBar> createState() => _ReadingBarState();
}

class _ReadingBarState extends State<ReadingBar> {
  int _chapter = 3;

  @override
  Widget build(BuildContext context) => BottomBar(
    theme: BottomBarThemeData.minimal(),
    motion: const BottomBarMotion.cupertino(),
    scrollBehavior: const BottomBarScrollBehavior(followScroll: true),
    showIcon: false,
    body: widget.body,
    child: Row(
      children: [
        IconButton(
          tooltip: 'Previous chapter',
          onPressed: _chapter > 1 ? () => setState(() => _chapter--) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text('Chapter $_chapter', maxLines: 1),
              LinearProgressIndicator(
                value: _chapter / 12,
                semanticsLabel: 'Reading progress',
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Next chapter',
          onPressed: _chapter < 12 ? () => setState(() => _chapter++) : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}
''',
  'travel': r'''
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

class TravelBar extends StatefulWidget {
  const TravelBar({required this.body, super.key});

  final Widget body;

  @override
  State<TravelBar> createState() => _TravelBarState();
}

class _TravelBarState extends State<TravelBar> {
  static const _teal = Color(0xFF0B5563);
  int _tab = 0;

  @override
  Widget build(BuildContext context) => BottomBar(
    layout: const BottomBarLayout.adaptive(maxWidth: 440),
    theme: const BottomBarThemeData(
      surface: BottomBarSurface.solid(color: _teal, fallbackColor: _teal),
      items: BottomBarItemThemeData(
        color: Color(0xFFD5E8F0),
        selectedColor: Colors.white,
        padding: EdgeInsets.fromLTRB(6, 8, 6, 14),
      ),
    ),
    leading: IconButton(
      tooltip: 'Menu',
      onPressed: () {},
      icon: const Icon(Icons.menu),
    ),
    trailing: IconButton(
      tooltip: 'Search',
      onPressed: () {},
      icon: const Icon(Icons.search),
    ),
    body: widget.body,
    child: BottomBarItems(
      selectedIndex: _tab,
      onSelected: (i) => setState(() => _tab = i),
      dragToSelect: true,
      indicator: const BottomBarIndicator.dot(color: Colors.white),
      children: const [
        BottomBarItem(icon: Icon(Icons.explore), label: Text('Explore')),
        BottomBarItem(icon: Icon(Icons.luggage), label: Text('Trips')),
        BottomBarItem(icon: Icon(Icons.favorite), label: Text('Saved')),
      ],
    ),
  );
}
''',
};
