# Add a badge to a bottom navigation bar item

`BottomBarBadge` puts a dot, a count or a short label on an item's icon. Pass
it to `BottomBarItem.badge`.

{{code badges}}

{{golden badge}}

{{demo badged-nav}}

- `.dot()` is a small dot with no text.
- `.count(n)` shows the number. Above `max`, which defaults to 99, it shows
  "99+". At 0 it hides unless `showZero` is true.
- `.label('New')` shows a short word. It hides when the text is empty.

Badges scale in with a slight overshoot and scale out before they go. A count
rolls its digits up when it grows and down when it shrinks. The width follows
the text. Reduced motion snaps every change.

Hide a badge with `show: false` or a count of 0, not with a null `badge`. That
way the out animation can play.

`outline` draws a ring that separates the badge from the icon. Use the surface
colour, such as `BorderSide(color: colorScheme.surface, width: 2)`. `offset`
shifts the badge. Positive x moves it toward the item's end, and positive y
moves it down.

Style every badge through `BottomBarBadgeThemeData`, set as
`BottomBarItemThemeData.badge`:

{{code badge-theme}}

The fields are `backgroundColor`, `textColor`, `textStyle`, `dotSize`,
`height`, `padding`, `offset`, `outlineColor`, `outlineWidth` and `motion`.
Every field is optional. Arguments on a badge win over the theme.

The item announces its name and its badge, as in "Inbox, 3 new". By default a
count announces "3 new", or "More than 99 new" above its max. A dot announces
"New". A label announces its text. An empty `semanticLabel` announces nothing.

Translate these through `BottomBarLocalizations` (see
[Accessibility](accessibility.md)), or pass a `semanticLabel` for one badge:

{{code badge-semantics}}

Any other widget in `badge` keeps its old placement at the top-end corner. The
item does not announce it.

## Common mistakes

- You pass `badge: null` to hide a badge. It then disappears with no animation. Pass `show: false` or a count of 0.
- The badge covers the icon. Add an `outline`, or move the badge with `offset`.
- You use the Material `Badge` widget and screen readers skip the count. Use `BottomBarBadge`, which the item announces.
