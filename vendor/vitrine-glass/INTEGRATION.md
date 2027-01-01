# Vitrine Glass import status

## Upstream source
- Repository: https://github.com/kings9vippro/vitrine
- Revision: `18b0f82b35febab571b759fdc3b224884b145772`
- License: GPL-3.0 (see the repository-root `LICENSE` in this project).

## Imported source
This directory preserves selected Vitrine Core and Redesigned/Kit source files at the pinned revision. The source snapshot is retained for porting and dependency analysis.

## Current Chrome build integration
Chrome now has a rootless Theos tweak target in `theos/Makefile`, plus Chrome-owned Glass components under `Sources/ChromeGlass/`. The selected Vitrine snapshot in this directory is **not** part of `ChromeSpotifyGlass_FILES`; it is not currently compiled into the tweak. The active tab-bar, snow capsule, vector glyph and playlist-row presentation are Chrome-owned adapters, not a complete Vitrine runtime integration.

The imported Vitrine sources remain coupled to Vitrine's Spotify-specific view tree, preference system, runtime services, Logos hooks and other modules. Before any of them can be added to the target, their complete dependency closure must be imported and audited, and Spotify-specific call sites must be replaced with Chrome-owned adapters. Do not copy Vitrine hooks into Chrome unchanged.

## Dependency closure notes
- Selected Redesigned/Kit sources have direct supporting files such as `SGRChips`, `SGRPass` and `SGRAccent` in this snapshot.
- `SGRRepaint.x` and `SGRAccent.x` are Logos sources; their presence does not make them safe or build-ready for Chrome.
- Core declarations such as `SGRuntime.h` refer to runtime services and app-specific facilities not supplied by this selected subset.
- The full playlist source files remain under `vendor/vitrine-playlist/`; they depend on `SGCore`, `SGRKit`, `SGRRepaint`, Pages and Spotify-specific classes. Chrome currently compiles a separate, narrower playlist visual adapter.

This is a source import, not a completed port. A successful Theos build and device-level runtime tests are still required. The active Chrome core CMake/Swift checks passed in GitHub Actions run 53139912015, and the active Theos rootless arm64/arm64e package build passed in run 53139912127. These results validate the active Chrome target only, not this excluded Vitrine snapshot.

## Compatibility
Vitrine's redesigned implementation uses `UIGlassEffect` on iOS 26+ and legacy/blur paths on earlier systems. Some legacy paths use private Core Animation APIs and must remain guarded and fail-soft. Do not claim support for a device or iOS version until it has been built and tested there.

## Hook boundary
Do not import Vitrine's `SGRGlassDesign.x`, `SGRGlassLook.x` or `SGRGlassMotion.x` into Chrome unchanged. They depend on Vitrine redesign flags, settings and Spotify runtime classes. They are intentionally excluded until those behaviours are replaced with Chrome-owned adapters.

## Provenance and redistribution
These files are copied from the upstream revision above. Preserve GPL-3.0 terms and attribution when modifying or redistributing derivatives. The import contains no RipChroma binary, signing certificate, provisioning profile, private key or credential.
