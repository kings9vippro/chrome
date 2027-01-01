# Vitrine Glass import status

## Upstream source
- Repository: https://github.com/kings9vippro/vitrine
- Revision: `18b0f82b35febab571b759fdc3b224884b145772`
- License: GPL-3.0 (see the repository-root `LICENSE` in this project).

## Imported source
The snapshot includes Vitrine's redesigned Glass implementation and selected supporting
Core sources under `Sources/Core` and `Sources/Redesigned/Kit`. The original upstream
relative source paths are retained beneath this directory.

## Important integration boundary
This is a source import, not a completed Chrome port. Vitrine's Glass code is coupled to
its Spotify-specific view tree, preference system, Logos hooks, and other modules. The
Chrome repository still has no Xcode project, workspace, Theos Makefile, app target, or
build pipeline. The imported files are therefore not currently part of a build target.

Before a binary can be built, the remaining dependency closure and call sites must be
ported or adapted, then a real iOS toolchain must compile and test the result. Do not
copy Vitrine's Spotify-specific hooks into Chrome without verifying the target app's
class and selector compatibility.

## Compatibility
Vitrine's redesigned implementation uses `UIGlassEffect` on iOS 26+ and falls back to
its legacy/blur paths on earlier systems. Some legacy paths use private Core Animation
APIs and must remain guarded and fail-soft. Do not claim support for a device or iOS
version until it has been built and tested there.

## Provenance and redistribution
These files are copied from the upstream revision above. Preserve GPL-3.0 terms and
this attribution when modifying or redistributing them. The import contains no
RipChroma binary, signing certificate, provisioning profile, private key, or credential.


## Dependency closure pass — 2027-01-01
The first import omitted two direct dependencies referenced by the selected Kit sources:
- `Sources/Redesigned/Kit/SGRChips.h/.m`
- `Sources/Redesigned/Kit/SGRPass.h/.m`

They have now been imported from the same pinned Vitrine revision. This closes those
four missing local include references in the selected Glass/Repaint subset. It does
**not** establish a complete standalone build: the code still depends on the wider
Vitrine Core/runtime, app-specific view classes and Logos hook context. In particular,
`SGRRepaint.x` contains app-specific paint hooks and must not be compiled into a Chrome
target unchanged. A target-specific adapter and an actual iOS SDK build remain required.

A follow-up symbol/include audit also found the token implementation's accent API:
- `Sources/Redesigned/Kit/SGRAccent.h/.x`

Both files are now present. The `.x` file is Logos source and still requires the
Vitrine/Theos Logos toolchain plus target-specific runtime validation; this import is
not evidence that its hooks are safe to apply to another app. The selected source set
remains a migration input, not a self-contained Chrome tweak.

## Core logger closure — 2027-01-01
The Core import originally contained `SGLog.h` without its implementation. The matching
`Sources/Core/SGLog.m` from the pinned Vitrine revision is now included. The Core
logger's direct imports are Foundation/OS logging only. This closes that known missing
implementation file; it does not resolve the broader runtime services declared by
`SGRuntime.h` or provide a Chrome-specific Logos entry point.

## Hook boundary
Do not import Vitrine's `SGRGlassDesign.x`, `SGRGlassLook.x` or
`SGRGlassMotion.x` into Chrome unchanged. They depend on Vitrine redesign flags,
settings and Spotify runtime classes. They are intentionally excluded until those
behaviours are replaced with Chrome-owned adapters. A source-level presence check is
not a compile or runtime test.
