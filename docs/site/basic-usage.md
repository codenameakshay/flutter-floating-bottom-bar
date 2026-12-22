# Install the package and build a first bar

Add the package, then put a `BottomBar` in the `body` of your `Scaffold`. The bar floats above your list, hides when you scroll down and comes back when you scroll up.

```bash
flutter pub add flutter_floating_bottom_bar
```

{{code first-bar}}

{{golden bottom_bar_default}}

{{demo minimal-api}}

The package needs Dart 3.12 and Flutter 3.44 or later. The samples import
Material from `package:material_ui/material_ui.dart`, because Flutter 3.50
deprecates `package:flutter/material.dart`. Your app needs `material_ui` in its
`pubspec.yaml` for that import. Run `flutter pub add material_ui`.

```dart
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';
```

`BottomBar` has two required arguments:

- `body` is your page. The bar listens to the `ScrollNotification`s of the
  lists inside it, so most apps need no `ScrollController`.
- `child` is the floating widget.

The bar is stacked above the body. Wrap the body in `BottomBarBodyPadding` to
keep the last row clear of the bar.

## Use any widget as the bar

`child` can be a `TabBar`, a row of [items](items.md), a search field, a
message field or your own `Row`.

{{code custom-child}}

## Common mistakes

- The bar ignores the colours of your app. Your `MaterialApp` or theme comes from `package:flutter/material.dart`, and the bar reads the theme of `material_ui`. Change the import in every file that builds the app, the theme or the page.
- You put `BottomBar` in `Scaffold.bottomNavigationBar`. It goes in `Scaffold.body`, with your page inside it.
- The list is outside `BottomBar.body`. The bar cannot see it, so it never hides.
- The last row sits behind the bar. Wrap the body in [`BottomBarBodyPadding`](body-padding.md).
- The body is a `Positioned` and layout fails with an unbounded-constraints error. A `Positioned` body needs a `BottomBar` with bounded height and width, such as one that fills `Scaffold.body`.
