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
