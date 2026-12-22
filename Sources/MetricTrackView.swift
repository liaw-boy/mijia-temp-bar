import AppKit

extension NSColor {
    static let metricTemperature = NSColor(red: 1.0, green: 0.48, blue: 0.12, alpha: 1.0)  // 暖橙
    static let metricHumidity = NSColor(red: 0.05, green: 0.68, blue: 1.0, alpha: 1.0)     // 湛藍
    static let metricBattery = NSColor(red: 0.10, green: 0.88, blue: 0.52, alpha: 1.0)     // 翠綠 (電量與電壓)
    static let metricWarning = NSColor(red: 1.0, green: 0.38, blue: 0.38, alpha: 1.0)      // 低電量
    /// 卡片與圖表底色的近似實色，圓點外圈用它與線條隔開
    static let metricSurface = NSColor(white: 0.16, alpha: 1.0)
}

/// 指標卡片的刻度軌：亮起的區段是範圍 (今日高低溫、舒適濕度、剩餘電量)，圓點是目前讀數
final class MetricTrackView: NSView {
    private var color = NSColor.white
    private var band: ClosedRange<Double>?
    private var marker: Double?

    /// 位置都以 0~1 表示，超出的部分貼齊兩端；band 為 nil 時只畫空軌
    func show(color: NSColor, band: ClosedRange<Double>?, marker: Double? = nil) {
        self.color = color
        self.band = band
        self.marker = marker
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        let height: CGFloat = 4, radius: CGFloat = 4, ring: CGFloat = 1.5
        let inset = radius + ring  // 圓點在兩端時不被裁掉
        let left = inset, width = bounds.width - inset * 2
        func x(_ ratio: Double) -> CGFloat { left + CGFloat(max(0, min(1, ratio))) * width }
        func bar(_ from: CGFloat, _ to: CGFloat) -> NSBezierPath {
            NSBezierPath(roundedRect: NSRect(x: from, y: bounds.midY - height / 2, width: to - from, height: height),
                         xRadius: height / 2, yRadius: height / 2)
        }
        NSColor(white: 1.0, alpha: 0.12).setFill()
        bar(left, left + width).fill()
        guard let band else { return }
        color.withAlphaComponent(marker == nil ? 1.0 : 0.45).setFill()
        bar(x(band.lowerBound), max(x(band.upperBound), x(band.lowerBound) + height)).fill()
        if let marker {
            func dot(_ r: CGFloat) -> NSBezierPath {
                NSBezierPath(ovalIn: NSRect(x: x(marker) - r, y: bounds.midY - r, width: r * 2, height: r * 2))
            }
            NSColor.metricSurface.setFill()
            dot(radius + ring).fill()
            color.setFill()
            dot(radius).fill()
        }
    }
}
