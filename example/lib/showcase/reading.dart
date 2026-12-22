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

  void _open(int to) => setState(() => _chapter = to.clamp(1, 12));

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
          onPressed: () => _open(_chapter - 1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text('Chapter $_chapter', maxLines: 1),
              LinearProgressIndicator(value: _chapter / 12),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Next chapter',
          onPressed: () => _open(_chapter + 1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}
