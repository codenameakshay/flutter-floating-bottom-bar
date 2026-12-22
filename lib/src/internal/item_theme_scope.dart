import 'package:material_ui/material_ui.dart';

import '../bottom_bar_theme.dart';
import '../widgets/bottom_bar_item_theme.dart';

/// Carries a [BottomBar]'s resolved [BottomBarThemeData.items], its reselect
/// hook and whether it is docked to its child.
class ItemThemeScope extends InheritedWidget {
  const ItemThemeScope({
    super.key,
    required this.items,
    this.scrollToStart,
    this.docked = false,
    required super.child,
  });

  final BottomBarItemThemeData? items;

  /// Shows the bar and scrolls the visible list in its body to the start.
  final VoidCallback? scrollToStart;

  /// Whether the bar's surface ends at the bottom edge of the screen.
  final bool docked;

  @override
  bool updateShouldNotify(ItemThemeScope oldWidget) =>
      items != oldWidget.items || docked != oldWidget.docked;
}

/// Whether [context] is inside a docked [BottomBar].
bool inDockedBar(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<ItemThemeScope>()?.docked ??
    false;

/// The item theme in effect at [context]: the enclosing [BottomBar]'s, or the
/// `ThemeData.extensions` one outside a [BottomBar].
BottomBarItemThemeData itemThemeOf(BuildContext context) {
  final scope = context.dependOnInheritedWidgetOfExactType<ItemThemeScope>();
  return (scope != null
          ? scope.items
          : Theme.of(context).extension<BottomBarThemeData>()?.items) ??
      const BottomBarItemThemeData();
}

/// Shows the enclosing [BottomBar] and scrolls the visible list in its body to
/// the start. Does nothing outside a [BottomBar].
void barScrollToStart(BuildContext context) => context
    .getInheritedWidgetOfExactType<ItemThemeScope>()
    ?.scrollToStart
    ?.call();
