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
