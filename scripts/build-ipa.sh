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
python3 - "$IPA" <<'PY'
import plistlib, sys, zipfile
path = sys.argv[1]
try:
    with zipfile.ZipFile(path) as archive:
        apps = sorted({name.split("/")[1] for name in archive.namelist()
                       if name.startswith("Payload/") and name.count("/") >= 2 and name.split("/")[1].endswith(".app")})
        if len(apps) != 1:
            raise SystemExit(f"Expected exactly one Payload/*.app, found {len(apps)}")
        info = plistlib.loads(archive.read(f"Payload/{apps[0]}/Info.plist"))
        bundle = info.get("CFBundleIdentifier")
        if bundle != "com.spotify.client":
            raise SystemExit(f"Expected Spotify bundle com.spotify.client, got {bundle!r}")
        executable = info.get("CFBundleExecutable")
        if not executable or f"Payload/{apps[0]}/{executable}" not in archive.namelist():
            raise SystemExit("Spotify executable is missing from the IPA")
except (OSError, zipfile.BadZipFile, KeyError, plistlib.InvalidFileException) as error:
    raise SystemExit(f"Invalid IPA: {error}")
PY
mkdir -p "$(dirname "$OUTPUT")"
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
shasum -a 256 "$OUTPUT"
echo "==> Built: $OUTPUT"
