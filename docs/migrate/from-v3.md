# Upgrade from version 3.x

Version 4.0.0 looks and moves like 3.3.1. It removes the `motor` dependency
and two old names. Most apps only change the version:

```sh
flutter pub add flutter_floating_bottom_bar:^4.0.0
```

It needs Flutter 3.44 and Dart 3.12, the same as 3.x. Are you on 2.x? Do the
[3.0.0 step](../../CHANGELOG.md#300) too. For 1.x, start with
[the 1.x guide](from-v1.md).

## Names to change

Your app needs a change only if you find one of these in it. The analyzer
reports each one.

| 3.x | 4.0 |
| --- | --- |
| `BottomBarItems(spacing: ...)` and `BottomBarItems.spacing` | `mainAxisAlignment`, with the same values |
| `BottomBarMotion.motor(...)` | `BottomBarMotion.custom(...)`, with the same arguments |
| `BottomBarMotionMode.motor` | `BottomBarMotionMode.custom` |
| `motorMotion`, the field and the `copyWith` argument | `customMotion` |

`BottomBarItems.mainAxisAlignment` works in 3.3.0 too, so you can change that
name before you upgrade.

## If you import `package:motor`

`Motion`, `CurvedMotion`, `LinearMotion`, `SpringMotion`, `CupertinoMotion` and
`MaterialSpringMotion` are now classes of this package. Their names,
constructors and defaults are the same.

- For a motion that you give to a bar, import the class from
  `package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart`. A
  `Motion` from `motor` no longer fits.
- `motor` has classes with the same names. In a file that uses both packages,
  import `motor` with a prefix: `import 'package:motor/motor.dart' as motor;`.
- `NoMotion` and `TrimmedMotion` exist only in `motor`. Use `Motion.none()` for
  the first one. The second one has no replacement here.
- If only the bar used `motor`, remove it with `flutter pub remove motor`. If
  your app uses it elsewhere, any version works now.

## If you wrote your own `Motion`

Your subclass needs only `createSimulation`. Remove the overrides of
`needsSettle` and `unboundedWillSettle`, which are gone.

## What moves differently

- An animation that switches from a curve to a spring on its way no longer
  jumps ahead. A `CurvedMotion` reported four times its real speed.
- A `transitionBuilder` gets an animation with the status `completed` when the
  bar rests in view. It was `dismissed` until the bar first moved. Check your
  builder if it reads `animation.status`.

[All changes in 4.0.0](../../CHANGELOG.md#400) ·
[All migration guides](README.md)
