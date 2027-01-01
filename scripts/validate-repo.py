#!/usr/bin/env python3
"""Static repository checks for the Chrome Theos tweak."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
MAKEFILE = ROOT / "theos" / "Makefile"
errors = []
text = MAKEFILE.read_text(encoding="utf-8")

archs = re.search(r"^ARCHS\s*=\s*(.+)$", text, re.MULTILINE)
if not archs or not {"arm64", "arm64e"}.issubset(set(archs.group(1).split())):
    errors.append("Theos ARCHS must include arm64 and arm64e.")

if "THEOS_PACKAGE_SCHEME = rootless" not in text:
    errors.append("Theos rootless package scheme is missing.")

files_line = re.search(r"^ChromeSpotifyGlass_FILES\s*=\s*(.+)$", text, re.MULTILINE)
if not files_line:
    errors.append("ChromeSpotifyGlass_FILES is missing.")
else:
    for item in files_line.group(1).split():
        path = (ROOT / "theos" / item).resolve()
        if not path.is_file():
            errors.append(f"Missing Theos source listed in Makefile: {item}")

tweak = (ROOT / "theos" / "Tweak.xm").read_text(encoding="utf-8")
identity = ROOT / "theos" / "ChromeBuildIdentity.h"
if not identity.is_file():
    errors.append("ChromeBuildIdentity.h is missing.")
elif '#import "ChromeBuildIdentity.h"' not in tweak:
    errors.append("Tweak.xm does not import ChromeBuildIdentity.h.")

if "ChromeTabSwipeCoordinator" not in tweak:
    errors.append("Content swipe coordinator is missing.")
elif "[controller.view addGestureRecognizer:left]" not in tweak or "[controller.view addGestureRecognizer:right]" not in tweak:
    errors.append("Horizontal tab swipes are not attached to the content view.")

styler = (ROOT / "theos" / "ChromeTabBarStyler.m").read_text(encoding="utf-8")
if "Chrome.Winter.SelectionSlide" not in styler:
    errors.append("Selected winter capsule animation is missing.")
if "Chrome.Winter.CapsuleSlide" in styler:
    errors.append("Obsolete duplicate capsule animation remains.")

if errors:
    for error in errors:
        print(f"ERROR: {error}", file=sys.stderr)
    sys.exit(1)

print("Chrome static repository checks passed.")
print("Verified Theos source paths, arm64/arm64e, rootless, developer identity, content swipes and single capsule animator.")
