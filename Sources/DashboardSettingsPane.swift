import AppKit
import CoreWLAN

// 儀表板的「設定」分頁 (從 DashboardWindowController.swift 拆出，避免單檔過大)

/// 設定區塊容器：標題 + 圓角卡片，列由上往下排
final class SettingsSection: CardView {
    override var isFlipped: Bool { true }
    var nextY: CGFloat = 4
    var lastCaption: NSTextField?
    var lastTitle: NSTextField?
}

extension DashboardWindowController {
    // MARK: - 設定視圖 (Settings View)

    func setupSettingsView() {
        settingsScrollView = NSScrollView(frame: NSRect(x: 0, y: 0, width: 710, height: 535))
        settingsScrollView.hasVerticalScroller = true
        settingsScrollView.autohidesScrollers = true
        settingsScrollView.drawsBackground = false
        mainContainer.addSubview(settingsScrollView)

        settingsContentView = FlippedView(frame: NSRect(x: 0, y: 0, width: settingsWidth, height: 700))
        settingsScrollView.documentView = settingsContentView

        var cursor: CGFloat = 4

        func button(_ title: String, _ width: CGFloat, _ action: Selector) -> NSButton {
            let b = NSButton(title: title, target: self, action: action)
            b.bezelStyle = .rounded
            b.frame.size = NSSize(width: width, height: 24)
            return b
        }
        func checkbox(_ action: Selector?) -> NSSwitch {
            let c = NSSwitch()
            c.target = action == nil ? nil : self
            c.action = action
            c.sizeToFit()
            return c
        }
        func popUp(_ width: CGFloat) -> NSPopUpButton {
            let p = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: width, height: 24), pullsDown: false)
            return p
        }

        // 0. 裝置 (每台一列，改名／移除直接按)
        addDevicesSection(at: &cursor)

        // 1. 更新與省電
        var card = beginSection("更新與省電", at: &cursor)
        intervalPopUp = popUp(160)
        let intervalPresets: [(String, Double)] = [
            ("30 秒", 30.0), ("1 分鐘", 60.0), ("3 分鐘", 180.0), ("5 分鐘 (預設)", 300.0),
            ("10 分鐘", 600.0), ("15 分鐘", 900.0), ("30 分鐘", 1800.0), ("1 小時", 3600.0),
            ("2 小時", 7200.0), ("自訂...", -1.0)
        ]
        for (t, sec) in intervalPresets {
            let item = NSMenuItem(title: t, action: #selector(handleSelectInterval), keyEquivalent: "")
            item.target = self
            item.representedObject = sec
            intervalPopUp.menu?.addItem(item)
        }
        customIntervalField = NSTextField(frame: NSRect(x: 0, y: 0, width: 96, height: 22))
        customIntervalField.placeholderString = "自訂分鐘"
        customIntervalField.alignment = .center
        customIntervalField.target = self
        customIntervalField.action = #selector(handleCustomIntervalEntered)
        addRow(to: card, title: "更新間隔", caption: Self.intervalHint,
               controls: [intervalPopUp, customIntervalField])
        intervalCaption = card.lastCaption
        let retention = popUp(96)
        for days in DeviceHistory.retentionOptions {
            let item = NSMenuItem(title: days == 365 ? "1 年" : "\(days) 天", action: nil, keyEquivalent: "")
            item.representedObject = days
            retention.menu?.addItem(item)
        }
        retention.target = self
        retention.action = #selector(handleRetentionChanged)
        retentionPopUp = retention
        addRow(to: card, title: "歷史保存天數", caption: "最近 30 天完整保留，更舊的每小時留一筆；空白會用溫濕度計內存的紀錄補上。",
               controls: [retention])
        endSection(card, at: &cursor)

        // 2. 狀態列
        card = beginSection("狀態列", at: &cursor)
        stylePopUp = popUp(200)
        let styles = ["雙行膠囊 (TMP / HUM)", "純數字雙行 (26.1° / 63%)", "橫向完整 (26°C  65%)", "僅溫度 (26°C)", "緊湊單行 (26.1° 65%)"]
        for (i, st) in styles.enumerated() {
            let item = NSMenuItem(title: st, action: #selector(handleSelectStyle), keyEquivalent: "")
            item.target = self
            item.tag = i
            stylePopUp.menu?.addItem(item)
        }
        addRow(to: card, title: "圖示樣式", caption: nil, controls: [stylePopUp])
        palettePopUp = popUp(96)
        palettePopUp.addItems(withTitles: ["鮮豔", "柔和"])
        palettePopUp.target = self
        palettePopUp.action = #selector(handlePaletteChanged)
        addRow(to: card, title: "面板配色", caption: "溫度、濕度、電量與圖表的顏色；狀態列圖示不變。", controls: [palettePopUp])
        hideWhenDisconnectedCheckbox = checkbox(#selector(handleToggleHideWhenDisconnected))
        addRow(to: card, title: "僅連線時顯示", caption: "所有裝置都連不到時隱藏圖示；再開一次 App 會顯示 10 秒。", controls: [hideWhenDisconnectedCheckbox])
        launchAtLoginCheckbox = checkbox(#selector(handleToggleLaunchAtLogin))
        addRow(to: card, title: "登入時自動啟動", caption: "登入後自動在狀態列顯示。", controls: [launchAtLoginCheckbox])
        launchAtLoginCaption = card.lastCaption
        endSection(card, at: &cursor)

        // 通知
        card = beginSection("通知", at: &cursor)
        lowBatteryCheckbox = checkbox(#selector(handleToggleLowBatteryNotification))
        addRow(to: card, title: "低電量通知", caption: "電量 ≤ 15% 或電壓 ≤ 2.60V 時提醒，每台裝置每天最多一次。", controls: [lowBatteryCheckbox])

        humidityAlertCheckbox = checkbox(#selector(handleToggleHumidityAlert))
        addRow(to: card, title: "濕度警示", caption: "超出下方設定範圍時通知，持續超標每 3 小時再提醒。", controls: [humidityAlertCheckbox])

        func percentField() -> NSTextField {
            let f = NSTextField(frame: NSRect(x: 0, y: 0, width: 64, height: 22))
            f.alignment = .center
            f.target = self
            f.action = #selector(handleHumidityThresholdEntered)
            return f
        }
        humidityHighField = percentField()
        addRow(to: card, title: "濕度上限 (%)", caption: Self.humidityHighHint, controls: [humidityHighField])
        humidityHighCaption = card.lastCaption
        humidityLowField = percentField()
        addRow(to: card, title: "濕度下限 (%)", caption: Self.humidityLowHint, controls: [humidityLowField])
        humidityLowCaption = card.lastCaption

        // 用按鈕讀剪貼簿而不用輸入欄：App 沒有「編輯」選單，輸入欄收不到 ⌘V；網址也不必顯示出來
        discordPasteButton = button("貼上網址", 80, #selector(handlePasteDiscordWebhook))
        discordTestButton = button("測試", 56, #selector(handleTestDiscordWebhook))
        discordRemoveButton = button("移除", 56, #selector(handleRemoveDiscordWebhook))
        addRow(to: card, title: "Discord 通知", caption: "", controls: [discordPasteButton, discordTestButton, discordRemoveButton])
        discordCaption = card.lastCaption
        discordPushPopUp = popUp(110)
        for minutes in ReadingPushPolicy.intervalMinutes {
            let title = minutes == 0 ? "關閉" : minutes < 60 ? "每 \(minutes) 分鐘" : "每 \(minutes / 60) 小時"
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.representedObject = minutes
            discordPushPopUp.menu?.addItem(item)
        }
        discordPushPopUp.target = self
        discordPushPopUp.action = #selector(handleDiscordPushChanged)
        addRow(to: card, title: "定時傳送溫濕度", caption: "連不到裝置時也會通知一次；頻道成員可能因此看出你何時不在家。", controls: [discordPushPopUp])
        endSection(card, at: &cursor)

        // 3. 居家感應
        card = beginSection("居家感應", at: &cursor)
        wifiCheckbox = checkbox(#selector(handleToggleWiFiOnly))
        addRow(to: card, title: "僅在指定 Wi-Fi 時連線", caption: "離開這個 Wi-Fi 時暫停讀取溫濕度。", controls: [wifiCheckbox])

        wifiSSIDTextField = NSTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 22))
        wifiSSIDTextField.placeholderString = "Wi-Fi 名稱 (SSID)"
        addRow(to: card, title: "Wi-Fi 名稱", caption: nil,
               controls: [wifiSSIDTextField, button("儲存", 56, #selector(handleSaveWiFiSSID)), button("清除", 56, #selector(handleClearWiFiSSID))])

        addRow(to: card, title: "使用目前連線的 Wi-Fi", caption: "將目前連上的 Wi-Fi 設為指定網路。",
               controls: [button("使用目前 Wi-Fi", 108, #selector(handleUseCurrentWiFi))])
        wifiHintLabel = card.lastCaption

        wifiBindGatewayCheckbox = checkbox(#selector(handleToggleMatchGateway))
        addRow(to: card, title: "同時比對路由器 MAC", caption: "讀取路由器資訊中...", controls: [wifiBindGatewayCheckbox])
        wifiGatewayInfoLabel = card.lastCaption

        geofenceCheckbox = checkbox(#selector(handleToggleGeofence))
        addRow(to: card, title: "GPS 地理圍欄", caption: "用大概位置判斷是否在家，離家時暫停讀取。", controls: [geofenceCheckbox])

        geofenceRadiusPopUp = popUp(100)
        for r in [100.0, 200.0, 500.0, 1000.0] {
            let item = NSMenuItem(title: "\(Int(r)) 公尺", action: #selector(handleSelectRadius), keyEquivalent: "")
            item.target = self
            item.representedObject = r
            geofenceRadiusPopUp.menu?.addItem(item)
        }
        addRow(to: card, title: "感應半徑", caption: nil,
               controls: [geofenceRadiusPopUp, button("設為目前位置", 100, #selector(handleRecordHomeLocation)), button("清除", 56, #selector(handleClearHomeLocation))])

        presenceStatusBadge = NSTextField(labelWithString: "")
        presenceStatusBadge.frame = NSRect(x: 16, y: card.nextY + 12, width: settingsWidth - 32, height: 18)
        presenceStatusBadge.lineBreakMode = .byTruncatingTail
        presenceStatusBadge.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        card.addSubview(presenceStatusBadge)
        card.nextY += 46
        endSection(card, at: &cursor)

        // 4. 版本更新
        card = beginSection("版本更新", at: &cursor)
        updateButton = button("檢查更新", 108, #selector(handleUpdateButton))
        addRow(to: card, title: "目前版本 \(UpdateChecker.shared.currentVersion)", caption: "查詢 GitHub 上是否有新版本。",
               controls: [updateButton])
        updateStatusLabel = card.lastCaption
        autoUpdateCheckbox = checkbox(#selector(handleToggleAutoUpdate))
        autoUpdateCheckbox.state = UpdateChecker.shared.autoCheckEnabled ? .on : .off
        addRow(to: card, title: "自動檢查更新", caption: "每天啟動時檢查一次，有新版本會標示在「設定」。", controls: [autoUpdateCheckbox])
        endSection(card, at: &cursor)

        // 5. 關於
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"
        let about = NSTextField(labelWithString: "MijiaTempBar v\(version)  ·  米家藍牙溫濕度計 2 (LYWSD03MMC)  ·  github.com/liaw-boy/mijia-temp-bar")
        about.frame = NSRect(x: 16, y: cursor + 2, width: settingsWidth - 32, height: 16)
        about.font = NSFont.systemFont(ofSize: 11)
        about.textColor = .textSecondary
        settingsContentView.addSubview(about)
        cursor += 28

        settingsContentView.frame.size.height = max(cursor, 535)
    }

    private func beginSection(_ title: String, at cursor: inout CGFloat) -> SettingsSection {
        let header = NSTextField(labelWithString: title)
        header.frame = NSRect(x: 16, y: cursor, width: 300, height: 16)
        header.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
        header.textColor = .textSecondary
        settingsContentView.addSubview(header)
        cursor += 22

        let card = SettingsSection(frame: NSRect(x: 0, y: cursor, width: settingsWidth, height: 40))
        settingsContentView.addSubview(card)
        return card
    }

    private func endSection(_ card: SettingsSection, at cursor: inout CGFloat) {
        card.frame.size.height = card.nextY + 4
        cursor += card.frame.height + 18
    }

    /// 單列 (統一規格)：左側標題 + 一行說明，右側控制項由右往左靠齊。
    /// 說明只佔控制項左側的剩餘寬度，一律單行；訊息過長以「…」截斷並放進 tooltip。
    private func addRow(to card: SettingsSection, title: String, caption: String?, controls: [NSView]) {
        let rowH: CGFloat = 52
        let inset: CGFloat = 16
        let y = card.nextY
        if card.nextY > 4 {
            let sep = NSBox(frame: NSRect(x: inset, y: y, width: settingsWidth - inset * 2, height: 1))
            sep.boxType = .separator
            card.addSubview(sep)
        }

        let controlsWidth = controls.reduce(0) { $0 + $1.frame.width } + CGFloat(max(0, controls.count - 1)) * 8
        let textWidth = settingsWidth - inset * 2 - controlsWidth - 16

        let titleLabel = NSTextField(labelWithString: title)
        card.lastTitle = titleLabel
        titleLabel.font = NSFont.systemFont(ofSize: 13, weight: .medium)
        titleLabel.textColor = .textPrimary
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.frame = NSRect(x: inset, y: y + (caption == nil ? (rowH - 18) / 2 : 9), width: textWidth, height: 18)
        card.addSubview(titleLabel)

        let captionLabel = NSTextField(labelWithString: caption ?? "")
        captionLabel.font = NSFont.systemFont(ofSize: 11)
        captionLabel.textColor = .textSecondary
        captionLabel.lineBreakMode = .byTruncatingTail
        captionLabel.frame = NSRect(x: inset, y: y + 28, width: textWidth, height: 16)
        captionLabel.isHidden = (caption == nil)
        card.addSubview(captionLabel)
        card.lastCaption = captionLabel

        var right = settingsWidth - inset
        for c in controls.reversed() {
            let w = c.frame.width
            right -= w
            c.frame.origin = NSPoint(x: right, y: y + (rowH - c.frame.height) / 2)
            // 按鈕唸自己的文字，再補上是哪一列的 (每台裝置都有「移除…」)；其他控制項沒有文字，用列名當名稱
            if c is NSButton, !(c is NSPopUpButton) { c.setAccessibilityHelp(title) } else { c.setAccessibilityLabel(title) }
            card.addSubview(c)
            right -= 8
        }
        card.nextY += rowH
    }


    private static let intervalHint = "間隔越長越省電；自訂請輸入分鐘後按 Enter。"
    private static let humidityHighHint = "高於此值時通知。輸入後按 Enter。"
    private static let humidityLowHint = "低於此值時通知。輸入後按 Enter。"

    /// 輸入沒有生效時，在同一列說明原因 (VoiceOver 也唸出來)
    private func warn(_ caption: NSTextField?, _ text: String) {
        caption?.stringValue = text
        caption?.textColor = .statusAttention
        NSAccessibility.post(element: NSApp as Any, notification: .announcementRequested,
                             userInfo: [.announcement: text, .priority: NSAccessibilityPriorityLevel.high.rawValue])
    }

    private func updateGatewayRow() {
        guard LocationGatekeeper.shared.matchesGateway else {
            wifiBindGatewayCheckbox.state = .off
            wifiGatewayInfoLabel.stringValue = "只看 Wi-Fi 名稱；沒有允許定位就讀不到名稱，會一直暫停。"
            return
        }
        wifiBindGatewayCheckbox.state = .on
        guard let gateway = LocationGatekeeper.shared.gateway else { return }  // 還在讀；讀到後會再更新
        if let mac = gateway.gatewayMAC {
            wifiGatewayInfoLabel.stringValue = "目前的路由器 MAC: \(mac) (IP: \(gateway.gatewayIP ?? "未知"))"
        } else {
            wifiGatewayInfoLabel.stringValue = "目前沒有連上區域網路"
        }
    }

    // MARK: - 設定頁面數值載入
    func reloadSettingsValues() {
        retentionPopUp?.selectItem(at: DeviceHistory.retentionOptions.firstIndex(of: HistoryManager.retentionDays) ?? 0)
        // Wi-Fi 狀態
        wifiCheckbox.state = LocationGatekeeper.shared.isWiFiOnlyEnabled ? .on : .off
        wifiSSIDTextField.stringValue = LocationGatekeeper.shared.targetWiFiSSID ?? ""
        if wifiSSIDTextField.stringValue.isEmpty, let curSSID = CWWiFiClient.shared().interface()?.ssid(), !curSSID.isEmpty {
            wifiSSIDTextField.placeholderString = "Wi-Fi 名稱 (SSID)"
        } else {
            wifiSSIDTextField.placeholderString = "Wi-Fi 名稱 (SSID)"
        }

        LocationGatekeeper.shared.checkCurrentStatus(readingGateway: true)  // 讀到後由 updatePresenceStatus 更新該列

        // GPS 地理圍欄
        geofenceCheckbox.state = LocationGatekeeper.shared.isEnabled ? .on : .off
        let currentRadius = LocationGatekeeper.shared.geofenceRadius
        if let idx = geofenceRadiusPopUp.menu?.items.firstIndex(where: { abs(($0.representedObject as? Double ?? 0) - currentRadius) < 1.0 }) {
            geofenceRadiusPopUp.selectItem(at: idx)
        }

        // 上次輸入有誤的說明換回平常的
        for (caption, text) in [(intervalCaption, Self.intervalHint), (humidityHighCaption, Self.humidityHighHint), (humidityLowCaption, Self.humidityLowHint)] {
            caption?.stringValue = text
            caption?.textColor = .textSecondary
        }

        // 間隔頻率
        let savedSec = UserDefaults.standard.double(forKey: "RefreshIntervalSeconds")
        let currentSec = savedSec > 0 ? savedSec : 300.0
        var matched = false
        for item in intervalPopUp.itemArray {
            if let s = item.representedObject as? Double, abs(s - currentSec) < 0.1 {
                intervalPopUp.select(item)
                matched = true
                break
            }
        }
        if !matched {
            let lastItem = intervalPopUp.itemArray.last
            intervalPopUp.select(lastItem)
            let mins = currentSec / 60.0
            let text = mins.truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", mins) : String(format: "%.1f", mins)
            lastItem?.title = "自訂 (\(text) 分鐘)"
            customIntervalField.stringValue = text
        } else {
            intervalPopUp.itemArray.last?.title = "自訂..."
            customIntervalField.stringValue = ""
        }

        // 樣式
        let currentStyle = UserDefaults.standard.integer(forKey: "DisplayStyle")
        stylePopUp.selectItem(withTag: currentStyle)
        palettePopUp.selectItem(at: PanelPalette.isVivid ? 0 : 1)

        // 隱藏與通知
        hideWhenDisconnectedCheckbox.state = UserDefaults.standard.bool(forKey: "HideWhenDisconnected") ? .on : .off
        lowBatteryCheckbox.state = NotificationManager.shared.isEnabled ? .on : .off
        humidityAlertCheckbox.state = NotificationManager.shared.isHumidityAlertEnabled ? .on : .off
        humidityHighField.stringValue = "\(NotificationManager.shared.humidityHigh)"
        humidityLowField.stringValue = "\(NotificationManager.shared.humidityLow)"
        humidityHighField.isEnabled = NotificationManager.shared.isHumidityAlertEnabled
        humidityLowField.isEnabled = NotificationManager.shared.isHumidityAlertEnabled

        reloadDiscordRow()
        reloadDeviceSection()
        reloadLaunchAtLogin()
        updatePresenceStatus()
    }

    private func reloadDiscordRow() {
        guard !isTestingDiscord else { return }  // 測試中不能移除，否則測試成功後又會存回去
        let connected = DiscordWebhook.url != nil
        discordPasteButton.isEnabled = true
        discordTestButton.isEnabled = connected
        discordRemoveButton.isEnabled = connected
        discordPushPopUp.isEnabled = connected
        discordPushPopUp.selectItem(at: ReadingPushPolicy.intervalMinutes.firstIndex(of: NotificationManager.shared.discordPushMinutes) ?? 0)
        discordCaption?.stringValue = connected ? "已連接，上方開啟的警示也會傳到 Discord。" : "在 Discord 頻道設定複製 Webhook 網址，再按「貼上網址」。"
        discordCaption?.textColor = .textSecondary
    }

    func updatePresenceStatus() {
        guard presenceStatusBadge != nil else { return }
        updateGatewayRow()

        let isHome = LocationGatekeeper.shared.isInHomeArea
        if LocationGatekeeper.shared.isWiFiOnlyEnabled {
            let target = LocationGatekeeper.shared.targetWiFiSSID ?? "未指定"
            presenceStatusBadge.stringValue = isHome ? "狀態：已連上「\(target)」，正常讀取"
                : "狀態：沒有連上「\(target)」，暫停讀取"
        } else if LocationGatekeeper.shared.isEnabled, !isHome, LocationGatekeeper.shared.isLocationUnavailable {
            presenceStatusBadge.stringValue = "狀態：讀不到目前位置，暫停讀取。請到「系統設定 > 隱私權與安全性」開啟定位服務"
        } else if LocationGatekeeper.shared.isEnabled {
            let distance = LocationGatekeeper.shared.lastKnownDistance.map { String(format: " (距家約 %.0f 公尺)", $0) } ?? ""
            presenceStatusBadge.stringValue = isHome ? "狀態：在家\(distance)，正常讀取"
                : "狀態：不在家\(distance)，暫停讀取"
        } else {
            presenceStatusBadge.stringValue = "狀態：沒有開啟居家感應，隨時都會讀取"
            presenceStatusBadge.textColor = .textSecondary
            return
        }
        presenceStatusBadge.textColor = isHome ? .metricBattery : .statusAttention
    }

    // MARK: - 設定頁面動作處理
    @objc private func handleToggleWiFiOnly() {
        if LocationGatekeeper.shared.targetWiFiSSID == nil {
            handleSaveWiFiSSID()
            return
        }
        LocationGatekeeper.shared.isWiFiOnlyEnabled.toggle()
        wifiCheckbox.state = LocationGatekeeper.shared.isWiFiOnlyEnabled ? .on : .off
        updatePresenceStatus()
        onSettingsChanged?()
    }

    @objc private func handleToggleMatchGateway() {
        LocationGatekeeper.shared.matchesGateway = (wifiBindGatewayCheckbox.state == .on)
        updatePresenceStatus()  // 不整頁重新載入，正在輸入的 Wi-Fi 名稱才不會消失
        onSettingsChanged?()
    }

    /// 以目前連線的 Wi-Fi 直接綁定 (不跳額外視窗，訊息顯示在該列說明)
    @objc private func handleUseCurrentWiFi() {
        wifiHintLabel.textColor = .textSecondary
        wifiHintLabel.stringValue = "讀取目前 Wi-Fi 中..."
        LocationGatekeeper.shared.readCurrentSSID { [weak self] ssid, error in
            guard let self = self else { return }
            guard let ssid = ssid else {
                self.wifiHintLabel.stringValue = error ?? "讀不到目前的 Wi-Fi"
                self.wifiHintLabel.textColor = .statusAttention
                return
            }
            self.wifiSSIDTextField.stringValue = ssid
            LocationGatekeeper.shared.setTargetWiFi(ssid: ssid)
            self.wifiHintLabel.stringValue = "已綁定目前的 Wi-Fi：\(ssid)"
            self.reloadSettingsValues()
            self.onSettingsChanged?()
        }
    }

    // MARK: - 版本更新
    @objc private func handleUpdateButton() {
        if let url = availableUpdateURL {
            NSWorkspace.shared.open(url)
            return
        }
        updateStatusLabel.textColor = .textSecondary
        updateStatusLabel.stringValue = "檢查中..."
        updateButton.isEnabled = false
        UpdateChecker.shared.check { [weak self] status in
            self?.showUpdateStatus(status)
        }
    }

    @objc private func handleToggleAutoUpdate() {
        UpdateChecker.shared.autoCheckEnabled = (autoUpdateCheckbox.state == .on)
    }

    func showUpdateStatus(_ status: UpdateStatus) {
        updateButton.isEnabled = true
        switch status {
        case .upToDate(let current):
            availableUpdateURL = nil
            updateButton.title = "檢查更新"
            updateStatusLabel.stringValue = "已是最新版本 (\(current))。"
            updateStatusLabel.textColor = .metricBattery
            topSegmentedControl.setLabel("設定", forSegment: 1)
        case .available(let version, let url):
            availableUpdateURL = url
            updateButton.title = "前往下載"
            updateStatusLabel.stringValue = "有新版本 \(version)，請前往 GitHub 下載。"
            updateStatusLabel.textColor = .statusAttention
            topSegmentedControl.setLabel("設定 (有更新)", forSegment: 1)
        case .failed(let message):
            availableUpdateURL = nil
            updateButton.title = "檢查更新"
            updateStatusLabel.stringValue = message
            updateStatusLabel.textColor = .statusAttention
        }
    }

    @objc private func handleSaveWiFiSSID() {
        var ssid = wifiSSIDTextField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if ssid.isEmpty, let curSSID = CWWiFiClient.shared().interface()?.ssid(), !curSSID.isEmpty {
            ssid = curSSID
            wifiSSIDTextField.stringValue = ssid
        }

        guard !ssid.isEmpty, ssid.utf8.count <= 32 else {
            let alert = NSAlert()
            alert.messageText = "請輸入有效的 Wi-Fi 名稱"
            alert.informativeText = "請在輸入框填入您家中的 Wi-Fi 名稱 (SSID)。"
            alert.runModal()
            wifiCheckbox.state = LocationGatekeeper.shared.isWiFiOnlyEnabled ? .on : .off  // 沒設定成功，開關退回原狀
            return
        }

        LocationGatekeeper.shared.setTargetWiFi(ssid: ssid)
        reloadSettingsValues()
        onSettingsChanged?()

        let alert = NSAlert()
        alert.messageText = "Wi-Fi 綁定成功"
        alert.informativeText = "已綁定 Wi-Fi: \(ssid)\n現在只有連上這個 Wi-Fi 時才會讀取溫濕度計；離開或換到其他網路就會暫停。"
        alert.runModal()
    }

    @objc private func handleClearWiFiSSID() {
        LocationGatekeeper.shared.clearWiFiSettings()
        wifiSSIDTextField.stringValue = ""
        reloadSettingsValues()
        onSettingsChanged?()
    }

    @objc private func handleToggleGeofence() {
        if !LocationGatekeeper.shared.hasHomeLocation {
            handleRecordHomeLocation()
            return
        }
        LocationGatekeeper.shared.isEnabled.toggle()
        geofenceCheckbox.state = LocationGatekeeper.shared.isEnabled ? .on : .off
        updatePresenceStatus()
        onSettingsChanged?()
    }

    @objc private func handleRecordHomeLocation() {
        LocationGatekeeper.shared.recordCurrentAsHome { [weak self] success, msg in
            DispatchQueue.main.async {
                self?.reloadSettingsValues()
                self?.onSettingsChanged?()
                let alert = NSAlert()
                alert.messageText = success ? "居家位置設定成功" : "設定提示"
                alert.informativeText = msg
                alert.runModal()
            }
        }
    }

    @objc private func handleClearHomeLocation() {
        LocationGatekeeper.shared.clearHomeLocation()
        reloadSettingsValues()
        onSettingsChanged?()
    }

    @objc private func handleSelectRadius() {
        guard let r = geofenceRadiusPopUp.selectedItem?.representedObject as? Double else { return }
        LocationGatekeeper.shared.geofenceRadius = r
        onSettingsChanged?()
    }

    @objc private func handleSelectInterval() {
        guard let sec = intervalPopUp.selectedItem?.representedObject as? Double else { return }
        if sec < 0 {
            // 自訂：游標移到同列的輸入欄，不開額外視窗
            customIntervalField.window?.makeFirstResponder(customIntervalField)
            return
        }
        onIntervalChanged?(sec)
        reloadSettingsValues()
        onSettingsChanged?()
    }

    @objc private func handleCustomIntervalEntered() {
        let text = customIntervalField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        // 0.5 分鐘 ~ 24 小時；無效輸入就還原成目前設定
        let mins = Double(text).flatMap { (0.5...1440).contains($0) ? $0 : nil }
        if let mins {
            onIntervalChanged?(mins * 60.0)
            onSettingsChanged?()
        }
        reloadSettingsValues()
        if mins == nil && !text.isEmpty { warn(intervalCaption, "沒有變更：請輸入 0.5 到 1440 分鐘。") }
        customIntervalField.window?.makeFirstResponder(nil)
    }

    @objc private func handleSelectStyle() {
        let tag = stylePopUp.selectedTag()
        if let style = DisplayStyle(rawValue: tag) {
            onStyleChanged?(style)
            onSettingsChanged?()
        }
    }

    @objc private func handlePaletteChanged() {
        PanelPalette.isVivid = palettePopUp.indexOfSelectedItem == 0
        func redraw(_ view: NSView) {
            view.needsDisplay = true
            view.subviews.forEach(redraw)
        }
        redraw(mainContainer)
    }

    @objc private func handleToggleHideWhenDisconnected() {
        let hide = (hideWhenDisconnectedCheckbox.state == .on)
        onHideWhenDisconnectedChanged?(hide)
        onSettingsChanged?()
    }

    @objc private func handleToggleHumidityAlert() {
        NotificationManager.shared.isHumidityAlertEnabled = (humidityAlertCheckbox.state == .on)
        reloadSettingsValues()
        onSettingsChanged?()
    }

    /// 上限需大於下限且皆在 0~100；輸入無效就還原成目前設定
    @objc private func handleHumidityThresholdEntered(_ sender: NSTextField) {
        let high = Int(humidityHighField.stringValue.trimmingCharacters(in: .whitespaces))
        let low = Int(humidityLowField.stringValue.trimmingCharacters(in: .whitespaces))
        var valid = false
        if let h = high, let l = low, (0...100).contains(h), (0...100).contains(l), l < h {
            NotificationManager.shared.humidityHigh = h
            NotificationManager.shared.humidityLow = l
            valid = true
        }
        reloadSettingsValues()
        if !valid { warn(sender === humidityHighField ? humidityHighCaption : humidityLowCaption, "沒有變更：請輸入 0 到 100，且上限要大於下限。") }
        humidityHighField.window?.makeFirstResponder(nil)
    }

    @objc private func handleToggleLowBatteryNotification() {
        NotificationManager.shared.isEnabled = (lowBatteryCheckbox.state == .on)
        onSettingsChanged?()
    }

    @objc private func handlePasteDiscordWebhook() {
        guard let url = DiscordWebhook.parse(pasteboard.string(forType: .string) ?? "") else {
            reloadDiscordRow()
            warn(discordCaption, "沒有變更：剪貼簿裡不是 Discord Webhook 網址。")
            return
        }
        sendDiscordTest(to: url)
    }

    @objc private func handleTestDiscordWebhook() {
        if let url = DiscordWebhook.url { sendDiscordTest(to: url) }
    }

    @objc private func handleRemoveDiscordWebhook() {
        DiscordWebhook.url = nil
        reloadDiscordRow()
    }

    @objc private func handleDiscordPushChanged() {
        guard let minutes = discordPushPopUp.selectedItem?.representedObject as? Int else { return }
        NotificationManager.shared.discordPushMinutes = minutes
    }

    /// 測試訊息送達才儲存網址，存下來的一定是能用的
    private func sendDiscordTest(to url: URL) {
        isTestingDiscord = true
        for button in [discordPasteButton, discordTestButton, discordRemoveButton] { button?.isEnabled = false }
        discordCaption?.stringValue = "傳送測試訊息中..."
        discordCaption?.textColor = .textSecondary
        DiscordWebhook.send(title: "MijiaTempBar 測試訊息", body: "看到這則訊息，代表通知可以傳到這個頻道。", to: url, waitForNetwork: false) { [weak self] failure in
            if failure == nil { DiscordWebhook.url = url }
            self?.isTestingDiscord = false
            self?.reloadDiscordRow()
            if let failure {
                self?.warn(self?.discordCaption, failure)
            } else {
                self?.discordCaption?.stringValue = "已送出測試訊息，請到 Discord 查看。"
            }
        }
    }

    @objc private func handleRetentionChanged() {
        guard let days = retentionPopUp?.selectedItem?.representedObject as? Int else { return }
        let old = HistoryManager.retentionDays
        guard days != old else { return }
        if days < old {
            // 縮短會刪掉較舊的紀錄，無法復原：先確認
            let alert = NSAlert()
            alert.messageText = "縮短歷史保存天數？"
            alert.informativeText = "超過 \(days) 天的紀錄會在下次更新時刪除，無法復原。"
            alert.addButton(withTitle: "縮短")
            alert.addButton(withTitle: "取消")
            alert.buttons[0].keyEquivalent = ""     // 會刪資料：按 Enter 預設是取消
            alert.buttons[1].keyEquivalent = "\r"
            guard alert.runModal() == .alertFirstButtonReturn else {
                retentionPopUp?.selectItem(at: DeviceHistory.retentionOptions.firstIndex(of: old) ?? 0)
                return
            }
        } else {
            coordinator?.historyRetentionExtended()  // 範圍變大：重新檢查更早的空白
        }
        HistoryManager.retentionDays = days
        mijiaLog("歷史保存天數改為 \(days) 天")
    }

    // MARK: - 裝置區塊 (每台一列，操作按鈕直接放在列上)
    private func addDevicesSection(at cursor: inout CGFloat) {
        let card = beginSection("裝置", at: &cursor)
        deviceCard = card
        buildDeviceRows(card)
        endSection(card, at: &cursor)
    }

    private func buildDeviceRows(_ card: SettingsSection) {
        card.subviews.forEach { $0.removeFromSuperview() }
        card.nextY = 4
        let devices = coordinator?.devices ?? []
        let primaryID = coordinator?.primaryID
        deviceRowIDs = devices.map(\.id)
        deviceRowCaptions = [:]

        func small(_ title: String, _ width: CGFloat, _ action: Selector, tag: Int) -> NSButton {
            let b = NSButton(title: title, target: self, action: action)
            b.bezelStyle = .rounded
            b.controlSize = .small
            b.font = NSFont.systemFont(ofSize: 11)
            b.frame.size = NSSize(width: width, height: 22)
            b.tag = tag
            return b
        }
        for (i, device) in devices.enumerated() {
            let isPrimary = device.id == primaryID
            var controls: [NSView] = []
            if devices.count > 1 && !isPrimary {
                controls.append(small("顯示在狀態列", 96, #selector(handleRowMakePrimary(_:)), tag: i))
            }
            controls.append(small("重新命名…", 78, #selector(handleRowRename(_:)), tag: i))
            controls.append(small("移除…", 56, #selector(handleRowRemove(_:)), tag: i))
            let star = devices.count > 1 && isPrimary ? " · 狀態列顯示中" : ""
            addRow(to: card, title: device.name + star, caption: deviceCaption(device.id), controls: controls)
            deviceRowCaptions[device.id] = card.lastCaption
        }
        let search = small("搜尋新裝置…", 96, #selector(handleSearchDevices), tag: -1)
        addRow(to: card, title: devices.isEmpty ? "尚未加入裝置" : "加入其他溫濕度計",
               caption: "掃描附近的裝置後勾選加入；移除裝置不會刪除它的歷史紀錄。", controls: [search])
    }

    private func deviceCaption(_ id: String) -> String {
        guard let state = coordinator?.state(for: id) else { return "" }
        guard let r = state.reading else { return state.status }
        return "\(DisplayRules.formatTemp(r.temperature))° · \(DisplayRules.formatHum(r.humidity))% · 電量 \(r.batteryPercent)% · \(state.status)"
    }

    /// 讀數或狀態改變只換文字：重建按鈕會讓鍵盤與 VoiceOver 的焦點消失
    func refreshDeviceCaption(_ id: String) {
        deviceRowCaptions[id]?.stringValue = deviceCaption(id)
    }

    /// 裝置清單改變時重建裝置列；高度改變時把下面的區塊一起移動
    func reloadDeviceSection() {
        guard let card = deviceCard else { return }
        let oldHeight = card.frame.height
        buildDeviceRows(card)
        card.frame.size.height = card.nextY + 4
        let delta = card.frame.height - oldHeight
        guard delta != 0 else { return }
        for v in settingsContentView.subviews where v !== card && v.frame.minY > card.frame.minY {
            v.frame.origin.y += delta
        }
        settingsContentView.frame.size.height = max(settingsContentView.frame.height + delta, 535)
    }

    private func rowDeviceID(_ sender: NSButton) -> String? {
        deviceRowIDs.indices.contains(sender.tag) ? deviceRowIDs[sender.tag] : nil
    }

    @objc private func handleRowMakePrimary(_ sender: NSButton) {
        if let id = rowDeviceID(sender) { coordinator?.setPrimary(id) }
    }

    @objc private func handleRowRename(_ sender: NSButton) {
        if let id = rowDeviceID(sender) { coordinator?.renameDevice(id) }
    }

    @objc private func handleRowRemove(_ sender: NSButton) {
        if let id = rowDeviceID(sender) { coordinator?.removeDevice(id) }
    }

    @objc private func handleSearchDevices() {
        coordinator?.openDeviceSearch()
    }

    // MARK: - 登入時自動啟動
    func reloadLaunchAtLogin() {
        guard let checkbox = launchAtLoginCheckbox else { return }
        let state = LoginItemManager.currentState()
        checkbox.state = state.isOn ? .on : .off
        launchAtLoginCaption?.stringValue = state.caption
        launchAtLoginCaption?.toolTip = state.caption
    }

    @objc private func handleToggleLaunchAtLogin() {
        let state = LoginItemManager.setEnabled(launchAtLoginCheckbox.state == .on)
        launchAtLoginCheckbox.state = state.isOn ? .on : .off
        launchAtLoginCaption?.stringValue = state.caption
        launchAtLoginCaption?.toolTip = state.caption
        if case .requiresApproval = state {
            LoginItemManager.openLoginItemsSettings()
        }
    }
}
