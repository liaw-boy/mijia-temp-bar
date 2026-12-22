"""折線圖座標精簡與刻度 (純邏輯，不依賴 GTK)。"""

import math
from typing import List, Optional, Sequence, Tuple

Point = Tuple[float, float]


def thin(coords: Sequence[Point]) -> List[Point]:
    """畫折線前的精簡：每 1px 寬只留第一、最低、最高與最後一點 (尖峰不會消失)。coords 的 x 必須由小到大。"""
    result: List[Point] = []
    start = 0
    while start < len(coords):
        column = math.floor(coords[start][0])
        end = low = high = start
        while end + 1 < len(coords) and math.floor(coords[end + 1][0]) == column:
            end += 1
            if coords[end][1] < coords[low][1]:
                low = end
            if coords[end][1] > coords[high][1]:
                high = end
        result.extend(coords[i] for i in sorted({start, low, high, end}))
        start = end + 1
    return result


def nice_axis(low: float, high: float, min_step: float, limit: Optional[float] = None) -> Tuple[float, float]:
    """回傳 (最小值, 刻度間距)：固定 4 格，刻度都是好讀的數字且涵蓋 low~high；limit 是上限 (百分比用 100，下限為 0)。"""
    exponent = math.floor(math.log10(min_step))
    while True:
        for base in (1.0, 2.0, 2.5, 5.0):
            step = base * 10.0 ** exponent
            if step < min_step * 0.999:
                continue
            start = math.floor(low / step + 1e-6) * step
            if limit is not None:
                start = max(0.0, min(start, limit - 4 * step))
            if start + 4 * step >= high - step * 1e-6:
                return start, step
        exponent += 1
