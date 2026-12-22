"""折線圖座標精簡 (純邏輯，不依賴 GTK)。"""

import math
from typing import List, Sequence, Tuple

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
