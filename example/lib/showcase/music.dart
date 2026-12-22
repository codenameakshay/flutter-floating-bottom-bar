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
