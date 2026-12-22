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
