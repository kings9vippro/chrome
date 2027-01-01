# ChromeGlass

Chrome-owned UIKit glass components, independent of Spotify's private view classes and runtime hooks.

## Components

- `ChromeGlassView`: reusable material surface with a child `contentView`.
- `ChromeGlassButton`: glass-backed `UIControl` button with touch feedback, enabled/prominent states, Dynamic Type, and Reduce Motion support.
- `ChromeGlassPillView`: compact capsule surface for short labels, filters, and status text.
- `ChromeGlassCardView`: glass card with optional title/subtitle and a body container for caller-owned views.
- `ChromeGlassToolbar`: horizontal toolbar with title/subtitle and leading/trailing accessory stacks.
- `ChromeGlassTabBar`: equally distributed tab selector that emits `UIControlEventValueChanged`.
- `ChromeGlassSearchField`: glass-backed search input with a system search glyph, clear button, Dynamic Type, and a public `UITextField` for delegate/target integration.

## Example

```objc
#import "ChromeGlassButton.h"
#import "ChromeGlassPillView.h"
#import "ChromeGlassCardView.h"
#import "ChromeGlassToolbar.h"
#import "ChromeGlassTabBar.h"
#import "ChromeGlassSearchField.h"

ChromeGlassButton *action = [[ChromeGlassButton alloc] initWithTitle:@"Play" cornerRadius:18.0];
[action addTarget:self action:@selector(playTapped:) forControlEvents:UIControlEventTouchUpInside];

ChromeGlassPillView *status = [[ChromeGlassPillView alloc] initWithText:@"LIVE"];

ChromeGlassCardView *card = [[ChromeGlassCardView alloc] initWithTitle:@"Now playing" subtitle:@"Your current session" cornerRadius:22.0];
// Add app-owned labels, artwork, or controls to card.bodyView.

ChromeGlassToolbar *toolbar = [[ChromeGlassToolbar alloc] initWithTitle:@"Library" subtitle:@"Recently played" cornerRadius:20.0];
[toolbar addLeadingItem:status];
[toolbar addTrailingItem:action];

ChromeGlassTabBar *tabs = [[ChromeGlassTabBar alloc] initWithItems:@[@"Home", @"Search", @"Library"]];
[tabs addTarget:self action:@selector(tabSelectionChanged:) forControlEvents:UIControlEventValueChanged];

ChromeGlassSearchField *search = [[ChromeGlassSearchField alloc] initWithPlaceholder:@"Search your library" cornerRadius:18.0];
search.textField.delegate = self; // Or attach editing targets to search.textField.
```

## Accessibility and behavior

- Uses public UIKit APIs only; no Logos hooks, method swizzling, or host-app class names.
- Uses system material blur when Reduce Transparency is off and an opaque dynamic surface when it is on.
- Button press animation is skipped when Reduce Motion is enabled.
- Text components use Dynamic Type-compatible preferred text styles.
- Tab selection is exposed with the selected accessibility trait.
- Search input exposes its underlying `UITextField` so the host can use standard editing delegates and events.
- Call `refreshMaterial` after an accessibility setting change if the host does not recreate the view.

## Build status

These files are source additions only. The repository currently has no Xcode project/workspace or Theos target, so compilation and device validation have not yet been performed. Add all implementation files to the eventual app/tweak target.
