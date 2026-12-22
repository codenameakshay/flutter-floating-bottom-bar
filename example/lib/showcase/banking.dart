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
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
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
