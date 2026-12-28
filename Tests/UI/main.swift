import AppKit

// 儀表板與設定頁的狀態測試：不顯示視窗、不搶焦點，資料都是虛構的

var failures = 0
func check(_ ok: Bool, _ name: String, line: Int = #line) {
    if !ok { failures += 1; print("✗ \(name) (main.swift:\(line))") }
}
func descendants(_ view: NSView) -> [NSView] { view.subviews.flatMap { [$0] + descendants($0) } }

NSApplication.shared.setActivationPolicy(.prohibited)
let gatekeeper = LocationGatekeeper.shared
gatekeeper.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "02:00:00:00:00:01") }
/// 路由器在背景讀：等判斷完 (最多 10 秒)
func waitForGateway() {
    let deadline = Date().addingTimeInterval(10)
    while gatekeeper.isReadingGateway, Date() < deadline { RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.01)) }
    check(!gatekeeper.isReadingGateway, "路由器沒有在時限內讀完")
}

let a = DeviceRecord(id: "00000000-0000-0000-0000-0000000000A1", name: "測試書房", kind: .stock)
let b = DeviceRecord(id: "00000000-0000-0000-0000-0000000000B2", name: "測試臥室", kind: .broadcast)
let coordinator = FakeCoordinator()
coordinator.devices = [a, b]
coordinator.primaryID = a.id
let dashboard = DashboardWindowController()
dashboard.coordinator = coordinator
dashboard.reloadDevices()
dashboard.switchTab(.settings)

// 沒有 Wi-Fi 名稱時打開開關：跳出說明後，開關要回到關閉
dashboard.wifiCheckbox.performClick(nil)
check(NSAlert.shown == ["請輸入有效的 Wi-Fi 名稱"], "沒有 Wi-Fi 名稱會說明")
check(!gatekeeper.isWiFiOnlyEnabled && dashboard.wifiCheckbox.state == .off, "沒有設定成功，開關不能停在開啟")

// 人在別的網路時輸入家裡的 Wi-Fi 名稱：不能把眼前的路由器當成家裡的
CWWiFiClient.currentSSID = "Example-Office"
gatekeeper.setTargetWiFi(ssid: "Example-Home")
waitForGateway()
check(gatekeeper.homeGatewayMAC == nil && !gatekeeper.isInHomeArea, "在別的網路設定時不綁定目前的路由器")
CWWiFiClient.currentSSID = "Example-Home"
gatekeeper.setTargetWiFi(ssid: "Example-Home")
waitForGateway()
check(gatekeeper.homeGatewayMAC != nil && gatekeeper.isInHomeArea, "連著指定網路時綁定路由器")

// 關掉「同時比對路由器 MAC」：重新載入設定後仍是關的，且名稱不符就停機；地理圍欄用的路由器不清掉
dashboard.wifiBindGatewayCheckbox.performClick(nil)
waitForGateway()
dashboard.reloadSettingsValues()
waitForGateway()
check(dashboard.wifiBindGatewayCheckbox.state == .off, "路由器比對可以關掉")
CWWiFiClient.currentSSID = "Example-Office"
gatekeeper.checkCurrentStatus()
waitForGateway()
check(!gatekeeper.isInHomeArea && gatekeeper.homeGatewayMAC != nil, "關掉後只看 Wi-Fi 名稱")
dashboard.wifiBindGatewayCheckbox.performClick(nil)
waitForGateway()
check(gatekeeper.isInHomeArea && dashboard.wifiBindGatewayCheckbox.state == .on, "再打開就立刻用路由器判斷")
dashboard.wifiBindGatewayCheckbox.performClick(nil)
waitForGateway()
gatekeeper.homeGatewayMAC = nil
CWWiFiClient.currentSSID = "Example-Home"
gatekeeper.setTargetWiFi(ssid: "Example-Home")
waitForGateway()
check(gatekeeper.isInHomeArea && gatekeeper.homeGatewayMAC == nil, "關掉時不記住目前的路由器")
dashboard.wifiBindGatewayCheckbox.performClick(nil)
waitForGateway()
gatekeeper.clearWiFiSettings()
waitForGateway()

// 停機中的說明不能用「正常」的綠色
UserDefaults.standard.values = ["GeofenceEnabled": true, "HomeGatewayMAC": "02:00:00:00:00:02"]
gatekeeper.checkCurrentStatus()
waitForGateway()
dashboard.updatePresenceStatus()
let badge = dashboard.presenceStatusBadge!
check(badge.stringValue.contains("暫停讀取"), "離家時寫明暫停")
check(badge.textColor == .statusAttention, "停機用橘色")
check(dashboard.wifiGatewayInfoLabel.stringValue.contains("02:00:00:00:00:01"), "設定頁顯示讀到的路由器")

// 讀不到位置而暫停：要說明原因與怎麼處理，不能只說不在家
UserDefaults.standard.values = ["GeofenceEnabled": true, "HomeLatitude": 10.0, "HomeLongitude": 20.0]
gatekeeper.checkCurrentStatus()
waitForGateway()
dashboard.updatePresenceStatus()
check(badge.stringValue.contains("讀不到目前位置") && badge.stringValue.contains("系統設定"), "說明讀不到位置：\(badge.stringValue)")

// 狀態更新只改文字，不重建按鈕 (重建會讓鍵盤與 VoiceOver 的焦點消失)
func rowButtons() -> [NSView] { descendants(dashboard.deviceCard!).filter { $0 is NSButton } }
let before = rowButtons()
coordinator.states[a.id] = DeviceState().withStatus("更新數據連線中...", reachable: nil)
dashboard.deviceStateChanged(a.id)
check(rowButtons() == before, "狀態更新不重建裝置列按鈕")
check(descendants(dashboard.deviceCard!).contains { ($0 as? NSTextField)?.stringValue == "更新數據連線中..." }, "裝置列顯示新狀態")

// 新讀數進來時，滑鼠停著的提示要留著
let start = Date().addingTimeInterval(-19 * 300)
let points = (0..<20).map {
    HistoryPoint(timestamp: start.addingTimeInterval(Double($0) * 300), temperature: 24 + Double($0) / 10, humidity: 50, voltage: 3, batteryPercent: 80)
}
let chart = ChartView(frame: NSRect(x: 0, y: 0, width: 710, height: 370))
func picture() -> Data {
    let rep = chart.bitmapImageRepForCachingDisplay(in: chart.bounds)!
    chart.cacheDisplay(in: chart.bounds, to: rep)
    return rep.tiffRepresentation!
}
chart.updatePoints(points)
let plain = picture()
let mouse = NSEvent.mouseEvent(with: .mouseMoved, location: NSPoint(x: 300, y: 150), modifierFlags: [], timestamp: 0,
                               windowNumber: 0, context: nil, eventNumber: 0, clickCount: 0, pressure: 0)!
chart.mouseMoved(with: mouse)
check(picture() != plain, "滑鼠停在圖上會顯示提示")
// 圖表右端是現在，每次更新都會動一點：跟滑鼠移開後的同一張圖比，不跟更新前的比
chart.updatePoints(points)
let updated = picture()
chart.mouseExited(with: mouse)
check(picture() != updated, "資料更新後提示仍在")
chart.mouseMoved(with: mouse)
chart.updatePoints(Array(points.suffix(2)))
let kept = picture()
chart.mouseExited(with: mouse)
check(picture() == kept, "那一筆已不在範圍內就收起提示")

// 狀態列數字跟著狀態列的深淺，不跟 App 的外觀 (淺色模式配深色桌布時狀態列是深的)
func brightness(of image: NSImage, on look: NSAppearance.Name) -> CGFloat {
    let view = NSImageView(frame: NSRect(origin: .zero, size: image.size))
    view.image = image
    view.appearance = NSAppearance(named: look)
    let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
    view.cacheDisplay(in: view.bounds, to: rep)
    var total: CGFloat = 0, count: CGFloat = 0
    for x in rep.pixelsWide * 32 / Int(image.size.width)..<rep.pixelsWide {  // 膠囊右邊的數字
        for y in 0..<rep.pixelsHigh {
            if let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB), c.alphaComponent > 0.9 { total += c.brightnessComponent; count += 1 }
        }
    }
    return total / max(count, 1)
}
for app in [NSAppearance.Name.aqua, .darkAqua] {
    NSApp.appearance = NSAppearance(named: app)
    let image = StatusItemRenderer.makeStatsBadgeImage(temp: "24.6°", hum: "58%")
    check(brightness(of: image, on: .darkAqua) > 0.8, "深色狀態列用淺色數字 (App: \(app.rawValue))")
    check(brightness(of: image, on: .aqua) < 0.3, "淺色狀態列用深色數字 (App: \(app.rawValue))")
}
NSApp.appearance = nil

// 深淺兩種外觀下，文字對兩種底色的對比都要有 4.5:1
func luminance(_ color: NSColor) -> CGFloat {
    let c = color.usingColorSpace(.sRGB)!
    func linear(_ v: CGFloat) -> CGFloat { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
    return 0.2126 * linear(c.redComponent) + 0.7152 * linear(c.greenComponent) + 0.0722 * linear(c.blueComponent)
}
let inks: [(String, NSColor)] = [("溫度", .metricTemperature), ("濕度", .metricHumidity), ("電量", .metricBattery), ("低電量", .metricWarning),
                                 ("注意", .statusAttention), ("主要文字", .textPrimary), ("次要文字", .textSecondary)]
check(PanelPalette.isVivid, "預設用鮮豔配色")
for vivid in [true, false] {
PanelPalette.isVivid = vivid
for look in [NSAppearance.Name.aqua, .darkAqua] {
    NSAppearance(named: look)!.performAsCurrentDrawingAppearance {
        for (name, ink) in inks {
            for paper in [NSColor.pageFill, .metricSurface] {
                let (x, y) = (luminance(ink), luminance(paper))
                let ratio = (max(x, y) + 0.05) / (min(x, y) + 0.05)
                check(ratio >= 4.5, "\(name)對比 \(ratio) (\(look.rawValue)，\(vivid ? "鮮豔" : "柔和"))")
            }
        }
    }
}
}
PanelPalette.isVivid = true

// 狀態列五種樣式都不用表情符號，而且都有 VoiceOver 名稱
let trayButton = NSStatusBarButton(frame: NSRect(x: 0, y: 0, width: 120, height: 24))
for raw in 0...4 {
    StatusItemRenderer.apply(style: DisplayStyle(rawValue: raw)!, temp: 24.6, hum: 58, to: trayButton)
    check(!trayButton.title.unicodeScalars.contains { $0.properties.isEmojiPresentation || $0.value == 0xFE0F }, "樣式 \(raw) 不用表情符號")
    check(trayButton.accessibilityLabel() == "溫度 24.6 度，濕度 58%", "樣式 \(raw) 有 VoiceOver 名稱")
}
StatusItemRenderer.apply(style: .statsBadge, temp: nil, hum: nil, to: trayButton)
check(trayButton.accessibilityLabel() == "連不到溫濕度計", "連不到時 VoiceOver 要說明")
StatusItemRenderer.apply(style: .statsBadge, temp: nil, hum: nil, offline: "電腦藍牙已關閉", to: trayButton)
check(trayButton.accessibilityLabel() == "電腦藍牙已關閉", "VoiceOver 唸真正的原因")
StatusItemRenderer.showText("尚未加入裝置", on: trayButton)
check(trayButton.accessibilityLabel() == "尚未加入裝置" && trayButton.image == nil, "換回文字時不留舊名稱與舊圖")

// 過場：只在面板開著、看得見的內容真的變了才動；快速連續切換後畫面是最後選的那台
func reading(_ t: Double, _ h: Double) -> DeviceState {
    DeviceState(reading: SensorReading(temperature: t, humidity: h, batteryPercent: 80, voltage: 2.98, rssi: -60, deviceName: "",
                                       lastUpdated: Date(), mode: "", isBroadcast: false), reachable: true, status: "已連線", cached: false)
}
let tempCard = dashboard.tempValueLabel.superview!, humCard = dashboard.humValueLabel.superview!
func moves(_ view: NSView) -> Bool { view.layer?.animation(forKey: kCATransition) != nil }
func settle() { for v in [tempCard, humCard, dashboard.chartView!, dashboard.mainContainer!] { v.wantsLayer = true; v.layer?.removeAllAnimations() } }
coordinator.states = [a.id: reading(20, 50), b.id: reading(30, 60)]
dashboard.selectDevice(a.id)
dashboard.deviceStateChanged(a.id)
settle()
coordinator.states[a.id] = reading(21, 50)
dashboard.deviceStateChanged(a.id)
check(!moves(tempCard), "面板沒開著時不動")
let whenVisible = Motion.isAllowed
Motion.isAllowed = { _ in true }
coordinator.states[a.id] = reading(22, 50)
dashboard.deviceStateChanged(a.id)
check(moves(tempCard) && !moves(humCard), "只有變了的卡片會動")
settle()
dashboard.deviceStateChanged(a.id)
check(!moves(tempCard) && !moves(dashboard.chartView), "內容沒變就不動")
HistoryManager.forDevice(a.id).addPoint(temp: 22, hum: 50, volt: 2.98, battery: 80, at: Date().addingTimeInterval(1))
dashboard.deviceStateChanged(a.id)
check(moves(dashboard.chartView) && !moves(tempCard), "圖表多一筆時只有圖表會動")
coordinator.states[a.id] = DeviceState(reading: reading(22, 50).reading!, reachable: false, status: "連不到裝置", cached: false)
dashboard.deviceStateChanged(a.id)
check(moves(dashboard.statusDotLabel), "連不到裝置時狀態會動")
for i in [1, 0, 1] {
    dashboard.devicePopUp.selectItem(at: i)
    _ = dashboard.devicePopUp.sendAction(dashboard.devicePopUp.action, to: dashboard)
}
check(moves(dashboard.mainContainer) && dashboard.tempValueLabel.stringValue.hasPrefix("30.0"), "連按切換後是最後選的那台")
dashboard.rangePopUp.selectItem(at: 0)
_ = dashboard.rangePopUp.sendAction(dashboard.rangePopUp.action, to: dashboard)
check(moves(dashboard.chartView) && dashboard.chartView.timeRange == 6 * 3600, "換時間範圍時圖表會動且立刻生效")
Motion.isAllowed = whenVisible

// VoiceOver：設定頁每個控制項都有名稱，同名按鈕要分得出是哪一列；圖表會唸出範圍
for control in descendants(dashboard.settingsContentView) where control is NSSwitch || control is NSPopUpButton || (control as? NSTextField)?.isEditable == true {
    check(control.accessibilityLabel()?.isEmpty == false, "設定頁控制項沒有名稱：\(control.className)")
}
let removeHelp = rowButtons().filter { ($0 as? NSButton)?.title == "移除…" }.map { $0.accessibilityHelp() ?? "" }
check(removeHelp.count == 2 && removeHelp[0].hasPrefix(a.name) && removeHelp[1].hasPrefix(b.name), "「移除…」分得出是哪一台")
for control in [dashboard.devicePopUp, dashboard.rangePopUp, dashboard.topSegmentedControl, dashboard.chartSegmentedControl] as [NSView] {
    check(control.accessibilityLabel()?.isEmpty == false, "儀表板控制項沒有名稱")
}
chart.updatePoints(points)
check(chart.accessibilityValue() as? String == "溫度 24.0 到 25.9 度，濕度 50 到 50%，共 20 筆", "圖表唸出範圍")

// 搜尋視窗：Esc 可關閉；沒勾選就不能按「加入所選」 (換成不會顯示的視窗)
final class HiddenPanel: NSPanel {
    override func makeKeyAndOrderFront(_ sender: Any?) {}
    override func orderFront(_ sender: Any?) {}
    override var isVisible: Bool { true }
}
let search = DeviceSearchWindowController(duration: 20) { [] }
let panel = HiddenPanel(contentRect: search.window!.frame, styleMask: [.titled], backing: .buffered, defer: true)
let searchView = search.window!.contentView!
search.window!.contentView = NSView()
panel.contentView = searchView
search.window = panel
func searchButton(_ title: String) -> NSButton? { descendants(searchView).compactMap { $0 as? NSButton }.first { $0.title.hasPrefix(title) } }
search.showSearching()
check(searchButton("取消")?.keyEquivalent == "\u{1b}", "搜尋中按 Esc 可取消")
search.finish([DiscoveredDevice(id: "C1", name: "LYWSD03MMC", kind: .stock, rssi: -48, measurement: nil),
               DiscoveredDevice(id: "C2", name: "ATC_000001", kind: .broadcast, rssi: -70, measurement: nil)])
check(searchButton("加入所選")?.isEnabled == false, "沒勾選不能按加入")
searchButton("LYWSD03MMC")?.performClick(nil)
check(searchButton("加入所選")?.isEnabled == true, "勾選後可以按加入")

// 輸入無效時要說明，下一次有效輸入後說明換回平常的
func enter(_ text: String, in field: NSTextField) { field.stringValue = text; _ = field.sendAction(field.action, to: field.target) }
var intervals: [Double] = []
dashboard.onIntervalChanged = { intervals.append($0) }
enter("0", in: dashboard.customIntervalField)
check(intervals.isEmpty && dashboard.intervalCaption!.stringValue.contains("0.5 到 1440"), "間隔無效時說明範圍")
enter("3", in: dashboard.customIntervalField)
check(intervals == [180] && dashboard.intervalCaption!.textColor == .textSecondary, "有效輸入後收起說明")
let highBefore = NotificationManager.shared.humidityHigh
enter("5", in: dashboard.humidityHighField)
check(NotificationManager.shared.humidityHigh == highBefore && dashboard.humidityHighCaption!.stringValue.contains("沒有變更"), "上限低於下限時說明")

// Discord：測試訊息送達才儲存網址，警示會另外傳過去 (用測試專用的剪貼簿，不連網)
DiscordWebhook.makeConfiguration = {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [FakeDiscord.self]
    return configuration
}
let pasteboard = NSPasteboard(name: NSPasteboard.Name("mijia-tests-\(UUID().uuidString)"))
dashboard.pasteboard = pasteboard
func waitUntil(_ done: () -> Bool) {
    let deadline = Date().addingTimeInterval(10)
    while !done(), Date() < deadline { RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.01)) }
}
func paste(_ text: String) {
    pasteboard.clearContents()
    pasteboard.setString(text, forType: .string)
    dashboard.discordPasteButton.performClick(nil)
    waitUntil { dashboard.discordPasteButton.isEnabled }
}
let hook = "https://discord.com/api/webhooks/" + "123/fake-token"
check(!dashboard.discordTestButton.isEnabled && !dashboard.discordRemoveButton.isEnabled, "還沒連接時不能測試或移除")
paste("https://example.com/api/webhooks/123/x")
check(FakeDiscord.requests.isEmpty && DiscordWebhook.url == nil && dashboard.discordCaption!.stringValue.contains("沒有變更"), "不是 Discord 網址時不連網也不儲存")
FakeDiscord.status = 404
paste(hook)
check(FakeDiscord.requests.count == 1 && DiscordWebhook.url == nil && dashboard.discordCaption!.stringValue.contains("失效"), "被 Discord 拒絕時不儲存")
FakeDiscord.status = nil
paste(hook)
check(DiscordWebhook.url == nil && dashboard.discordCaption!.stringValue.contains("無法連線"), "斷線時說明")
FakeDiscord.status = 307
let beforeRedirect = FakeDiscord.requests.count
paste(hook)
check(FakeDiscord.requests.count == beforeRedirect + 1 && DiscordWebhook.url == nil, "不跟隨轉址")
FakeDiscord.status = 204
paste(hook)
check(DiscordWebhook.url?.absoluteString == hook && dashboard.discordRemoveButton.isEnabled, "測試訊息送達後儲存")
check(FakeDiscord.requests.last.map { $0.url == hook && $0.method == "POST" && $0.content.contains("測試訊息") } == true, "測試訊息的內容")
check(!descendants(dashboard.settingsContentView).contains { ($0 as? NSTextField)?.stringValue.contains("fake-token") == true }, "畫面不顯示網址")
FakeDiscord.holds = true
dashboard.discordTestButton.performClick(nil)
waitUntil { FakeDiscord.held != nil }
dashboard.reloadSettingsValues()
check(!dashboard.discordPasteButton.isEnabled && !dashboard.discordTestButton.isEnabled && !dashboard.discordRemoveButton.isEnabled
      && dashboard.discordCaption!.stringValue.contains("傳送"), "測試途中重新載入設定，按鈕仍停用")
FakeDiscord.holds = false
FakeDiscord.held?.respond()
FakeDiscord.held = nil
waitUntil { dashboard.discordTestButton.isEnabled }
check(dashboard.discordRemoveButton.isEnabled && dashboard.discordCaption!.stringValue.contains("已送出"), "「測試」完成後恢復")
// 定時傳讀數：連接後預設每小時，同一時段每台只傳一次
let normal = SensorReading(temperature: 23.98, humidity: 52, batteryPercent: 87, voltage: 2.9, rssi: nil, deviceName: a.name, lastUpdated: Date(), mode: "測試")
func choosePush(_ minutes: Int) {
    dashboard.discordPushPopUp.selectItem(at: ReadingPushPolicy.intervalMinutes.firstIndex(of: minutes)!)
    _ = dashboard.discordPushPopUp.sendAction(dashboard.discordPushPopUp.action, to: dashboard.discordPushPopUp.target)
}
func requestsAfter(_ work: () -> Void) -> [String] {
    let before = FakeDiscord.requests.count
    work()
    RunLoop.main.run(until: Date().addingTimeInterval(0.4))
    return FakeDiscord.requests.dropFirst(before).map(\.content)
}
check(dashboard.discordPushPopUp.isEnabled && dashboard.discordPushPopUp.titleOfSelectedItem == "每 1 小時", "連接後可選間隔，預設每小時")
choosePush(720)  // 測試剛好跨過時段的機會最小
var pushed = requestsAfter { for d in [a, a, b] { NotificationManager.shared.checkReading(normal, deviceID: d.id, deviceName: d.name) } }
check(pushed.count == 2 && pushed.contains { $0.contains(a.name) && $0.contains("溫度 24.0°C｜濕度 52%｜電量 87%") } && pushed.contains { $0.contains(b.name) }, "每台裝置每個時段傳一次讀數")
// 不在範圍內：持續 5 分鐘才通知，再連上前只通知一次；連上後馬上繼續傳讀數
let seen = Date(timeIntervalSince1970: 1_700_000_000)
func presence(_ uptime: TimeInterval, missing: Bool = true) {
    NotificationManager.shared.checkPresence(deviceID: a.id, deviceName: a.name, lastSeen: seen, missing: missing, uptime: uptime)
}
func readA() { NotificationManager.shared.checkReading(normal, deviceID: a.id, deviceName: a.name) }
pushed = requestsAfter { presence(0); presence(299); readA(); presence(301); presence(600); presence(601, missing: false); presence(602); presence(901) }
check(pushed.isEmpty, "偶爾逾時、中間有連上就重新計時")
FakeDiscord.status = 500
pushed = requestsAfter { presence(902); presence(903) }
check(pushed.count == 1, "傳送中不重複通知")
FakeDiscord.status = 204
pushed = requestsAfter { presence(1201) }
check(pushed.isEmpty, "沒送達時隔 5 分鐘再試")
pushed = requestsAfter { presence(1202) }
check(pushed.count == 1 && pushed[0].contains("\(a.name) - 不在範圍內") && pushed[0].contains("最後連線時間：<t:1700000000:f>"), "持續連不到時通知，附最後連線時間")
pushed = requestsAfter { presence(1502); presence(9999) }
check(pushed.isEmpty, "已送達就不再重複通知")
pushed = requestsAfter { readA(); readA() }
check(pushed.count == 1 && pushed[0].contains("溫度 24.0°C"), "回到範圍後馬上傳一次讀數，之後照時段")
choosePush(0)
pushed = requestsAfter { presence(20000); presence(20300) }
check(pushed.isEmpty, "定時傳送關閉時不通知離開範圍")
UserDefaults.standard.removeObject(forKey: DeviceKeys.discordPushDates)
pushed = requestsAfter { NotificationManager.shared.checkReading(normal, deviceID: a.id, deviceName: a.name) }
check(pushed.isEmpty && NotificationManager.shared.discordPushMinutes == 0, "選「關閉」就不傳讀數")
let low = SensorReading(temperature: 24, humidity: 50, batteryPercent: 10, voltage: 2.5, rssi: nil, deviceName: a.name, lastUpdated: Date(), mode: "測試")
var sent = FakeDiscord.requests.count
NotificationManager.shared.checkReading(low, deviceID: a.id, deviceName: a.name)
waitUntil { FakeDiscord.requests.count > sent }
check(FakeDiscord.requests.count == sent + 1 && FakeDiscord.requests.last!.content.contains("\(a.name) - 低電量提醒"), "低電量警示傳到 Discord")
FakeDiscord.holds = true
NotificationManager.shared.checkReading(low, deviceID: "queued", deviceName: b.name)
waitUntil { FakeDiscord.held != nil }
RunLoop.main.run(until: Date().addingTimeInterval(0.1))  // 讓前面請求的結束通知先處理完
let stoppedBefore = FakeDiscord.stopped
dashboard.discordRemoveButton.performClick(nil)
waitUntil { FakeDiscord.stopped > stoppedBefore }
check(FakeDiscord.stopped == stoppedBefore + 1, "移除時取消還沒送出的警示")
FakeDiscord.holds = false
check(DiscordWebhook.url == nil && !dashboard.discordTestButton.isEnabled && !dashboard.discordPushPopUp.isEnabled, "移除後停用")
choosePush(60)
sent = FakeDiscord.requests.count
NotificationManager.shared.checkReading(low, deviceID: b.id, deviceName: b.name)
RunLoop.main.run(until: Date().addingTimeInterval(0.3))
check(FakeDiscord.requests.count == sent, "移除後不再傳送")
pasteboard.releaseGlobally()
if let path = ProcessInfo.processInfo.environment["SETTINGS_PNG"], let view = dashboard.settingsContentView,
   let image = view.bitmapImageRepForCachingDisplay(in: view.bounds) {
    view.cacheDisplay(in: view.bounds, to: image)
    try? image.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
}

// 面板配色：選了就記住，並要求整個面板重畫
final class RedrawProbe: NSView {  // needsDisplay 在離屏時讀回來一律是 false，改記有沒有被要求
    var asked = false
    override var needsDisplay: Bool { didSet { asked = true } }
}
let probe = RedrawProbe()
dashboard.chartView.superview!.addSubview(probe)
func choosePalette(_ index: Int) -> CGFloat {
    probe.asked = false
    dashboard.palettePopUp.selectItem(at: index)
    _ = dashboard.palettePopUp.sendAction(dashboard.palettePopUp.action, to: dashboard.palettePopUp.target)
    check(probe.asked, "換配色後圖表頁要重畫")
    return NSColor.metricBattery.usingColorSpace(.sRGB)!.saturationComponent
}
check(dashboard.palettePopUp.titleOfSelectedItem == "鮮豔", "選單顯示預設配色")
func panelPicture() -> [Data] {
    [dashboard.humTrack!, dashboard.statusDotLabel!].map { view in
        let image = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: image)
        return image.tiffRepresentation!
    }
}
let vividPicture = panelPicture()
let soft = choosePalette(1), softSaved = !PanelPalette.isVivid
check(zip(vividPicture, panelPicture()).allSatisfy { $0 != $1 }, "刻度軌與狀態文字畫出來的顏色真的變了")
dashboard.palettePopUp.selectItem(at: 0)
dashboard.reloadSettingsValues()
check(dashboard.palettePopUp.titleOfSelectedItem == "柔和", "設定頁載入已存的配色")
let vivid = choosePalette(0)
check(softSaved && PanelPalette.isVivid && vivid > soft + 0.3, "鮮豔的彩度明顯高於柔和")
probe.removeFromSuperview()

check(dashboard.selectedDeviceID == b.id && !dashboard.exportButton.isEnabled && dashboard.refreshButton.toolTip != nil,
      "沒有紀錄時不能匯出；不能手動更新時說明原因")

// 面板關著時新讀數不更新畫面，打開時要是最新的 (包含設定頁每台裝置的說明)
dashboard.isShown = { false }
coordinator.states[a.id] = reading(11, 41)
coordinator.states[b.id] = reading(12, 42)
let hiddenText = dashboard.tempValueLabel.stringValue
dashboard.deviceStateChanged(a.id)
dashboard.deviceStateChanged(b.id)
check(dashboard.tempValueLabel.stringValue == hiddenText, "面板關著時不更新畫面")
dashboard.prepareToShow()
check(dashboard.selectedDeviceID == coordinator.primaryID && dashboard.tempValueLabel.stringValue.hasPrefix("11.0"), "打開時是主裝置的最新讀數")
check(dashboard.deviceRowCaptions[a.id]!.stringValue.contains("41%") && dashboard.deviceRowCaptions[b.id]!.stringValue.contains("42%"), "打開時裝置列也是最新的")
coordinator.globalStatus = "藍牙已關閉"
dashboard.adapterStatusChanged()
check(!dashboard.statusDotLabel.stringValue.contains("藍牙已關閉"), "面板關著時藍牙狀態變了也不重畫")
dashboard.prepareToShow()
check(dashboard.statusDotLabel.stringValue.contains("藍牙已關閉"), "打開時是目前的藍牙狀態")
dashboard.isShown = { true }
coordinator.globalStatus = nil
dashboard.adapterStatusChanged()
check(!dashboard.statusDotLabel.stringValue.contains("藍牙已關閉"), "面板開著時藍牙恢復立刻更新")

print("介面狀態測試失敗 \(failures) 項")
exit(failures == 0 ? 0 : 1)
