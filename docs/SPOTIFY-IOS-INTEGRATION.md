# Spotify iOS integration plan

## Verified target and unresolved IPA identity

The Theos filter in `theos/ChromeSpotifyGlass.plist` targets bundle identifier `com.spotify.client`, and the Makefile sets an iOS 16.1 deployment target. The repository's IPA audit notes are inconsistent: `docs/COMPATIBILITY-9.2.8.md` records bundle identifier `com.john.george1`, while earlier integration notes record `com.spotify.client`. Do not assume these refer to the same IPA. Before injecting, inspect the exact input IPA's `Info.plist` and confirm the bundle identifier matches the tweak filter. Do not silently rewrite the filter to accommodate an unverified binary.

## Navigation approach

`theos/Tweak.xm` hooks the public UIKit `UITabBarController` lifecycle. When the host exposes exactly four tab items, it assigns Vietnamese labels to those existing items: Trang chủ, Tìm kiếm, Thư viện and Tạo. It preserves the existing four view controllers and their navigation stacks; the fourth item's title/icon are relabelled, but its underlying screen is not replaced by a Chrome Create/Design hub.

The tweak attaches left/right swipe recognizers to the controller's content view. Its gesture delegate rejects touches originating inside the tab bar and horizontally scrollable scroll views. Therefore the intended swipe area is the content area, not the navigation pill. The tab bar itself is repositioned and styled as a floating glass surface, with custom vector glyphs and selected-state feedback.

This hook only runs when the host actually uses a `UITabBarController` with exactly four items. Spotify 9.2.8's runtime class hierarchy and tab layout have not yet been verified on-device. If Spotify uses a different navigation controller, this implementation will not create or adapt that navigation surface automatically; a target-specific adapter requires runtime evidence first.

## Build the tweak

The latest verified main commit `840ad2f0f28cc9b087ca9a09b80a7680c6a5a711c114b17bfe02f60836d27638` passed:
- Core CMake configure/build/CTest and Swift ChromeCore package/C++ tests in [GitHub Actions run 53229147494](https://github.com/kings9vippro/chrome/actions/runs/53229147494).
- Theos rootless arm64/arm64e package build in [GitHub Actions run 53229147468](https://github.com/kings9vippro/chrome/actions/runs/53229147468).

The uploaded artifact is a Debian tweak package (`.deb`), not an IPA. A successful compile still needs runtime validation on the exact Spotify IPA and supported iOS/device matrix.

## Injecting into an IPA

The manual workflow `.github/workflows/build-ipa.yml` requires a direct HTTPS URL to a decrypted Spotify IPA. It validates that the archive contains one `Payload/*.app` and that its bundle identifier is `com.spotify.client`, then builds and injects the tweak using the repository script. A Gofile landing-page URL is not necessarily a direct IPA URL and may not satisfy this input.

Do not distribute or reuse another person's Spotify binary, credentials, certificates, provisioning profiles or private entitlements. For a personal test build, use a legally obtained IPA and the owner's own signing identity. Verify the final bundle identifier, entitlements, URL schemes and nested code signatures. The workflow has not yet produced a verified IPA artifact.

## Spotify sign-in and Apple ID

Spotify authentication is owned by Spotify. A user who has linked Apple as a Spotify login method should complete that choice on Spotify's official login surface. Do not request Apple ID credentials and exchange them for a Spotify session, scrape Spotify cookies, copy tokens from another process, or hardcode account credentials.

For a separate Chrome-owned account, Sign in with Apple uses AuthenticationServices and requires the developer's own Apple Developer capability, bundle ID, team and provisioning profile. It does not authenticate a user into Spotify by itself.

## Known gaps before calling this complete

- Reconcile the supplied IPA's actual bundle identifier with the Theos filter before attempting injection.
- Confirm whether Spotify 9.2.8 actually presents primary navigation using `UITabBarController` on the target iOS version.
- Test safe-area layout, mini-player overlap, rotation, Dynamic Type, VoiceOver, Reduce Transparency, light/dark appearance and background/foreground transitions.
- Verify injection, signing, installation and launch with an authorized IPA and signing identity.
- Test login, playback, playlist add, accessibility, performance and crash behavior on the supported device/OS matrix.
- AutoMix planning and audio processing helpers are not yet verified as connected to Spotify's live playback/audio callbacks.
