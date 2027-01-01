# Build and integration guide

## What this repository can build today

The repository now has two build entry points:

- `CMakeLists.txt` builds the portable C++17 `ChromeCore` library and its unit-test executable. It does not compile UIKit or Vitrine sources.
- `Package.swift` declares Swift Package Manager library targets for `ChromeCore`, `ChromeGlass`, and `ChromeStorage`. These are source libraries, not an installable Spotify app or tweak.

## CMake: portable core

```sh
cmake -S . -B build -DBUILD_TESTING=ON
cmake --build build --config Release
ctest --test-dir build --output-on-failure
```

Requires CMake 3.20+ and a C++17 compiler.

## Swift Package: Apple platform libraries

On macOS with Xcode and an iOS SDK installed:

```sh
swift package describe
swift build --target ChromeCore
swift build --target ChromeGlass
swift build --target ChromeStorage
swift test
```

`ChromeStorage` resolves only an App Group identifier explicitly supplied by the host app. The final signed app must possess the corresponding entitlement. The package does not create or grant entitlements.

## What is still required before an IPA can be built

This repository is not yet a complete Xcode application or Theos tweak project. The following work remains intentionally unclaimed:

1. A real host target (`.xcodeproj`/`.xcworkspace` or a correctly configured Theos project) and its source entry point.
2. A target-specific integration layer connecting Chrome-owned UI and core modules to verified host-app lifecycle and playback interfaces. No Spotify private selectors or hooks should be guessed from binary strings.
3. A Vitrine dependency-closure and adaptation pass. `vendor/vitrine-glass` is a GPL-3.0 migration snapshot; its Logos `.x` files and app-coupled hooks are not compiled by the current package targets.
4. App resources, asset catalogs, Info.plist settings, supported architectures, deployment target, linker/framework settings and packaging configuration for the chosen host target.
5. A real signing configuration supplied by the developer: team, bundle identifier, provisioning profile and any legitimately owned entitlements. No signing secrets or vendor credentials belong in this repository.
6. Device/simulator validation on the intended iOS versions, including Reduce Transparency, light/dark appearance, memory, lifecycle and crash testing.

## RipChroma provenance boundary

The inspected IPA provides compiled dylibs, not their original C/C++/Rust/Swift source projects. The ChromeCore modules are clean, app-independent implementations of selected safe behaviours; they are not decompilations or binary-identical replacements. The premium/ad-gate patching dylib is not part of this build.

## CI

`.github/workflows/ci.yml` runs the portable CMake build/tests and the Swift package core tests on macOS. A green CI run is required before describing those checks as passed. It does not produce or sign an IPA.
