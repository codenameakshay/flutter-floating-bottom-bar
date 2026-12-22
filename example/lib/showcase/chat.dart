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
