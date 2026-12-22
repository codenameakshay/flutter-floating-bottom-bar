# Bottom bar in right-to-left languages

Items, the indicator, badges, the centre action and side buttons mirror with no setup. If you moved the bar to one side, use the directional fields so that it mirrors too.

{{code rtl}}

{{golden rtl_start_aligned}}

{{demo docked}}

`alignment`, `borderRadius` and `iconOffset` are physical. They do not mirror
under `TextDirection.rtl`. Set the directional field to follow the reading
direction. When it is set, it wins over its physical field:

- `directionalAlignment` replaces `alignment`, such as
  `AlignmentDirectional.bottomStart`.
- `directionalBorderRadius` replaces `borderRadius`, such as
  `BorderRadiusDirectional.only(topStart: Radius.circular(16))`.
- `directionalIconOffset` replaces `iconOffset`. Its `dx` points to the end
  side.

Set `BottomBarMotion.directionalSlide` to `true` so `slideStart` and
`slideEnd` mirror their `dx` under RTL too. Items, the indicator, badges, the
centre action and groups already mirror, so they need no setup.

The bar sits on the left in `TextDirection.ltr` and on the right in
`TextDirection.rtl`. The [docked demo](https://codenameakshay.github.io/flutter-floating-bottom-bar/#/docked)
has a right to left switch.

## Common mistakes

- A bar with `alignment: Alignment.bottomLeft` stays on the left in Arabic or Hebrew. Use `directionalAlignment`.
- You set both `alignment` and `directionalAlignment`. The directional one wins.
