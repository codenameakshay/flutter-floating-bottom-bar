import 'package:material_ui/material_ui.dart';

import '../widgets/bottom_bar_surface.dart';

/// [surface] as the bar paints it, its colours filled in from the
/// [ColorScheme].
///
/// High contrast fills it with an opaque colour: its own fallback colour, or
/// its own fill when nothing shows through that. Item colours are chosen for
/// that fill, so replacing it could hide them. A see-through surface takes
/// the fill of [base], the surface it stands in for, or `surfaceContainer`,
/// with any transparency removed.
BottomBarSurface? effectiveSurface(
  BuildContext context,
  BottomBarSurface? surface, {
  BottomBarSurface? base,
}) {
  if (surface == null) return null;
  final container = Theme.of(context).colorScheme.surfaceContainer;
  final tint = surface.tint ?? container;
  if (MediaQuery.maybeHighContrastOf(context) != true) {
    return surface.copyWith(tint: tint);
  }
  final fallback = surface.fallbackColor;
  final opaque = surface.fillOpacity == 1 && tint.a == 1;
  final (fill, gradient) = fallback != null
      ? (fallback, null)
      : opaque
      ? (tint, surface.gradient)
      : (base?.tint ?? container, base?.gradient);
  return BottomBarSurface(
    // An opaque colour stays the same object, such as a MaterialColor.
    tint: fill.a == 1 ? fill : fill.withValues(alpha: 1),
    gradient: gradient,
    border: surface.border,
    shadows: surface.shadows,
  );
}
