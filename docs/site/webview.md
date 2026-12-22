# Hide the bar when a WebView scrolls

A WebView scrolls inside itself and sends no scroll events to Flutter. Report its scroll to the `BottomBarController`, and the bar hides and shows as it does for a list.

{{code webview}}

Call this from the scroll callback of your WebView plugin, with the last and the
new position. Pass the same controller to `BottomBar(controller: controller)`.

This drives the same threshold/reverse/`hideOnScroll` visibility rules as
body scrolling. It only affects visibility. `scrollToStart()`/`scrollToEnd()`
still require a real `ScrollPosition`, which a WebView cannot provide.

## Common mistakes

- You pass the position and not the change. `delta` is the new position minus the old one.
- The back-to-top button does not scroll the page in a WebView. It only shows the bar. Set `showIcon: false`, or pass an `icon` with a matching `iconTooltip` and `iconSemanticLabel`.
