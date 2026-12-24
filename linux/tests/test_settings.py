import os
import stat
import subprocess
import sys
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


class RuntimeDirTests(unittest.TestCase):
    """在另一個行程載入，確認載入時就決定好的資料夾。"""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name) / "home"
        self.temp = Path(tmp.name) / "tmp"
        self.temp.mkdir()

    def load(self, **extra):
        env = {k: v for k, v in os.environ.items() if not k.startswith("XDG_")}
        env.update(HOME=str(self.home), TMPDIR=str(self.temp), **extra)
        out = subprocess.run(
            [sys.executable, "-c", "from mijia_temp_bar.status_file import STATUS_JSON_PATH as p; print(p)"],
            env=env, cwd=Path(__file__).parents[1], capture_output=True, text=True, timeout=60)
        self.assertEqual(out.returncode, 0, out.stderr)
        return Path(out.stdout.strip()).parent

    def assertPrivate(self, path):
        self.assertEqual(stat.S_IMODE(path.lstat().st_mode), 0o700)

    def test_without_runtime_dir_uses_own_state_folder(self):
        expected = self.home / ".local/state/mijia-temp-bar/runtime"
        for _ in range(2):  # 每次啟動都是同一個位置
            self.assertEqual(self.load(), expected)
            self.assertPrivate(expected)
        self.assertEqual(list(self.temp.iterdir()), [])

    def test_folder_that_cannot_be_created_does_not_stop_loading(self):
        self.home.write_text("not a folder")
        self.assertEqual(self.load(), self.home / ".local/state/mijia-temp-bar/runtime")

    def test_runtime_dir_is_used_when_set(self):
        used = self.load(XDG_RUNTIME_DIR=str(self.temp))
        self.assertEqual(used, self.temp / "mijia-temp-bar")
        self.assertPrivate(used)


if __name__ == "__main__":
    unittest.main()
