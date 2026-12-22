# Full-width docked bottom bar

`BottomBarLayout.docked()` gives a full-width bar on the bottom edge, like the
Material 3 docked toolbar. It has no side margin and no `offset`.

{{code docked}}

{{golden docked_solid}}

{{demo docked}}

- The corners are square. Pass `borderRadius` to round them.
- The surface runs down under the bottom inset, and the items stay above it.
- Hiding slides the whole surface off screen, inset included.
- `barHeight` and `BottomBarBodyPadding` include the inset.
- The indicator, a raised or notched centre action, glass or solid surfaces,
  the scroll edge surface and high contrast all work.
- A docked bar is one surface, so it ignores `leading` and `trailing`. Put
  those widgets in `child`.

## Common mistakes

- You want a margin around the bar. A docked bar has no `width` or `offset`. Use `BottomBarLayout.adaptive` for a floating bar.
- The bottom corners are round too. `BorderRadius.circular` rounds all four. Use `BorderRadius.vertical(top: ...)`.
