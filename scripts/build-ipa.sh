#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IPA="${1:-}"
OUTPUT="${2:-$ROOT/out/chrome-mod.ipa}"
THEOS="${THEOS:-$ROOT/.theos}"
export THEOS

if [[ -z "$IPA" || ! -f "$IPA" ]]; then
  echo "Usage: $0 /path/to/decrypted-spotify.ipa [output.ipa]" >&2
  exit 2
fi

for tool in gmake python3 cyan ldid; do
  command -v "$tool" >/dev/null 2>&1 || { echo "Missing required tool: $tool" >&2; exit 1; }
done

# Validate the supplied app and temporarily align the tweak's bundle filter with
# the IPA. Some legitimate Spotify dumps use a custom bundle identifier.
FILTER_PLIST="$ROOT/theos/ChromeSpotifyGlass.plist"
FILTER_BACKUP="$(mktemp)"
cp "$FILTER_PLIST" "$FILTER_BACKUP"
restore_filter() {
  cp "$FILTER_BACKUP" "$FILTER_PLIST"
  rm -f "$FILTER_BACKUP"
}
trap restore_filter EXIT

BUNDLE_ID="$(python3 - "$IPA" "$FILTER_PLIST" <<'PY'
import plistlib
import sys
import zipfile

ipa_path, filter_path = sys.argv[1:3]
try:
    with zipfile.ZipFile(ipa_path) as archive:
        apps = sorted({
            name.split("/")[1]
            for name in archive.namelist()
            if name.startswith("Payload/") and name.count("/") >= 2
            and name.split("/")[1].endswith(".app")
        })
        if len(apps) != 1:
            raise SystemExit(f"Expected exactly one Payload/*.app, found {len(apps)}")
        app = apps[0]
        info_path = f"Payload/{app}/Info.plist"
        info = plistlib.loads(archive.read(info_path))
        bundle = info.get("CFBundleIdentifier")
        executable = info.get("CFBundleExecutable")
        if not isinstance(bundle, str) or not bundle.strip():
            raise SystemExit("Spotify bundle identifier is missing")
        if not executable or f"Payload/{app}/{executable}" not in archive.namelist():
            raise SystemExit("Spotify executable is missing from the IPA")
        names = " ".join(str(info.get(key, "")) for key in
                         ("CFBundleDisplayName", "CFBundleName", "CFBundleExecutable"))
        if "spotify" not in names.lower() and not bundle.lower().startswith("com.spotify."):
            raise SystemExit(
                f"The supplied app does not identify as Spotify (bundle {bundle!r}, name {names!r})"
            )
        with open(filter_path, "rb") as stream:
            filter_plist = plistlib.load(stream)
        filter_plist.setdefault("Filter", {})["Bundles"] = [bundle]
        with open(filter_path, "wb") as stream:
            plistlib.dump(filter_plist, stream, sort_keys=True)
        print(bundle)
except (OSError, zipfile.BadZipFile, KeyError, plistlib.InvalidFileException) as error:
    raise SystemExit(f"Invalid IPA: {error}")
PY
)"

mkdir -p "$(dirname "$OUTPUT")"
echo "==> Spotify bundle: $BUNDLE_ID"
echo "==> Building Chrome rootless tweak for arm64/arm64e"
env -u MAKELEVEL gmake -C "$ROOT/theos" clean package

DEB="$(find "$ROOT/theos/packages" -maxdepth 1 -type f -name '*.deb' -print | sort | tail -n 1)"
if [[ -z "$DEB" || ! -s "$DEB" ]]; then
  echo "Theos did not produce a .deb package" >&2
  exit 1
fi

echo "==> Injecting Chrome package into the supplied Spotify IPA"
cyan -i "$IPA" -o "$OUTPUT" -f "$DEB" -w -s -u --overwrite
[[ -s "$OUTPUT" ]] || { echo "IPA injection produced no output" >&2; exit 1; }

# Do not report success for a ZIP that merely exists: require the injected
# Chrome dylib and its loader filter to be present in the resulting IPA.
python3 - "$OUTPUT" <<'PY'
import sys
import zipfile

path = sys.argv[1]
try:
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        dylibs = [name for name in names if name.endswith("/ChromeSpotifyGlass.dylib")]
        filters = [name for name in names if name.endswith("/ChromeSpotifyGlass.plist")]
        if not dylibs:
            raise SystemExit("ChromeSpotifyGlass.dylib is missing from the output IPA")
        if not filters:
            raise SystemExit("ChromeSpotifyGlass.plist is missing from the output IPA")
except (OSError, zipfile.BadZipFile) as error:
    raise SystemExit(f"Output IPA is invalid: {error}")
print(f"Verified injected dylib: {dylibs[0]}")
print(f"Verified loader filter: {filters[0]}")
PY

shasum -a 256 "$OUTPUT"
echo "==> Built and structurally verified: $OUTPUT"
