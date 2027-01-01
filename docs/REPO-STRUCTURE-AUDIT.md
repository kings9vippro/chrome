# Chrome repository structure audit

Updated: 2027-01-01
Audited ref: main
Audited commit: f3f695edc17a42b55a9c6e1952e17045bb536847e1dacb9baf3a67dc35efe42c

## Inventory

The recursive Git tree was fetched from GitHub with `truncated=false`: 224 tree entries, including 180 tracked files. The tree includes:
- root build and package manifests;
- 5 ChromeCore C/C++ implementation files and their headers;
- ChromeGlass UIKit component sources and headers;
- Theos tweak, Logos hooks, package metadata and build manifest;
- CMake/Swift/C++ tests and static validation scripts;
- GitHub Actions workflows for core checks, Theos package build and manual IPA injection;
- documentation, patch/provenance files and vendored dependencies.

Third-party and imported source snapshots are present under `vendor/`. Their presence in Git does not mean they are compiled into the active tweak. In particular, the Vitrine Playlist, Pixie and Glass snapshots are explicitly excluded from the current Theos source list because their dependency closures and Spotify-version compatibility are not established. Signalsmith Stretch is vendored but has no verified runtime adapter.

## Active build graph

- `CMakeLists.txt` builds ChromeCore and its C++ regression executable.
- `Package.swift` builds ChromeCore, ChromeGlass and ChromeStorage package targets and the C++ test executable.
- `theos/Makefile` builds the rootless Spotify tweak for arm64 and arm64e.
- `scripts/build-ipa.sh` injects the resulting Debian tweak package into a supplied decrypted Spotify IPA.
- `scripts/validate-repo.py` checks source registration, selected integration invariants and regression-test presence.

## Latest verified build evidence

For commit `b62b948e5e9dcb5a1b0a04f3df144c3a8a4f396bb015ab63a23ac7519526c080`:
- GitHub Actions run 53139912015: CMake/core and Swift package checks passed.
- GitHub Actions run 53139912127: Theos rootless tweak build passed and produced the package artifact.

For the latest documentation-only commit `f3f695edc17a42b55a9c6e1952e17045bb536847e1dacb9baf3a67dc35efe42c`, build-checks run 53139920321 passed. The Theos source tree was unchanged from the successful Theos build above.

## Boundaries

This repository is a Theos tweak plus reusable source packages, not a conventional Xcode application project. No `.xcodeproj` or `.xcworkspace` is present. The IPA workflow has not been run with a user-provided IPA URL. No signing, installation, Spotify 9.2.8 runtime validation or real-device test is claimed.

The tree inventory is complete for the audited commit. It is not a claim that every line of every vendored upstream file has been semantically reviewed. Vendor snapshots require separate license, provenance, dependency-closure and compatibility review before activation.
