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
