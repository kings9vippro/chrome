# CHROME repository structure audit

Updated: 2027-01-01

## Scope inspected

Inspected the complete recursive Git tree of `kings9vippro/chrome` at `main`. GitHub reported 16 entries and `truncated=false`.

Tracked files:
- `LICENSE`
- `README.md`
- `docs/AI-HUB-IMPLEMENTATION.md`
- `docs/AI-MODE.md`
- `docs/BUILD-AND-TEST.md`
- `docs/COMPATIBILITY-9.2.8.md`
- `docs/FEATURE-MERGE-MATRIX.md`
- `docs/INTEGRATION-STATUS.md`
- `docs/OVERLAY-REPAIR.md`
- `docs/PERFORMANCE-HUD.md`
- `docs/SOURCE-AUDIT.md`
- `patches/0001-chrome-developer-credit.patch`
- `upstream/README.md`

The remaining three entries are the `docs`, `patches` and `upstream` directories.

## Buildability findings

No `.xcodeproj`, `.xcworkspace`, `Package.swift`, `project.yml`, Theos `Makefile`, Objective-C/Swift source tree, asset catalog, app target or GitHub Actions workflow was found in CHROME.

Therefore:
- Xcode cannot open/build CHROME as an application from this repository as it currently exists.
- There is no CHROME UI here to render, screenshot or inspect in the iOS Simulator.
- The patch targets files in the separate Vitrine upstream repository; it is not a self-contained CHROME implementation.
- A real build requires the pinned Vitrine source, the correct local Spotify input and a supported macOS/Xcode/Theos environment.

## Upstream implementation status

Vitrine `main` is pinned at `18b0f82b35febab571b759fdc3b224884b145772`.

The combined source change is in [Vitrine PR #13](https://github.com/kings9vippro/vitrine/pull/13), currently draft and unmerged. Earlier PRs #10, #11 and #12 were closed as superseded; no change has been merged to Vitrine `main`.

## Recommended release gates

1. Materialize the exact upstream source revision and verify license/submodule provenance.
2. Apply one narrowly scoped change at a time.
3. Run `make check` and the upstream Theos build on macOS.
4. Inspect the produced package and all architectures/dependencies.
5. Test the actual target Spotify version on real devices and supported iOS versions.
6. Only then merge the reviewed PR to upstream `main` and update CHROME's pinned source revision.

Do not copy the upstream repository wholesale into CHROME or claim Xcode compatibility until a reproducible project/build target exists.
