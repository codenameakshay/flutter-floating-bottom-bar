import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../bottom_bar_localizations.dart';
import '../internal/bar_surface.dart';
import '../internal/bottom_bar_item_height.dart';
import '../internal/focus_ring.dart';
import '../internal/item_theme_scope.dart';
import '../internal/label_text_scale.dart';
import '../internal/reduce_motion.dart';
import '../internal/tab_position.dart';
import 'bottom_bar_badge.dart';
import 'bottom_bar_indicator.dart';
import 'bottom_bar_item_theme.dart';
import 'bottom_bar_items.dart';

/// The gap between an icon and a label beside it:
/// https://m3.material.io/components/navigation-bar/specs
const _sideLabelGap = 4.0;

/// A simple, opinionated nav-item widget for use inside [BottomBar.child].
///
/// Renders an [icon] (or [selectedIcon] when [selected]), an optional [label]
/// underneath, and an optional [badge] floating on the icon's top-end.
/// Wraps the whole thing in an [InkWell] with an explicit 48 by 48 minimum
/// interactive target, button semantics, and an optional [Tooltip].
///
/// Use [semanticLabel] to provide a deterministic accessible name when the
/// visible [label] is decorative, custom, or otherwise unsuitable for
/// accessibility. When [semanticLabel] is null, [tooltip] becomes the explicit
/// accessible name fallback. If neither is provided, the child's own semantics
/// remain visible.
///
/// No internal selection state. Pass [selected] from your own state and
/// handle [onTap], or let a [BottomBarItems] with a
/// [BottomBarItems.selectedIndex] select it.
///
/// Style it through [BottomBarItemThemeData]. Selection changes animate on
/// [BottomBarItemThemeData.motion]: the colour, the icon, the label style
/// and, with [BottomBarLabelBehavior.onlySelected], the label itself. A row
/// indicator that reveals the selected look (pill, tint, underline) drives
/// the colour and icon instead.
class BottomBarItem extends StatelessWidget {
  const BottomBarItem({
    super.key,
    required this.icon,
    this.selectedIcon,
    this.label,
    this.badge,
    this.selected = false,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.tooltip,
    this.color,
    this.selectedColor,
  });

  /// The icon displayed when [selected] is `false`.
  final Widget icon;

  /// The icon displayed when [selected] is `true`.
  ///
  /// Falls back to [icon] when null.
  final Widget? selectedIcon;

  /// Optional label rendered below the icon, or beside it in a row at least
  /// [BottomBarItemThemeData.sideLabelBreakpoint] wide.
  ///
  /// Styled with `textTheme.labelSmall` (or [BottomBarItemThemeData.labelStyle])
  /// tinted to [color] or [selectedColor].
  /// A `Text` label with non-null `data` stays on one line. It follows the
  /// text scale up to 1.3x and shrinks back toward 1.0x when that is too wide
  /// for its slot, so a label that fits at the normal size never truncates.
  /// A label too long even then ends in an ellipsis.
  /// `Text.rich` keeps its wrapping and overflow settings, with the same
  /// text-scale cap. Other widgets are left untouched.
  /// Label visibility is controlled by the enclosing
  /// [BottomBarItems.labelBehavior].
  final Widget? label;

  /// Optional badge on the icon's top-end corner.
  ///
  /// Use a [BottomBarBadge] for a dot, a count or a short label that
  /// animates, follows the theme and joins the item's accessible name. Any
  /// other widget sits 4 pixels past the corner and is not announced.
  final Widget? badge;

  /// Whether this item is currently the active/selected tab.
  ///
  /// Does not maintain state internally — pass from your own state and update
  /// in [onTap].
  ///
  /// Ignored inside a [BottomBarItems] with a non-null
  /// [BottomBarItems.selectedIndex], which decides selection instead.
  final bool selected;

  /// Called when the item is tapped.
  ///
  /// Inside a [BottomBarItems] with a [BottomBarItems.selectedIndex], this
  /// runs first and [BottomBarItems.onSelected] runs after it.
  final VoidCallback? onTap;

  /// Called when the item is long-pressed.
  ///
  /// Inside a [BottomBarItems] with a [BottomBarItems.selectedIndex], this
  /// runs first and [BottomBarItems.onLongPressed] runs after it. While a
  /// long-press handler is set, [tooltip] shows on hover only, and the
  /// item's semantics offer a long-press action.
  final VoidCallback? onLongPress;

  /// Explicit accessible name for this item.
  ///
  /// When non-null, this name is exposed as the only semantics label for the
  /// item and descendant semantics are excluded to prevent duplicate
  /// announcements. When null, [tooltip] becomes the explicit accessible name
  /// fallback. If both are null, descendant semantics remain visible.
  final String? semanticLabel;

  /// Tooltip shown on long-press, or on hover only when the item has a
  /// long-press handler.
  ///
  /// When [semanticLabel] is null, this also becomes the explicit accessible
  /// name fallback. When null no tooltip is rendered.
  final String? tooltip;

  /// Icon and label colour when [selected] is `false`.
  ///
  /// Defaults to [BottomBarItemThemeData.color], then
  /// `colorScheme.onSurfaceVariant`.
  final Color? color;

  /// Icon and label colour when [selected] is `true`.
  ///
  /// Defaults to a colour that contrasts with the row's
  /// [BottomBarItems.indicator] (`colorScheme.onPrimary` over the default
  /// pill), then [BottomBarItemThemeData.selectedColor], then
  /// `colorScheme.primary`.
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) => _ItemView(item: this);
}

class _ItemView extends StatefulWidget {
  const _ItemView({required this.item});

  final BottomBarItem item;

  @override
  State<_ItemView> createState() => _ItemViewState();
}

class _ItemViewState extends State<_ItemView>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _defaultMotion = CupertinoMotion.smooth(
    duration: Duration(milliseconds: 300),
  );

  /// Selection progress: 0 unselected, 1 selected.
  SingleMotionController? _selection;

  /// Content scale: 1 at rest, the theme's pressed scale while pressed.
  SingleMotionController? _press;
  double? _selectionTarget;
  double? _pressTarget;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_ItemView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void didChangeAccessibilityFeatures() => _sync();

  @override
  void deactivate() {
    _pressed = false;
    super.deactivate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _selection?.dispose();
    _press?.dispose();
    super.dispose();
  }

  // The reveal mounts the icon and label twice, which a GlobalKey forbids.
  bool _ink(BottomBarItemSelectionScope? selection) =>
      (selection?.ink ?? false) &&
      ![
        widget.item.icon,
        widget.item.selectedIcon,
        widget.item.label,
      ].any((part) => part?.key is GlobalKey);

  // The indicator reveals the selected look, so with ink the selection
  // spring shows only in a growing label or a selected size or style.
  bool _springs(BottomBarItemThemeData theme, bool ink) =>
      !ink ||
      BottomBarItemsScope.maybeOf(context) ==
          BottomBarLabelBehavior.onlySelected ||
      theme.selectedIconSize != null ||
      theme.selectedLabelStyle != null;

  /// Moves both springs toward their targets, or jumps under reduced motion
  /// so no ticker outlives the change.
  void _sync() {
    final theme = itemThemeOf(context);
    final motion = theme.motion ?? _defaultMotion;
    final reduced = reduceMotion(context);
    final selectionScope = BottomBarItemSelectionScope.maybeOf(context);
    final selectionTarget = (selectionScope?.selected ?? widget.item.selected)
        ? 1.0
        : 0.0;
    final springs = _springs(theme, _ink(selectionScope));
    final pressTarget = _pressed ? theme.pressedScale ?? 1 : 1.0;
    final selection = _selection ??= SingleMotionController(
      motion: motion,
      vsync: this,
      initialValue: _selectionTarget = selectionTarget,
    );
    final press = _press ??= SingleMotionController(
      motion: motion,
      vsync: this,
      initialValue: _pressTarget = pressTarget,
    );
    selection.motion = motion;
    press.motion = motion;
    _selectionTarget = _drive(
      selection,
      _selectionTarget,
      selectionTarget,
      reduced || !springs,
    );
    _pressTarget = _drive(press, _pressTarget, pressTarget, reduced);
  }

  static double _drive(
    SingleMotionController controller,
    double? previous,
    double target,
    bool reduced,
  ) {
    if (reduced) {
      if (controller.isAnimating || controller.value != target) {
        controller.value = target;
      }
    } else if (previous != target) {
      controller.animateTo(target);
    }
    return target;
  }

  /// A spring stops within tolerance of its target, so a settled item uses
  /// the exact target and renders exactly as it did before animating.
  static double _settledValue(
    SingleMotionController controller,
    double target,
  ) => controller.isAnimating ? controller.value : target;

  void _onHighlightChanged(bool value) {
    _pressed = value;
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    final theme = itemThemeOf(context);
    final selection = BottomBarItemSelectionScope.maybeOf(context);
    final sidePiece = _isSidePiece(context);
    final pressedScale = theme.pressedScale ?? 1;
    final ink = _ink(selection);
    final springs = _springs(theme, ink);
    return ListenableBuilder(
      listenable: Listenable.merge([if (springs) _selection, _press]),
      builder: (context, _) => _build(
        context,
        theme: theme,
        selection: selection,
        ink: ink,
        selected: selection?.selected ?? widget.item.selected,
        sidePiece: sidePiece,
        t: _settledValue(_selection!, _selectionTarget!).clamp(0, 1),
        scale: pressedScale == 1 ? null : _settledValue(_press!, _pressTarget!),
      ),
    );
  }

  /// [t] runs from 0 (unselected) to 1 (selected). [scale] is null when the
  /// theme has no press scale, so the default tree carries no transform.
  Widget _build(
    BuildContext context, {
    required BottomBarItemThemeData theme,
    required BottomBarItemSelectionScope? selection,
    required bool ink,
    required bool selected,
    required bool sidePiece,
    required double t,
    required double? scale,
  }) {
    final item = widget.item;
    final icon = item.icon;
    final selectedIcon = item.selectedIcon;
    final badge = item.badge;
    final cs = Theme.of(context).colorScheme;
    final onSelect = selection?.onSelect;
    final onTap = onSelect == null
        ? item.onTap
        : () {
            item.onTap?.call();
            onSelect();
          };
    final onRowLongPress = selection?.onLongPress;
    final onLongPress = onRowLongPress == null
        ? item.onLongPress
        : () {
            item.onLongPress?.call();
            onRowLongPress();
          };
    final labelBehavior =
        BottomBarItemsScope.maybeOf(context) ??
        BottomBarLabelBehavior.alwaysShow;
    final showLabel = switch (labelBehavior) {
      BottomBarLabelBehavior.alwaysShow => true,
      BottomBarLabelBehavior.onlySelected => selected,
      BottomBarLabelBehavior.alwaysHide => false,
    };
    final growLabel = labelBehavior == BottomBarLabelBehavior.onlySelected;
    final labelShown = growLabel ? t : (showLabel ? 1.0 : 0.0);
    final plainColor = item.color ?? theme.color ?? cs.onSurfaceVariant;
    final selectedLookColor =
        item.selectedColor ??
        selection?.selectedForegroundColor ??
        theme.selectedColor ??
        cs.primary;
    final sideLabel = SideLabelScope.of(context);
    final selectedLabelLookColor =
        item.selectedColor ??
        (sideLabel ? null : selection?.selectedLabelColor) ??
        selectedLookColor;
    final minHeight = BottomBarItemHeightScope.maybeOf(context) ?? 48;

    final currentLabel = item.label;
    Widget labelChild = currentLabel ?? const SizedBox.shrink();
    if (currentLabel is Text) {
      final textScaler = (currentLabel.textScaler ?? labelTextScalerOf(context))
          .clamp(maxScaleFactor: maxLabelTextScale);
      labelChild = currentLabel.data == null
          ? Text.rich(
              currentLabel.textSpan!,
              key: currentLabel.key,
              style: currentLabel.style,
              strutStyle: currentLabel.strutStyle,
              textAlign: currentLabel.textAlign,
              textDirection: currentLabel.textDirection,
              locale: currentLabel.locale,
              softWrap: currentLabel.softWrap,
              textScaler: textScaler,
              maxLines: currentLabel.maxLines,
              overflow: currentLabel.overflow,
              semanticsLabel: currentLabel.semanticsLabel,
              semanticsIdentifier: currentLabel.semanticsIdentifier,
              textWidthBasis: currentLabel.textWidthBasis,
              textHeightBehavior: currentLabel.textHeightBehavior,
              selectionColor: currentLabel.selectionColor,
            )
          : Text(
              currentLabel.data!,
              key: currentLabel.key,
              style: currentLabel.style,
              strutStyle: currentLabel.strutStyle,
              textAlign: currentLabel.textAlign ?? TextAlign.center,
              textDirection: currentLabel.textDirection,
              locale: currentLabel.locale,
              softWrap: currentLabel.softWrap,
              textScaler: textScaler,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              semanticsLabel: currentLabel.semanticsLabel,
              semanticsIdentifier: currentLabel.semanticsIdentifier,
              textWidthBasis: currentLabel.textWidthBasis,
              textHeightBehavior: currentLabel.textHeightBehavior,
              selectionColor: currentLabel.selectionColor,
            );
      final scale = textScaler.scale(100) / 100;
      if (currentLabel.data != null && scale > 1) {
        labelChild = _FitLabel(scale: scale, child: labelChild);
      }
    }

    final textLabel = currentLabel is Text
        ? currentLabel.semanticsLabel ??
              currentLabel.data ??
              currentLabel.textSpan?.toPlainText(includePlaceholders: false)
        : null;
    final name =
        item.semanticLabel ??
        [
          item.tooltip,
          textLabel,
        ].nonNulls.where((n) => n.isNotEmpty).firstOrNull;
    final badgeLabel = badge is BottomBarBadge
        ? badgeSemanticsLabel(badge, BottomBarLocalizations.of(context))
        : null;
    final position = TabPosition.maybeOf(context);
    final tabLabel = position == null
        ? null
        : (Localizations.of<MaterialLocalizations>(
                    context,
                    MaterialLocalizations,
                  ) ??
                  const DefaultMaterialLocalizations())
              .tabLabel(tabIndex: position.index + 1, tabCount: position.count);
    final accessibleLabel = name == null
        ? null
        : [if (name.isNotEmpty) name, ?badgeLabel, ?tabLabel].join(', ');
    final tooltip =
        item.tooltip ??
        (showLabel &&
                (labelTextCapped(context) ||
                    (currentLabel is Text &&
                        currentLabel.textScaler != null &&
                        currentLabel.textScaler!.scale(100) / 100 >
                            maxLabelTextScale))
            ? textLabel
            : null);

    // The indicator drives colour and icon on the reveal path; the item
    // animates them itself everywhere else.
    final color = ink
        ? plainColor
        : Color.lerp(plainColor, selectedLookColor, t)!;
    final labelColor = ink
        ? plainColor
        : Color.lerp(plainColor, selectedLabelLookColor, t)!;

    final ambientIconSize = IconTheme.of(context).size;
    final iconSize = theme.iconSize == null && theme.selectedIconSize == null
        ? null
        : lerpDouble(
            theme.iconSize ?? ambientIconSize,
            theme.selectedIconSize ?? theme.iconSize ?? ambientIconSize,
            t,
          );

    Widget pressed(Widget child) =>
        scale == null ? child : Transform.scale(scale: scale, child: child);

    Widget grown(Widget child) => !growLabel
        ? child
        : Align(
            widthFactor: labelShown,
            heightFactor: labelShown,
            child: Opacity(
              opacity: labelShown,
              alwaysIncludeSemantics: true,
              child: Transform.scale(scale: labelShown, child: child),
            ),
          );

    Widget reveal(Widget plain, Widget selected) => Stack(
      children: [
        plain,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeFocus(
              child: ExcludeSemantics(child: IndicatorInk(child: selected)),
            ),
          ),
        ),
      ],
    );

    Widget tinted(Color color, Widget child) => IconTheme.merge(
      data: IconThemeData(color: color, size: iconSize),
      child: child,
    );

    Widget plainIcon() {
      if (ink ||
          t == 0 ||
          selectedIcon == null ||
          identical(icon, selectedIcon)) {
        return icon;
      }
      if (icon.key is GlobalKey && icon.key == selectedIcon.key) {
        return selected ? selectedIcon : icon;
      }
      if (t == 1) return selectedIcon;
      return Stack(
        alignment: Alignment.center,
        children: [
          ExcludeSemantics(
            excluding: selected,
            child: Opacity(
              opacity: 1 - t,
              alwaysIncludeSemantics: true,
              child: icon,
            ),
          ),
          ExcludeSemantics(
            excluding: !selected,
            child: Opacity(
              opacity: t,
              alwaysIncludeSemantics: true,
              child: selectedIcon,
            ),
          ),
        ],
      );
    }

    Widget iconStack(double? maxIconWidth) => Stack(
      clipBehavior: Clip.none,
      children: [
        if (ink)
          reveal(
            tinted(color, icon),
            tinted(
              selectedLookColor,
              OverflowBox(
                minWidth: 0,
                maxWidth: maxIconWidth,
                child: selectedIcon ?? icon,
              ),
            ),
          )
        else
          tinted(color, plainIcon()),
        if (badge is BottomBarBadge)
          Positioned.fill(child: ExcludeSemantics(child: badge))
        else if (badge != null)
          PositionedDirectional(top: -4, end: -4, child: badge),
      ],
    );

    final anchors = selection != null;
    Widget stack = pressed(
      ink
          ? LayoutBuilder(
              builder: (context, constraints) =>
                  iconStack(constraints.maxWidth),
            )
          : iconStack(null),
    );
    if (anchors) {
      stack = IndicatorAnchor(role: IndicatorAnchorRole.icon, child: stack);
    }

    final labelBase =
        (Theme.of(context).textTheme.labelSmall ?? const TextStyle()).merge(
          theme.labelStyle,
        );
    final label = pressed(
      ink
          ? reveal(
              labelChild,
              DefaultTextStyle.merge(
                style: TextStyle(color: selectedLabelLookColor),
                child: labelChild,
              ),
            )
          : labelChild,
    );

    Widget labelSlot(Widget child) => sideLabel
        ? Flexible(child: child)
        : sidePiece
        ? child
        : _FillBoundedWidth(child: child);
    final content = Flex(
      direction: sideLabel ? Axis.horizontal : Axis.vertical,
      mainAxisSize: MainAxisSize.min,
      children: [
        stack,
        // Names the item when neither it nor a Text label does.
        if (currentLabel != null && labelShown <= 0 && name == null)
          Align(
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
                child: labelChild,
              ),
            ),
          ),
        if (currentLabel != null && labelShown > 0) ...[
          sideLabel
              ? SizedBox(width: _sideLabelGap * labelShown)
              : SizedBox(height: (theme.iconLabelGap ?? 2) * labelShown),
          labelSlot(
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: maxLabelTextScale,
              child: DefaultTextStyle(
                style: lerpLabelStyle(
                  labelBase,
                  labelBase.merge(theme.selectedLabelStyle),
                  t,
                )!.copyWith(color: labelColor),
                child: selection == null
                    ? grown(label)
                    : Center(
                        widthFactor: sideLabel ? 1 : null,
                        heightFactor: 1,
                        child: anchors
                            ? IndicatorAnchor(
                                role: IndicatorAnchorRole.label,
                                child: grown(label),
                              )
                            : grown(label),
                      ),
              ),
            ),
          ),
        ],
      ],
    );

    Widget child = InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      onHighlightChanged: _onHighlightChanged,
      borderRadius: theme.inkBorderRadius ?? BorderRadius.circular(8),
      overlayColor: theme.overlayColor,
      splashFactory: theme.splashFactory,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: 48, minHeight: minHeight),
        child: Padding(
          padding:
              (sideLabel ? theme.sideLabelPadding : null) ??
              theme.padding ??
              const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          // heightFactor keeps the item content-tall when the bar hands it
          // loose height up to the full screen.
          child: Center(
            widthFactor: sidePiece ? 1 : null,
            heightFactor: 1,
            // Content taller than a short bar stays centred on it.
            child: OverflowBox(
              minHeight: 0,
              maxHeight: double.infinity,
              fit: OverflowBoxFit.deferToChild,
              child: content,
            ),
          ),
        ),
      ),
    );

    child = FocusRing(
      shape: RoundedRectangleBorder(
        borderRadius: theme.inkBorderRadius ?? BorderRadius.circular(8),
      ),
      child: child,
    );

    if (tooltip != null) {
      child = Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        triggerMode: onLongPress == null ? null : TooltipTriggerMode.manual,
        child: child,
      );
    }

    // Always present so a badge or label toggling the name keeps the subtree.
    child = ExcludeSemantics(excluding: accessibleLabel != null, child: child);
    if (accessibleLabel == null) {
      child = Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          child,
          Semantics(label: badgeLabel),
          Semantics(label: tabLabel),
        ],
      );
    }

    // One node per item, like NavigationBar: the selected flag is the only
    // selection announcement.
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onTap != null || onLongPress != null,
        selected: selected,
        label: accessibleLabel,
        onTap: accessibleLabel != null ? onTap : null,
        onLongPress: accessibleLabel != null ? onLongPress : null,
        child: child,
      ),
    );
  }
}

/// Whether the item at [context] is a [BottomBar.leading] or
/// [BottomBar.trailing] piece that may take the whole row's width. Such an
/// item is as wide as its content, or the pill would get no room.
bool _isSidePiece(BuildContext context) {
  if (BottomBarItemsScope.maybeOf(context) != null) return false;
  var sidePiece = false;
  context.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is BarSurface) {
      sidePiece =
          widget.key == const ValueKey('leading') ||
          widget.key == const ValueKey('trailing');
      return false;
    }
    return !(widget is SizedBox && widget.width != null ||
        widget is ConstrainedBox && widget.constraints.hasBoundedWidth);
  });
  return sidePiece;
}

/// Fills a bounded width and keeps its child's width when unbounded.
///
/// Not a [LayoutBuilder]: one rebuilds its child during layout, and an
/// [IndicatorAnchor] changed then would dirty ancestors outside that layout.
class _FillBoundedWidth extends SingleChildRenderObjectWidget {
  const _FillBoundedWidth({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFillBoundedWidth();
}

class _RenderFillBoundedWidth extends RenderProxyBox {
  BoxConstraints _fill(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints.tighten(width: constraints.maxWidth)
      : constraints;

  @override
  void performLayout() {
    child!.layout(_fill(constraints), parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(child!.getDryLayout(_fill(constraints)));
}

/// Lays a label out with up to [scale] times its slot's width, then shrinks
/// it to fit the slot. A label that fits at the normal text size never
/// truncates at a larger one; one too long even then keeps its ellipsis.
///
/// The slot's height is not passed on: the revealed copy is as tall as the
/// shrunk label, and a label laid out in that would shrink twice.
class _FitLabel extends SingleChildRenderObjectWidget {
  const _FitLabel({required this.scale, super.child});

  final double scale;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitLabel(scale);

  @override
  void updateRenderObject(BuildContext context, _RenderFitLabel renderObject) {
    renderObject.scale = scale;
  }
}

class _RenderFitLabel extends RenderProxyBox {
  _RenderFitLabel(this._scale);

  double _scale;
  set scale(double value) {
    if (value == _scale) return;
    _scale = value;
    markNeedsLayout();
  }

  Matrix4 _transform = Matrix4.identity();

  BoxConstraints _inner(BoxConstraints constraints) => BoxConstraints(
    maxWidth: constraints.hasBoundedWidth
        ? constraints.maxWidth * _scale
        : double.infinity,
  );

  double _factor(BoxConstraints constraints, Size child) =>
      constraints.hasBoundedWidth && child.width > constraints.maxWidth
      ? constraints.maxWidth / child.width
      : 1;

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(_inner(constraints), parentUsesSize: true);
    final factor = _factor(constraints, child.size);
    size = constraints.constrain(child.size * factor);
    _transform = Matrix4.translationValues(
      (size.width - child.size.width * factor) / 2,
      (size.height - child.size.height * factor) / 2,
      0,
    )..scaleByDouble(factor, factor, 1, 1);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child!.getDryLayout(_inner(constraints));
    return constraints.constrain(child * _factor(constraints, child));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _transform,
        position: position,
        hitTest: (result, position) =>
            child!.hitTest(result, position: position),
      );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }
}
