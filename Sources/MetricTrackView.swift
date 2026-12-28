import AppKit

/// 面板的強調色：鮮豔 (預設) 或柔和。顏色在繪製時才讀這個設定，改完重畫就會換色
enum PanelPalette {
    private static let key = "VividPanelColors"
    static var isVivid: Bool {
        get { UserDefaults.standard.object(forKey: key) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }
}

/// 跟著系統深淺切換；兩種配色的文字用色對底色的對比都在 4.5:1 以上 (Tests/UI 會計算)
extension NSColor {
    /// vivid 沒給就是兩種配色共用
    private static func adaptive(light: Int, dark: Int, vivid: (light: Int, dark: Int)? = nil) -> NSColor {
        NSColor(name: nil) {
            let pair = PanelPalette.isVivid ? vivid ?? (light, dark) : (light, dark)
            let hex = $0.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? pair.1 : pair.0
            return NSColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
    }
    static let metricTemperature = adaptive(light: 0xB04A14, dark: 0xE0915E, vivid: (0xC24100, 0xFF7A1F))  // 橙
    static let metricHumidity = adaptive(light: 0x2B6A9B, dark: 0x7DB0D8, vivid: (0x006FB8, 0x0DADFF))     // 藍
    static let metricBattery = adaptive(light: 0x3B7A45, dark: 0x86BC8E, vivid: (0x007A3D, 0x1AE085))      // 綠 (電量、電壓、連線正常)
    static let metricWarning = adaptive(light: 0xB3382E, dark: 0xEB9187, vivid: (0xD0021B, 0xFF6B6B))      // 低電量
    static let statusAttention = adaptive(light: 0x8A5500, dark: 0xDDAE68, vivid: (0x945600, 0xFFA633))    // 連不到、停機、輸入有誤
    static let textPrimary = adaptive(light: 0x222222, dark: 0xF0F0F0)
    static let textSecondary = adaptive(light: 0x5C5C5C, dark: 0xB4B4B4)
    static let pageFill = adaptive(light: 0xF2F1EE, dark: 0x262626)
    static let hairline = adaptive(light: 0xDAD8D3, dark: 0x484848)
    /// 卡片與圖表的底色，圓點外圈也用它與線條隔開
    static let metricSurface = adaptive(light: 0xFFFFFF, dark: 0x313131)
}

/// 卡片底：單色加細框。在 draw 裡上色，系統切換深淺時會自動重畫
class CardView: NSView {
    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 10, yRadius: 10)
        NSColor.metricSurface.setFill()
        path.fill()
        NSColor.hairline.setStroke()
        path.stroke()
    }
}

/// 整個面板的底色
final class PageView: NSView {
    override func draw(_ dirtyRect: NSRect) {
        NSColor.pageFill.setFill()
        bounds.fill()
    }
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
        NSColor.hairline.setFill()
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
