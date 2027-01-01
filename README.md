# CHROME

**A unified Spotify iOS customization build workspace**  
**Developer: Phạm Anh Khôi** · @hawkpull

CHROME is a source integration workspace. The intended output is one user-built Spotify IPA, not a second app and not a repackaging of third-party binaries.

## Verified inputs

- Base IPA link supplied: [Gofile file page](https://gofile.io/d/Cidqzd7v). The page identifies the file as `Spotify_9.2.8_1798501107.ipa` (182 MB), not a RipChroma IPA.
- IPA metadata previously inspected in this project: Spotify 9.2.8, build `920802985`, bundle ID `com.john.george1`, ARM64.
- Vitrine source: [kings9vippro/vitrine](https://github.com/kings9vippro/vitrine), reviewed at commit `18b0f82b35febab571b759fdc3b224884b145772`.
- Vitrine license: GPL-3.0. Preserve the license and required notices for derived source.

## Feature integration decisions

| Feature | Existing owner | CHROME decision |
|---|---|---|
| Spotify playback, queue, library, playlist and account | Spotify host app | Keep the original implementation; do not duplicate it. |
| Liquid Glass / redesigned UI and legacy UI | Vitrine | Keep Vitrine's implementation and OS availability guards. |
| Pixie offline downloads, download manager, device management and diagnostics | Vitrine optional Pixie build | Reuse the existing integration; do not write a second downloader. |
| Downloaded-track export | Pixie | Keep only where supported by the selected build and source license. |
| Player download menu / Download Center | Vitrine + Pixie | Keep one entry point per native UI surface; avoid duplicate menu rows. |
| Fake Dynamic Island / fake notch | Explicitly rejected by user | Do not implement. |
| Status bar, safe area, Mini Player and bottom navigation | Spotify + Vitrine view hierarchy | Fix at owning views; no global high-level overlay. |
| Developer attribution | CHROME | Show "Phạm Anh Khôi" compactly in About/Settings. |

## Compatibility gate

The current Vitrine README lists Spotify 9.2.10 and 9.1.90 as supported; 9.2.0, 9.2.2, 9.2.4 and 9.2.6 are marked likely to work. Spotify 9.2.8 is not listed. Pixie's binary patching requires a matching target profile or successful target discovery. A successful compile alone is not proof of runtime compatibility.

## Branding and notices

The final app's visible product branding can be changed to CHROME and the requested developer credit. Do not remove GPL-3.0 notices, copyright notices, or required attribution from source distributions. Do not imply endorsement by Spotify, Vitrine contributors, or Chroma.

## Build policy

- Use the user's own decrypted IPA as a local/CI build input; do not commit the IPA, decrypted Spotify assets, credentials, signing certificates, or provisioning profiles.
- Build on a supported macOS/Xcode/iOS SDK environment using Vitrine's documented pipeline.
- Produce an unsigned IPA for signing with the user's own certificate.
- Record target profile selection, build logs, checksums, source commit, and test results.
- Never claim device validation until a real install and runtime test has passed.

## Current status

This repository is currently a documentation and patch workspace, not a buildable Xcode or Theos project. The full Vitrine source is maintained separately at the pinned upstream revision in [upstream/README.md](upstream/README.md). The AI & Listening implementation is still in draft upstream PRs #10 and #11, and the developer-credit change is in draft PR #12; none is merged into Vitrine `main`. No CHROME IPA has been built or device-tested. See [the repository structure audit](docs/REPO-STRUCTURE-AUDIT.md), [source audit](docs/SOURCE-AUDIT.md), [feature matrix](docs/FEATURE-MERGE-MATRIX.md), [compatibility gate](docs/COMPATIBILITY-9.2.8.md), [performance HUD removal](docs/PERFORMANCE-HUD.md), [AI mode plan](docs/AI-MODE.md), [integration status](docs/INTEGRATION-STATUS.md), and [build/test plan](docs/BUILD-AND-TEST.md).
