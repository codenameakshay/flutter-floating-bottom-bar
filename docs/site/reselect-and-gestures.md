# Scroll to top on reselect, long-press and drag

`BottomBarItems` can react when the user taps the selected item again. It can also let the user drag across the row to pick an item.

{{code gestures}}

{{demo indicators}}

`onReselected`, `scrollToStartOnReselect`, `onLongPressed`, `dragToSelect` and
row haptics all require `BottomBarItems.selectedIndex`.

`onReselected` fires when the selected item is tapped again, or picked again
by a drag. `onSelected` still fires on a reselect, after `onReselected`.

`scrollToStartOnReselect` shows the bar if it is hidden. Then it scrolls the
list on screen back to its start. It uses the same target as
`BottomBarController.scrollToStart`. That is the most recently scrolled list
that is still visible, with `NestedScrollView` headers expanded. The scroll
starts before `onReselected` runs. It has no effect outside a `BottomBar` or
`BottomBarAdaptive`.

Haptics are off by default. Turn one on in the item theme.

{{code haptics}}

The row plays the haptic once per selection or reselect. A drag plays
`selectionClick` each time the finger crosses into another item. The setting
covers these selection haptics and any centre action, not `InkWell` platform
feedback: items still play a click sound on an Android tap, and a vibration on
an Android long-press. A tap does not vibrate twice.

Long-press is set per item with `BottomBarItem.onLongPress`, or per row with
`BottomBarItems.onLongPressed` (when `selectedIndex` is set). While either
active handler is set, the item's `tooltip` shows on hover only, and the item
exposes a long-press action to assistive technology.

Set `dragToSelect` to let the user press the row and slide sideways. The
indicator follows the finger, and the item under it shows its selected look.
Lifting the finger selects that item, or reselects it. The release springs
from the finger with its velocity. Sliding off the bar vertically, or a
cancelled gesture, springs the indicator back. Vertical drags are left alone.
Dragging works in RTL.

Drag is off in rows narrow enough to scroll, and in rows without an indicator.
With reduced motion, the indicator stays put during the drag, and the release
still selects.

There is no double-tap callback on purpose. A double-tap recognizer would make
every single tap wait for the double-tap timeout.

## Common mistakes

- `onSelected` pushes a page and it opens twice. It also runs on a reselect, after `onReselected`. Return early when the index did not change.
- `dragToSelect` does nothing. The row needs `selectedIndex` and an indicator, and it must be wide enough to fit its items without scrolling.
- The tooltip of an item does not show on long-press. A long-press callback takes the gesture, so the tooltip shows on hover only.
