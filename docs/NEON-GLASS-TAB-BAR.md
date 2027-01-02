# Winter Snow Glass Spotify Tab Bar

## Accepted visual direction

The previous neon-gradient outline is rejected and removed. The navigation now follows the Telegram-style floating pill structure from the supplied reference video, with a Christmas / winter treatment rather than a perimeter LED:
- A true floating pill, inset horizontally from the screen edges and lifted above the Home Indicator safe area; the whole bar has a continuous capsule silhouette with large rounded ends.
- A separate selected-tab capsule sits behind the active item and slides to the next slot with a spring animation; the selected icon also has its own short spring response.
- A dark, cool frosted-glass surface with no neon border, no animated perimeter stroke, and no LED sweep.
- A very thin, irregular snow accumulation along the top edge, with soft white frost shading.
- Three restrained particle families: small six-armed snow crystals, tiny powder flakes, and occasional faint ice glints.
- Snow is emitted from a narrow line just above the tab bar and falls slowly with varied scale, speed, spin, and lateral drift. It stays clipped to the rounded tab surface.
- Selected tab feedback is a short, subtle spring scale response; the icon remains legible and there is no glowing neon halo.

## Native implementation

- `theos/Tweak.xm` positions the native tab bar as a floating pill: 14 pt minimum horizontal inset on compact screens, a 560 pt maximum width centered on iPad / wide split-view layouts, 72 pt height, and an 8 pt gap above the bottom safe area (with a 16 pt minimum safe-area inset).
- `theos/ChromeTabBarStyler.m` applies continuous capsule cornering, a separate soft shadow layer, a selected-item capsule, and spring-driven selection transitions while preserving the original tab item selection.



Source: `theos/ChromeTabBarStyler.m`

- Uses Core Animation `CAEmitterLayer` and `CAEmitterCell`, not a per-frame UIKit timer or a custom CPU particle loop.
- Snowflake and powder images are drawn once and cached as small `CGImage` assets.
- The emitter is confined to the tab bar bounds and uses low birth rates and modest lifetimes to keep particle counts restrained.
- The top snow cap is a static `CAShapeLayer` path recalculated when the tab bar lays out.
- The host's existing `UITabBar`, tab items, selection, and navigation behavior are preserved.
- The snow emitter stops when the app is inactive, Reduce Motion is enabled, or Low Power Mode is active. Power-state notifications are marshalled back to the main thread before touching Core Animation.
- Dynamic colors support light and dark appearance. Reduce Transparency gets a solid background fallback.

## Research and engineering references

- Apple Core Animation particle system API: https://developer.apple.com/documentation/quartzcore/caemitterlayer
- Apple rendering efficiency guidance: https://developer.apple.com/documentation/xcode/improving-your-app-s-rendering-efficiency
- Apple Reduce Motion accessibility setting: https://developer.apple.com/documentation/uikit/uiaccessibility/isreducemotionenabled
- Apple Low Power Mode guidance: https://developer.apple.com/library/archive/documentation/Performance/Conceptual/EnergyGuide-iOS/LowPowerMode.html
- Element X iOS 2026 snow particle implementation and accessibility / Low Power Mode behavior: https://github.com/element-hq/element-x-ios/issues/6451
- Element X particle cell builder: https://github.com/element-hq/element-x-ios/blob/de931f543aa1b80bf00e5e6ff780af7939d247a0/ElementX/Sources/Other/ParticleEffects/ParticleEmitterBuilder.swift

## Figma

Updated editable concept:
https://www.figma.com/design/wxcPXOH8xqwERcL77HvR3k?node-id=1-5

The previous neon gradient stroke and selected glow were removed. The replacement frame is named `Winter Snow Glass Tab Bar`, with a cool glass surface, soft top-edge snow accumulation, and four delicate snow-crystal accents. The Figma design is a static visual concept; runtime particle motion is implemented natively in Core Animation.

## Compatibility and verification limits

- The Theos target remains iOS 16.1+.
- This hook still styles only Spotify screens backed by UIKit `UITabBarController` / `UITabBar`. If the actual Spotify build uses a custom navigation hierarchy, this hook will not attach until the live hierarchy is inspected and an appropriate adapter is implemented.
- The emitter configuration is source-implemented but has not yet been confirmed on a running Spotify device. Validate particle density, clipping, safe-area geometry, and icon overlap on the target device.
- No successful Theos package build or device test is claimed by this change.
