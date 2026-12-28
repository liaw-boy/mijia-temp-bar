import AppKit
import CoreWLAN


class FlippedView: NSView {
    override var isFlipped: Bool { true }
}

final class DashboardWindowController: NSWindowController {
    static let shared = DashboardWindowController()

    enum WindowTab: Int {
        case dashboard = 0
        case settings = 1
    }

    // 頂部列元件
    var topSegmentedControl: NSSegmentedControl!
    var deviceView: DeviceView!
    var modelBadgeLabel: NSTextField!
    var statusDotLabel: NSTextField!
    var lastUpdateLabel: NSTextField!

    // 容器分頁檢視
    var mainContainer: NSView!
    var dashboardContainerView: NSView!
    var settingsScrollView: NSScrollView!
    var settingsContentView: FlippedView!

    // === 儀表板頁面元件 ===
    var tempValueLabel: NSTextField!
    var tempSubLabel: NSTextField!
    var humValueLabel: NSTextField!
    var humSubLabel: NSTextField!
    var batValueLabel: NSTextField!
    var batSubLabel: NSTextField!
    var tempTrack: MetricTrackView!
    var humTrack: MetricTrackView!
    var batTrack: MetricTrackView!

    var chartSegmentedControl: NSSegmentedControl!
    var chartView: ChartView!
    var rangePopUp: NSPopUpButton!
    var refreshButton: NSButton!
    var exportButton: NSButton!

    // === 設定頁面元件 ===
    // 1. 網路與在席感應
    var wifiCheckbox: NSSwitch!
    var wifiSSIDTextField: NSTextField!
    var wifiBindGatewayCheckbox: NSSwitch!
    var isShown: () -> Bool = { true }
    var wifiGatewayInfoLabel: NSTextField!
    var wifiHintLabel: NSTextField!
    var updateStatusLabel: NSTextField!
    var updateButton: NSButton!
    var autoUpdateCheckbox: NSSwitch!
    var availableUpdateURL: URL?
    var geofenceCheckbox: NSSwitch!
    var geofenceRadiusPopUp: NSPopUpButton!
    var presenceStatusBadge: NSTextField!

    // 2. 頻率與省電
    var intervalPopUp: NSPopUpButton!
    var retentionPopUp: NSPopUpButton?
    var customIntervalField: NSTextField!
    var intervalCaption: NSTextField?

    // 3. 外觀與通知
    var stylePopUp: NSPopUpButton!
    var palettePopUp: NSPopUpButton!
    var hideWhenDisconnectedCheckbox: NSSwitch!
    var lowBatteryCheckbox: NSSwitch!
    var humidityAlertCheckbox: NSSwitch!
    var humidityHighField: NSTextField!
    var humidityLowField: NSTextField!
    var humidityHighCaption: NSTextField?
    var humidityLowCaption: NSTextField?
    var discordPasteButton: NSButton!
    var discordTestButton: NSButton!
    var discordRemoveButton: NSButton!
    var discordCaption: NSTextField?
    var discordPushPopUp: NSPopUpButton!
    var isTestingDiscord = false
    var pasteboard = NSPasteboard.general

    // 4. 裝置與登入時自動啟動 (設定分頁)
    var deviceCard: SettingsSection?
    var deviceRowIDs: [String] = []   // 裝置列按鈕的 tag 對應的裝置
    var deviceRowCaptions: [String: NSTextField] = [:]
    var launchAtLoginCheckbox: NSSwitch!
    var launchAtLoginCaption: NSTextField?

    let settingsWidth: CGFloat = 692

    // 多裝置：資料來源 (StatusBarController) 與目前選的裝置
    weak var coordinator: DeviceCoordinator?
    private(set) var selectedDeviceID: String?
    var devicePopUp: NSPopUpButton!
    var primaryButton: NSButton!
    private var popUpDeviceIDs: [String] = []

    // 回呼閉包 (與 StatusBarController 連動)；立即更新帶目前選的裝置
    var onRefreshRequested: ((String?) -> Void)?
    var onIntervalChanged: ((Double) -> Void)?
    var onStyleChanged: ((DisplayStyle) -> Void)?
    var onHideWhenDisconnectedChanged: ((Bool) -> Void)?
    var onSettingsChanged: (() -> Void)?

    convenience init() {
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 750, height: 630),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        win.title = "米家藍牙溫濕度計 - 數據圖表"
        win.titlebarAppearsTransparent = true
        win.titleVisibility = .hidden
        win.isReleasedWhenClosed = false
        win.center()

        self.init(window: win)
        setupUI()
    }

    private func setupUI() {
        guard let win = window else { return }

        let page = PageView(frame: win.contentView!.bounds)
        page.autoresizingMask = [.width, .height]
        win.contentView = page

        mainContainer = NSView(frame: NSRect(x: 20, y: 15, width: 710, height: 595))
        page.addSubview(mainContainer)

        setupHeaderBar()
        setupDashboardView()
        setupSettingsView()

        switchTab(.dashboard)
    }

    // MARK: - 頂部導覽列 (Header Bar)
    private func setupHeaderBar() {
        let headerBar = NSView(frame: NSRect(x: 0, y: 545, width: 710, height: 48))
        mainContainer.addSubview(headerBar)

        // 設備示意圖：依實機樣式繪製，數值隨感測數據更新
        deviceView = DeviceView(frame: NSRect(x: 0, y: 2, width: 46, height: 46))
        headerBar.addSubview(deviceView)

        // 裝置切換 (取代原本固定的標題) 與型號標章
        devicePopUp = NSPopUpButton(frame: NSRect(x: 54, y: 22, width: 180, height: 24), pullsDown: false)
        devicePopUp.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        devicePopUp.target = self
        devicePopUp.action = #selector(handleDeviceSelected)
        devicePopUp.toolTip = "選擇要查看的裝置"
        devicePopUp.setAccessibilityLabel("裝置")
        headerBar.addSubview(devicePopUp)

        // 下拉選單只決定儀表板看哪一台；按這個按鈕才改狀態列顯示的主裝置 (只有一台時隱藏，放在右側時間下方)
        primaryButton = NSButton(title: "顯示在狀態列", target: self, action: #selector(handleMakePrimary))
        primaryButton.bezelStyle = .recessed
        primaryButton.controlSize = .small
        primaryButton.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        primaryButton.frame = NSRect(x: 578, y: 2, width: 130, height: 20)
        primaryButton.toolTip = "狀態列 (螢幕右上角) 的溫濕度顯示這一台"
        headerBar.addSubview(primaryButton)

        modelBadgeLabel = NSTextField(labelWithString: "LYWSD03MMC")
        modelBadgeLabel.frame = NSRect(x: 210, y: 26, width: 85, height: 16)
        modelBadgeLabel.font = NSFont.systemFont(ofSize: 10, weight: .semibold)
        modelBadgeLabel.textColor = .metricHumidity
        headerBar.addSubview(modelBadgeLabel)

        statusDotLabel = NSTextField(labelWithString: "● 連線正常 (省電輪詢模式)")
        statusDotLabel.frame = NSRect(x: 58, y: 5, width: 190, height: 16)
        statusDotLabel.lineBreakMode = .byTruncatingTail  // 完整文字在 tooltip
        statusDotLabel.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        statusDotLabel.textColor = .metricBattery
        headerBar.addSubview(statusDotLabel)

        // 中央頂部切換導覽分頁 (數據圖表 vs 偏好設定)
        topSegmentedControl = NSSegmentedControl(
            labels: ["數據圖表", "設定"],
            trackingMode: .selectOne,
            target: self,
            action: #selector(handleTopTabChanged)
        )
        topSegmentedControl.frame = NSRect(x: 255, y: 10, width: 200, height: 28)  // 置中
        topSegmentedControl.selectedSegment = 0
        topSegmentedControl.setAccessibilityLabel("分頁")
        headerBar.addSubview(topSegmentedControl)

        // 最右側最後更新時間
        lastUpdateLabel = NSTextField(labelWithString: "最後讀取 --:--")
        lastUpdateLabel.frame = NSRect(x: 478, y: 16, width: 230, height: 16)
        lastUpdateLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular)
        lastUpdateLabel.alignment = .right
        lastUpdateLabel.textColor = .textSecondary
        headerBar.addSubview(lastUpdateLabel)
    }

    // MARK: - 儀表板視圖 (Dashboard View)
    private func setupDashboardView() {
        dashboardContainerView = NSView(frame: NSRect(x: 0, y: 0, width: 710, height: 535))
        mainContainer.addSubview(dashboardContainerView)

        // 1. 三大指標卡片 (Y: 425, Height: 100, Width: 226 each)
        let cardW: CGFloat = 226
        let cardH: CGFloat = 100
        let cardY: CGFloat = 425

        // 卡片 1：溫度
        let (card1, tVal, tSub, tTrack) = makeMetricCard(
            x: 0, y: cardY, w: cardW, h: cardH,
            category: "溫度"
        )
        dashboardContainerView.addSubview(card1)
        tempValueLabel = tVal
        tempSubLabel = tSub
        tempTrack = tTrack

        // 卡片 2：濕度
        let (card2, hVal, hSub, hTrack) = makeMetricCard(
            x: 242, y: cardY, w: cardW, h: cardH,
            category: "相對濕度"
        )
        dashboardContainerView.addSubview(card2)
        humValueLabel = hVal
        humSubLabel = hSub
        humTrack = hTrack

        // 卡片 3：電池電量
        let (card3, bVal, bSub, bTrack) = makeMetricCard(
            x: 484, y: cardY, w: cardW, h: cardH,
            category: "電池狀態"
        )
        dashboardContainerView.addSubview(card3)
        batValueLabel = bVal
        batSubLabel = bSub
        batTrack = bTrack

        // 2. 圖表操作列 (Y: 382)
        let chartHeaderY: CGFloat = 382
        let chartLabel = NSTextField(labelWithString: "歷史趨勢")
        chartLabel.frame = NSRect(x: 2, y: chartHeaderY - 3, width: 110, height: 22)
        chartLabel.font = NSFont.systemFont(ofSize: 13.5, weight: .semibold)
        chartLabel.textColor = .textPrimary
        dashboardContainerView.addSubview(chartLabel)

        chartSegmentedControl = NSSegmentedControl(
            labels: ["總覽", "溫度", "濕度", "電壓"],
            trackingMode: .selectOne,
            target: self,
            action: #selector(handleChartSegmentChanged)
        )
        chartSegmentedControl.frame = NSRect(x: 120, y: chartHeaderY - 2, width: 310, height: 26)
        chartSegmentedControl.selectedSegment = 0
        chartSegmentedControl.setAccessibilityLabel("圖表內容")
        dashboardContainerView.addSubview(chartSegmentedControl)

        rangePopUp = NSPopUpButton(frame: NSRect(x: 436, y: chartHeaderY - 2, width: 90, height: 26), pullsDown: false)
        rangePopUp.addItems(withTitles: ["6 小時", "24 小時", "7 天", "全部"])
        rangePopUp.selectItem(at: 1)
        rangePopUp.target = self
        rangePopUp.action = #selector(handleRangeChanged)
        rangePopUp.setAccessibilityLabel("圖表時間範圍")
        dashboardContainerView.addSubview(rangePopUp)

        exportButton = NSButton(frame: NSRect(x: 532, y: chartHeaderY - 2, width: 86, height: 26))
        exportButton.title = "匯出 CSV"
        exportButton.bezelStyle = .rounded
        exportButton.target = self
        exportButton.action = #selector(handleExportCSV)
        dashboardContainerView.addSubview(exportButton)

        refreshButton = NSButton(frame: NSRect(x: 622, y: chartHeaderY - 2, width: 88, height: 26))
        refreshButton.title = "立即更新"
        refreshButton.bezelStyle = .rounded
        refreshButton.target = self
        refreshButton.action = #selector(handleRefreshClicked)
        dashboardContainerView.addSubview(refreshButton)

        // 3. 向量折線圖 (Y: 0, Height: 370)
        chartView = ChartView(frame: NSRect(x: 0, y: 0, width: 710, height: 370))
        chartView.timeRange = 24 * 3600
        dashboardContainerView.addSubview(chartView)

        reloadData()
    }

    private func makeMetricCard(
        x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat,
        category: String
    ) -> (NSView, NSTextField, NSTextField, MetricTrackView) {
        let card = CardView(frame: NSRect(x: x, y: y, width: w, height: h))

        let headerLabel = NSTextField(labelWithString: category)
        headerLabel.frame = NSRect(x: 14, y: h - 24, width: w - 28, height: 16)
        headerLabel.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        headerLabel.textColor = .textSecondary
        card.addSubview(headerLabel)

        let valLabel = NSTextField(labelWithString: "--")
        valLabel.frame = NSRect(x: 12, y: 35, width: w - 24, height: 38)
        valLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 30, weight: .semibold)
        valLabel.textColor = .textPrimary
        card.addSubview(valLabel)

        let track = MetricTrackView(frame: NSRect(x: 10, y: 26, width: w - 20, height: 12))  // 軌道內縮後與文字左緣對齊
        card.addSubview(track)

        let subLabel = NSTextField(labelWithString: "載入中...")
        subLabel.frame = NSRect(x: 14, y: 8, width: w - 28, height: 16)
        subLabel.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        subLabel.textColor = .textSecondary
        card.addSubview(subLabel)

        return (card, valLabel, subLabel, track)
    }

    /// 大數字配小一號的單位
    private func setValue(_ label: NSTextField, _ number: String, unit: String, color: NSColor = .textPrimary) {
        let text = NSMutableAttributedString(string: number, attributes: [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 30, weight: .semibold), .foregroundColor: color
        ])
        text.append(NSAttributedString(string: " " + unit, attributes: [
            .font: NSFont.systemFont(ofSize: 15, weight: .medium), .foregroundColor: NSColor.textSecondary
        ]))
        label.attributedStringValue = text
    }

    // MARK: - 分頁切換 (Tab Navigation)
    @objc private func handleTopTabChanged() {
        let tab = WindowTab(rawValue: topSegmentedControl.selectedSegment) ?? .dashboard
        Motion.fade(mainContainer)
        switchTab(tab)
    }

    /// 取出視窗內容，改由狀態列面板承載 (視窗本身不再顯示)
    func detachContentView() -> NSView? {
        guard let content = window?.contentView else { return nil }
        window?.contentView = NSView()
        return content
    }

    func show(tab: WindowTab = .dashboard) {
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        switchTab(tab)
    }

    func switchTab(_ tab: WindowTab) {
        topSegmentedControl.selectedSegment = tab.rawValue
        switch tab {
        case .dashboard:
            dashboardContainerView.isHidden = false
            settingsScrollView.isHidden = true
            lastUpdateLabel.isHidden = false
            primaryButton.frame.origin.y = 2
            window?.title = "米家藍牙溫濕度計 - 數據圖表"
            reloadData()
        case .settings:
            dashboardContainerView.isHidden = true
            settingsScrollView.isHidden = false
            lastUpdateLabel.isHidden = true
            primaryButton.frame.origin.y = 14  // 上方沒有時間，與分頁切換同高
            window?.title = "米家藍牙溫濕度計 - 設定"
            reloadSettingsValues()
        }
    }


    // MARK: - 裝置切換
    /// 裝置清單變動：重建下拉選單 (保留目前選擇，被移除時改選主裝置)
    func reloadDevices() {
        let devices = coordinator?.devices ?? []
        popUpDeviceIDs = devices.map(\.id)
        devicePopUp.removeAllItems()
        // 直接加 NSMenuItem：addItem(withTitle:) 會把同名的項目合併，改名成相同名稱時會少一台
        let titles = devices.map(\.name)
        for title in titles.isEmpty ? ["尚未加入裝置"] : titles {
            devicePopUp.menu?.addItem(NSMenuItem(title: title, action: nil, keyEquivalent: ""))
        }
        devicePopUp.isEnabled = !devices.isEmpty
        let keep = popUpDeviceIDs.contains(selectedDeviceID ?? "") ? selectedDeviceID : coordinator?.primaryID
        selectDevice(keep)
        reloadDeviceSection()
    }

    func selectDevice(_ id: String?) {
        selectedDeviceID = popUpDeviceIDs.contains(id ?? "") ? id : nil
        if let id = selectedDeviceID, let i = popUpDeviceIDs.firstIndex(of: id) {
            devicePopUp.selectItem(at: i)
        }
        applySelectedState()
    }

    @objc private func handleMakePrimary() {
        if let id = selectedDeviceID { coordinator?.setPrimary(id) }
    }

    @objc private func handleDeviceSelected() {
        let i = devicePopUp.indexOfSelectedItem
        guard popUpDeviceIDs.indices.contains(i) else { return }
        selectedDeviceID = popUpDeviceIDs[i]
        Motion.fade(mainContainer)
        applySelectedState()
    }

    /// 面板打開前補上關著時略過的更新，並選回主裝置
    func prepareToShow() {
        popUpDeviceIDs.forEach(refreshDeviceCaption)
        selectDevice(coordinator?.primaryID)
    }

    /// 某台裝置有新讀數或狀態 (由 StatusBarController 呼叫)；面板關著時不做事，打開時由 prepareToShow 補上
    func deviceStateChanged(_ id: String) {
        guard isShown() else { return }
        refreshDeviceCaption(id)  // 設定頁的裝置列顯示每台的讀數與狀態
        guard id == selectedDeviceID else { return }
        let values: [NSTextField] = [tempValueLabel, humValueLabel, batValueLabel]
        let shown = values.map(\.attributedStringValue), status = statusDotLabel.stringValue, latest = chartView.latest
        applySelectedState()
        // 只有看得見的內容變了才動；字的顏色也算 (連不到時數字會變淡)
        let changed = zip(values, shown).filter { $0.attributedStringValue != $1 }.map(\.0)
        for label in changed { label.superview.map(Motion.fade) }
        if !changed.isEmpty { Motion.fade(deviceView) }
        if statusDotLabel.stringValue != status { Motion.fade(statusDotLabel) }
        if chartView.latest != latest { Motion.fade(chartView) }
    }

    /// 藍牙開關狀態變了；面板關著時不做事，打開時由 prepareToShow 補上
    func adapterStatusChanged() {
        if isShown() { applySelectedState() }
    }

    func applySelectedState() {
        let device = coordinator?.devices.first { $0.id == selectedDeviceID }
        modelBadgeLabel.stringValue = device?.kind == .broadcast ? "開源廣播" : "LYWSD03MMC"
        modelBadgeLabel.isHidden = true  // 位置讓給「設為狀態列」按鈕；連線模式在右鍵選單的裝置資訊裡
        let isPrimary = device != nil && device?.id == coordinator?.primaryID
        let multiple = (coordinator?.devices.count ?? 0) > 1
        primaryButton.title = isPrimary ? "狀態列顯示中" : "顯示在狀態列"
        primaryButton.image = isPrimary ? NSImage(systemSymbolName: "checkmark", accessibilityDescription: nil) : nil
        primaryButton.imagePosition = isPrimary ? .imageLeading : .noImage
        primaryButton.imageHugsTitle = true
        primaryButton.isEnabled = device != nil && !isPrimary
        primaryButton.isHidden = device == nil || !multiple
        // 有按鈕時時間往上移，兩者疊成右側一欄；沒有就垂直置中
        lastUpdateLabel.frame.origin.y = primaryButton.isHidden ? 16 : 27
        refreshButton.isEnabled = device?.kind == .stock  // 開源廣播裝置本來就持續更新
        refreshButton.toolTip = device?.kind == .broadcast ? "這台會自己持續送出數據，不需要手動更新" : nil
        let state = selectedDeviceID.flatMap { coordinator?.state(for: $0) } ?? DeviceState()
        if let r = state.reading {
            showReading(r, outdated: DisplayRules.isOutdated(state, interval: UserDefaults.standard.double(forKey: "RefreshIntervalSeconds")))
        } else {
            showEmpty()
        }
        refreshStatus()
        reloadData()
    }

    /// 標頭的連線狀態：顏色依可否連線 (綠 = 正常、藍 = 尚未確認、橘 = 連不到)
    private func statusInfo() -> (text: String, reachable: Bool?) {
        guard let id = selectedDeviceID else { return ("請到「設定」搜尋新裝置", nil) }
        if let global = coordinator?.globalStatus { return (global, false) }
        let state = coordinator?.state(for: id) ?? DeviceState()
        return (state.status, state.reachable)
    }

    func refreshStatus() {
        let (text, reachable) = statusInfo()
        statusDotLabel.stringValue = "● \(text)"
        statusDotLabel.toolTip = text
        statusDotLabel.setAccessibilityValue(text)  // 不唸前面的圓點
        switch reachable {
        case true?: statusDotLabel.textColor = .metricBattery
        case false?: statusDotLabel.textColor = .statusAttention
        case nil: statusDotLabel.textColor = .metricHumidity
        }
    }

    // MARK: - 數據同步與更新 (Data Update)
    private var selectedHistory: HistoryManager? {
        selectedDeviceID.map { HistoryManager.forDevice($0) }
    }

    private func showEmpty() {
        for label in [tempValueLabel, humValueLabel, batValueLabel] {
            label?.stringValue = "--"
            label?.textColor = .textPrimary
        }
        for label in [tempSubLabel, humSubLabel, batSubLabel] { label?.stringValue = "尚無數據" }
        batSubLabel.textColor = .textSecondary
        for track in [tempTrack, humTrack, batTrack] { track?.show(color: .textSecondary, band: nil) }
        deviceView.temperature = nil
        deviceView.humidity = nil
        deviceView.batteryPercent = nil
        deviceView.alphaValue = 1
        lastUpdateLabel.stringValue = "最後讀取 --:--"
    }

    /// outdated：連不到裝置，數字是上次讀到的；調暗並寫明多久以前，免得被當成現在的讀數
    private func showReading(_ r: SensorReading, outdated: Bool) {
        let valueColor: NSColor = outdated ? .textSecondary : .textPrimary
        let age = DisplayRules.ageText(since: r.lastUpdated)
        func trackColor(_ color: NSColor) -> NSColor { outdated ? .textSecondary : color }
        setValue(tempValueLabel, String(format: "%.1f", r.temperature), unit: "°C", color: valueColor)
        if let range = selectedHistory?.todayTemperatureRange() {
            tempSubLabel.stringValue = String(format: "今日 %.1f° ~ %.1f°", range.min, range.max)
            let span = range.max - range.min
            tempTrack.show(color: trackColor(.metricTemperature), band: 0...1, marker: span > 0 ? (r.temperature - range.min) / span : 0.5)
        } else {
            tempSubLabel.stringValue = "今日尚無紀錄"
            tempTrack.show(color: .metricTemperature, band: nil)
        }

        setValue(humValueLabel, String(format: "%.0f", r.humidity), unit: "%", color: valueColor)
        let comfort = (r.humidity >= 40 && r.humidity <= 65) ? "舒適" : (r.humidity > 65 ? "偏濕" : "偏乾")
        humSubLabel.stringValue = outdated ? "\(age)的讀數" : comfort
        humTrack.show(color: trackColor(.metricHumidity), band: 0.40...0.65, marker: r.humidity / 100)  // 亮段是舒適範圍

        let low = LowBatteryPolicy.isLow(percent: r.batteryPercent, voltage: r.voltage)
        setValue(batValueLabel, "\(r.batteryPercent)", unit: "%", color: low ? .metricWarning : valueColor)
        batTrack.show(color: low ? .metricWarning : trackColor(.metricBattery), band: 0...max(0, Double(r.batteryPercent) / 100))
        if low {
            batSubLabel.stringValue = String(format: "%.3f V · 電量過低，請更換電池", r.voltage)
            batSubLabel.textColor = .metricWarning
        } else {
            batSubLabel.stringValue = String(format: "%.3f V · 正常", r.voltage)
            batSubLabel.textColor = .textSecondary
        }

        deviceView.temperature = r.temperature
        deviceView.humidity = r.humidity
        deviceView.batteryPercent = r.batteryPercent
        deviceView.alphaValue = outdated ? 0.5 : 1

        let df = DateFormatter()
        df.dateFormat = Calendar.current.isDateInToday(r.lastUpdated) ? "HH:mm:ss" : "MM/dd HH:mm"
        lastUpdateLabel.stringValue = "最後讀取 \(df.string(from: r.lastUpdated))" + (outdated ? "（\(age)）" : "")
    }

    func reloadData() {
        chartView.maxGap = DeviceHistory.chartGap(interval: UserDefaults.standard.double(forKey: "RefreshIntervalSeconds"))
        let points = selectedHistory?.points ?? []
        chartView.updatePoints(points)
        exportButton.isEnabled = !points.isEmpty
    }

    @objc private func handleRangeChanged() {
        let ranges: [TimeInterval?] = [6 * 3600, 24 * 3600, 7 * 86400, nil]
        let i = rangePopUp.indexOfSelectedItem
        guard ranges.indices.contains(i) else { return }
        Motion.fade(chartView)
        chartView.timeRange = ranges[i]
    }

    @objc private func handleChartSegmentChanged() {
        Motion.fade(chartView)
        switch chartSegmentedControl.selectedSegment {
        case 0: chartView.dataType = .overview
        case 1: chartView.dataType = .temperature
        case 2: chartView.dataType = .humidity
        case 3: chartView.dataType = .voltage
        default: break
        }
    }

    @objc private func handleRefreshClicked() {
        onRefreshRequested?(selectedDeviceID)
    }

    @objc private func handleExportCSV() {
        guard let id = selectedDeviceID, let history = selectedHistory else { return }
        let savePanel = NSSavePanel()
        savePanel.title = "匯出溫濕度歷史數據"
        savePanel.allowedContentTypes = [.commaSeparatedText]
        savePanel.nameFieldStringValue = "mijia_temp_history_\(DeviceList.fileID(id).prefix(8))_\(Int(Date().timeIntervalSince1970)).csv"

        savePanel.begin { response in
            guard response == .OK, let url = savePanel.url else { return }
            do {
                try history.exportCSV(to: url)
                let alert = NSAlert()
                alert.messageText = "匯出成功"
                alert.informativeText = "數據已成功儲存至:\n\(url.path)"
                alert.runModal()
            } catch {
                let alert = NSAlert()
                alert.messageText = "匯出失敗"
                alert.informativeText = error.localizedDescription
                alert.runModal()
            }
        }
    }
}

/// 狀態列面板：直接承載儀表板內容
final class DashboardPanelViewController: NSViewController {
    /// 內容以 750x630 的座標排版，整體縮放成較小的面板
    static let contentSize = NSSize(width: 750, height: 630)
    static let panelScale: CGFloat = 0.84
    static let panelSize = NSSize(width: contentSize.width * panelScale, height: contentSize.height * panelScale)

    private let content: NSView

    init(content: NSView) {
        self.content = content
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        content.frame = NSRect(origin: .zero, size: Self.panelSize)
        content.setBoundsSize(Self.contentSize)
        view = content
    }
}
