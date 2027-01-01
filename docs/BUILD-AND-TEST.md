# CHROME build and validation

## Build input

Use the user's own decrypted Spotify 9.2.8 IPA locally. The supplied Gofile page names the input `Spotify_9.2.8_1798501107.ipa` (182 MB). Do not commit it to this public repository.

## Source

Vitrine repository: https://github.com/kings9vippro/vitrine  
Pinned review commit: `18b0f82b35febab571b759fdc3b224884b145772`

The Vitrine pipeline uses Theos, cyan and an iPhoneOS 26+ SDK; use a macOS/Xcode build runner. Its workflow supports optional Pixie builds. Consult upstream README and `docs/pixie.md` before changing pipeline flags.

## Staged build plan

1. Verify IPA metadata, executable UUID, architectures, bundle ID, extensions and embedded frameworks.
2. Run Vitrine's build without Pixie first to validate injection/packaging against 9.2.8.
3. Audit version-specific Objective-C classes, selectors, ivars, Logos hooks and feature flags.
4. Run Pixie's target selector/discovery. Enable Pixie only if the 9.2.8 target is validated.
5. Add CHROME branding and developer credit without deleting required license notices.
6. Build an unsigned IPA, record SHA-256, and inspect the final archive structure.
7. Sign locally with the user's own certificate and provisioning profile.
8. Install on a test device and verify launch, login, playback, library, navigation, Mini Player, downloads, cancellation and offline playback.

## Signing and secrets

Never commit certificates, private keys, provisioning profiles, Apple ID credentials, Spotify session tokens or secrets. Use GitHub Actions secrets only when the user configures them; prefer local signing.

## Validation status

The current environment has inspected source and metadata but has not executed the macOS/Theos build or installed the IPA on a device. Do not label the artifact production-ready until those checks pass.

## CHROME repository buildability note — 2027-01-01

The CHROME repository itself currently has no `.xcodeproj`, `.xcworkspace`, `Package.swift`, Theos `Makefile`, source tree or CI workflow. Xcode cannot build an application from this repository as it stands. The build steps above apply to the separate Vitrine upstream source after it is materialized and the required local Spotify input is supplied.

No Xcode/Simulator screenshot, Theos build, IPA output or device result has been produced in this session. Do not treat source inspection or PR creation as build validation.


## Vitrine Glass source import — 2027-01-01

A selected source snapshot of Vitrine's redesigned Glass implementation and its supporting
Core files has been added under `vendor/vitrine-glass/`, pinned to
`18b0f82b35febab571b759fdc3b224884b145772`. The import includes the upstream GPL-3.0
attribution and integration notes. It is not yet wired into a Chrome target; the remaining
Vitrine-specific dependency closure and app call sites still need porting. No build result
is claimed from this import.


## Chrome-owned UIKit glass component — 2027-01-01

An independent public-UIKit component is now available at `Sources/ChromeGlass/`:
`ChromeGlassView.h/.m` and its README. It uses `UIVisualEffectView` with system
material blur, switches to an opaque dynamic-color surface when Reduce Transparency
is enabled, and exposes a content view for host controls. It does not use Spotify
runtime classes or Logos hooks. This is a portable material surface, not a claim to
reproduce the iOS 26 `UIGlassEffect` API. It has not yet been compiled with an iOS SDK.

To integrate, add both `ChromeGlassView.m` and `ChromeGlassView.h` to the intended
Xcode app target, then build on macOS with Xcode. The repository still has no app target,
so no project-level build can be run from this repo yet.
