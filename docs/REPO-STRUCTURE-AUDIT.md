# CHROME repository structure audit

Updated: 2027-01-01

## Scope inspected

Inspected the complete recursive Git tree of `kings9vippro/chrome` at the `main` branch. GitHub reported 16 tree entries and `truncated=false`.

The tracked entries are:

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

There are 16 tree entries including the `docs`, `patches` and `upstream` directories. No application source files are present in this repository tree.

## Buildability findings

No `.xcodeproj`, `.xcworkspace`, `Package.swift`, `project.yml`, Theos `Makefile`, Objective-C/Swift source tree, asset catalog, app target, or GitHub Actions workflow was found in CHROME.

Therefore:

- Xcode cannot open/build CHROME as an application from this repository as it currently exists.
- There is no CHROME UI in this repository to render, screenshot or inspect in the iOS Simulator.
- The existing patch targets a file in the separate Vitrine upstream repository; it is not a self-contained CHROME implementation.
- A real build requires materializing the pinned Vitrine source, applying reviewed changes there, providing the correct local Spotify input, and using a supported macOS/Xcode/Theos environment.

## Upstream implementation status

Vitrine `main` is pinned at `18b0f82b35febab571b759fdc3b224884b145772`.

The AI & Listening work is in draft PRs:

- [Vitrine PR #10](https://github.com/kings9vippro/vitrine/pull/10): initial unified AI & Listening navigation.
- [Vitrine PR #11](https://github.com/kings9vippro/vitrine/pull/11): Lyrics summary, duplicate API keys navigation and 13-language localization.
- [Vitrine PR #12](https://github.com/kings9vippro/vitrine/pull/12): developer credit in About and 13-language localization.

These changes are not merged into Vitrine `main`. No Theos build, full static check suite, CI success or device test is claimed.

## Recommended release gates

1. Materialize the exact upstream source revision and verify its license/submodule provenance.
2. Apply one narrowly scoped change at a time.
3. Run `make check` and the upstream CI/Theos build on macOS.
4. Inspect the produced package and all architectures/dependencies.
5. Test the actual target Spotify version on real devices and supported iOS versions.
6. Only then merge the corresponding PR to upstream `main` and update CHROME's pinned source revision.

Do not copy the upstream repository wholesale into CHROME or claim Xcode compatibility until a reproducible project/build target exists.
