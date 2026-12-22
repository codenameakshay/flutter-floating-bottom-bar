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
