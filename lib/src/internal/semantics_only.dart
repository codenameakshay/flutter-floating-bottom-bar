import 'package:flutter/widgets.dart';

/// Keeps [child]'s semantics and state without its pixels, space or tickers.
class SemanticsOnly extends StatelessWidget {
  const SemanticsOnly({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    widthFactor: 0,
    heightFactor: 0,
    child: TickerMode(
      enabled: false,
      child: Visibility(
        visible: false,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        maintainSemantics: true,
        child: child,
      ),
    ),
  );
}
