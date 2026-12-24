"""延長保存天數時，正在讀的那次歷史不能把「已讀到哪裡」寫回去。"""
import types
import unittest
from unittest import mock

try:
    from mijia_temp_bar import status_bar
    HAS_TRAY = True
except (ImportError, ValueError):  # CI 沒有 GTK / AppIndicator
    HAS_TRAY = False

DEVICE = "AA:BB:CC:00:00:01"


class DictStore:
    def __init__(self):
        self.data = {}

    def get(self, key, default=None):
        return self.data.get(key, default)

    def set(self, key, value):
        self.data[key] = value


@unittest.skipUnless(HAS_TRAY, "需要 GTK 與 AppIndicator")
class RetentionRaceTests(unittest.TestCase):
    def setUp(self):
        C = status_bar.StatusBarController
        self.store = DictStore()
        self.ctl = types.SimpleNamespace(
            _retention_generation=0, _gap_generation={},
            _backfill=status_bar.device_history.BackfillProgress(self.store),
            device_store=mock.Mock(get=lambda _id: object()),
            bluetooth_manager=mock.Mock(),
        )
        self.gap = lambda: C.history_gap_start(self.ctl, DEVICE, 300)
        self.extend = lambda: C.history_retention_extended(self.ctl)
        self.receive = lambda: C.did_receive_hourly_history(
            self.ctl, DEVICE, [], 0, mock.Mock(voltage=3.0, battery_percent=90), 1000.0)
        history = mock.Mock(points=[])
        for p in (mock.patch.object(status_bar, "settings", self.store),
                  mock.patch.object(status_bar.HistoryManager, "for_device", return_value=history)):
            p.start()
            self.addCleanup(p.stop)

    def covered(self):
        return self.store.get(status_bar.device_history.COVERED_KEY, {}).get(DEVICE)

    def test_normal_read_records_covered(self):
        self.gap()
        self.receive()
        self.assertEqual(self.covered(), 1000.0)

    def test_extension_during_read_drops_covered(self):
        self.gap()
        self.extend()
        self.receive()
        self.assertIsNone(self.covered())
        self.ctl.bluetooth_manager.reset_history_retry.assert_called_once()

    def test_next_read_after_extension_records_again(self):
        self.gap()
        self.extend()
        self.receive()
        self.gap()
        self.receive()
        self.assertEqual(self.covered(), 1000.0)


if __name__ == "__main__":
    unittest.main()
