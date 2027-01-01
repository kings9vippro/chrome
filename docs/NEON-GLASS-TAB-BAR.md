# Neon Glass Spotify Tab Bar

## Design direction

A floating, thin-material navigation capsule with a restrained cyan → violet → magenta neon outline. The outline is a real gradient stroke with a soft external glow; it is not a solid neon fill. The selected tab receives a short spring scale response and a cyan halo. Inactive tabs remain quiet so the active destination is obvious.

Editable Figma concept: https://www.figma.com/design/wxcPXOH8xqwERcL77HvR3k

## Implementation decisions

- Keep Spotify's existing tab controller, tab item ordering, and navigation actions. This pass styles the existing UIKit UITabBar; it does not replace Spotify navigation.
- Use UITabBarAppearance and UIBlurEffectStyleSystemThinMaterial for the glass surface, with a solid dynamic-color fallback when Reduce Transparency is enabled.
- Draw the neon outline using CAGradientLayer masked by a rounded CAShapeLayer; keep the glow outside the tab bar by not clipping the tab bar layer.
- Detect a changed selectedItem and animate only the icon nearest the selected item's slot with a restrained spring scale. Respect Reduce Motion.
- Recompute the outline path from current bounds to support rotation and size changes.

## Research references

- Apple, https://developer.apple.com/documentation/quartzcore/cagradientlayer: gradient colors, locations, and animatable endpoints.
- Apple, https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass: keep navigation as a distinct topmost layer and make tab bars float above content.
- Apple, https://developer.apple.com/documentation/symbols/bouncesymboleffect: native symbol feedback is available from iOS 17 when using SwiftUI symbols; the tweak uses UIKit view animation to remain compatible with its deployment target.
- https://github.com/kai7win/animatedglasstabs: reference for per-tab selected icon animation and glass styling; its SwiftUI Liquid Glass implementation targets iOS 26+, so it is not copied directly.
- https://github.com/TelegramMessenger/Telegram-iOS/blob/release-6.1.2/submodules/Display/Source/TabBarController.swift: reference for keeping selected-index state explicit and updating it on the main queue.
- https://nemecek.be/blog/144/gradient-borders-in-uikit: reference for UIKit gradient-border construction.

## Compatibility and limitations

- Intended baseline: iOS 16.1+, matching the current Theos target. Uses UIKit and Core Animation APIs available on that baseline.
- This hook only applies if the Spotify screen uses UITabBarController / UITabBar. If Spotify's current navigation is a custom view hierarchy, this implementation will not magically replace it; inspect the live hierarchy before adding a custom controller hook.
- The selected-icon animation finds the image view nearest the selected item's horizontal slot. UIKit does not publish the internal tab icon view as a public API, so this part is best-effort and must be verified on-device against the targeted Spotify build.
- No IPA was built or signed by this change. A successful source commit does not establish runtime compatibility.
