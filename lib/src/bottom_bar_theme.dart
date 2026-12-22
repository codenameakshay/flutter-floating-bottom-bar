import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'bottom_bar_presets.dart';
import 'config/bottom_bar_layout.dart';
import 'config/bottom_bar_motion.dart';
import 'config/bottom_bar_scroll_behavior.dart';
import 'widgets/bottom_bar_indicator.dart';
import 'widgets/bottom_bar_item_theme.dart';
import 'widgets/bottom_bar_surface.dart';

/// App-wide defaults for [BottomBar].
///
/// Add to your `ThemeData.extensions` to change the defaults across the app:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: const [
///       BottomBarThemeData(iconWidth: 36, iconHeight: 36),
///     ],
///   ),
/// );
/// ```
///
/// Resolution order at build time, lowest → highest precedence:
/// 1. Built-in defaults (Material 3 colors).
/// 2. `Theme.of(context).extension<BottomBarThemeData>()`.
/// 3. The `theme:` argument on [BottomBar].
/// 4. Per-widget config arguments (`layout`, `motion`, `scrollBehavior`).
///
/// [items] follows the same order and continues it: [BottomBarItems]
/// arguments, then [BottomBarItem] arguments. See [BottomBarItemThemeData].
@immutable
class BottomBarThemeData extends ThemeExtension<BottomBarThemeData> {
  /// Creates a theme. Every field is optional, and a null field falls back to
  /// the next level of the resolution order above.
  const BottomBarThemeData({
    this.barDecoration,
    this.iconDecoration,
    this.iconWidth,
    this.iconHeight,
    this.layout,
    this.motion,
    this.scrollBehavior,
    this.items,
    this.surface,
    this.scrollEdgeSurface,
  });

  /// The iOS 26 tab bar: a floating glass capsule that clears at the scroll
  /// edge, a tinted capsule behind the selected item, springs and the
  /// selection haptic.
  ///
  /// [accent] colours the selected item and its tint, default
  /// `colorScheme.primary`. [indicator] replaces the tint.
  ///
  /// Colours left null fill from the [ColorScheme] when the bar builds, so
  /// the preset follows light, dark and dynamic colour. A preset is a plain
  /// [BottomBarThemeData]: pass it as `theme:` or add it to
  /// `ThemeData.extensions`, and change the rest with [copyWith] or [merge]:
  ///
  /// ```dart
  /// BottomBar(
  ///   theme: BottomBarThemeData.glass().merge(
  ///     const BottomBarThemeData(
  ///       items: BottomBarItemThemeData(haptics: BottomBarHaptics.none),
  ///     ),
  ///   ),
  ///   body: body,
  ///   child: items,
  /// )
  /// ```
  factory BottomBarThemeData.glass({
    Color? accent,
    BottomBarIndicator? indicator,
  }) => glassPreset(accent: accent, indicator: indicator);

  /// Flutter's Material 3 [NavigationBar]: docked full width on a solid
  /// `surfaceContainer`, an 80 tall row, the 64 x 32 stadium indicator in
  /// `secondaryContainer` behind the icon, and 12 sp medium labels.
  ///
  /// As in [NavigationBar], the selected icon takes `onSecondaryContainer`
  /// and the selected label `onSurface`, from
  /// [BottomBarIndicator.container]. Labels always show unless
  /// [BottomBarItems.labelBehavior] says otherwise.
  ///
  /// [backgroundColor] and [indicatorColor] replace the two fills. Null
  /// colours fill from the [ColorScheme] when the bar builds. Pass the preset
  /// as `theme:` or a `ThemeData` extension, and change the rest with
  /// [copyWith] or [merge]:
  ///
  /// ```dart
  /// BottomBarThemeData.material3().copyWith(
  ///   motion: const BottomBarMotion.curved(),
  /// )
  /// ```
  factory BottomBarThemeData.material3({
    Color? backgroundColor,
    Color? indicatorColor,
  }) => material3Preset(
    backgroundColor: backgroundColor,
    indicatorColor: indicatorColor,
  );

  /// Material 3 Expressive's flexible navigation bar: docked full width on a
  /// solid `surfaceContainer`, 64 tall, with a stadium in
  /// `secondaryContainer`.
  ///
  /// In a bar narrower than 600, labels sit below the icons and the stadium
  /// is 56 x 32 behind the icon. From 600 the label moves beside the icon,
  /// the stadium is 40 tall around both, and the items sit in the centre, at
  /// most 140 wide each. Change the width with
  /// [BottomBarItemThemeData.sideLabelBreakpoint].
  ///
  /// The selected icon takes `onSecondaryContainer`. The selected label takes
  /// `secondary` below the icon and `onSecondaryContainer` beside it.
  ///
  /// [backgroundColor] and [indicatorColor] replace the two fills. Null
  /// colours fill from the [ColorScheme] when the bar builds. Pass the preset
  /// as `theme:` or a `ThemeData` extension, and change the rest with
  /// [copyWith] or [merge]:
  ///
  /// ```dart
  /// BottomBarThemeData.material3Flexible().merge(
  ///   const BottomBarThemeData(
  ///     items: BottomBarItemThemeData(sideLabelBreakpoint: 840),
  ///   ),
  /// )
  /// ```
  factory BottomBarThemeData.material3Flexible({
    Color? backgroundColor,
    Color? indicatorColor,
  }) => material3FlexiblePreset(
    backgroundColor: backgroundColor,
    indicatorColor: indicatorColor,
  );

  /// Material 3 Expressive's floating toolbar: a 64 tall capsule with a
  /// shadow, 16 from the screen's edges, with icons only and a 40 round
  /// container behind the selected one.
  ///
  /// The default is the standard colours: `surfaceContainer`, icons in
  /// `onSurfaceVariant` and the selected icon in `onSecondaryContainer` on
  /// `secondaryContainer`. They fill from the [ColorScheme] when the bar
  /// builds.
  ///
  /// Pass a [ColorScheme] as [vibrant] for the vibrant colours:
  /// `primaryContainer`, icons in `onPrimaryContainer` and the selected icon
  /// in `onSurface` on `surfaceContainer`. These are fixed when you create the
  /// preset, so create it where you read the scheme:
  ///
  /// ```dart
  /// BottomBar(
  ///   theme: BottomBarThemeData.material3Toolbar(
  ///     vibrant: Theme.of(context).colorScheme,
  ///   ),
  ///   body: body,
  ///   child: items,
  /// )
  /// ```
  ///
  /// The bar is at most 272 wide, which fits five items. Set
  /// [BottomBarLayout.maxWidth] to 12 plus 52 for each item to fit another
  /// count. Labels are hidden and still name the items for screen readers.
  /// With another [BottomBarItemThemeData.labelBehavior] they show beside the
  /// icons, which needs a wider bar.
  ///
  /// To put a [BottomBarIndicator.tint] on the vibrant colours, give it
  /// `foregroundColor: colorScheme.onPrimaryContainer`. Its default,
  /// `primary`, is too close to the bar's fill for a label.
  factory BottomBarThemeData.material3Toolbar({ColorScheme? vibrant}) =>
      material3ToolbarPreset(vibrant: vibrant);

  /// A floating, fully rounded solid bar with a soft shadow, a sliding pill
  /// behind the selected item, a small press scale and the selection haptic.
  ///
  /// [accent] fills the pill, default `colorScheme.primary`, and the content
  /// it covers takes black or white for contrast. [indicator] replaces the
  /// pill.
  ///
  /// Null colours fill from the [ColorScheme] when the bar builds. Pass the
  /// preset as `theme:` or a `ThemeData` extension, and change the rest with
  /// [copyWith] or [merge]:
  ///
  /// ```dart
  /// BottomBarThemeData.pill(accent: Colors.teal).merge(
  ///   const BottomBarThemeData(
  ///     layout: BottomBarLayout.adaptive(maxWidth: 360),
  ///   ),
  /// )
  /// ```
  factory BottomBarThemeData.pill({
    Color? accent,
    BottomBarIndicator? indicator,
  }) => pillPreset(accent: accent, indicator: indicator);

  /// A flat floating bar with no shadow, a dot under the selected item,
  /// no ink and short, quiet motion. The bar fades instead of sliding.
  ///
  /// With [BottomBarScrollBehavior.followScroll] it fades under the finger
  /// too. Pass a `motion:` with [BottomBarTransition.slide] to make it move
  /// instead.
  ///
  /// Only the selected item shows its label. Set
  /// [BottomBarItemThemeData.labelBehavior] or [BottomBarItems.labelBehavior]
  /// to change that, for example to [BottomBarLabelBehavior.alwaysHide].
  ///
  /// [accent] colours the selected item and the dot, default
  /// `colorScheme.primary`. [indicator] replaces the dot, for example with
  /// `BottomBarIndicator.underline()`.
  ///
  /// Null colours fill from the [ColorScheme] when the bar builds. Pass the
  /// preset as `theme:` or a `ThemeData` extension, and change the rest with
  /// [copyWith] or [merge]:
  ///
  /// ```dart
  /// BottomBarThemeData.minimal(
  ///   indicator: const BottomBarIndicator.underline(),
  /// )
  /// ```
  factory BottomBarThemeData.minimal({
    Color? accent,
    BottomBarIndicator? indicator,
  }) => minimalPreset(accent: accent, indicator: indicator);

  /// Decoration applied to the floating bar's outer container.
  ///
  /// Defaults to `BoxDecoration(color: colorScheme.surfaceContainer,
  /// borderRadius: BorderRadius.circular(28))` when unset. [surface], when
  /// set, paints instead of it.
  ///
  /// **Its `borderRadius` counts only while no layout is set**, neither here
  /// in [layout] nor on [BottomBar.layout]. Any layout brings its own
  /// [BottomBarLayout.borderRadius], 28 by default and square when docked,
  /// and that one wins. Every preset sets a layout.
  final BoxDecoration? barDecoration;

  /// Decoration applied to the back-to-top icon's container.
  ///
  /// Defaults to `BoxDecoration(color: colorScheme.primary,
  /// shape: BoxShape.circle)` when unset.
  final BoxDecoration? iconDecoration;

  /// Width of the back-to-top icon in logical pixels. Defaults to `30`.
  final double? iconWidth;

  /// Height of the back-to-top icon in logical pixels. Defaults to `30`.
  final double? iconHeight;

  /// Theme-level layout defaults. Overridden by the `layout:` argument on
  /// the individual [BottomBar] widget. Defaults to [BottomBarLayout.new]'s
  /// values.
  ///
  /// Its [BottomBarLayout.borderRadius] replaces the radius of
  /// [barDecoration].
  final BottomBarLayout? layout;

  /// Theme-level motion defaults. Overridden by the `motion:` argument on
  /// the individual [BottomBar] widget. Defaults to [BottomBarMotion.new]'s
  /// spring.
  final BottomBarMotion? motion;

  /// Theme-level scroll behaviour defaults. Overridden by the
  /// `scrollBehavior:` argument on the individual [BottomBar] widget. Defaults
  /// to [BottomBarScrollBehavior.new]'s values, which hide on scroll.
  final BottomBarScrollBehavior? scrollBehavior;

  /// Defaults for [BottomBarItem]s and [BottomBarItems] rows.
  ///
  /// [BottomBar] passes its resolved value to its `child` subtree. Items
  /// outside a [BottomBar] read the `ThemeData.extensions` value.
  final BottomBarItemThemeData? items;

  /// How the bar's surface paints, such as [BottomBarSurface.glass].
  ///
  /// When set, it paints the bar instead of the fill, gradient, image, border
  /// and shadows of [barDecoration]. The corner radius still comes from
  /// [BottomBarLayout.borderRadius] when a layout is given, else from
  /// [barDecoration]. Null paints [barDecoration] as before.
  final BottomBarSurface? surface;

  /// The surface while nothing scrolls under the bar, like UIKit's
  /// `scrollEdgeAppearance`. For example `BottomBarSurface(fillOpacity: 0)`
  /// for a clear bar.
  ///
  /// The bar follows the vertical list that scrolled last and is on screen.
  /// It is at the edge when that list's content does not reach under the bar:
  /// it is scrolled to its end, or to its start when it is reversed, or it is
  /// shorter than the viewport. A horizontal list never counts. With no list,
  /// the bar paints [surface].
  ///
  /// The bar blends between [surface] and this surface with
  /// [BottomBarSurface.lerp] and the bar's motion. Reduced motion snaps.
  /// When [surface] is null, the bar blends from the fill, gradient, border
  /// and shadows of [barDecoration] instead, and drops its image. Null always
  /// paints [surface].
  ///
  /// The presets set it, so changing only [surface] on one still blends to the
  /// preset's edge. Remove it with `copyWith(clearScrollEdgeSurface: true)`.
  final BottomBarSurface? scrollEdgeSurface;

  /// Returns a new theme where non-null fields of [other] override fields of
  /// `this`. Null fields of [other] preserve `this`. [items] merges field by
  /// field, so this is the way to change one item field of a preset. To
  /// remove a surface, use [copyWith].
  BottomBarThemeData merge(BottomBarThemeData? other) {
    if (other == null) return this;
    return BottomBarThemeData(
      barDecoration: other.barDecoration ?? barDecoration,
      iconDecoration: other.iconDecoration ?? iconDecoration,
      iconWidth: other.iconWidth ?? iconWidth,
      iconHeight: other.iconHeight ?? iconHeight,
      layout: other.layout ?? layout,
      motion: other.motion ?? motion,
      scrollBehavior: other.scrollBehavior ?? scrollBehavior,
      items: items?.merge(other.items) ?? other.items,
      surface: other.surface ?? surface,
      scrollEdgeSurface: other.scrollEdgeSurface ?? scrollEdgeSurface,
    );
  }

  /// Returns a copy of this theme with the given fields replaced by
  /// non-null values. Null arguments leave the corresponding field unchanged.
  ///
  /// [items] replaces the whole item theme. To change one field of it, use
  /// [merge].
  ///
  /// Set [clearSurface] to true to paint [barDecoration] again, and
  /// [clearScrollEdgeSurface] to paint [surface] at the scroll edge too. Both
  /// default to false. For the other fields, pass the value you want instead,
  /// such as `const BottomBarLayout()` for the default layout.
  @override
  BottomBarThemeData copyWith({
    BoxDecoration? barDecoration,
    BoxDecoration? iconDecoration,
    double? iconWidth,
    double? iconHeight,
    BottomBarLayout? layout,
    BottomBarMotion? motion,
    BottomBarScrollBehavior? scrollBehavior,
    BottomBarItemThemeData? items,
    BottomBarSurface? surface,
    bool clearSurface = false,
    BottomBarSurface? scrollEdgeSurface,
    bool clearScrollEdgeSurface = false,
  }) {
    assert(
      !clearSurface || surface == null,
      'surface and clearSurface cannot both be provided.',
    );
    assert(
      !clearScrollEdgeSurface || scrollEdgeSurface == null,
      'scrollEdgeSurface and clearScrollEdgeSurface cannot both be provided.',
    );
    return BottomBarThemeData(
      barDecoration: barDecoration ?? this.barDecoration,
      iconDecoration: iconDecoration ?? this.iconDecoration,
      iconWidth: iconWidth ?? this.iconWidth,
      iconHeight: iconHeight ?? this.iconHeight,
      layout: layout ?? this.layout,
      motion: motion ?? this.motion,
      scrollBehavior: scrollBehavior ?? this.scrollBehavior,
      items: items ?? this.items,
      surface: clearSurface ? null : surface ?? this.surface,
      scrollEdgeSurface: clearScrollEdgeSurface
          ? null
          : scrollEdgeSurface ?? this.scrollEdgeSurface,
    );
  }

  /// Linearly interpolates between this theme and [other] at fraction [t].
  ///
  /// Decoration fields use [BoxDecoration.lerp]. Numeric fields use standard
  /// linear interpolation. Config objects ([layout], [motion], [scrollBehavior])
  /// step at `t == 0.5` — `this` for `t < 0.5`, [other] for `t >= 0.5`.
  /// [items] uses [BottomBarItemThemeData.lerp], and [surface] and
  /// [scrollEdgeSurface] use [BottomBarSurface.lerp].
  @override
  BottomBarThemeData lerp(
    covariant ThemeExtension<BottomBarThemeData>? other,
    double t,
  ) {
    if (other is! BottomBarThemeData) return this;
    return BottomBarThemeData(
      barDecoration: BoxDecoration.lerp(barDecoration, other.barDecoration, t),
      iconDecoration: BoxDecoration.lerp(
        iconDecoration,
        other.iconDecoration,
        t,
      ),
      iconWidth: lerpDouble(iconWidth, other.iconWidth, t),
      iconHeight: lerpDouble(iconHeight, other.iconHeight, t),
      // Config objects are stepped at t < 0.5 → this, t >= 0.5 → other.
      layout: t < 0.5 ? layout : other.layout,
      motion: t < 0.5 ? motion : other.motion,
      scrollBehavior: t < 0.5 ? scrollBehavior : other.scrollBehavior,
      items: BottomBarItemThemeData.lerp(items, other.items, t),
      surface: BottomBarSurface.lerp(surface, other.surface, t),
      scrollEdgeSurface: BottomBarSurface.lerp(
        scrollEdgeSurface,
        other.scrollEdgeSurface,
        t,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BottomBarThemeData &&
      other.barDecoration == barDecoration &&
      other.iconDecoration == iconDecoration &&
      other.iconWidth == iconWidth &&
      other.iconHeight == iconHeight &&
      other.layout == layout &&
      other.motion == motion &&
      other.scrollBehavior == scrollBehavior &&
      other.items == items &&
      other.surface == surface &&
      other.scrollEdgeSurface == scrollEdgeSurface;

  @override
  int get hashCode => Object.hash(
    barDecoration,
    iconDecoration,
    iconWidth,
    iconHeight,
    layout,
    motion,
    scrollBehavior,
    items,
    surface,
    scrollEdgeSurface,
  );
}
