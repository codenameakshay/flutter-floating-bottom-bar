# Change the bar for a selection or a message field

`BottomBarSwitcher` swaps the bar's content with a morph of the bar itself. It
suits a contextual dock, such as a nav row that becomes a "3 selected" action
row, and then a composer. The bar springs to the new size and shape as the
children cross-fade.

{{code switcher}}

{{golden switcher_midpoint}}

{{demo switcher}}

- Give each child a distinct key. A child with a new key or type starts a
  morph. A child with the same key and type updates in place.
- The height always morphs. The width morphs only where the constraints are
  loose. Inside a `BottomBar` the width is the bar's resolved width, so it
  does not change.
- The outline, glass, shadows and notch follow the morph on every frame. A
  capsule stays a capsule as the height changes.
- A switch mid-flight retargets from the current size and velocity, so it
  never jumps.
- With reduced motion, the size snaps and the children swap at once.
- From the first frame of a switch, only the new child takes pointers, focus
  and semantics.
- If focus was in the old child, it moves into the new child once the switch
  is built. It goes to a node the app focuses, such as a `TextField` with
  `autofocus`. Otherwise it goes to the new child's first focusable widget. An
  `autofocus` node also takes focus when nothing has focus or when focus is on
  another control in the same bar, such as a side button.
- A child that leaves is disposed when its fade ends. To keep its state while
  it is away, give it a `GlobalKey`.
- Body padding follows the live height, one frame behind. A list scrolled away
  from its end does not move. A list scrolled to its end, or content pinned to
  the bottom of the body, moves with the bar's top edge.
- While the bar is minimized, a switch lands at once with no morph, and the new
  child shows when the bar expands. Set `compactChild` on the bar when its child
  is a switcher, because the default pill only reads a `BottomBarItems` child.
- `motion` defaults to the bar's `motion`. Pass a `Motion` (such as
  `Motion.snappySpring()`) to tune the morph on its own.

The [selection dock recipe](recipes.md#selection-dock) is a full page.

## Common mistakes

- The content changes with no morph. Both children have the same type and no key. Give each one its own key.
- The text in a field is gone when it comes back. The old child is disposed. Keep the `TextEditingController` in the page, or give the child a `GlobalKey`.
- The bar hides instead of shrinking when it minimizes. Set `compactChild`.
