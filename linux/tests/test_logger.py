import logging
import stat
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from mijia_temp_bar import logger


class MaskTests(unittest.TestCase):
    def test_every_way_an_address_is_written(self):
        for text, masked in {
            "連線 [A4:C1:38:00:12:AB]": "連線 […12AB]",
            "/org/bluez/hci0/dev_A4_C1_38_00_12_AB failed": "/org/bluez/hci0/dev_…12AB failed",
            "無法寫入歷史檔 A4C1380012AB.json": "無法寫入歷史檔 …12AB.json",
        }.items():
            self.assertEqual(logger.mask_addresses(text), masked)

    def test_other_numbers_stay(self):
        for text in ("從 07/12 10:15 起", "電壓=2.876V", "settings.corrupt-1700000000000000000.json", "數值不合理: 92093200b8"):
            self.assertEqual(logger.mask_addresses(text), text)


class LogFileTests(unittest.TestCase):
    def test_private_files_without_addresses(self):
        with tempfile.TemporaryDirectory() as tmp:
            state = Path(tmp) / "state"
            state.mkdir(mode=0o755)
            path = state / "app.log"
            path.write_text("old\n")
            path.chmod(0o644)
            log = logging.Logger("test")
            with mock.patch.multiple(logger, _logger=log, STATE_DIR=state, LOG_PATH=path), \
                    mock.patch.object(logger.sys, "stderr"):
                logger.setup_logging()
                logger.mijia_log("連線 [A4:C1:38:00:12:AB]")
                log.warning("失敗 %s: %s", "x", OSError("dev_A4_C1_38_00_12_AB"))
                log.handlers[1].doRollover()
                logger.mijia_log("next")
                for handler in log.handlers:
                    handler.close()
            files = sorted(state.iterdir())
            self.assertEqual([f.name for f in files], ["app.log", "app.log.1"])
            self.assertEqual({stat.S_IMODE(f.stat().st_mode) for f in files}, {0o600})
            self.assertEqual(stat.S_IMODE(state.stat().st_mode), 0o700)
            text = files[1].read_text(encoding="utf-8")
            self.assertEqual((text.count("12AB"), text.count("C1")), (2, 0))


if __name__ == "__main__":
    unittest.main()
