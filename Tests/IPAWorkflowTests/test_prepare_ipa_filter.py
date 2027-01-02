import plistlib
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
HELPER = ROOT / "scripts" / "prepare-ipa-filter.py"


class PrepareIPAFiltersTests(unittest.TestCase):
    def make_ipa(self, root: Path, *, bundle: str, display_name: str,
                 executable: str = "Spotify") -> Path:
        ipa = root / "input.ipa"
        info = {
            "CFBundleIdentifier": bundle,
            "CFBundleDisplayName": display_name,
            "CFBundleExecutable": executable,
        }
        with zipfile.ZipFile(ipa, "w", compression=zipfile.ZIP_DEFLATED) as archive:
            archive.writestr("Payload/Spotify.app/Info.plist", plistlib.dumps(info))
            archive.writestr(f"Payload/Spotify.app/{executable}", b"fake executable")
        return ipa

    def make_filter(self, root: Path) -> Path:
        path = root / "ChromeSpotifyGlass.plist"
        path.write_bytes(plistlib.dumps({
            "Filter": {"Bundles": ["com.spotify.client"]}
        }))
        return path

    def test_custom_spotify_bundle_id_updates_filter(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            ipa = self.make_ipa(
                root, bundle="com.john.george1", display_name="Spotify"
            )
            filter_path = self.make_filter(root)
            result = subprocess.run(
                [sys.executable, str(HELPER), str(ipa), str(filter_path)],
                check=True, capture_output=True, text=True,
            )
            self.assertEqual(result.stdout.strip(), "com.john.george1")
            updated = plistlib.loads(filter_path.read_bytes())
            self.assertEqual(updated["Filter"]["Bundles"], ["com.john.george1"])

    def test_rejects_non_spotify_app(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            ipa = self.make_ipa(
                root, bundle="com.example.other", display_name="Other App", executable="OtherApp"
            )
            filter_path = self.make_filter(root)
            result = subprocess.run(
                [sys.executable, str(HELPER), str(ipa), str(filter_path)],
                capture_output=True, text=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("does not identify as Spotify", result.stderr)

    def test_rejects_multiple_apps(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            ipa = self.make_ipa(root, bundle="com.spotify.client", display_name="Spotify")
            with zipfile.ZipFile(ipa, "a") as archive:
                archive.writestr(
                    "Payload/Another.app/Info.plist",
                    plistlib.dumps({"CFBundleIdentifier": "com.example.other"}),
                )
            filter_path = self.make_filter(root)
            result = subprocess.run(
                [sys.executable, str(HELPER), str(ipa), str(filter_path)],
                capture_output=True, text=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("exactly one Payload/*.app", result.stderr)


if __name__ == "__main__":
    unittest.main()
