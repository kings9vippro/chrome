# CHROME integration status

Updated: 2027-01-01

## Verified

- CHROME `main` is a source/documentation workspace, not yet a buildable app or tweak project.
- Vitrine latest reviewed `main` revision: `18b0f82b35febab571b759fdc3b224884b145772`.
- Vitrine Glass source is vendored under `vendor/vitrine-glass/Sources`, with attribution and integration constraints documented.
- Chrome-owned UIKit components are under `Sources/ChromeGlass`: `ChromeGlassView`, `ChromeGlassButton`, `ChromeGlassPillView`, `ChromeGlassCardView`, `ChromeGlassToolbar`, `ChromeGlassTabBar`, and `ChromeGlassSearchField`, `ChromeGlassSwitch`, and `ChromeGlassSlider`.
- The new button uses standard `UIControlEventTouchUpInside`, supports Dynamic Type and Reduce Motion, and delegates its material surface to `ChromeGlassView`.
- The pill is a compact capsule surface with Dynamic Type and adjustable content insets.
- `ChromeGlassCardView` provides a titled/subtitled glass card and a body container for app-owned content.
- `ChromeGlassToolbar` provides title/subtitle plus leading and trailing accessory stacks.
- `ChromeGlassTabBar` provides an equally distributed accessible selector and emits `UIControlEventValueChanged`.
- `ChromeGlassSearchField` provides a glass-backed search input with a system glyph, clear button, Dynamic Type text, and exposed `UITextField` integration.
- `ChromeGlassSwitch` and `ChromeGlassSlider` wrap native UIKit controls and forward `UIControlEventValueChanged` from the contained control.
- The Chrome-owned controls use public UIKit APIs and do not require Spotify private class names or Logos hooks.
- Consolidated AI & Listening and About attribution source changes are in Vitrine draft PR #13; they are not in Vitrine `main`.
- Spotify 9.2.8 compatibility remains unverified. No Xcode/Theos compile, IPA packaging, signing, or device test has been completed.

## Not yet done

- Add the Chrome-owned sources to a real Xcode or Theos target and compile against the intended iOS SDK.
- Materialize the pinned Vitrine source and run its complete static checks and Theos build in a supported macOS environment.
- Inspect the complete target IPA archive and enumerate embedded frameworks and injected dylibs.
- Identify and verify the exact target Spotify 9.2.8 hooks and compatibility.
- Build, sign and install an IPA and perform device tests.
- Verify ARM64e across the tweak, all static libraries and package dependencies; do not enable a partial architecture slice.

## Release gate

Do not call CHROME complete or production-ready until source checks, Xcode/Theos build, packaging, signing, cold launch, navigation, playback, AI fallback, UI, accessibility and overlay tests pass on the supported device/OS matrix. Do not enable unverified binary patches or claim device compatibility from a successful compile alone.
