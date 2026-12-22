import 'package:flutter/foundation.dart' show internal;
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import 'bottom_bar_theme.dart';
import 'config/bottom_bar_layout.dart';
import 'config/bottom_bar_motion.dart';
import 'widgets/bottom_bar_indicator.dart';
import 'widgets/bottom_bar_item_theme.dart';
import 'widgets/bottom_bar_items.dart' show BottomBarLabelBehavior;
import 'widgets/bottom_bar_surface.dart';

const _capsule = BorderRadius.all(Radius.circular(100));

// Only the container indicator has value equality, so the other defaults stay
// const and two calls to one preset compare equal.

@internal
BottomBarThemeData glassPreset({
  Color? accent,
  BottomBarIndicator? indicator,
}) => BottomBarThemeData(
  layout: const BottomBarLayout.adaptive(
    maxWidth: 440,
    offset: 16,
    borderRadius: _capsule,
  ),
  motion: const BottomBarMotion.cupertino(
    preset: BottomBarCupertinoMotion.smooth,
  ),
  surface: const BottomBarSurface.glass(fillOpacity: 0.98),
  scrollEdgeSurface: const BottomBarSurface(fillOpacity: 0),
  items: BottomBarItemThemeData(
    selectedColor: accent,
    iconSize: 24,
    labelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    iconLabelGap: 2,
    inkBorderRadius: _capsule,
    motion: const CupertinoMotion.bouncy(),
    indicator:
        indicator ??
        (accent == null
            ? const BottomBarIndicator.tint(
                inset: EdgeInsets.all(4),
                borderRadius: _capsule,
                stretch: true,
              )
            : BottomBarIndicator.tint(
                color: accent.withValues(alpha: 0.12),
                inset: const EdgeInsets.all(4),
                borderRadius: _capsule,
                stretch: true,
              )),
    indicatorMotion: const CupertinoMotion.bouncy(),
    haptics: BottomBarHaptics.selectionClick,
  ),
);

/// Icon size, indicator height and label gap of Flutter's Material 3
/// [NavigationBar].
const _m3IconSize = 24.0;
const _m3IndicatorHeight = 32.0;
const _m3LabelGap = 4.0;

const _m3LabelStyle = TextStyle(
  fontSize: 12,
  height: 16 / 12,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.5,
);

@internal
BottomBarThemeData material3Preset({
  Color? backgroundColor,
  Color? indicatorColor,
}) => BottomBarThemeData(
  layout: const BottomBarLayout.docked(),
  motion: const BottomBarMotion.curved(curve: Curves.easeInOutCubicEmphasized),
  surface: BottomBarSurface.solid(color: backgroundColor),
  scrollEdgeSurface: BottomBarSurface.solid(color: backgroundColor),
  items: BottomBarItemThemeData(
    iconSize: _m3IconSize,
    labelStyle: _m3LabelStyle,
    // An 80 tall row: the indicator band and label sit centred, as in
    // NavigationBar, with the label 4 below the indicator.
    padding: const EdgeInsets.only(top: 18, bottom: 14),
    iconLabelGap: (_m3IndicatorHeight - _m3IconSize) / 2 + _m3LabelGap,
    inkBorderRadius: const BorderRadius.all(Radius.circular(16)),
    indicator: indicatorColor == null
        ? const BottomBarIndicator.container()
        : BottomBarIndicator.container(color: indicatorColor),
  ),
);

/// Every size is from the tokens and diagrams on
/// https://m3.material.io/components/navigation-bar/specs. The 600 is the
/// medium breakpoint: https://m3.material.io/foundations/layout/breakpoints
@internal
BottomBarThemeData material3FlexiblePreset({
  Color? backgroundColor,
  Color? indicatorColor,
}) {
  final surface = BottomBarSurface.solid(
    color: backgroundColor,
    fallbackColor: backgroundColor,
  );
  return BottomBarThemeData(
    layout: const BottomBarLayout.docked(),
    motion: const BottomBarMotion.curved(
      curve: Curves.easeInOutCubicEmphasized,
    ),
    surface: surface,
    scrollEdgeSurface: surface,
    items: BottomBarItemThemeData(
      iconSize: _m3IconSize,
      labelStyle: _m3LabelStyle,
      // 64 tall: 6, the 32 indicator, 4, the 16 label and 6.
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      iconLabelGap: (_m3IndicatorHeight - _m3IconSize) / 2 + _m3LabelGap,
      sideLabelBreakpoint: 600,
      // 64 tall: 12, the 40 indicator and 12. The indicator ends 16 past the
      // icon and the label.
      sideLabelPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 20,
      ),
      inkBorderRadius: const BorderRadius.all(Radius.circular(16)),
      indicator: flexibleIndicator(indicatorColor),
    ),
  );
}

/// Every size is from the tokens and diagrams on
/// https://m3.material.io/components/toolbars/specs. The 40 container is the
/// small button of https://m3.material.io/components/icon-buttons/specs.
@internal
BottomBarThemeData material3ToolbarPreset({ColorScheme? vibrant}) {
  final surface = BottomBarSurface.solid(
    color: vibrant?.primaryContainer,
    fallbackColor: vibrant?.primaryContainer,
    // Elevation level 3.
    shadows: const [
      BoxShadow(color: Color(0x4D000000), blurRadius: 3, offset: Offset(0, 1)),
      BoxShadow(
        color: Color(0x26000000),
        blurRadius: 8,
        spreadRadius: 3,
        offset: Offset(0, 4),
      ),
    ],
  );
  return BottomBarThemeData(
    layout: const BottomBarLayout.adaptive(
      // Five 48 targets, 4 apart, 8 from the ends.
      maxWidth: 272,
      offset: 16,
      borderRadius: _capsule,
    ),
    motion: const BottomBarMotion.curved(
      curve: Curves.easeInOutCubicEmphasized,
    ),
    surface: surface,
    scrollEdgeSurface: surface,
    items: BottomBarItemThemeData(
      color: vibrant?.onPrimaryContainer,
      selectedColor: vibrant?.onPrimaryContainer,
      labelBehavior: BottomBarLabelBehavior.alwaysHide,
      iconSize: _m3IconSize,
      labelStyle: _m3LabelStyle,
      // 64 tall: 12, the 40 container and 12.
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
      sideLabelBreakpoint: 0,
      sideLabelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
      inkBorderRadius: _capsule,
      indicator: vibrant == null
          ? const BottomBarIndicator.container(size: Size.square(40))
          : BottomBarIndicator.container(
              color: vibrant.surfaceContainer,
              foregroundColor: vibrant.onSurface,
              size: const Size.square(40),
            ),
    ),
  );
}

@internal
BottomBarThemeData pillPreset({
  Color? accent,
  BottomBarIndicator? indicator,
}) => BottomBarThemeData(
  layout: const BottomBarLayout.adaptive(
    maxWidth: 420,
    offset: 16,
    borderRadius: _capsule,
  ),
  motion: const BottomBarMotion.cupertino(),
  surface: const BottomBarSurface.solid(
    shadows: [
      BoxShadow(color: Color(0x24000000), blurRadius: 20, offset: Offset(0, 6)),
    ],
  ),
  scrollEdgeSurface: const BottomBarSurface.solid(
    shadows: [
      BoxShadow(color: Color(0x24000000), blurRadius: 20, offset: Offset(0, 6)),
    ],
  ),
  items: BottomBarItemThemeData(
    iconSize: 22,
    labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    inkBorderRadius: _capsule,
    pressedScale: 0.92,
    indicator:
        indicator ??
        (accent == null
            ? const BottomBarIndicator.pill(
                inset: EdgeInsets.all(6),
                stretch: true,
              )
            : BottomBarIndicator.pill(
                color: accent,
                inset: const EdgeInsets.all(6),
                stretch: true,
              )),
    indicatorMotion: const CupertinoMotion.snappy(),
    haptics: BottomBarHaptics.selectionClick,
  ),
);

@internal
BottomBarThemeData minimalPreset({
  Color? accent,
  BottomBarIndicator? indicator,
}) => BottomBarThemeData(
  layout: const BottomBarLayout.adaptive(
    maxWidth: 360,
    offset: 16,
    borderRadius: BorderRadius.all(Radius.circular(20)),
  ),
  motion: const BottomBarMotion.curved(
    duration: Duration(milliseconds: 200),
    transition: BottomBarTransition.fade,
  ),
  surface: const BottomBarSurface.solid(),
  scrollEdgeSurface: const BottomBarSurface.solid(),
  items: BottomBarItemThemeData(
    selectedColor: accent,
    labelBehavior: BottomBarLabelBehavior.onlySelected,
    iconSize: 24,
    labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
    splashFactory: NoSplash.splashFactory,
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    motion: const CurvedMotion(Duration(milliseconds: 200), Curves.easeOut),
    indicator:
        indicator ??
        (accent == null
            ? const BottomBarIndicator.dot()
            : BottomBarIndicator.dot(color: accent)),
    indicatorMotion: const CupertinoMotion.smooth(
      duration: Duration(milliseconds: 350),
    ),
  ),
);
