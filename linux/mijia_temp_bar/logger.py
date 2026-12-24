"""輕量本機除錯日誌 (~/.local/state/mijia-temp-bar/mijia_temp_bar.log)。"""

import logging
import os
import re
import sys
from logging.handlers import RotatingFileHandler

from .settings import STATE_DIR

LOG_PATH = STATE_DIR / "mijia_temp_bar.log"

_logger = logging.getLogger("MijiaTempBar")
# 藍牙位址，含 BlueZ 路徑 (底線) 與歷史檔名 (沒有分隔) 的寫法
_MAC = re.compile(r"(?<![0-9A-Fa-f])(?:[0-9A-Fa-f]{2}[:_-]?){4}([0-9A-Fa-f]{2})[:_-]?([0-9A-Fa-f]{2})(?![0-9A-Fa-f])")


def mask_addresses(text: str) -> str:
    """藍牙位址只留最後 4 碼：日誌常被貼到問題回報裡。"""
    return _MAC.sub(r"…\1\2", text)


def _mask_record(record: logging.LogRecord) -> bool:
    record.msg, record.args = mask_addresses(record.getMessage()), ()
    return True


class _PrivateFileHandler(RotatingFileHandler):
    def _open(self):
        stream = super()._open()
        os.fchmod(stream.fileno(), 0o600)
        return stream


def setup_logging() -> None:
    if _logger.handlers:
        return
    _logger.setLevel(logging.INFO)
    _logger.addFilter(_mask_record)

    stream = logging.StreamHandler(sys.stderr)
    stream.setFormatter(logging.Formatter("[MijiaTempBar] %(message)s"))
    _logger.addHandler(stream)

    try:
        STATE_DIR.mkdir(mode=0o700, parents=True, exist_ok=True)
        os.chmod(STATE_DIR, 0o700)
        file_handler = _PrivateFileHandler(LOG_PATH, maxBytes=1_000_000, backupCount=2, encoding="utf-8")
        file_handler.setFormatter(logging.Formatter("[%(asctime)s] %(message)s", "%Y-%m-%dT%H:%M:%S%z"))
        _logger.addHandler(file_handler)
    except OSError as e:
        _logger.warning("無法建立日誌檔 %s: %s", LOG_PATH, e)


def mijia_log(message: str) -> None:
    _logger.info(message)
