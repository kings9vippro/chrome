# Build a Chrome-mod IPA with GitHub Actions

## One-click build

1. Push the Chrome source changes to `main`.
2. Open the repository's **Actions** tab.
3. Choose **Build Chrome mod IPA** and press **Run workflow**.
4. Supply a direct HTTPS URL to a decrypted Spotify IPA that you are entitled to use.
5. Wait for the job to finish. Download `Chrome-Spotify-Mod-IPA` from the run's Artifacts section.

The workflow installs Xcode/SDK tooling and a pinned Theos checkout, builds the rootless package for `arm64` and `arm64e`, injects that package into the supplied IPA, validates the input bundle ID, and uploads the resulting IPA as a short-lived Actions artifact.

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
- The script checks that the archive contains exactly one Spotify app with bundle ID `com.spotify.client`.
- The IPA is downloaded as data and never executed on the runner.
- The workflow does not accept signing credentials.
- Do not upload IPA files, decrypted executables, account tokens, certificates, or provisioning profiles to Git.

## Current integration limits

- The workflow packages only Chrome's current Theos target and its declared source dependencies.
- Vitrine's two playlist source files are preserved under `vendor/vitrine-playlist/` with their GPL license. They are not compiled yet because their full Vitrine `SGCore` / `SGRKit` dependency closure is not part of Chrome.
- Pixie's NativeDownloads source is intentionally not imported: it contains Spotify entitlement and protected offline-cache handling that is outside this pipeline.
- RipChroma's seven dylibs are compiled binaries, not recoverable source projects. The existing C++ modules are clean-room implementations, not source-identical conversions.
- A successful GitHub Actions run is required before claiming that an IPA was produced. A build artifact is not proof of installation or runtime compatibility on Spotify 9.2.8.
