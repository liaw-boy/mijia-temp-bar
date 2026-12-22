import Foundation

enum ChartSampling {
    /// 畫折線前的精簡：每 1pt 寬只留第一、最低、最高與最後一點 (尖峰不會消失)。coords 的 x 必須由小到大
    static func thin(_ coords: [CGPoint]) -> [CGPoint] {
        var result: [CGPoint] = []
        var start = 0
        while start < coords.count {
            let column = coords[start].x.rounded(.down)
            var end = start, low = start, high = start
            while end + 1 < coords.count, coords[end + 1].x.rounded(.down) == column {
                end += 1
                if coords[end].y < coords[low].y { low = end }
                if coords[end].y > coords[high].y { high = end }
            }
            result += Set([start, low, high, end]).sorted().map { coords[$0] }
            start = end + 1
        }
        return result
    }
}
