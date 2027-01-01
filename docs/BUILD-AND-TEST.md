# Chrome build and validation

## Build entry points

- `make package`: builds the rootless Theos tweak for arm64/arm64e.
- `make build-ipa IPA=/path/to/decrypted-spotify.ipa`: builds the tweak and injects it into a supplied Spotify IPA on macOS.
- GitHub Actions: open **Actions → Build Chrome mod IPA → Run workflow**, supply a direct HTTPS URL to your own decrypted Spotify IPA, and download the `Chrome-Spotify-Mod-IPA` artifact when the run succeeds.
- `make check`: runs the portable CMake core build and tests.

The build uses Theos, Xcode/iPhoneOS SDK, GNU make, cyan and ldid. The workflow installs a pinned Theos checkout and the build tools automatically.

## Input and output

The IPA must contain one `Payload/*.app` with bundle ID `com.spotify.client`. The script validates the archive and bundle identifier before injecting the rootless Chrome package. Local IPA files and build outputs are ignored by Git.

The workflow does not keep signing certificates, provisioning profiles, private keys or Apple account credentials. The resulting IPA must be installed with a signing method and entitlement profile appropriate to the user's device and distribution method.

## Vitrine source

- Upstream repository: https://github.com/kings9vippro/vitrine
- Reviewed revision: `18b0f82b35febab571b759fdc3b224884b145772`
- The exact Vitrine playlist add-row and add-search source files are preserved under `vendor/vitrine-playlist/` with the GPL-3.0 license.
- Those files are not compiled yet: they depend on Vitrine's complete `SGCore` / `SGRKit` implementation and runtime hooks. Chrome currently builds its own limited visual adapter.
- Vitrine Pixie NativeDownloads is not imported because its offline-cache and entitlement modifications are outside this safe integration.

## RipChroma source audit

The supplied RipChroma IPA contains seven compiled dylibs and no original source project. Existing Chrome C++ modules are clean-room implementations of selected safe behaviours, not source-identical conversions. See `docs/RIPCHROMA-1.4.0-V2-AUDIT.md`.

## Validation status

The core CMake build/tests and Swift package checks passed in run 53139912015. The Theos rootless arm64/arm64e package build passed in run 53139912127. The manual GitHub Actions IPA workflow has not yet been run with a supplied IPA URL. No successful IPA build, signing, install, or Spotify 9.2.8 runtime test is claimed. A successful IPA workflow run and device validation remain release gates.
