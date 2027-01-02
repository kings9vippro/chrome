# Build a Chrome-mod IPA with GitHub Actions

## One-click build

1. Push the Chrome source changes to `main`.
2. Open the repository's **Actions** tab.
3. Choose **Build Chrome mod IPA** and press **Run workflow**.
4. Supply a direct HTTPS URL to a decrypted Spotify IPA that you are entitled to use.
5. Wait for the job to finish. Download `Chrome-Spotify-Mod-IPA` from the run's Artifacts section.

The workflow installs Xcode/SDK tooling and a pinned Theos checkout, builds the rootless package for `arm64` and `arm64e`, injects that package into the supplied IPA, reads the Spotify app's actual bundle ID, temporarily aligns the tweak's loader filter to it, injects the package, and verifies that both the Chrome dylib and loader plist are present in the output IPA.

## Local build

On macOS with Xcode, Theos, GNU make, `cyan`, and `ldid` installed:

```sh
export THEOS="$HOME/theos"
make build-ipa IPA="/path/to/decrypted-spotify.ipa"
```

Output defaults to `out/chrome-mod.ipa`; override with `OUT=/path/to/output.ipa`.

## Signing and installation

The pipeline does not store a developer certificate, provisioning profile, Apple account password, or private key in GitHub. The produced artifact must be installed using a signing method and entitlement profile appropriate to the user's own device and distribution method. Keep all signing material out of this repository and out of workflow inputs.

## Input safety

- Use a direct link to an IPA you are authorized to modify.
- The script checks that the archive contains exactly one Spotify app and a matching executable. It supports Spotify dumps with custom bundle IDs by setting the tweak filter to the detected ID for that build only; the tracked default filter is restored on exit.
- The IPA is downloaded as data and never executed on the runner.
- The workflow does not accept signing credentials.
- Do not upload IPA files, decrypted executables, account tokens, certificates, or provisioning profiles to Git.

## Current integration limits

- The workflow packages only Chrome's current Theos target and its declared source dependencies.
- Vitrine's two playlist source files are preserved under `vendor/vitrine-playlist/` with their GPL license. They are not compiled yet because their full Vitrine `SGCore` / `SGRKit` dependency closure is not part of Chrome.
- Pixie's NativeDownloads source is intentionally not imported: it contains Spotify entitlement and protected offline-cache handling that is outside this pipeline.
- RipChroma's seven dylibs are compiled binaries, not recoverable source projects. The existing C++ modules are clean-room implementations, not source-identical conversions.
- CI runs shell syntax checks and unit tests for bundle-ID detection, custom bundle IDs, non-Spotify rejection, and multi-app rejection. A successful GitHub Actions IPA run is still required before claiming that an IPA was produced. A build artifact is not proof of installation or runtime compatibility on Spotify 9.2.8.
