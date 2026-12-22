# Change the hide and show animation

`BottomBarMotion` sets how the bar moves. Pick a curve or a spring, then pick slide, fade, scale, or your own transition.

{{code curved-motion}}

{{golden bottom_bar_transition_slideAndFade}}

{{demo custom-transition}}

- `BottomBarMotion()` is the default. It is a Cupertino spring that keeps its
  speed when the scroll changes direction.
- `BottomBarMotion.cupertino(preset: ...)` has the presets `smooth`, `snappy`,
  `bouncy` and `interactive`.
- `BottomBarMotion.curved(...)` takes a duration and a curve.
- `BottomBarMotion.motor(...)` takes any `Motion` from the `motor` package. This
  package exports `Motion`, so you need no other import.

{{code motor-motion}}

`motor` stays on `^1.1.0` in every 3.x version. If your app needs motor 2, wait
for the next major version.

With reduced motion, the bar jumps to its final state.

## Write your own transition

Custom transition builders must preserve the child's layout footprint. Use
paint-only wrappers such as `Opacity`, `Transform.translate`, or
`Transform.scale`.

Do not use layout-changing widgets such as `SizeTransition` or `Align` with a
`heightFactor`; those break the stable footprint contract used by
`BottomBarScope.barHeight` and `BottomBarBodyPadding`.

{{code custom-transition}}

To go back to a built-in transition, use
`copyWith(clearTransitionBuilder: true)`. Passing `transition` alone keeps the
builder.

Spring progress can overshoot. Clamp `animation.value` before using it for
opacity or scale.

## Common mistakes

- The bar flickers or throws at the end of a spring. The value can go below 0 or past 1. Clamp it before you use it as an opacity.
- The content jumps while the bar hides. Your transition changes the layout size. Use `Opacity` or `Transform` only.
- You wrap a glass bar in `Opacity`. See [glass](glass-surface.md#common-mistakes).
