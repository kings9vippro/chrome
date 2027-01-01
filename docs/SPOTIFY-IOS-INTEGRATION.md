# Spotify iOS integration plan

## Verified target

The inspected RipChroma IPA contains Spotify 9.2.8 (build 920802985), bundle identifier `com.spotify.client`, and a minimum iOS version of 16.1. The Theos target is scoped to that bundle identifier and uses an iOS 16.1 deployment target so it can run on iOS 18 without relying on iOS 26-only APIs.

## Navigation approach

`theos/Tweak.xm` hooks the public UIKit `UITabBarController` lifecycle. When the host exposes exactly four tab items, it assigns the requested Vietnamese labels and SF Symbols in order: Trang chủ (`house`), Tìm kiếm (`magnifyingglass`), Thư viện (`books.vertical`), Tạo (`plus.square`). It adds left/right swipe recognizers to the tab bar only, so the swipe area is deliberately limited to the navigation pill rather than the entire content view. `ChromeTabBarStyler` applies system material blur, adaptive light/dark colors, snow particles, a floating pill silhouette, selected-item capsule and icon feedback. Item images are configured once per item to avoid repeated layout churn. The existing four view controllers are preserved: **the fourth item's title/icon are relabelled, but its underlying screen is not yet replaced by a Chrome Create/Design hub**. If Spotify's current screen is not backed by `UITabBarController`, this hook will not create a new tab bar; a target-specific adapter must be based on verified runtime class/layout evidence before adding one.

This is a Telegram-inspired visual treatment, not copied Telegram source or assets. It follows Apple's tab-bar guidance: top-level navigation, visible labels, familiar SF Symbol-compatible items and no repurposed tab for transient actions.

## Build the tweak

Install Theos and an iOS SDK/toolchain, then:

```sh
cd theos
make clean package
```

The Makefile targets arm64 and arm64e, rootless packaging, and iOS 16.1+. The output is a Theos tweak package/dylib, not a signed IPA. A successful compile still needs runtime validation on Spotify 9.2.8 and iOS 18.

## Injecting into an IPA

Do not distribute or reuse the inspected Spotify binary, vendor credentials, certificates, provisioning profiles or private entitlements. To make a personal test IPA, use a legally obtained Spotify IPA and your own signing identity. Injection requires adding the built dylib to the app's Frameworks directory, adding a load command for the dylib to the app executable with a compatible injection tool, embedding the filter/configuration as appropriate for the chosen loader, and re-signing the complete app bundle and nested code with a valid provisioning profile. The final bundle identifier, entitlements and URL schemes must remain consistent with the signed profile. This repository does not yet automate that signing/injection pipeline.

## Spotify sign-in and Apple ID

Spotify authentication is not the same thing as Sign in with Apple for a third-party app. Spotify's supported mobile OAuth flow is Authorization Code with PKCE: create a fresh verifier and state, open Spotify's `/authorize` page, validate the redirect/state, exchange the code at `/api/token`, and securely store/refresh tokens. A Spotify user who has linked Apple as a login method should complete that choice on Spotify's official login surface. Do not request an Apple ID credential and try to exchange it for a Spotify session, scrape Spotify cookies, copy tokens from another process, or hardcode account credentials.

For a separate Chrome-owned account, Sign in with Apple uses AuthenticationServices and requires the developer's own Apple Developer capability, bundle ID, team and provisioning profile. It does not authenticate a user into Spotify by itself.

## Known gaps before calling this complete

- Confirm whether Spotify 9.2.8 actually presents its primary navigation using `UITabBarController` on iOS 18. If not, inspect the view hierarchy and implement a narrow adapter only after confirming public/available integration points.
- Test safe-area layout, mini-player overlap, rotation, Dynamic Type, VoiceOver, Reduce Transparency, light/dark appearance and background/foreground transitions.
- Verify Theos build and package output with a real installed toolchain. No build result is claimed by this source commit.
- Build a reproducible IPA injection and re-sign pipeline using the owner's own IPA and signing assets, kept outside Git.
