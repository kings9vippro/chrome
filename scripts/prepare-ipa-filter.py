#!/usr/bin/env python3
"""Validate a Spotify IPA and align the Theos tweak filter to its bundle ID."""

from __future__ import annotations

import plistlib
import sys
import zipfile
from pathlib import Path


def prepare(ipa_path: Path, filter_path: Path) -> str:
    try:
        with zipfile.ZipFile(ipa_path) as archive:
            bad_member = archive.testzip()
            if bad_member:
                raise ValueError(f"Corrupt ZIP member: {bad_member}")

            apps = sorted({
                name.split("/")[1]
                for name in archive.namelist()
                if name.startswith("Payload/")
                and name.count("/") >= 2
                and name.split("/")[1].endswith(".app")
            })
            if len(apps) != 1:
                raise ValueError(f"Expected exactly one Payload/*.app, found {len(apps)}")

            app = apps[0]
            info_path = f"Payload/{app}/Info.plist"
            info = plistlib.loads(archive.read(info_path))
            bundle = info.get("CFBundleIdentifier")
            executable = info.get("CFBundleExecutable")
            if not isinstance(bundle, str) or not bundle.strip():
                raise ValueError("Spotify bundle identifier is missing")
            if not isinstance(executable, str) or not executable:
                raise ValueError("Spotify executable name is missing")
            if f"Payload/{app}/{executable}" not in archive.namelist():
                raise ValueError("Spotify executable is missing from the IPA")

            identity = " ".join(
                str(info.get(key, ""))
                for key in ("CFBundleDisplayName", "CFBundleName", "CFBundleExecutable")
            )
            if "spotify" not in identity.lower() and not bundle.lower().startswith("com.spotify."):
                raise ValueError(
                    f"The supplied app does not identify as Spotify "
                    f"(bundle {bundle!r}, name {identity!r})"
                )

        with filter_path.open("rb") as stream:
            filter_plist = plistlib.load(stream)
        filter_plist.setdefault("Filter", {})["Bundles"] = [bundle]
        with filter_path.open("wb") as stream:
            plistlib.dump(filter_plist, stream, sort_keys=True)
        return bundle
    except (OSError, zipfile.BadZipFile, KeyError, plistlib.InvalidFileException) as error:
        raise ValueError(f"Invalid IPA: {error}") from error


def main() -> int:
    if len(sys.argv) != 3:
        print(f"Usage: {Path(sys.argv[0]).name} input.ipa tweak-filter.plist", file=sys.stderr)
        return 2
    try:
        print(prepare(Path(sys.argv[1]), Path(sys.argv[2])))
    except ValueError as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
