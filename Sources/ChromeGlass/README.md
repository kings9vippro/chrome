# ChromeGlass

Chrome-owned UIKit glass components, independent of Spotify's private view classes and runtime hooks.

## Components

- `ChromeGlassView`: reusable material surface with a child `contentView`.
- `ChromeGlassButton`: `UIControl` button backed by `ChromeGlassView`; emits `UIControlEventTouchUpInside`, supports enabled/prominent states, Dynamic Type, and Reduce Motion.
- `ChromeGlassPillView`: compact capsule surface for short labels, filters, and status text.

## Example

```objc
#import "ChromeGlassButton.h"
#import "ChromeGlassPillView.h"

ChromeGlassButton *action = [[ChromeGlassButton alloc]
    initWithTitle:@"Play" cornerRadius:18.0];
[action addTarget:self
           action:@selector(playTapped:)
 forControlEvents:UIControlEventTouchUpInside];

ChromeGlassPillView *status = [[ChromeGlassPillView alloc] initWithText:@"LIVE"];
status.prominent = NO;
status.translatesAutoresizingMaskIntoConstraints = NO;
action.translatesAutoresizingMaskIntoConstraints = NO;

[container addSubview:action];
[container addSubview:status];
[NSLayoutConstraint activateConstraints:@[
    [action.centerXAnchor constraintEqualToAnchor:container.centerXAnchor],
    [action.centerYAnchor constraintEqualToAnchor:container.centerYAnchor],
    [status.topAnchor constraintEqualToAnchor:action.bottomAnchor constant:12.0],
    [status.centerXAnchor constraintEqualToAnchor:action.centerXAnchor]
]];
```

## Accessibility and behavior

- Uses public UIKit APIs only; no Logos hooks, method swizzling, or host-app class names.
- Uses system material blur when Reduce Transparency is off and an opaque dynamic surface when it is on.
- Button press animation is skipped when Reduce Motion is enabled.
- Call `refreshMaterial` after an accessibility setting change if the host does not recreate the view.

## Build status

These files are source additions only. The repository currently has no Xcode project/workspace or Theos target, so compilation and device validation have not yet been performed. Add all three implementation files to the eventual app/tweak target.
