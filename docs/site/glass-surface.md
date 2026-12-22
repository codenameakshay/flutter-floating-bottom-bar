# Frosted glass bottom bar in Flutter

`BottomBarSurface.glass()` paints the bar as frosted glass that blurs the
content under it. Set it as `BottomBarThemeData.surface`. `BottomBarSurface.solid()` is a plain fill.

{{code glass}}

{{golden glass_default}}

{{demo glass-surface}}

The glass shows only when the list scrolls under the bar. [Pad the end of the list](body-padding.md#let-the-list-scroll-under-the-bar) in place of `BottomBarBodyPadding`.

For a finished iOS-style bar in one line, use the [`glass()` preset](presets.md#glass).

Pass options to the glass. This sample blurs more, lets more colour through,
and removes the edge highlight.

{{code glass-options}}

The fields are below. The defaults shown are the `glass` defaults.

| Field | Glass default | Effect |
| --- | --- | --- |
| `blur` | `16` | Gaussian blur sigma for the content behind the bar. `0` reads no backdrop. |
| `saturation` | `1.6` | Saturation of the blurred backdrop. `1` leaves colours unchanged. Ignored when `blur` is `0`. |
| `tint` | `ColorScheme.surfaceContainer` | Fill colour. |
| `fillOpacity` | `0.8` | Opacity of `tint` and `gradient`. `1` is opaque. |
| `gradient` | none | Gradient drawn over `tint`. |
| `border` | none | Border drawn along the outline. The notch is included. |
| `edgeHighlight` | 35 percent white | A 1 pixel line along the inside of the top edge. It fades down the sides. `null` draws none. |
| `shadows` | One soft drop shadow | Shadows drawn outside the outline. They never show through a translucent fill. `null` draws none. |
| `fallbackColor` | None. See [High contrast](#high-contrast) | Fill used in high contrast. |

`BottomBarSurface.solid()` is an opaque fill. It sets `blur` to `0` and
`fillOpacity` to `1`.

When `surface` is set, it replaces the colour, gradient, image, border and
shadows of `barDecoration`. The corner radius still comes from `layout`
(`directionalBorderRadius` or `borderRadius`) when a layout is set. Otherwise,
it comes from `barDecoration.borderRadius`.

`surface` resolves in the same order as the rest of the theme. The order is
the built-in defaults, then `ThemeExtension`, then `BottomBar(theme:)`.

`solid` and `glass` are presets of one class. `BottomBarSurface.lerp` blends
between them. Blur grows from `0`, and the fill opacity moves smoothly. A null
surface on one side switches at the halfway point.

A notched centre action cuts its notch out of the surface. The blur and the
fill follow the notch.

## High contrast

When the platform asks for high contrast, `MediaQuery.highContrastOf` returns
`true`. The bar then paints no blur and an opaque fill, and keeps the outline,
`border` and `shadows`. The fill is the first of these that applies:

- `fallbackColor`, when you set one.
- The surface's own `tint` and `gradient`, when the surface is opaque.
- `ColorScheme.surfaceContainer`.

So a glass bar with a dark `tint` turns light in a light app. Give it a
`fallbackColor` in the same dark colour.

## Reduced transparency

Flutter 3.44 has no reduced-transparency flag. So the package cannot read the
iOS Reduce Transparency setting. An app that wants a solid bar can set
`surface: BottomBarSurface.solid()` itself.

The built-in `fade` and `slideAndFade` transitions fade the glass by scaling
its blur, so the glass fades in and out with no jump. A custom
`transitionBuilder` that wraps the bar in `Opacity` puts the glass inside an
opacity layer. There Impeller has no backdrop to blur, so the blur shows only
when the fade ends. Fade a glass bar with a built-in transition, or move or
scale it in a custom one.

A backdrop blur samples the screen behind the bar again on every frame where
the content moves. With blur `0`, or while the bar is hidden, no backdrop layer
is pushed.

## Common mistakes

- The glass looks solid because nothing is behind it. `BottomBarBodyPadding` stops the list above the bar. [Let the list scroll under the bar](body-padding.md#let-the-list-scroll-under-the-bar).
- You set `barDecoration` and `surface`. `surface` replaces the colour, border and shadows of `barDecoration`.
- The blur appears late in your own transition. An `Opacity` around the bar hides the blur until the fade ends. Use a built-in fade, or move or scale the bar.
