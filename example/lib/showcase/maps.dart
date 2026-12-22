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
