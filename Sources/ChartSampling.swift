import Foundation

enum ChartSampling {
    /// 圖表右端是現在 (離線的時段留白)，不是最後一筆；times 由舊到新。回傳可見資料的索引範圍；
    /// 晚於現在的讀數 (時鐘曾經調快) 不算，否則會把目前的資料擠出範圍
    static func visible(_ times: [Date], range: TimeInterval?, now: Date) -> Range<Int> {
        let end = times.firstIndex { $0 > now } ?? times.count
        guard let range else { return 0..<end }
        let cutoff = now.addingTimeInterval(-range)
        return (times[..<end].firstIndex { $0 >= cutoff } ?? end)..<end
    }

    /// 相隔超過 maxGap 就斷開，避免用直線連過沒有資料的時段；times 由舊到新
    static func segments(_ times: [Date], maxGap: TimeInterval) -> [Range<Int>] {
        guard !times.isEmpty else { return [] }
        let cuts = times.indices.dropFirst().filter { times[$0].timeIntervalSince(times[$0 - 1]) > maxGap }
        return zip([0] + cuts, cuts + [times.count]).map { $0..<$1 }
    }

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

    /// 回傳 (最小值, 刻度間距)：固定 4 格，刻度都是好讀的數字且涵蓋 low~high；limit 是上限 (百分比用 100，下限為 0)
    static func niceAxis(low: Double, high: Double, minStep: Double, limit: Double? = nil) -> (min: Double, step: Double) {
        var exponent = floor(log10(minStep))
        while true {
            for base in [1.0, 2.0, 2.5, 5.0] {
                let step = base * pow(10, exponent)
                if step < minStep * 0.999 { continue }
                var start = floor(low / step + 1e-6) * step
                if let limit { start = max(0, min(start, limit - 4 * step)) }
                if start + 4 * step >= high - step * 1e-6 { return (start, step) }
            }
            exponent += 1
        }
    }
}
