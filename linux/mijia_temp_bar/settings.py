"""偏好設定與 XDG 路徑 (對應 macOS 版的 UserDefaults)。"""

import json
import logging
import os
import tempfile
import threading
import time
from pathlib import Path

APP_ID = "io.github.liaw_boy.MijiaTempBar"
APP_DIR_NAME = "mijia-temp-bar"

_logger = logging.getLogger("MijiaTempBar")  # logger.py 引用本模組，這裡不能反過來引用


def xdg_dir(env: str, fallback: str) -> Path:
    value = os.environ.get(env)
    return Path(value) if value else Path.home() / fallback


CONFIG_DIR = xdg_dir("XDG_CONFIG_HOME", ".config") / APP_DIR_NAME
DATA_DIR = xdg_dir("XDG_DATA_HOME", ".local/share") / APP_DIR_NAME
STATE_DIR = xdg_dir("XDG_STATE_HOME", ".local/state") / APP_DIR_NAME
def _runtime_dir() -> Path:
    base = os.environ.get("XDG_RUNTIME_DIR")
    if base:
        return Path(base) / APP_DIR_NAME
    # 沒有 XDG_RUNTIME_DIR 時退回暫存目錄，加上 uid 並在使用處以 0700 建立，避免共用 /tmp 被他人讀寫
    return Path(tempfile.gettempdir()) / f"{APP_DIR_NAME}-{os.getuid()}"


RUNTIME_DIR = _runtime_dir()
try:
    RUNTIME_DIR.mkdir(mode=0o700, parents=True, exist_ok=True)
    os.chmod(RUNTIME_DIR, 0o700)
except OSError:
    pass


def atomic_write_text(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=f".{path.name}.")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(text)
        os.replace(tmp, path)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise


class Settings:
    """以 JSON 檔保存的簡易鍵值設定，可跨執行緒讀寫。"""

    def __init__(self, path: Path = CONFIG_DIR / "settings.json"):
        self._path = path
        self._lock = threading.Lock()
        self._data: dict = {}
        self._read_only = False  # 讀不到或無法另存原檔時不寫入，避免蓋掉使用者的裝置清單
        try:
            loaded = json.loads(path.read_text(encoding="utf-8"))
            if not isinstance(loaded, dict):
                raise ValueError("not a JSON object")
            self._data = loaded
        except FileNotFoundError:
            pass
        except OSError as e:
            self._read_only = True
            _logger.warning("無法讀取設定檔，本次不寫入: %s", e)
        except ValueError:
            self._set_aside_corrupted()

    def _set_aside_corrupted(self) -> None:
        backup = self._path.with_name(f"{self._path.stem}.corrupt-{time.time_ns()}.json")
        try:
            os.rename(self._path, backup)
            _logger.warning("設定檔損毀，已另存為 %s", backup.name)
        except OSError as e:
            self._read_only = True
            _logger.warning("設定檔損毀且無法另存，本次不寫入: %s", e)

    def get(self, key: str, default=None):
        with self._lock:
            return self._data.get(key, default)

    def set(self, key: str, value) -> None:
        with self._lock:
            self._data[key] = value
            if self._read_only:
                return
            text = json.dumps(self._data, ensure_ascii=False, indent=2)
            # 寫檔也放在鎖內，避免兩個執行緒的寫入順序對調而蓋掉較新的設定
            try:
                atomic_write_text(self._path, text)
            except OSError as e:
                _logger.warning("無法寫入設定檔: %s", e)


settings = Settings()
