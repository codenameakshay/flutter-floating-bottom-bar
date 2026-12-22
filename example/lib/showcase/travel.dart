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
