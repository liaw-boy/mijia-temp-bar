import os
import stat
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from mijia_temp_bar.settings import Settings, private_dir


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


class PrivateDirTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.path = Path(tmp.name) / "app-1000"

    def assertPrivate(self, path):
        info = path.lstat()
        self.assertTrue(stat.S_ISDIR(info.st_mode))
        self.assertEqual((stat.S_IMODE(info.st_mode), info.st_uid), (0o700, os.getuid()))

    def test_creates_and_reuses_own_folder(self):
        self.assertEqual(private_dir(self.path), self.path)
        self.assertPrivate(self.path)
        self.assertEqual(private_dir(self.path), self.path)

    def test_never_uses_a_prepared_folder(self):
        elsewhere = self.path.parent / "elsewhere"
        elsewhere.mkdir(mode=0o700)
        cases = {
            "symlink": lambda: self.path.symlink_to(elsewhere),
            "open folder": lambda: (self.path.mkdir(), self.path.chmod(0o777)),
            "file": lambda: self.path.write_text("x"),
        }
        for name, prepare in cases.items():
            with self.subTest(name):
                prepare()
                used = private_dir(self.path)
                self.assertNotEqual(used, self.path)
                self.assertPrivate(used)
                self.path.rmdir() if self.path.is_dir() and not self.path.is_symlink() else self.path.unlink()

    def test_folder_owned_by_someone_else(self):
        self.path.mkdir(mode=0o700)
        with mock.patch("mijia_temp_bar.settings.os.getuid", return_value=os.getuid() + 1):
            self.assertNotEqual(private_dir(self.path), self.path)


if __name__ == "__main__":
    unittest.main()
