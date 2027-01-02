#!/usr/bin/env python3
"""Static repository checks for Chrome build manifests and tweak integration."""
from pathlib import Path
import plistlib
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

def read(relative):
    path = ROOT / relative
    if not path.is_file():
        errors.append(f"Required file is missing: {relative}")
        return ""
    return path.read_text(encoding="utf-8")

makefile = read("theos/Makefile")
archs = re.search(r"^ARCHS\s*=\s*(.+)$", makefile, re.MULTILINE)
if not archs or not {"arm64", "arm64e"}.issubset(set(archs.group(1).split())):
    errors.append("Theos ARCHS must include arm64 and arm64e.")
if "THEOS_PACKAGE_SCHEME = rootless" not in makefile:
    errors.append("Theos rootless package scheme is missing.")

files_line = re.search(r"^ChromeSpotifyGlass_FILES\s*=\s*(.+)$", makefile, re.MULTILINE)
theos_sources = files_line.group(1).split() if files_line else []
if not files_line:
    errors.append("ChromeSpotifyGlass_FILES is missing.")
else:
    for item in theos_sources:
        if not (ROOT / "theos" / item).resolve().is_file():
            errors.append(f"Missing Theos source listed in Makefile: {item}")

cmake = read("CMakeLists.txt")
cmake_sources = re.findall(r"^\s+(Sources/[^\s)]+\.(?:cpp|c))\s*$", cmake, re.MULTILINE)
if not cmake_sources:
    errors.append("CMakeLists.txt declares no ChromeCore source files.")
for item in cmake_sources:
    if not (ROOT / item).is_file():
        errors.append(f"Missing CMake source: {item}")

package = read("Package.swift")
if '"Audio/ChromeAudioSessionMonitor.mm"' not in package:
    errors.append("Portable Swift package must exclude the iOS Objective-C++ audio session monitor.")
if "ChromeAudioSessionMonitor.mm" in package and '"Audio/ChromeAudioSessionMonitor.mm"' not in package:
    errors.append("iOS audio session monitor must not be compiled into the portable Swift package.")

for required in (
    "Sources/ChromeCore/Audio/ChromeTransitionEnvelope.cpp",
    "Sources/ChromeCore/Audio/ChromeCrossfeedProcessor.cpp",
    "Sources/ChromeCore/AutoMix/ChromeAutoMixPlanner.cpp",
):
    if required not in cmake_sources:
        errors.append(f"Required audio source is not registered with CMake: {required}")
    theos_path = required.replace("Sources/", "../Sources/")
    if theos_path not in theos_sources:
        errors.append(f"Required audio source is not registered with Theos: {required}")

tweak = read("theos/Tweak.xm")
identity = ROOT / "theos" / "ChromeBuildIdentity.h"
if not identity.is_file():
    errors.append("ChromeBuildIdentity.h is missing.")
elif '#import "ChromeBuildIdentity.h"' not in tweak:
    errors.append("Tweak.xm does not import ChromeBuildIdentity.h.")
if "ChromeTabSwipeCoordinator" not in tweak:
    errors.append("Content swipe coordinator is missing.")
elif "[controller.view addGestureRecognizer:left]" not in tweak or "[controller.view addGestureRecognizer:right]" not in tweak:
    errors.append("Horizontal tab swipes are not attached to the content view.")

# Keep the injected bundle filter and Debian package identity in sync.
filter_path = ROOT / "theos" / "ChromeSpotifyGlass.plist"
if filter_path.is_file():
    try:
        with filter_path.open("rb") as stream:
            tweak_filter = plistlib.load(stream)
        bundles = tweak_filter.get("Filter", {}).get("Bundles", [])
        if bundles != ["com.spotify.client"]:
            errors.append(f"Tweak bundle filter must target only com.spotify.client; found {bundles!r}.")
    except (OSError, plistlib.InvalidFileException, AttributeError) as error:
        errors.append(f"Invalid ChromeSpotifyGlass.plist: {error}")
else:
    errors.append("ChromeSpotifyGlass.plist is missing.")

control = read("theos/control")
control_fields = {}
for line in control.splitlines():
    if ": " in line:
        key, value = line.split(": ", 1)
        control_fields[key] = value
if control_fields.get("Package") != "com.kings9vippro.chromespotifyglass":
    errors.append("Theos Debian package identifier is missing or incorrect.")
if control_fields.get("Architecture") != "iphoneos-arm64":
    errors.append("Theos Debian package architecture must be iphoneos-arm64.")
if "mobilesubstrate" not in control_fields.get("Depends", ""):
    errors.append("Theos Debian package must declare its MobileSubstrate dependency.")

styler = read("theos/ChromeTabBarStyler.m")
if "Chrome.Winter.SelectionSlide" not in styler:
    errors.append("Selected winter capsule animation is missing.")
if "Chrome.Winter.CapsuleSlide" in styler:
    errors.append("Obsolete duplicate capsule animation remains.")
if "UIAccessibilityReduceTransparencyStatusDidChangeNotification" not in styler:
    errors.append("Live Reduce Transparency change observation is missing.")
if "tabBar.standardAppearance = appearance" not in styler or "tabBar.scrollEdgeAppearance = appearance" not in styler:
    errors.append("Reduce Transparency fallback is not applied to both tab bar appearances.")

playlist_adapter = read("theos/ChromePlaylistAddSongs.x")
if "ChromeObserveGlassAccessibility" not in playlist_adapter:
    errors.append("Playlist glass controls do not observe Reduce Transparency changes.")
if "UIAccessibilityReduceTransparencyStatusDidChangeNotification" not in playlist_adapter:
    errors.append("Playlist glass controls do not register the Reduce Transparency notification.")

glass_view = read("Sources/ChromeGlass/ChromeGlassView.m")
if "CAGradientLayer" not in glass_view or "specularLayer" not in glass_view:
    errors.append("Adaptive glass specular reflection layer is missing.")
if "UIAccessibilityIsReduceTransparencyEnabled()" not in glass_view or "self.specularLayer.colors" not in glass_view:
    errors.append("Glass reflection does not provide an accessibility-aware fallback.")

audio_monitor = read("Sources/ChromeCore/Audio/ChromeAudioSessionMonitor.mm")
audio_monitor_header = read("Sources/ChromeCore/Audio/ChromeAudioSessionMonitor.hpp")
theos_makefile = read("theos/Makefile")
tweak_entry = read("theos/Tweak.xm")
if "AVAudioSessionRouteChangeNotification" not in audio_monitor:
    errors.append("Passive AVAudioSession route monitoring is missing.")
if "AVAudioSessionMediaServicesWereResetNotification" not in audio_monitor:
    errors.append("Audio media-services reset monitoring is missing.")
if "OutputLatencySample" not in audio_monitor or "outputLatency" not in audio_monitor:
    errors.append("Audio output-latency sampling is missing.")
if "ChromeAudioSessionMonitor.mm" not in theos_makefile or "AVFAudio" not in theos_makefile:
    errors.append("Theos target does not compile/link the audio session monitor.")
if "startAudioSessionMonitoring" not in tweak_entry or "startAudioSessionMonitoring" not in audio_monitor_header:
    errors.append("Spotify runtime does not start passive audio session monitoring.")

tests = read("Tests/ChromeCoreTests/ChromeCoreTests.cpp")
for symbol in ("TransitionEnvelope::gains", "AutoMixPlanner::makePlan", "CrossfeedProcessor", "AudioDiagnostics"):
    if symbol not in tests:
        errors.append(f"Core regression tests do not cover: {symbol}")

if errors:
    for error in errors:
        print(f"ERROR: {error}", file=sys.stderr)
    sys.exit(1)

print("Chrome static repository checks passed.")
print("Verified Theos/CMake source registration, portable package exclusions, rootless arm64/arm64e settings, package/filter identity, navigation, capsule and core audio regression coverage.")
