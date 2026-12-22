import unittest

from mijia_temp_bar.chart_sampling import nice_axis, thin


class ThinTests(unittest.TestCase):
    def test_sparse_points_unchanged(self):
        coords = [(58.0 + i * 2, float(i % 7)) for i in range(300)]
        self.assertEqual(thin(coords), coords)
        self.assertEqual(thin([]), [])
        self.assertEqual(thin([(1.0, 2.0)]), [(1.0, 2.0)])

    def test_column_keeps_first_low_high_last(self):
        coords = [(10 + i / 10, y) for i, y in enumerate([5.0, 1.0, 7.0, 9.0, 6.0])]
        self.assertEqual([y for _, y in thin(coords)], [5.0, 1.0, 9.0, 6.0])

    def test_dense_points_keep_spikes_ends_and_order(self):
        coords = [(58.0 + i / 100, 50.0 + (i % 3) * 0.1) for i in range(10_000)]
        coords[5_050] = (coords[5_050][0], 99.0)  # 同一欄中間的單點尖峰與低谷
        coords[5_060] = (coords[5_060][0], 1.0)
        result = thin(coords)
        self.assertIn(coords[5_050], result)
        self.assertIn(coords[5_060], result)
        self.assertEqual((result[0], result[-1]), (coords[0], coords[-1]))
        self.assertEqual(result, sorted(result, key=lambda p: p[0]))
        self.assertLessEqual(len(result), 4 * 101)


class NiceAxisTests(unittest.TestCase):
    CASES = [  # low, high, min_step, limit, 最小值, 間距
        (21.0, 27.0, 0.5, None, 20.0, 2.0),
        (24.0, 24.0, 0.5, None, 24.0, 0.5),
        (-3.2, 1.1, 0.5, None, -4.0, 2.0),
        (46.0, 80.0, 5.0, 100.0, 40.0, 10.0),
        (0.0, 100.0, 5.0, 100.0, 0.0, 25.0),
        (98.0, 100.0, 5.0, 100.0, 80.0, 5.0),
        (2.89, 2.91, 0.005, None, 2.89, 0.005),
    ]

    def test_clean_ticks_cover_the_data(self):
        for low, high, min_step, limit, start, step in self.CASES:
            with self.subTest(low=low, high=high):
                got_start, got_step = nice_axis(low, high, min_step, limit)
                self.assertAlmostEqual(got_start, start)
                self.assertAlmostEqual(got_step, step)
                self.assertLessEqual(got_start, low + 1e-6)
                self.assertGreaterEqual(got_start + 4 * got_step, high - 1e-6)


if __name__ == "__main__":
    unittest.main()
