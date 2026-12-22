import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../internal/bottom_bar_item_height.dart';
import '../internal/haptics.dart';
import '../internal/item_theme_scope.dart';
import '../internal/reduce_motion.dart';
import '../internal/tab_position.dart';
import 'bottom_bar_center_action.dart';
import 'bottom_bar_indicator.dart';
import 'bottom_bar_item_theme.dart';

/// The most a [BottomBarItem] takes with its label beside its icon. Material 3
/// gives these items a fixed width without a number, and its diagram measures
/// 140: https://m3.material.io/components/navigation-bar/specs
const _sideLabelItemWidth = 140.0;

/// Controls when a [BottomBarItem]'s label is visible when it is placed
/// inside a [BottomBarItems] row.
enum BottomBarLabelBehavior {
  /// Always show the label, regardless of selection state.
  alwaysShow,

  /// Only show the label on the selected item.
  onlySelected,

  /// Never show the label.
  alwaysHide,
}

/// A thin row layout helper for [BottomBarItem]s (or any other widgets).
///
/// Arranges [children] horizontally, aligned by [mainAxisAlignment].
/// In bounded rows wide enough for each child's 48px minimum target, each
/// child is wrapped in [Expanded] so all items share the available width
/// equally. Narrow bounded rows use a horizontal [SingleChildScrollView] to
/// preserve those targets. Unbounded rows keep their raw children. Designed
/// to be passed as [BottomBar.child]:
///
/// ```dart
/// BottomBar(
///   child: BottomBarItems(
///     children: [
///       BottomBarItem(icon: Icon(Icons.home), selected: true, onTap: () {}),
///       BottomBarItem(icon: Icon(Icons.search), onTap: () {}),
///     ],
///   ),
///   body: ...,
/// )
/// ```
///
/// Set [selectedIndex] to let the row own selection: each child learns its
/// index and whether it is selected through [BottomBarItemSelectionScope],
/// a [BottomBarItem] uses that over its own [BottomBarItem.selected], and
/// tapping an item calls its own `onTap` and then [onSelected]. Add an
/// [indicator] to draw a selection indicator that slides between items:
///
/// ```dart
/// BottomBarItems(
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
///   indicator: const BottomBarIndicator.pill(),
///   children: [...],
/// )
/// ```
///
/// Tapping the selected item again calls [onReselected], and
/// [scrollToStartOnReselect] scrolls the visible list back to its start.
/// [dragToSelect] lets the user slide a finger along the row to pick an item.
/// There is no double-tap callback: a double-tap recognizer would delay every
/// single tap.
///
/// Add a [centerAction] for a primary action in the middle of the row,
/// inline, raised above the bar, or raised with a notch cut into the bar.
///
/// Set [direction] to [Axis.vertical] to stack the items in a column, as in a
/// navigation rail. [BottomBarAdaptive] does this on wide screens.
class BottomBarItems extends StatelessWidget {
  /// Creates a [BottomBarItems] row.
  const BottomBarItems({
    super.key,
    required this.children,
    @Deprecated(
      'Use mainAxisAlignment instead. It takes the same values. '
      'spacing will be removed in 4.0.',
    )
    MainAxisAlignment spacing = MainAxisAlignment.spaceAround,
    MainAxisAlignment? mainAxisAlignment,
    this._labelBehavior,
    this.selectedIndex,
    this.onSelected,
    this.indicator,
    this.indicatorMotion,
    this.onReselected,
    this.scrollToStartOnReselect = false,
    this.onLongPressed,
    this.dragToSelect = false,
    this.centerAction,
    this.direction = Axis.horizontal,
  }) : mainAxisAlignment = mainAxisAlignment ?? spacing;

  /// The widgets to display in the row — typically [BottomBarItem] instances.
  final List<Widget> children;

  /// The [Row.mainAxisAlignment] of the row.
  ///
  /// Defaults to [MainAxisAlignment.spaceAround]. It rarely shows: inside a
  /// bar the [children] share the full width and leave nothing to align, and
  /// a row that scrolls or a vertical column is only as long as its items. It
  /// places a [centerAction] that has no [children] beside it. To move the
  /// items closer together, make the bar narrower with
  /// [BottomBarLayout.maxWidth].
  final MainAxisAlignment mainAxisAlignment;

  /// The old name of [mainAxisAlignment].
  @Deprecated(
    'Use mainAxisAlignment instead. It takes the same values. '
    'spacing will be removed in 4.0.',
  )
  MainAxisAlignment get spacing => mainAxisAlignment;

  /// The label behavior configured for this row, or
  /// [BottomBarLabelBehavior.alwaysShow] if the constructor argument was
  /// omitted or null.
  ///
  /// When no behavior is configured, rendering uses
  /// [BottomBarItemThemeData.labelBehavior], falling back to
  /// [BottomBarLabelBehavior.alwaysShow]. [BottomBarItemsScope] exposes the
  /// resolved value to descendants.
  BottomBarLabelBehavior get labelBehavior =>
      _labelBehavior ?? BottomBarLabelBehavior.alwaysShow;

  final BottomBarLabelBehavior? _labelBehavior;

  /// The index of the selected child, or null to leave selection to each
  /// child (for example [BottomBarItem.selected]).
  ///
  /// When non-null, it takes precedence over [BottomBarItem.selected]. An
  /// out-of-range index asserts in debug builds and shows no indicator in
  /// release builds.
  final int? selectedIndex;

  /// Called with a child's index when it is tapped, after the child's own
  /// `onTap`. Only used when [selectedIndex] is non-null.
  ///
  /// It also fires when the selected item is tapped again, after
  /// [onReselected].
  final ValueChanged<int>? onSelected;

  /// Called with the selected child's index when it is tapped again, or
  /// picked again by [dragToSelect]. Only used when [selectedIndex] is
  /// non-null.
  ///
  /// Runs after [scrollToStartOnReselect] starts its scroll and before
  /// [onSelected], so it can pop the tab's navigator to its root.
  final ValueChanged<int>? onReselected;

  /// Whether reselecting an item shows the enclosing [BottomBar] and scrolls
  /// the list on screen in [BottomBar.body] back to its start.
  ///
  /// It uses the same target as [BottomBarController.scrollToStart]: the
  /// most recently scrolled list that is still visible, with
  /// [NestedScrollView] headers expanded. Does nothing outside a
  /// [BottomBar]. Defaults to false.
  final bool scrollToStartOnReselect;

  /// Called with a child's index when it is long-pressed, after the child's
  /// own `onLongPress`. Only used when [selectedIndex] is non-null.
  ///
  /// While set, a [BottomBarItem.tooltip] shows on hover only.
  final ValueChanged<int>? onLongPressed;

  /// Whether pressing the row and sliding sideways picks an item, like the
  /// iOS tab bar.
  ///
  /// The [indicator] follows the finger and the item under it shows its
  /// selected look. Lifting the finger selects that item through
  /// [onSelected], or reselects it. Sliding off the bar vertically cancels.
  /// A plain tap works as before. It has no effect without an [indicator]
  /// or in a row too narrow for its items, which scrolls instead. Under
  /// reduced motion the indicator stays put during the drag and jumps on
  /// release. Defaults to false.
  final bool dragToSelect;

  /// The selection indicator drawn behind the selected child. Only used when
  /// [selectedIndex] is non-null.
  ///
  /// Defaults to [BottomBarItemThemeData.indicator]. Pass
  /// [BottomBarIndicator.none] to draw none whatever the theme says.
  final BottomBarIndicator? indicator;

  /// The spring the [indicator] moves on.
  ///
  /// Defaults to [BottomBarItemThemeData.indicatorMotion], then to a snappy
  /// Cupertino spring. Reduced motion skips the animation.
  final Motion? indicatorMotion;

  /// A primary action placed in the middle of the row.
  ///
  /// It is inserted at `children.length ~/ 2`, so with an even number of
  /// children it sits in the exact centre, and in RTL it mirrors with the
  /// row. It is not a tab: [selectedIndex], [onSelected], [onReselected],
  /// [onLongPressed], [dragToSelect] and the [indicator] count and see only
  /// [children]. In a row too narrow for its items, which scrolls, it sits
  /// inline whatever its [BottomBarCenterAction.style].
  final BottomBarCenterAction? centerAction;

  /// Whether the items run in a row ([Axis.horizontal], the default) or a
  /// column ([Axis.vertical]).
  ///
  /// A column stacks the items at their own height and stretches them to its
  /// width. Its [centerAction] moves to the top, inline, like the action at
  /// the top of a navigation rail. A column taller than the space it gets
  /// scrolls, and then [dragToSelect] has no effect. Everything else works as
  /// in a row: the [indicator] and its motion, badges, [dragToSelect] (by
  /// sliding up and down), reselect, long-press and haptics.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final index = selectedIndex;
    assert(
      index == null || (index >= 0 && index < children.length),
      'selectedIndex $index is out of range for ${children.length} children',
    );
    if (index != null) return _SelectableItems(items: this);
    return _layout(context, [
      for (var i = 0; i < children.length; i++)
        TabPosition(
          key: children[i].key == null ? null : ValueKey<Key>(children[i].key!),
          index: i,
          count: children.length,
          child: children[i],
        ),
    ], null);
  }

  Widget _layout(
    BuildContext context,
    List<Widget> children,
    Widget Function(Widget row, {required bool reveal})? track,
  ) {
    if (direction == Axis.vertical) {
      return _columnLayout(context, children, track);
    }
    Widget row(List<Widget> rowChildren, {bool reveal = false}) {
      final row = Row(
        // A subclass may still override the old getter.
        // ignore: deprecated_member_use_from_same_package
        mainAxisAlignment: spacing,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: rowChildren,
      );
      return track == null ? row : track(row, reveal: reveal);
    }

    final resolvedLabelBehavior =
        rowLabelBehavior(this) ??
        itemThemeOf(context).labelBehavior ??
        BottomBarLabelBehavior.alwaysShow;
    return BottomBarItemsScope(
      labelBehavior: resolvedLabelBehavior,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final theme = itemThemeOf(context);
          final sideLabelBreakpoint = theme.sideLabelBreakpoint;
          final sideLabels =
              sideLabelBreakpoint != null &&
              constraints.hasBoundedWidth &&
              constraints.maxWidth >= sideLabelBreakpoint;
          Widget withItemHeight(Widget child) => BottomBarItemHeightScope(
            minHeight: constraints.hasTightHeight && constraints.maxHeight > 48
                ? constraints.maxHeight
                : 48,
            child: SideLabelScope(sideLabels: sideLabels, child: child),
          );

          List<Widget> withAction(List<Widget> items, {bool inline = false}) {
            final action = centerAction;
            if (action == null) return items;
            final at = children.length ~/ 2;
            return [
              ...items.take(at),
              CenterActionInline(inline: inline, child: action),
              ...items.skip(at),
            ];
          }

          if (!constraints.hasBoundedWidth) {
            return withItemHeight(row(withAction(children)));
          }
          final action = centerAction;
          final actionWidth = action == null
              ? 0.0
              : centerActionGeometry(context, action).slotWidth;
          final minItemWidth = sideLabels
              ? math.max(
                  48.0,
                  ((theme.sideLabelPadding ?? theme.padding)
                              ?.resolve(Directionality.of(context))
                              .horizontal ??
                          16.0) +
                      math.max(
                        theme.iconSize ?? IconTheme.of(context).size ?? 24.0,
                        theme.selectedIconSize ?? 0.0,
                      ) +
                      (resolvedLabelBehavior ==
                              BottomBarLabelBehavior.alwaysHide
                          ? 0.0
                          : 4.0),
                )
              : 48.0;
          if (constraints.maxWidth <
              children.length * minItemWidth + actionWidth) {
            return withItemHeight(
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: row(withAction(children, inline: true), reveal: true),
              ),
            );
          }
          final expanded = row(
            withAction([
              for (final child in children)
                Expanded(
                  key: child.key != null ? ValueKey<Key>(child.key!) : null,
                  child: child,
                ),
            ]),
          );
          if (sideLabelBreakpoint == null) return withItemHeight(expanded);
          final spare =
              constraints.maxWidth -
              children.length * _sideLabelItemWidth -
              actionWidth;
          return withItemHeight(
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sideLabels ? math.max(0, spare / 2) : 0,
              ),
              child: expanded,
            ),
          );
        },
      ),
    );
  }

  Widget _columnLayout(
    BuildContext context,
    List<Widget> children,
    Widget Function(Widget row, {required bool reveal})? track,
  ) {
    final action = centerAction;
    return BottomBarItemsScope(
      labelBehavior:
          rowLabelBehavior(this) ??
          itemThemeOf(context).labelBehavior ??
          BottomBarLabelBehavior.alwaysShow,
      child: BottomBarItemHeightScope(
        minHeight: 48,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final column = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: constraints.hasBoundedWidth
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.center,
              children: [
                if (action != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: CenterActionInline(inline: true, child: action),
                  ),
                ...children,
              ],
            );
            Widget tracked(bool scrolls) =>
                track == null ? column : track(column, reveal: scrolls);
            if (!constraints.hasBoundedHeight) return tracked(false);
            return _ColumnScroll(builder: tracked);
          },
        ),
      ),
    );
  }
}

/// Scrolls a column of items and tells [builder] whether it overflows.
class _ColumnScroll extends StatefulWidget {
  const _ColumnScroll({required this.builder});

  final Widget Function(bool scrolls) builder;

  @override
  State<_ColumnScroll> createState() => _ColumnScrollState();
}

class _ColumnScrollState extends State<_ColumnScroll> {
  bool _scrolls = false;

  bool _onMetrics(ScrollMetricsNotification notification) {
    final scrolls = notification.metrics.maxScrollExtent > 0;
    if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: SingleChildScrollView(child: widget.builder(_scrolls)),
      );
}

class _SelectableItems extends StatefulWidget {
  const _SelectableItems({required this.items});

  final BottomBarItems items;

  @override
  State<_SelectableItems> createState() => _SelectableItemsState();
}

class _SelectableItemsState extends State<_SelectableItems>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _defaultMotion = CupertinoMotion.snappy(
    duration: Duration(milliseconds: 450),
  );

  /// How far the finger may stray off the row, across its axis, before a
  /// drag cancels.
  static const _dragCancelSlop = 2 * kTouchSlop;

  late final IndicatorMotion _motion;
  bool _reduceMotion = false;
  BottomBarIndicator? _indicator;
  BottomBarHaptics _haptics = BottomBarHaptics.none;

  /// The item under the finger while a drag runs, else null.
  int? _dragIndex;

  @override
  void initState() {
    super.initState();
    _motion = IndicatorMotion(
      vsync: this,
      index: widget.items.selectedIndex!,
      motion: widget.items.indicatorMotion ?? _defaultMotion,
      axis: widget.items.direction,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTheme();
    _updateReducedMotion();
  }

  void _syncTheme() {
    final theme = itemThemeOf(context);
    _indicator = effectiveIndicator(widget.items.indicator, theme.indicator);
    _haptics = theme.haptics ?? BottomBarHaptics.none;
    if (_indicator == null && _dragIndex != null) {
      _dragIndex = null;
      _settle();
    }
    _motion
      ..motion =
          widget.items.indicatorMotion ??
          theme.indicatorMotion ??
          _defaultMotion
      ..indicator = _indicator;
  }

  @override
  void didChangeAccessibilityFeatures() {
    _updateReducedMotion();
  }

  void _updateReducedMotion() {
    final reduced = reduceMotion(context);
    if (reduced && !_reduceMotion) {
      _motion.jumpTo(widget.items.selectedIndex!);
    }
    _reduceMotion = reduced;
  }

  @override
  void didUpdateWidget(_SelectableItems oldWidget) {
    super.didUpdateWidget(oldWidget);
    final items = widget.items;
    final old = oldWidget.items;
    _motion.axis = items.direction;
    _syncTheme();
    final index = items.selectedIndex!;
    final moved = index != old.selectedIndex;
    if (_dragIndex != null &&
        (moved ||
            items.direction != old.direction ||
            items.children.length != old.children.length ||
            !items.dragToSelect ||
            _indicator == null)) {
      _dragIndex = null;
      _settle();
    }
    if (items.children.length != old.children.length ||
        (moved && reduceMotion(context))) {
      _motion.jumpTo(index);
    } else if (moved) {
      _motion.animateTo(index);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dragIndex = null;
    _motion.dispose();
    super.dispose();
  }

  void _select(int index) {
    final items = widget.items;
    playHaptics(_haptics);
    if (index == items.selectedIndex) {
      if (items.scrollToStartOnReselect) barScrollToStart(context);
      items.onReselected?.call(index);
    }
    items.onSelected?.call(index);
  }

  void _onDragStart(DragStartDetails details) {
    _dragIndex = widget.items.selectedIndex;
    _onDragUpdate(details.localPosition);
  }

  bool get _vertical => widget.items.direction == Axis.vertical;

  void _onDragUpdate(Offset position) {
    if (_dragIndex == null) return;
    final box = context.findRenderObject() as RenderBox?;
    final size = box != null && box.hasSize ? box.size : Size.zero;
    final (along, across, extent) = _vertical
        ? (position.dy, position.dx, size.width)
        : (position.dx, position.dy, size.height);
    if (across < -_dragCancelSlop || across > extent + _dragCancelSlop) {
      _cancelDrag();
      return;
    }
    if (!_reduceMotion) _motion.follow(along);
    final index = _motion.indexAt(along);
    if (index != null && index != _dragIndex) {
      setState(() => _dragIndex = index);
      if (_haptics != BottomBarHaptics.none) {
        playHaptics(BottomBarHaptics.selectionClick);
      }
    }
  }

  void _onDragEnd(DragEndDetails details) {
    final index = _dragIndex;
    if (index == null) return;
    setState(() => _dragIndex = null);
    if (_motion.dragging) {
      final velocity = details.velocity.pixelsPerSecond;
      _motion.release(index, velocity: _vertical ? velocity.dy : velocity.dx);
    }
    _select(index);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _dragIndex == null) _settle();
    });
  }

  void _cancelDrag() {
    if (!mounted || _dragIndex == null) return;
    setState(() => _dragIndex = null);
    _settle();
  }

  /// Returns the indicator to the selected item, after a cancelled drag or a
  /// release the parent did not accept.
  void _settle() {
    final index = widget.items.selectedIndex!;
    if (_reduceMotion) {
      if (_motion.dragging || _motion.target != index) _motion.jumpTo(index);
    } else {
      _motion.release(index);
    }
  }

  Map<Type, GestureRecognizerFactory> _dragGestures(bool enabled) {
    if (!enabled) return const {};
    void configure(DragGestureRecognizer recognizer) => recognizer
      ..onlyAcceptDragOnThreshold = true
      ..onStart = _onDragStart
      ..onUpdate = ((details) => _onDragUpdate(details.localPosition))
      ..onEnd = _onDragEnd
      ..onCancel = _cancelDrag;
    return _vertical
        ? {
            VerticalDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  VerticalDragGestureRecognizer
                >(
                  () => VerticalDragGestureRecognizer(debugOwner: this),
                  configure,
                ),
          }
        : {
            HorizontalDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  HorizontalDragGestureRecognizer
                >(
                  () => HorizontalDragGestureRecognizer(debugOwner: this),
                  configure,
                ),
          };
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final indicator = _indicator;
    final selectedIndex = items.selectedIndex!;
    final selectable =
        items.onSelected != null ||
        items.onReselected != null ||
        items.scrollToStartOnReselect;
    final onLongPressed = items.onLongPressed;
    final foreground = indicatorForeground(
      indicator,
      Theme.of(context).colorScheme,
    );
    final labelForeground = indicatorLabelForeground(
      indicator,
      Theme.of(context).colorScheme,
    );
    final ink = indicatorInks(indicator);
    final children = [
      for (var i = 0; i < items.children.length; i++)
        IndicatorAnchor(
          key: items.children[i].key == null
              ? null
              : ValueKey<Key>(items.children[i].key!),
          role: IndicatorAnchorRole.slot,
          child: BottomBarItemSelectionScope(
            index: i,
            selected: i == (_dragIndex ?? selectedIndex),
            onSelect: selectable ? () => _select(i) : null,
            onLongPress: onLongPressed == null ? null : () => onLongPressed(i),
            selectedForegroundColor: foreground,
            selectedLabelColor: labelForeground,
            ink: ink,
            child: TabPosition(
              index: i,
              count: items.children.length,
              child: items.children[i],
            ),
          ),
        ),
    ];
    return items._layout(
      context,
      children,
      indicator == null
          ? null
          : (row, {required reveal}) {
              if (reveal && _dragIndex != null) {
                SchedulerBinding.instance.addPostFrameCallback((_) {
                  _cancelDrag();
                });
              }
              return Listener(
                // An accepted drag reports a cancelled pointer through onEnd.
                onPointerCancel: (_) => _cancelDrag(),
                child: RawGestureDetector(
                  excludeFromSemantics: true,
                  gestures: _dragGestures(items.dragToSelect && !reveal),
                  child: IndicatorTrack(
                    motion: _motion,
                    indicator: indicator,
                    reveal: reveal,
                    row: row,
                  ),
                ),
              );
            },
    );
  }
}

/// Tells a child of a [BottomBarItems] row with a
/// [BottomBarItems.selectedIndex] its index and whether it is selected.
///
/// [BottomBarItem] reads it automatically. Custom children can read it with
/// [BottomBarItemSelectionScope.maybeOf] and call [onSelect] when tapped.
class BottomBarItemSelectionScope extends InheritedWidget {
  /// Creates a [BottomBarItemSelectionScope].
  const BottomBarItemSelectionScope({
    super.key,
    required this.index,
    required this.selected,
    this.onSelect,
    this.onLongPress,
    this.selectedForegroundColor,
    this.selectedLabelColor,
    this.ink = false,
    required super.child,
  });

  /// The child's index in the row.
  final int index;

  /// Whether the child is the selected one.
  final bool selected;

  /// Reports this child as selected through [BottomBarItems.onSelected],
  /// or reselected through [BottomBarItems.onReselected]. Null when the row
  /// has neither and no [BottomBarItems.scrollToStartOnReselect].
  final VoidCallback? onSelect;

  /// Reports a long-press on this child through
  /// [BottomBarItems.onLongPressed]. Null when the row has none.
  final VoidCallback? onLongPress;

  /// The content colour a selected child should use so it contrasts with
  /// the row's [BottomBarItems.indicator], or null to keep its own default.
  final Color? selectedForegroundColor;

  /// The label colour a selected child should use, or null to use
  /// [selectedForegroundColor]. [BottomBarIndicator.container] sets it
  /// because its capsule covers only the icon.
  final Color? selectedLabelColor;

  /// Whether the indicator reveals the selected look only where it covers
  /// this child. When true, [BottomBarItem] paints its plain look and lays
  /// its selected look over it, clipped to the indicator.
  final bool ink;

  /// Returns the nearest enclosing scope, or `null` if there isn't one.
  static BottomBarItemSelectionScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<BottomBarItemSelectionScope>();
  }

  @override
  bool updateShouldNotify(BottomBarItemSelectionScope oldWidget) {
    return index != oldWidget.index ||
        selected != oldWidget.selected ||
        onSelect != oldWidget.onSelect ||
        onLongPress != oldWidget.onLongPress ||
        selectedForegroundColor != oldWidget.selectedForegroundColor ||
        selectedLabelColor != oldWidget.selectedLabelColor ||
        ink != oldWidget.ink;
  }
}

/// Tells a [BottomBarItem] whether its row puts labels beside the icons.
/// Hidden from the package's public API.
@internal
class SideLabelScope extends InheritedWidget {
  const SideLabelScope({
    super.key,
    required this.sideLabels,
    required super.child,
  });

  final bool sideLabels;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SideLabelScope>()
          ?.sideLabels ??
      false;

  @override
  bool updateShouldNotify(SideLabelScope oldWidget) =>
      sideLabels != oldWidget.sideLabels;
}

/// The row's behavior before theme fallback. If the constructor argument is
/// unset and the getter returns `alwaysShow`, returns null so the theme can
/// apply. Reads the getter to preserve 3.1.0 subclass overrides. Hidden from
/// the package's public API.
BottomBarLabelBehavior? rowLabelBehavior(BottomBarItems items) {
  final behavior = items.labelBehavior;
  if (behavior == BottomBarLabelBehavior.alwaysShow &&
      items._labelBehavior == null) {
    return null;
  }
  return behavior;
}

/// Exposes the enclosing [BottomBarItems] row's resolved label behavior to
/// descendant [BottomBarItem]s.
///
/// [BottomBarItem] reads this via [BottomBarItemsScope.maybeOf] to decide
/// whether to render its label. An item used outside a [BottomBarItems] row
/// falls back to [BottomBarLabelBehavior.alwaysShow].
class BottomBarItemsScope extends InheritedWidget {
  /// Creates a [BottomBarItemsScope].
  const BottomBarItemsScope({
    super.key,
    required this.labelBehavior,
    required super.child,
  });

  /// The label behavior in effect for descendant [BottomBarItem]s.
  final BottomBarLabelBehavior labelBehavior;

  /// Returns the nearest enclosing [BottomBarItemsScope]'s [labelBehavior],
  /// or `null` if there isn't one.
  static BottomBarLabelBehavior? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<BottomBarItemsScope>()
        ?.labelBehavior;
  }

  @override
  bool updateShouldNotify(BottomBarItemsScope oldWidget) {
    return labelBehavior != oldWidget.labelBehavior;
  }
}
