import tempfile
import unittest
from pathlib import Path
from unittest import mock

from mijia_temp_bar.settings import Settings


class SettingsFileTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.path = Path(tmp.name) / "settings.json"

    def test_missing_file_starts_empty_and_saves(self):
        Settings(self.path).set("Key", 1)
        self.assertEqual(Settings(self.path).get("Key"), 1)

    def test_damaged_file_is_kept_aside(self):
        for damaged in (b'{"Devices": [', b"[1, 2]", b"\xff\xfe"):
            with self.subTest(damaged=damaged):
                self.path.write_bytes(damaged)
                with self.assertLogs("MijiaTempBar", "WARNING"):
                    settings = Settings(self.path)
                settings.set("Key", 1)
                self.assertEqual(Settings(self.path).get("Key"), 1)
                self.assertIn(damaged, [p.read_bytes() for p in self.path.parent.glob("settings.corrupt-*.json")])

    def test_unreadable_file_is_never_overwritten(self):
        self.path.write_text('{"Devices": ["kept"]}', encoding="utf-8")
        with mock.patch.object(Path, "read_text", side_effect=PermissionError), \
                self.assertLogs("MijiaTempBar", "WARNING"):
            settings = Settings(self.path)
        settings.set("Key", 1)
        self.assertEqual(settings.get("Key"), 1)  # 這次執行期間仍可使用
        self.assertEqual(self.path.read_text(encoding="utf-8"), '{"Devices": ["kept"]}')


if __name__ == "__main__":
    unittest.main()
