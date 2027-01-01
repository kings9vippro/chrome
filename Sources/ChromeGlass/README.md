# ChromeGlass

A Chrome-owned, reusable UIKit material surface.

## API

`ChromeGlassView` exposes a `contentView` for child controls, a continuous
corner radius, and a prominent material option. It uses public UIKit APIs only:
`UIVisualEffectView`, `UIBlurEffect`, dynamic colors, and the system
Reduce Transparency accessibility setting.

## Accessibility and appearance

- Reduce Transparency switches to an opaque surface rather than relying on blur.
- The opaque surface adapts to light and dark appearance.
- The view refreshes its material when the color appearance changes.
- The component does not install runtime hooks, modify another app's classes,
  or depend on Spotify-specific view names.

## Integration status

This is an independent UIKit source component, not yet attached to an Xcode
project or Theos target. It has not been compiled against an iOS SDK or tested
on a device. Add both source files to the intended app target before using it.
