import AppKit

enum ChartDataType: Int {
    case overview = 0
    case temperature = 1
    case humidity = 2
    case voltage = 3
}

final class ChartView: NSView {
    var dataType: ChartDataType = .overview {
        didSet {
            needsDisplay = true
        }
    }

    /// 只顯示最近 N 秒的資料；nil 表示全部
    var timeRange: TimeInterval? {
        didSet { applyRange() }
    }

    /// 兩筆相隔超過這麼久就不連線
    var maxGap = DeviceHistory.hourlyGapThreshold

    private var allPoints: [HistoryPoint] = []
    private var points: [HistoryPoint] = []
    private var endTime = Date()  // 圖表右端，繪製與滑鼠共用
    private var trackingArea: NSTrackingArea?
    private var hoveredPoint: HistoryPoint?
    private var hoveredPointCoord: CGPoint?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = 12
        layer?.masksToBounds = true
        layer?.backgroundColor = NSColor(white: 1.0, alpha: 0.05).cgColor  // 與指標卡片同一種底
        layer?.borderColor = NSColor(white: 1.0, alpha: 0.08).cgColor
        layer?.borderWidth = 1.0
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updatePoints(_ newPoints: [HistoryPoint]) {
        allPoints = newPoints
        applyRange()
    }

    private func applyRange() {
        endTime = Date()
        points = Array(allPoints[ChartSampling.visible(allPoints.map(\.timestamp), range: timeRange, now: endTime)])
        hoveredPoint = nil
        hoveredPointCoord = nil
        needsDisplay = true
    }

    /// 繪圖區 (滑鼠與繪製共用)：總覽上方留圖例、右側留百分比刻度
    private var graphRect: NSRect {
        let isOverview = (dataType == .overview)
        return NSRect(x: 58, y: 34, width: bounds.width - (isOverview ? 112 : 78), height: bounds.height - 34 - (isOverview ? 38 : 20))
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let existing = trackingArea {
            removeTrackingArea(existing)
        }
        trackingArea = NSTrackingArea(
            rect: bounds,
            options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(trackingArea!)
    }

    override func mouseMoved(with event: NSEvent) {
        let location = convert(event.locationInWindow, from: nil)
        guard let startTime = points.first?.timestamp else { return }

        let graphRect = self.graphRect
        if graphRect.contains(location) {
            let totalSpan = max(60.0, endTime.timeIntervalSince(startTime))
            let hoverSec = Double((location.x - graphRect.minX) / graphRect.width) * totalSpan
            let targetTime = startTime.addingTimeInterval(hoverSec)

            // 尋找時間最接近的點
            var nearest = points[0]
            var minDiff = abs(points[0].timestamp.timeIntervalSince(targetTime))
            for p in points {
                let diff = abs(p.timestamp.timeIntervalSince(targetTime))
                if diff < minDiff {
                    minDiff = diff
                    nearest = p
                }
            }

            guard nearest != hoveredPoint else { return }  // 還在同一點上就不重畫
            let ptX = graphRect.minX + CGFloat(nearest.timestamp.timeIntervalSince(startTime) / totalSpan) * graphRect.width
            hoveredPoint = nearest
            hoveredPointCoord = CGPoint(x: ptX, y: location.y)
            needsDisplay = true
            return
        }

        if hoveredPoint != nil {
            hoveredPoint = nil
            hoveredPointCoord = nil
            needsDisplay = true
        }
    }

    override func mouseExited(with event: NSEvent) {
        hoveredPoint = nil
        hoveredPointCoord = nil
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }

        let b = bounds
        let isOverview = (dataType == .overview)
        let graphRect = self.graphRect

        if points.isEmpty {
            let emptyMsg = (allPoints.isEmpty ? "尚無採樣數據，設備連線後將自動繪製..." : "這段時間沒有讀數，可改選較長的時間範圍") as NSString
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 13, weight: .medium),
                .foregroundColor: NSColor(white: 0.5, alpha: 1.0)
            ]
            let size = emptyMsg.size(withAttributes: attrs)
            emptyMsg.draw(at: NSPoint(x: (b.width - size.width) / 2, y: (b.height - size.height) / 2), withAttributes: attrs)
            return
        }

        guard let startTime = points.first?.timestamp else { return }
        let totalSpan = max(60.0, endTime.timeIntervalSince(startTime))

        // 繪製 X 軸整點時間刻度
        drawXAxisLabels(in: ctx, graphRect: graphRect, startTime: startTime, endTime: endTime, totalSpan: totalSpan)

        if isOverview {
            drawOverviewMode(in: ctx, graphRect: graphRect, startTime: startTime, totalSpan: totalSpan)
        } else {
            drawSingleMode(in: ctx, graphRect: graphRect, startTime: startTime, totalSpan: totalSpan)
        }
    }

    // MARK: - 繪製 X 軸時間刻度 (基於真實時間分佈)
    private func drawXAxisLabels(in ctx: CGContext, graphRect: NSRect, startTime: Date, endTime: Date, totalSpan: TimeInterval) {
        let labelAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular),
            .foregroundColor: NSColor(white: 0.65, alpha: 1.0)
        ]
        let df = DateFormatter()

        // 依圖表寬度挑選刻度間距，避免長時間跨度時標籤擠成一團
        let maxLabels = max(2.0, Double(graphRect.width) / 80.0)
        let candidates: [TimeInterval] = [600, 1800, 3600, 7200, 14400, 21600, 43200, 86400, 172800, 604800]
        let stepInterval = candidates.first { totalSpan / $0 <= maxLabels } ?? 604800
        df.dateFormat = stepInterval >= 86400 ? "M/d" : "HH:mm"

        let cal = Calendar.current
        var current = startTime
        // 對齊到最近的整點 (跨日刻度則對齊到當日零點)
        let alignComponents: Set<Calendar.Component> = stepInterval >= 86400 ? [.year, .month, .day] : [.year, .month, .day, .hour]
        if let baseDate = cal.date(from: cal.dateComponents(alignComponents, from: startTime)) {
            current = baseDate
            while current < startTime {
                current = current.addingTimeInterval(stepInterval)
            }
        }

        // 始末兩端時間標記；跨日但刻度仍是時分時，兩端補上日期
        let edge = DateFormatter()
        edge.dateFormat = totalSpan > 86400 && stepInterval < 86400 ? "M/d HH:mm" : df.dateFormat
        let startStr = edge.string(from: startTime) as NSString
        startStr.draw(at: NSPoint(x: graphRect.minX, y: 12), withAttributes: labelAttrs)
        let endStr = edge.string(from: endTime) as NSString
        let endLeft = graphRect.maxX - endStr.size(withAttributes: labelAttrs).width
        endStr.draw(at: NSPoint(x: endLeft, y: 12), withAttributes: labelAttrs)
        let startRight = graphRect.minX + startStr.size(withAttributes: labelAttrs).width

        while current <= endTime {
            let x = graphRect.minX + CGFloat(current.timeIntervalSince(startTime) / totalSpan) * graphRect.width
            let str = df.string(from: current) as NSString
            let half = str.size(withAttributes: labelAttrs).width / 2
            if x - half > startRight + 12 && x + half < endLeft - 12 {  // 避免與兩端重疊
                str.draw(at: NSPoint(x: x - half, y: 12), withAttributes: labelAttrs)
            }
            current = current.addingTimeInterval(stepInterval)
        }
    }

    // MARK: - 綜合總覽模式 (雙 Y 軸：左側溫度 °C，右側百分比 % 包含濕度與電池電量)
    private func drawOverviewMode(in ctx: CGContext, graphRect: NSRect, startTime: Date, totalSpan: TimeInterval) {
        let temps = points.map { $0.temperature }
        let hums = points.map { $0.humidity }

        let bats = points.map { Double($0.batteryPercent) }
        let tAxis = ChartSampling.niceAxis(low: temps.min() ?? 20.0, high: temps.max() ?? 30.0, minStep: 0.5)
        let pctAxis = ChartSampling.niceAxis(low: (hums + bats).min() ?? 40.0, high: (hums + bats).max() ?? 100.0, minStep: 5, limit: 100)
        let (minT, tempRange) = (tAxis.min, tAxis.step * 4)
        let (minPct, pctRange) = (pctAxis.min, pctAxis.step * 4)
        let tempColor = NSColor.metricTemperature, humColor = NSColor.metricHumidity, batColor = NSColor.metricBattery

        // 1. 水平參考線與雙 Y 軸刻度
        for i in 0...4 {
            let y = graphRect.minY + CGFloat(i) / 4 * graphRect.height
            drawGridLine(y: y, graphRect: graphRect, in: ctx)
            drawAxisLabel(String(format: "%.1f°", minT + Double(i) * tAxis.step), rightAt: graphRect.minX - 12, y: y)
            drawAxisLabel(String(format: "%.0f%%", minPct + Double(i) * pctAxis.step), leftAt: graphRect.maxX + 12, y: y)
        }

        // 2. 基於真實時間計算座標點 (確保 X 嚴格單調遞增，永不折返交叉)
        var coordsT: [CGPoint] = []
        var coordsH: [CGPoint] = []
        var coordsB: [CGPoint] = []

        for p in points {
            let xRatio = CGFloat(p.timestamp.timeIntervalSince(startTime) / totalSpan)
            let x = graphRect.minX + max(0.0, min(1.0, xRatio)) * graphRect.width

            let yT = graphRect.minY + CGFloat((p.temperature - minT) / tempRange) * graphRect.height
            let yH = graphRect.minY + CGFloat((p.humidity - minPct) / pctRange) * graphRect.height
            let yB = graphRect.minY + CGFloat((Double(p.batteryPercent) - minPct) / pctRange) * graphRect.height

            coordsT.append(CGPoint(x: x, y: yT))
            coordsH.append(CGPoint(x: x, y: yH))
            coordsB.append(CGPoint(x: x, y: yB))
        }
        let segments = ChartSampling.segments(points.map(\.timestamp), maxGap: maxGap)

        // 3. 主折線 (三條線疊在一起，不鋪底色才看得清楚) 與線尾的最後一筆讀數
        for (coords, color) in [(coordsB, batColor), (coordsH, humColor), (coordsT, tempColor)] {
            for s in segments { drawConnectedLine(coords: ChartSampling.thin(Array(coords[s])), color: color, in: ctx) }
            if let last = coords.last { drawDot(at: last, color: color, in: ctx) }
        }

        // 4. 圖例：色點加中性文字
        let legendAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12, weight: .medium),
            .foregroundColor: NSColor(white: 0.85, alpha: 1.0)
        ]
        var legendX = graphRect.minX
        for (title, color) in [("溫度 (°C)", tempColor), ("濕度 (%)", humColor), ("電量 (%)", batColor)] {
            let size = title.size(withAttributes: legendAttrs)
            let y = bounds.height - 12 - size.height
            ctx.setFillColor(color.cgColor)
            ctx.fillEllipse(in: CGRect(x: legendX, y: y + size.height / 2 - 4, width: 8, height: 8))
            title.draw(at: NSPoint(x: legendX + 14, y: y), withAttributes: legendAttrs)
            legendX += 14 + size.width + 18
        }

        // 5. 懸停提示
        if let hPoint = hoveredPoint, hoveredPointCoord != nil {
            let xRatio = CGFloat(hPoint.timestamp.timeIntervalSince(startTime) / totalSpan)
            let x = graphRect.minX + max(0.0, min(1.0, xRatio)) * graphRect.width
            let yT = graphRect.minY + CGFloat((hPoint.temperature - minT) / tempRange) * graphRect.height
            let yH = graphRect.minY + CGFloat((hPoint.humidity - minPct) / pctRange) * graphRect.height
            let yB = graphRect.minY + CGFloat((Double(hPoint.batteryPercent) - minPct) / pctRange) * graphRect.height

            drawCrosshair(x: x, graphRect: graphRect, in: ctx)
            drawDot(at: CGPoint(x: x, y: yB), color: batColor, in: ctx)
            drawDot(at: CGPoint(x: x, y: yH), color: humColor, in: ctx)
            drawDot(at: CGPoint(x: x, y: yT), color: tempColor, in: ctx)

            let df = DateFormatter()
            df.dateFormat = "M/d HH:mm"  // 範圍可能跨好幾天，一律帶日期
            let text = "\(df.string(from: hPoint.timestamp))    │    溫度 \(String(format: "%.1f°C", hPoint.temperature))     濕度 \(String(format: "%.0f%%", hPoint.humidity))     電量 \(hPoint.batteryPercent)%"
            let topY = max(yT, max(yH, yB))
            drawHUDTooltip(text: text, at: CGPoint(x: x, y: topY + 14), graphRect: graphRect, in: ctx)
        }
    }

    // MARK: - 單一指標模式 (溫度 / 濕度 / 電壓)
    private func drawSingleMode(in ctx: CGContext, graphRect: NSRect, startTime: Date, totalSpan: TimeInterval) {
        let values: [Double]
        let mainColor: NSColor
        let valFormat: String

        switch dataType {
        case .temperature:
            values = points.map { $0.temperature }
            mainColor = .metricTemperature
            valFormat = "%.1f°"
        case .humidity:
            values = points.map { $0.humidity }
            mainColor = .metricHumidity
            valFormat = "%g%%"
        case .voltage:
            values = points.map { $0.voltage }
            mainColor = .metricBattery
            valFormat = "%.3fV"
        case .overview:
            return
        }

        let low = values.min() ?? 0.0, high = values.max() ?? 1.0
        let axis: (min: Double, step: Double)
        switch dataType {
        case .voltage: axis = ChartSampling.niceAxis(low: low, high: high, minStep: 0.005)
        case .humidity: axis = ChartSampling.niceAxis(low: low, high: high, minStep: 1, limit: 100)
        default: axis = ChartSampling.niceAxis(low: low, high: high, minStep: 0.5)
        }
        let minVal = axis.min, maxVal = axis.min + 4 * axis.step

        // 1. 水平參考線與 Y 軸標籤
        for i in 0...4 {
            let y = graphRect.minY + CGFloat(i) / 4 * graphRect.height
            drawGridLine(y: y, graphRect: graphRect, in: ctx)
            drawAxisLabel(String(format: valFormat, minVal + Double(i) * axis.step), rightAt: graphRect.minX - 12, y: y)
        }

        // 2. 基於時間計算座標
        var coords: [CGPoint] = []
        for (i, p) in points.enumerated() {
            let xRatio = CGFloat(p.timestamp.timeIntervalSince(startTime) / totalSpan)
            let x = graphRect.minX + max(0.0, min(1.0, xRatio)) * graphRect.width
            let val = values[i]
            let y = graphRect.minY + CGFloat((val - minVal) / (maxVal - minVal)) * graphRect.height
            coords.append(CGPoint(x: x, y: y))
        }

        // 3. 漸層區域與主線
        let top = coords.map(\.y).max() ?? graphRect.minY
        for s in ChartSampling.segments(points.map(\.timestamp), maxGap: maxGap) {
            let part = ChartSampling.thin(Array(coords[s]))
            drawGradientArea(coords: part, minY: graphRect.minY, maxY: top, color: mainColor, in: ctx)
            drawConnectedLine(coords: part, color: mainColor, in: ctx)
        }
        if let last = coords.last { drawDot(at: last, color: mainColor, in: ctx) }

        // 4. 懸停提示
        if let hPoint = hoveredPoint, let _ = hoveredPointCoord {
            let xRatio = CGFloat(hPoint.timestamp.timeIntervalSince(startTime) / totalSpan)
            let x = graphRect.minX + max(0.0, min(1.0, xRatio)) * graphRect.width

            let val: Double
            switch dataType {
            case .temperature: val = hPoint.temperature
            case .humidity: val = hPoint.humidity
            case .voltage: val = hPoint.voltage
            default: val = 0.0
            }

            let y = graphRect.minY + CGFloat((val - minVal) / (maxVal - minVal)) * graphRect.height
            let pt = CGPoint(x: x, y: y)

            drawCrosshair(x: x, graphRect: graphRect, in: ctx)
            drawDot(at: pt, color: mainColor, in: ctx)

            let df = DateFormatter()
            df.dateFormat = "M/d HH:mm"  // 範圍可能跨好幾天，一律帶日期
            let text: String
            switch dataType {
            case .temperature: text = "\(df.string(from: hPoint.timestamp))    │    溫度 \(String(format: "%.1f °C", val))"
            case .humidity: text = "\(df.string(from: hPoint.timestamp))    │    濕度 \(String(format: "%.0f %%", val))"
            case .voltage: text = "\(df.string(from: hPoint.timestamp))    │    電壓 \(String(format: "%.3f V", val)) (\(hPoint.batteryPercent)%)"
            default: text = ""
            }

            drawHUDTooltip(text: text, at: CGPoint(x: x, y: y + 14), graphRect: graphRect, in: ctx)
        }
    }

    // MARK: - 精確折線與漸層渲染 (嚴格保證無自交或三角形黑塊 Bug)
    private func drawGridLine(y: CGFloat, graphRect: NSRect, in ctx: CGContext) {
        ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.08).cgColor)
        ctx.setLineWidth(1.0)
        ctx.move(to: CGPoint(x: graphRect.minX, y: y))
        ctx.addLine(to: CGPoint(x: graphRect.maxX, y: y))
        ctx.strokePath()
    }

    private func drawAxisLabel(_ text: String, rightAt right: CGFloat? = nil, leftAt left: CGFloat = 0, y: CGFloat) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular),
            .foregroundColor: NSColor(white: 0.65, alpha: 1.0)
        ]
        let size = text.size(withAttributes: attrs)
        text.draw(at: NSPoint(x: right.map { $0 - size.width } ?? left, y: y - size.height / 2), withAttributes: attrs)
    }

    private func drawConnectedLine(coords: [CGPoint], color: NSColor, in ctx: CGContext) {
        guard let first = coords.first else { return }

        let path = CGMutablePath()
        path.move(to: first)
        for pt in coords.count == 1 ? coords[...] : coords.dropFirst() {  // 前後都中斷的單筆畫成小圓點
            path.addLine(to: pt)
        }

        ctx.saveGState()
        ctx.setStrokeColor(color.cgColor)
        ctx.setLineWidth(coords.count == 1 ? 4.0 : 2.0)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.addPath(path)
        ctx.strokePath()
        ctx.restoreGState()
    }

    private func drawGradientArea(coords: [CGPoint], minY: CGFloat, maxY: CGFloat, color: NSColor, in ctx: CGContext) {
        guard coords.count >= 2, let first = coords.first, let last = coords.last else { return }

        // 多邊形嚴格封閉：底角 -> 沿折線 -> 右底角 -> 閉合
        let areaPath = CGMutablePath()
        areaPath.move(to: CGPoint(x: first.x, y: minY))
        for pt in coords {
            areaPath.addLine(to: pt)
        }
        areaPath.addLine(to: CGPoint(x: last.x, y: minY))
        areaPath.closeSubpath()

        ctx.saveGState()
        ctx.addPath(areaPath)
        ctx.clip()

        let colors = [color.withAlphaComponent(0.22).cgColor, color.withAlphaComponent(0.0).cgColor] as CFArray  // 靠近線最濃，到底部淡出
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) {
            ctx.drawLinearGradient(
                gradient,
                start: CGPoint(x: coords[0].x, y: maxY),
                end: CGPoint(x: coords[0].x, y: minY),
                options: []
            )
        }
        ctx.restoreGState()
    }

    private func drawCrosshair(x: CGFloat, graphRect: NSRect, in ctx: CGContext) {
        ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.35).cgColor)
        ctx.setLineWidth(1.0)
        ctx.move(to: CGPoint(x: x, y: graphRect.minY))
        ctx.addLine(to: CGPoint(x: x, y: graphRect.maxY))
        ctx.strokePath()
    }

    private func drawDot(at point: CGPoint, color: NSColor, in ctx: CGContext) {
        for (radius, fill) in [(CGFloat(6), NSColor.metricSurface), (4, color)] {  // 外圈用底色與線條隔開
            ctx.setFillColor(fill.cgColor)
            ctx.fillEllipse(in: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
        }
    }

    private func drawHUDTooltip(text: String, at point: CGPoint, graphRect: NSRect, in ctx: CGContext) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .semibold),
            .foregroundColor: NSColor.white
        ]
        let nsText = text as NSString
        let sz = nsText.size(withAttributes: attrs)
        let bubbleW = sz.width + 28
        let bubbleH: CGFloat = 26
        let x = max(graphRect.minX + 4, min(graphRect.maxX - bubbleW - 4, point.x - bubbleW / 2))
        
        var y = point.y
        if y + bubbleH > graphRect.maxY {
            y = max(graphRect.minY + 4, point.y - bubbleH - 28)
        }
        let rect = NSRect(x: x, y: y, width: bubbleW, height: bubbleH)

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: 8, color: NSColor.black.withAlphaComponent(0.6).cgColor)
        let path = NSBezierPath(roundedRect: rect, xRadius: 7, yRadius: 7)
        NSColor(white: 0.22, alpha: 0.97).setFill()
        path.fill()
        NSColor(white: 1.0, alpha: 0.20).setStroke()
        path.lineWidth = 1.0
        path.stroke()
        ctx.restoreGState()

        nsText.draw(at: NSPoint(x: x + 14, y: y + (bubbleH - sz.height) / 2), withAttributes: attrs)
    }
}
