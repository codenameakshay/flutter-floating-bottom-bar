# Accessible bottom navigation bar

Screen readers, keyboards, large text and high contrast work with no setup. Tests check each behaviour on this page.

{{golden large_text_2x}}

{{demo accessibility}}

The package guarantees these behaviours. Tests check each one, and every demo
passes Flutter's `androidTapTargetGuideline`, `iOSTapTargetGuideline`,
`labeledTapTargetGuideline` and `textContrastGuideline`.

- **Tabs.** In a `BottomBarItems` row or rail, each item is one button node
  with a selected state. Its name ends with its position from
  `MaterialLocalizations.tabLabel`, as in "Inbox, 3 new, Tab 2 of 4". The centre
  action is a separate button and is not counted. A selection change sets the
  selected state and announces nothing else, like `NavigationBar`.
- **Large text.** Item labels and badge text follow the system text size up to
  1.3x, the same cap as `NavigationBar`. A label that fits its slot at the
  normal size never truncates: when 1.3x is too wide, it shrinks toward 1.0x
  until it fits. A label too long even at 1.0x keeps its ellipsis. Above
  1.3x, a long-press shows the label in a tooltip at full size, and the
  screen reader name keeps the label. The bar
  grows with its content, and `BottomBarScope.barHeight` and
  `BottomBarBodyPadding` follow it.
- **Touch targets.** Items, the centre action, the minimized pill and the hidden
  action have a hit area of at least 48x48, which also covers iOS's 44x44.
- **Keyboard.** Tab moves through the bar in reading order, and arrow keys move
  between items. A 2 px ring in `colorScheme.primary` shows on the focused
  item, centre action, pill or hidden action when focus comes from a keyboard.
- **Contrast.** Every preset keeps 4.5:1 for labels and badge text and 3:1 for
  icons, with every indicator style, in light, dark and high contrast. One case
  needs your help: for `BottomBarIndicator.tint()` with visible labels on
  `material3Toolbar(vibrant: ...)`, pass
  `foregroundColor: colorScheme.onPrimaryContainer`. High
  contrast swaps the glass for an opaque fill.
- **Hidden bar.** While the bar is hidden, it takes no focus, taps or
  semantics.

## Translate the strings

`BottomBarLocalizations` holds every string the package announces, in English.
Strings that `MaterialLocalizations` already has ("Tab 2 of 4", "Expand") come
from there. To translate, extend the class and add a
`BottomBarLocalizationsDelegate`:

{{code translate}}

{{code translate-app}}

A per-widget argument wins over these strings: `BottomBar.iconSemanticLabel`,
`BottomBar.iconTooltip` and `BottomBarBadge.semanticLabel`.

## Common mistakes

- An item with only an icon has no name. Give it a `label`, a `tooltip` or a `semanticLabel`. With `labelBehavior: alwaysHide`, the hidden label is still its name.
- A `badge` that is not a `BottomBarBadge` is silent. Put its meaning in the `semanticLabel` of the item.
