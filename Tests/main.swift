import Foundation

// 純邏輯測試 (不需要 AppKit / CoreBluetooth)：./test_mac.sh 編譯執行。測試數據與 Linux 版 linux/tests 相同。

var failures = 0
var passed = 0

func check(_ condition: @autoclosure () -> Bool, _ message: String, file: String = #file, line: Int = #line) {
    if condition() {
        passed += 1
    } else {
        failures += 1
        print("✗ \(message) (\(URL(fileURLWithPath: file).lastPathComponent):\(line))")
    }
}

func hex(_ s: String) -> Data {
    var data = Data()
    var i = s.startIndex
    while i < s.endIndex {
        let j = s.index(i, offsetBy: 2)
        data.append(UInt8(s[i..<j], radix: 16)!)
        i = j
    }
    return data
}

let A = "AAAAAAAA-0000-4000-8000-000000000001"
// 子程序：模擬正常結束程式，看還沒寫的讀數有沒有存進檔案
if let i = CommandLine.arguments.firstIndex(of: "--exit-save") {
    let h = HistoryManager.forDevice(A, in: URL(fileURLWithPath: CommandLine.arguments[i + 1]))
    h.addPoint(temp: 20, hum: 50, volt: 3, battery: 100)
    h.addPoint(temp: 21, hum: 50, volt: 3, battery: 100)
    HistoryManager.flush()  // main.swift 的 applicationWillTerminate 只做這件事
    exit(0)
}
let B = "11111111-2222-3333-4444-555555555555"

// MARK: - 解析
do {
    let m = AdvertisementParser.parseStockGATT(hex("1b09203c0b"))!
    check(m.temperature == 23.31 && m.humidity == 32 && m.voltage == 2.876 && m.batteryPercent == 86, "原廠 GATT 實機數據")
    check(AdvertisementParser.parseStockGATT(hex("f3fd50b80b"))!.temperature == -5.25, "原廠 GATT 負溫度")
    check(AdvertisementParser.parseStockGATT(hex("1b0920")) == nil, "原廠 GATT 長度不足")
    check(AdvertisementParser.batteryFromVoltage(2.6) == 55, "電壓換算電量")

    let mac = hex("a4c138000001")
    var atc = mac; atc.append(hex("00eb2d57" + "0b86" + "01"))   // 23.5°C 45% 87% 2950mV
    let a = AdvertisementParser.parseEnvironmental(atc)!
    check(a.temperature == 23.5 && a.humidity == 45 && a.batteryPercent == 87 && a.voltage == 2.95 && a.mode == AdvertisementParser.modeATC, "ATC1441")

    var pvvx = Data(mac.reversed()); pvvx.append(hex("000a" + "0014" + "860b" + "57" + "0105"))  // 25.60°C 51.20%
    let p = AdvertisementParser.parseEnvironmental(pvvx)!
    check(p.temperature == 25.6 && p.humidity == 51.2 && p.mode == AdvertisementParser.modePVVX, "pvvx 不被誤判為 ATC")
    atc[9] = 0xFF; pvvx[12] = 0xFF  // 廣播可偽造：電量不超過 100%
    check(AdvertisementParser.parseEnvironmental(atc)?.batteryPercent == 100, "ATC1441 電量上限 100")
    check(AdvertisementParser.parseEnvironmental(pvvx)?.batteryPercent == 100, "pvvx 電量上限 100")
    check(AdvertisementParser.parseEnvironmental(Data(repeating: 0xff, count: 13)) == nil, "廣播亂碼")

    let bt = AdvertisementParser.parseBTHome(hex("40" + "0001" + "015a" + "022909" + "03d711" + "0c860b"))!
    check(bt.temperature == 23.45 && bt.humidity == 45.67 && bt.batteryPercent == 90 && bt.voltage == 2.95, "BTHome v2")
    let bt2 = AdvertisementParser.parseBTHome(hex("40" + "45eb00" + "2e2d"))!
    check(bt2.temperature == 23.5 && bt2.humidity == 45 && bt2.batteryPercent == 100, "BTHome 替代物件")
    check(AdvertisementParser.parseBTHome(hex("40" + "022909" + "03d711" + "ff0102"))?.humidity == 45.67, "BTHome 遇未知物件停止")
    check(AdvertisementParser.parseBTHome(hex("41" + "022909" + "03d711")) == nil, "BTHome 加密封包忽略")
    check(AdvertisementParser.parseBTHome(hex("40" + "015a" + "022909")) == nil, "BTHome 缺濕度")
}

// MARK: - 退避與排程
do {
    check(Backoff.retryDelay(failures: 1, interval: 300) == 60, "退避 1 次")
    check(Backoff.retryDelay(failures: 2, interval: 30) == 30, "退避不超過間隔")
    check(Backoff.retryDelay(failures: 3, interval: 300) == 300, "退避 3 次")
    check(Backoff.retryDelay(failures: 5, interval: 300) == 900, "退避 5 次")
    check(Backoff.retryDelay(failures: 6, interval: 3600) == 3600, "退避不短於間隔")
    check(Backoff.connectTimeout(failures: 2) == 20 && Backoff.connectTimeout(failures: 3) == 8, "連線逾時")

    let now = Date(timeIntervalSince1970: 100)
    let d = { (s: Double) in Date(timeIntervalSince1970: s) }
    check(Backoff.pickNextDue(due: [:], order: [], now: now, maxWait: 60) == (nil, 60), "沒有裝置")
    check(Backoff.pickNextDue(due: [A: d(90), B: d(50)], order: [A, B], now: now).id == A, "到期依優先順序")
    check(Backoff.pickNextDue(due: [A: d(90), B: d(50)], order: [B, A], now: now).id == B, "到期依優先順序 2")
    check(Backoff.pickNextDue(due: [A: d(130), B: d(110)], order: [A, B], now: now, maxWait: 60) == (nil, 10), "等最早到期")
    check(Backoff.pickNextDue(due: [A: d(1000)], order: [A], now: now, maxWait: 60) == (nil, 60), "等待上限")
    check(Backoff.dueAfterIntervalChange(lastSuccess: nil, interval: 300, now: d(1000)) == d(1000), "改間隔：沒成功過")
    check(Backoff.dueAfterIntervalChange(lastSuccess: d(900), interval: 300, now: d(1000)) == d(1200), "改間隔：重新起算")
    check(Backoff.isBroadcastStale(lastSeen: d(800), interval: 30, now: d(1000)), "廣播過期 (最少 2 分鐘)")
    check(!Backoff.isBroadcastStale(lastSeen: d(900), interval: 30, now: d(1000)), "廣播未過期")
}

// MARK: - 裝置清單
do {
    let a = DeviceRecord(id: A, name: "客廳", kind: .stock)
    let b = DeviceRecord(id: B, name: "臥室", kind: .broadcast)
    check(DeviceList.parse(DeviceList.serialize([a, b])) == [a, b], "清單往返")
    let messy: [Any] = [["id": A.lowercased(), "name": "客廳", "kind": "stock"], ["id": A, "name": "重複", "kind": "stock"],
                        ["id": "", "name": "空", "kind": "stock"], ["id": B, "name": "x", "kind": "unknown"], "壞的"]
    check(DeviceList.parse(messy) == [a], "丟棄格式錯誤與重複")
    check(DeviceList.parse([["id": A, "name": "  ", "kind": "stock"]]).first?.name == "溫濕度計 1", "空白名稱給預設")
    check(DeviceList.defaultName(existing: [DeviceRecord(id: A, name: "溫濕度計 1", kind: .stock)]) == "溫濕度計 2", "預設名稱編號")
    check(DeviceList.fileID("A4:C1:38:00:00:01") == "A4C138000001" && DeviceList.fileID("../..") == "unknown", "安全檔名")
    check((try? DeviceList.rename([a], id: A, to: "   ")) == nil, "空白名稱拒絕")
    check((try? DeviceList.cleanName(String(repeating: "字", count: 25))) == nil, "名稱過長拒絕")
    check(DeviceList.resolvePrimary([a, b], "missing") == A && DeviceList.resolvePrimary([], A) == nil, "主裝置解析")
}

// MARK: - 遷移與裝置儲存
do {
    let dir = testRoot.appendingPathComponent("migrate", isDirectory: true)
    try! FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    let legacy = dir.appendingPathComponent("history.json")
    try! Data("[]".utf8).write(to: legacy)
    let lowDate = Date(timeIntervalSince1970: 1234)
    let store = MemoryStore([DeviceKeys.legacyTarget: A.lowercased(), DeviceKeys.legacyLowBattery: lowDate])
    let ds = DeviceStore(store: store, historyDir: dir.appendingPathComponent("history"), legacyHistory: legacy)
    check((try? Migration.run(store: store, deviceStore: ds, logFile: AppPaths.logFile)) == true, "執行遷移")
    check(ds.devices.map(\.id) == [A] && ds.primaryID == A, "舊目標成為主裝置")
    check(FileManager.default.fileExists(atPath: ds.historyURL(for: A).path), "舊歷史已複製")
    check(FileManager.default.fileExists(atPath: legacy.path), "舊歷史保留")
    check(store.data[DeviceKeys.legacyTarget] as? String == A.lowercased(), "舊設定鍵保留")
    check((store.data[DeviceKeys.lowBatteryDates] as? [String: Date])?[A] == lowDate, "低電量冷卻遷移")
    ds.remove(A)
    check((try? Migration.run(store: store, deviceStore: ds, logFile: AppPaths.logFile)) == false && ds.devices.isEmpty, "移除後不會從舊鍵復活")

    let dest = dir.appendingPathComponent("keep.json")
    try! Data("keep".utf8).write(to: dest)
    check((try? FileOps.copyWithoutOverwrite(from: legacy, to: dest)) == false, "不覆寫既有檔案")
    check((try? String(contentsOf: dest, encoding: .utf8)) == "keep", "既有檔案內容不變")

    let s2 = MemoryStore()
    let ds2 = DeviceStore(store: s2, historyDir: dir.appendingPathComponent("h2"), legacyHistory: legacy)
    _ = try? Migration.run(store: s2, deviceStore: ds2, logFile: AppPaths.logFile)
    check(s2.data[DeviceKeys.legacyUnclaimed] as? Bool == true, "廣播用戶的舊歷史標為無主")
    ds2.add([DeviceRecord(id: B, name: "臥室", kind: .broadcast)])
    check(FileManager.default.fileExists(atPath: ds2.historyURL(for: B).path), "第一台加入的裝置接收舊歷史")
    check(ds2.primaryID == B && s2.data[DeviceKeys.legacyUnclaimed] as? Bool == false, "無主歷史已認領")
    ds2.add([DeviceRecord(id: A, name: "客廳", kind: .stock)])
    ds2.setPrimary(A)
    check(ds2.orderedIDs == [A, B], "主裝置排第一")
    try? ds2.rename(A, to: "書房")
    check(ds2.device(A)?.name == "書房", "改名")

    // 複製失敗 (歷史目錄位置被一般檔案佔住) → 標記未完成；之後加了別台裝置也會補做遷移
    let blocked = dir.appendingPathComponent("blocked")
    try! Data("x".utf8).write(to: blocked)
    let s3 = MemoryStore([DeviceKeys.legacyTarget: A])
    let ds3 = DeviceStore(store: s3, historyDir: blocked, legacyHistory: legacy)
    check((try? Migration.run(store: s3, deviceStore: ds3, logFile: AppPaths.logFile)) == nil, "複製失敗時丟出錯誤")
    check(s3.data[DeviceKeys.migrationPending] as? Bool == true && s3.data[DeviceKeys.devices] == nil, "標記遷移未完成")
    ds3.add([DeviceRecord(id: B, name: "臥室", kind: .broadcast)])
    try! FileManager.default.removeItem(at: blocked)
    check((try? Migration.run(store: s3, deviceStore: ds3, logFile: AppPaths.logFile)) == true, "下次啟動補做遷移")
    check(ds3.devices.map(\.id) == [A, B] && ds3.primaryID == B, "補做時保留期間加入的裝置與主裝置")
    check(s3.data[DeviceKeys.migrationPending] as? Bool == false, "清除未完成標記")

    let log = "[2026-11-13T15:45:31Z] 收到原廠數據: 溫度=20.85°C, 濕度=21.0%, 電壓=2.789V, 電量=76%\n" +
              "[2026-11-13T15:50:31Z] 收到原廠數據: 溫度=21.0°C, 濕度=22.0%, 電壓=2.8V, 電量=77% [\(A)]\n雜訊行"
    let pts = Migration.parseLogPoints(log)
    check(pts.count == 2 && pts[0].temperature == 20.85 && pts[1].batteryPercent == 77, "日誌回填 (新舊格式)")
}

// MARK: - 歷史
do {
    let dir = testRoot.appendingPathComponent("hist", isDirectory: true)
    let h = HistoryManager.forDevice(A, in: dir)
    check(h === HistoryManager.forDevice(A, in: dir), "同一台共用實例")
    h.addPoint(temp: 20, hum: 50, volt: 3, battery: 100)
    check(HistoryManager.forDevice(B, in: dir).points.isEmpty, "每台獨立")
    check(h.todayTemperatureRange()?.min == 20, "今日範圍")
    // 寫檔在背景進行、一分鐘最多一次；結束程式前補寫，整批寫回則當場寫完
    let file = dir.appendingPathComponent("\(DeviceList.fileID(A)).json")
    func saved() -> [Double] { HistoryManager(storageURL: file).points.map(\.temperature) }
    for t in [21.0, 22, 23] { h.addPoint(temp: t, hum: 50, volt: 3, battery: 100) }
    HistoryManager.forDevice(B, in: dir).replaceAll([])  // 寫檔依序執行：另一台寫完，前面排的也都寫完了
    check(saved() == [20], "短時間內的多筆讀數不會每筆都重寫整個檔案")
    HistoryManager.flush()
    check(saved() == [20, 21, 22, 23], "結束前補寫所有讀數")
    h.addPoint(temp: 24, hum: 50, volt: 3, battery: 100)
    h.replaceAll(h.points)
    check(saved() == [20, 21, 22, 23, 24], "整批寫回後檔案立刻是新的")
    let exitDir = testRoot.appendingPathComponent("exit", isDirectory: true)
    let child = Process()
    child.executableURL = Bundle.main.executableURL
    child.arguments = ["--exit-save", exitDir.path]
    try! child.run()
    child.waitUntilExit()
    let exited = HistoryManager(storageURL: exitDir.appendingPathComponent("\(DeviceList.fileID(A)).json"))
    check(exited.points.map(\.temperature) == [20, 21], "正常結束程式時讀數都存進檔案")

    // 補歷史：寫進檔案才記補到哪裡；寫不進去就先停止補讀，過一陣子再試
    let store = MemoryStore()
    var progress = BackfillProgress(store: store)
    let blockedDir = dir.appendingPathComponent("blocked")
    try! Data("x".utf8).write(to: blockedDir)  // 同名的檔案擋住資料夾，寫不進去
    let through = Date(timeIntervalSince1970: 1000)
    let blocked = HistoryManager.forDevice(A, in: blockedDir)
    check(!progress.save(h.points, to: blocked, id: A, through: through, uptime: 100), "寫不進去要回報")
    check(progress.covered(A) == nil && progress.isPaused(A, uptime: 200) && !progress.isPaused(B, uptime: 200), "沒寫進檔案不記補到哪裡，也不馬上重讀")
    check(!progress.isPaused(A, uptime: 100 + BackfillProgress.retryInterval), "三小時後再試")
    try! FileManager.default.removeItem(at: blockedDir)
    check(progress.save(h.points, to: blocked, id: A, through: through, uptime: 300), "恢復後寫得進去")
    check(progress.covered(A) == through && !progress.isPaused(A, uptime: 301), "寫進檔案後才記補到哪裡")
    let broken = dir.appendingPathComponent("broken.json")
    try! Data("{bad".utf8).write(to: broken)
    check(HistoryManager(storageURL: broken).points.isEmpty, "損毀檔讀為空")
    let backups = (try? FileManager.default.contentsOfDirectory(atPath: dir.path))?.filter { $0.hasPrefix("broken.corrupt-") } ?? []
    check(backups.count == 1, "損毀檔另存")
    let unreadable = dir.appendingPathComponent("unreadable.json")
    try! FileManager.default.createDirectory(at: unreadable, withIntermediateDirectories: true)
    let readOnly = HistoryManager(storageURL: unreadable)
    readOnly.addPoint(temp: 20, hum: 50, volt: 3, battery: 100)
    check(!readOnly.replaceAll(readOnly.points), "唯讀時整批寫回要回報沒有寫入")
    var isDir: ObjCBool = false
    check(FileManager.default.fileExists(atPath: unreadable.path, isDirectory: &isDir) && isDir.boolValue, "讀不到的歷史檔不會被覆蓋")
}

// MARK: - 損毀或不認得的封包 (與 linux/tests/test_parsers.py 相同)
do {
    let bthome = hex("40" + "0001" + "015a" + "022909" + "03d711" + "0c860b")
    check(AdvertisementParser.parseStockGATT(hex("1b09203c0b"))?.temperature == 23.31, "原廠：正常封包")
    check(AdvertisementParser.parseStockGATT(hex("ffffffffff")) == nil, "原廠：濕度 255% 丟棄")
    check(AdvertisementParser.parseStockGATT(hex("ff7f323c0b")) == nil, "原廠：327°C 丟棄")
    check(AdvertisementParser.parseEnvironmental(hex("a4c13800000100eb2d570b8601"))?.temperature == 23.5, "ATC1441：正常封包")
    check(AdvertisementParser.parseEnvironmental(hex("010000 38c1a4 2909 d711 860b 57 01 05".replacingOccurrences(of: " ", with: "")))?.humidity == 45.67, "pvvx：正常封包")
    check(AdvertisementParser.parseEnvironmental(hex("a4c13800000100eb2d5700")) == nil, "加密廣播 (11 bytes) 不能當成讀數")
    check(AdvertisementParser.parseEnvironmental(hex("a4c13800000100eb2d570b86")) == nil, "截斷的 ATC1441 丟棄")
    // 濕度 655.35% 的 pvvx 封包，改用 ATC1441 解讀會變成看似合理的 1.0°C / 0%
    check(AdvertisementParser.parseEnvironmental(hex("01000038c1a4000a00ff860b570105")) == nil, "損毀的 pvvx 不改用別的格式解讀")
    check(AdvertisementParser.broadcastMeasurement(["181A": hex("0102"), "FCD2": bthome])?.temperature == 23.45, "181A 解不開時改讀 BTHome")
}

// MARK: - 通知規則
do {
    let t = { (s: Double) in Date(timeIntervalSince1970: s) }
    check(LowBatteryPolicy.next(lastAlert: nil, percent: 10, voltage: 2.5, now: t(1000)) == (true, t(1000)), "低電量首次通知")
    check(LowBatteryPolicy.next(lastAlert: t(1000), percent: 10, voltage: 2.5, now: t(1500)) == (false, t(1000)), "低電量冷卻")
    check(LowBatteryPolicy.next(lastAlert: t(1000), percent: 80, voltage: 3.0, now: t(1500)) == (false, nil), "換電池重置")
    check(LowBatteryPolicy.next(lastAlert: t(1000), percent: 25, voltage: 2.8, now: t(1500)) == (false, t(1000)), "未回升保留冷卻")
    // 2.60V 換算約 55%：電壓在門檻附近跳動時，不能把 24 小時冷卻清掉
    check(LowBatteryPolicy.next(lastAlert: t(1000), percent: 56, voltage: 2.61, now: t(1500)) == (false, t(1000)), "電壓在門檻附近保留冷卻")
    check(LowBatteryPolicy.next(lastAlert: t(1000), percent: 67, voltage: 2.71, now: t(1500)) == (false, nil), "電壓明顯回升才重置")

    // 電壓損毀 (0V / 65V)：溫濕度照用；真的低電量提醒過後，壞封包不能被當成換了新電池
    let mac = "a4c138000001", tail = "00eb2d"
    let low = AdvertisementParser.parseEnvironmental(hex(mac + tail + "32" + "09f6" + "01"))!  // 50% 2.550V
    check(low.voltage == 2.55 && LowBatteryPolicy.isLow(percent: low.batteryPercent, voltage: low.voltage), "2.55V 是低電量")
    for volt in ["0000", "ffff"] {
        let bad = AdvertisementParser.parseEnvironmental(hex(mac + tail + "32" + volt + "01"))!
        check(bad.temperature == 23.5 && (1.8...3.7).contains(bad.voltage), "電壓不合理仍保留溫濕度：\(bad.voltage)")
        check(LowBatteryPolicy.next(lastAlert: t(1000), percent: bad.batteryPercent, voltage: bad.voltage, now: t(1500)) == (false, t(1000)), "壞封包不清除冷卻")
        check(!LowBatteryPolicy.next(lastAlert: nil, percent: bad.batteryPercent, voltage: bad.voltage, now: t(1500)).notify, "壞封包不自己觸發提醒")
    }
    let badPVVX = AdvertisementParser.parseEnvironmental(hex("010000" + "38c1a4" + "2909d711" + "ffff" + "57" + "0105"))
    check(badPVVX?.humidity == 45.67 && badPVVX?.voltage ?? 9 < 3, "pvvx 電壓不合理")
    check(AdvertisementParser.parseEnvironmental(hex(mac + tail + "64" + "0ce4" + "01"))?.voltage == 3.3, "新電池 3.3V 照實顯示")
    check(AdvertisementParser.parseBTHome(hex("40" + "0132" + "022909" + "03d711" + "0cffff"))?.voltage == 2.61, "BTHome 也用電量估計")

    // 系統時間往回調：上次時間在未來，當作到期
    check(LowBatteryPolicy.next(lastAlert: t(900_000), percent: 10, voltage: 2.5, now: t(1000)) == (true, t(1000)), "時間往回調後低電量仍會提醒")
    var back = HumidityMonitor()
    _ = back.check(humidity: 75, high: 70, low: 30, now: t(900_000))
    check(back.check(humidity: 75, high: 70, low: 30, now: t(1000)) == .high, "時間往回調後濕度仍會提醒")

    var m = HumidityMonitor()
    check(m.check(humidity: 75, high: 70, low: 30, now: t(0)) == .high, "濕度過高通知")
    check(m.check(humidity: 76, high: 70, low: 30, now: t(20)) == nil, "持續超標不重複")
    check(m.check(humidity: 69, high: 70, low: 30, now: t(30)) == nil, "緩衝區內")
    check(m.check(humidity: 75, high: 70, low: 30, now: t(40)) == nil, "未重新武裝")
    check(m.check(humidity: 75, high: 70, low: 30, now: t(HumidityMonitor.repeatInterval)) == .high, "3 小時再提醒")
    var other = HumidityMonitor()
    check(other.check(humidity: 55, high: 70, low: 30, now: t(1)) == nil && m.state == .high, "每台狀態獨立")
    // 上下限只差 3% 時，回到範圍內也要能重新武裝
    var narrow = HumidityMonitor()
    check(narrow.check(humidity: 55, high: 50, low: 47, now: t(0)) == .high, "窄範圍：過高通知")
    check(narrow.check(humidity: 48, high: 50, low: 47, now: t(10)) == nil, "窄範圍：回到範圍內")
    check(narrow.check(humidity: 55, high: 50, low: 47, now: t(20)) == .high, "窄範圍：再次過高要通知")
}

// MARK: - 顯示規則與搜尋
do {
    let r = SensorReading(temperature: 24.5, humidity: 68, batteryPercent: 76, voltage: 2.789, rssi: nil,
                          deviceName: "客廳", lastUpdated: Date(), mode: AdvertisementParser.modeStock)
    let up = DeviceState().withReading(r)
    let down = up.withStatus("設備未在連線範圍內", reachable: false)
    check(DisplayRules.trayValues(up) == (24.5, 68), "可連線顯示數字")
    check(DisplayRules.trayValues(DeviceState(reading: r, reachable: nil, status: "快取", cached: true)) == (24.5, 68), "快取顯示數字")
    check(DisplayRules.trayValues(down) == (nil, nil) && down.reading != nil, "連不到顯示 --")
    check(DisplayRules.shouldHideIcon(hideEnabled: true, deviceIDs: [A, B], states: [A: down, B: down]), "全部連不到才隱藏")
    check(!DisplayRules.shouldHideIcon(hideEnabled: true, deviceIDs: [A, B], states: [A: down, B: up]), "有一台可連不隱藏")
    check(!DisplayRules.shouldHideIcon(hideEnabled: true, deviceIDs: [A, B], states: [A: down]), "未確認不隱藏")
    check(!DisplayRules.shouldHideIcon(hideEnabled: true, deviceIDs: [], states: [:]), "沒有裝置不隱藏")
    check(DisplayRules.summaryText(name: "客廳", state: up) == "客廳 · 24.5° · 68%", "摘要")
    check(DisplayRules.summaryText(name: "客廳", state: down) == "客廳 · -- (設備未在連線範圍內)", "摘要連不到")
    check(DisplayRules.summaryText(name: "臥室", state: DeviceState()) == "臥室 · 等待讀取", "摘要等待")
    let readAt = r.lastUpdated
    check(DisplayRules.isOutdated(down, interval: 300, now: readAt), "連不到：讀數標為舊的")
    check(!DisplayRules.isOutdated(up, interval: 300, now: readAt.addingTimeInterval(600)), "兩個間隔內：不是舊的")
    check(DisplayRules.isOutdated(up, interval: 300, now: readAt.addingTimeInterval(601)), "上次連得到但太久沒讀 (藍牙剛恢復)：舊的")
    let cached = DeviceState(reading: r, reachable: nil, status: "快取", cached: true)
    check(DisplayRules.isOutdated(cached, interval: 300, now: readAt.addingTimeInterval(86400)), "啟動時的舊快取：舊的")
    check(!DisplayRules.isOutdated(DeviceState().withStatus("連不到", reachable: false), interval: 300), "沒有讀數就沒有新舊")
    let t0 = Date(timeIntervalSince1970: 1_700_000_000)
    let seconds: [TimeInterval] = [-30, 59, 60, 3599, 3600, 57600, 172_799, 172_800]
    let ages = seconds.map { DisplayRules.ageText(since: t0, now: t0.addingTimeInterval($0)) }
    check(ages == ["剛剛", "剛剛", "1 分鐘前", "59 分鐘前", "1 小時前", "16 小時前", "47 小時前", "2 天前"], "多久以前")

    // 換地方：主裝置不在附近時改顯示附近那台 (最近讀到的)，不改主裝置
    func st(_ reachable: Bool?, _ minute: Double) -> DeviceState {
        var rr = r
        rr.lastUpdated = Date(timeIntervalSince1970: minute * 60)
        return DeviceState(reading: rr, reachable: reachable, status: "", cached: false)
    }
    let C = "C0000000-0000-0000-0000-000000000000"
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B], states: [A: st(true, 0), B: st(true, 5)]) == A, "主裝置在附近")
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B], states: [A: st(false, 0), B: st(true, 0)]) == B, "主裝置不在改顯示附近那台")
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B, C], states: [A: st(false, 0), B: st(true, 1), C: st(true, 9)]) == C, "取最近讀到的")
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B], states: [A: st(false, 0), B: st(false, 0)]) == A, "都不在仍是主裝置")
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B], states: [A: st(nil, 0), B: st(true, 0)]) == A, "主裝置尚未確認")
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B], states: [A: st(false, 0), B: DeviceState(reachable: true)]) == A, "附近那台沒有讀數不算")
    check(DisplayRules.displayDeviceID(primaryID: nil, orderedIDs: [], states: [:]) == nil, "沒有主裝置")
    // 兩台都在附近時維持目前顯示的那台，不會因為讀取順序跳來跳去
    let both = [A: st(false, 0), B: st(true, 9), C: st(true, 1)]
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B, C], states: both, current: C) == C, "維持目前顯示的附近裝置")
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B, C], states: both, current: nil) == B, "沒有目前顯示的取最近讀到的")
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B, C], states: [A: st(false, 0), B: st(true, 1), C: st(false, 9)], current: C) == B, "目前顯示的那台離開就換")
    check(DisplayRules.displayDeviceID(primaryID: A, orderedIDs: [A, B], states: [A: st(true, 0), B: st(true, 9)], current: B) == A, "主裝置回來就換回")

    let bt = hex("40" + "0001" + "015a" + "022909" + "03d711" + "0c860b")
    let stock = DeviceDiscovery.candidate(id: A, name: "LYWSD03MMC", rssi: -61, serviceData: [:])
    check(stock?.kind == .stock && stock?.measurement == nil, "搜尋：原廠名稱")
    check(DeviceDiscovery.candidate(id: A, name: "LYWSD03MMC", rssi: -50, serviceData: ["FCD2": bt])?.kind == .broadcast, "搜尋：可解析廣播優先")
    check(DeviceDiscovery.candidate(id: A, name: "", rssi: -50, serviceData: ["FCD2": bt])?.name == "BTHome 溫濕度計", "搜尋：無名稱")
    check(DeviceDiscovery.candidate(id: A, name: "Phone", rssi: -40, serviceData: [:]) == nil, "搜尋：無關裝置")
    let long = String(repeating: "長", count: 200)
    check(DeviceDiscovery.candidate(id: A, name: long + "LYWSD03MMC", rssi: -50, serviceData: [:])?.name.count == DeviceList.maxNameLength, "搜尋：名稱過長要縮短，分類不受影響")
    let c1 = DiscoveredDevice(id: A, name: "a", kind: .stock, rssi: -80, measurement: nil)
    let c2 = DiscoveredDevice(id: B, name: "b", kind: .stock, rssi: nil, measurement: nil)
    let c3 = DiscoveredDevice(id: "C", name: "c", kind: .stock, rssi: -40, measurement: nil)
    check(DeviceDiscovery.newCandidates([c1, c2, c3], existingIDs: [A]).map(\.id) == ["C", B], "搜尋：排除已加入並依訊號排序")
    check(DeviceDiscovery.merge(DiscoveredDevice(id: A, name: "x", kind: .broadcast, rssi: -50, measurement: nil),
                                DiscoveredDevice(id: A, name: "", kind: .stock, rssi: -70, measurement: nil)) ==
          DiscoveredDevice(id: A, name: "x", kind: .broadcast, rssi: -50, measurement: nil), "搜尋：合併")
    // 127 是藍牙規格的「沒有訊號值」，不是最強訊號
    check(DeviceDiscovery.progressText(newCount: 0, waiting: "電腦藍牙已關閉") == "等待藍牙：電腦藍牙已關閉", "搜尋：藍牙沒開要說明原因")
    check(DeviceDiscovery.progressText(newCount: 2, waiting: nil).contains("2 台"), "搜尋：掃描中顯示台數")
    check(DeviceDiscovery.candidate(id: A, name: "LYWSD03MMC", rssi: 127, serviceData: [:])?.rssi == nil, "搜尋：127 視為沒有訊號值")

    let payload = StatusFile.payload(devices: [DeviceRecord(id: A, name: "客廳", kind: .stock), DeviceRecord(id: B, name: "臥室", kind: .broadcast)],
                                     states: [A: up], primaryID: A, displayedID: A, interval: 300, adapterStatus: nil)
    check(payload["temperature"] as? Double == 24.5 && payload["deviceName"] as? String == "客廳", "狀態檔頂層為主裝置")
    check((payload["devices"] as? [[String: Any]])?.count == 2 && payload["primaryDeviceId"] as? String == A, "狀態檔裝置陣列")
    check(StatusFile.payload(devices: [], states: [:], primaryID: nil, displayedID: nil, interval: 300, adapterStatus: "電腦藍牙已關閉")["status"] as? String == "電腦藍牙已關閉", "狀態檔藍牙狀態")
    var warm = r
    warm.temperature = 26.0
    let away = StatusFile.payload(devices: [DeviceRecord(id: A, name: "客廳", kind: .stock), DeviceRecord(id: B, name: "臥室", kind: .stock)],
                                  states: [A: down, B: DeviceState().withReading(warm)], primaryID: A, displayedID: B,
                                  interval: 300, adapterStatus: nil)
    check(away["temperature"] as? Double == 26.0 && away["deviceName"] as? String == "臥室" && away["status"] as? String == DeviceState.statusOK,
          "狀態檔頂層跟著狀態列顯示的那台")
    check(away["primaryDeviceId"] as? String == A && away["displayedDeviceId"] as? String == B, "狀態檔主裝置與顯示裝置")
}

// MARK: - 換網路判斷 (只有預設閘道換了才重新偵測)
do {
    let home = NetworkSignature(gatewayIP: "192.168.1.1", gatewayMAC: "aa:aa:aa:aa:aa:aa")
    let office = NetworkSignature(gatewayIP: "192.168.1.1", gatewayMAC: "bb:bb:bb:bb:bb:bb")
    let none = NetworkSignature(gatewayIP: nil, gatewayMAC: nil)
    let noMAC = NetworkSignature(gatewayIP: "192.168.1.1", gatewayMAC: nil)
    check(NetworkSignature.isDifferentPlace(previous: home, current: office), "閘道硬體位址不同")
    check(!NetworkSignature.isDifferentPlace(previous: home, current: NetworkSignature(gatewayIP: "192.168.50.1", gatewayMAC: "AA:AA:AA:AA:AA:AA")), "同一台路由器")
    check(!NetworkSignature.isDifferentPlace(previous: home, current: noMAC), "沒有硬體位址時比對 IP")
    check(NetworkSignature.isDifferentPlace(previous: home, current: NetworkSignature(gatewayIP: "10.0.0.1", gatewayMAC: nil)), "閘道 IP 不同")
    check(!NetworkSignature.isDifferentPlace(previous: nil, current: home) && !NetworkSignature.isDifferentPlace(previous: home, current: none), "無法判斷視為沒換")

    let t0 = Date(timeIntervalSince1970: 0)
    var gate = ReprobeGate()
    check(!gate.afterNetworkChange(home, now: t0) && gate.baseline == home, "第一次只記錄")
    var fires = 0
    for i in 1...18 {
        if gate.afterNetworkChange(home, now: t0 + Double(i) * 510) { fires += 1 }
    }
    check(fires == 0, "同一個網路的假變動不重讀")
    check(gate.afterNetworkChange(office, now: t0 + 10_000), "換網路重讀")
    check(!gate.afterNetworkChange(home, now: t0 + 10_000 + ReprobeGate.networkGap - 1) && gate.baseline == home, "保底間隔內只更新記錄")
    check(gate.afterNetworkChange(office, now: t0 + 10_000 + 2 * ReprobeGate.networkGap), "間隔後再換網路")

    var g2 = ReprobeGate()
    _ = g2.afterNetworkChange(home, now: t0)
    check(!g2.afterNetworkChange(none, now: t0 + 1000) && g2.baseline == home, "斷線維持記錄")
    check(!g2.afterNetworkChange(home, now: t0 + 2000), "重連同一個網路")
    check(!g2.afterNetworkChange(noMAC, now: t0 + 3000) && g2.baseline == home, "硬體位址未查到時保留")
    check(g2.afterNetworkChange(office, now: t0 + 4000), "同 IP 不同路由器")

    var g3 = ReprobeGate()
    _ = g3.afterNetworkChange(home, now: t0)
    check(g3.afterWake(now: t0 + 5000), "喚醒重讀")
    check(!g3.afterWake(now: t0 + 5000 + ReprobeGate.wakeGap - 1), "喚醒間隔")
    check(g3.afterWake(now: t0 + 5000 + ReprobeGate.wakeGap), "喚醒間隔已過")
    check(!g3.afterNetworkChange(office, now: t0 + 5068) && g3.baseline == office, "喚醒後換網路只更新記錄")
    check(g3.afterNetworkChange(home, now: t0 + 5060 + 180), "喚醒幾分鐘後換網路照樣重讀")

    // 保底間隔內又換網路：先記著，間隔到了補讀
    var g4 = ReprobeGate()
    _ = g4.afterNetworkChange(home, now: t0)
    check(g4.afterNetworkChange(office, now: t0 + 1000) && g4.pendingDueAt == nil, "換網路重讀後沒有待補讀")
    check(!g4.afterNetworkChange(home, now: t0 + 1100) && g4.pendingDueAt == t0 + 1000 + ReprobeGate.networkGap, "間隔內換網路記著")
    check(!g4.afterPendingDue(now: t0 + 1000 + ReprobeGate.networkGap - 1), "還沒到補讀時間")
    check(g4.afterPendingDue(now: t0 + 1000 + ReprobeGate.networkGap) && g4.pendingDueAt == nil, "間隔到補讀")
    check(!g4.afterPendingDue(now: t0 + 9000), "補讀過不再讀")
    _ = g4.afterNetworkChange(office, now: t0 + 1700)
    check(g4.pendingDueAt != nil && g4.afterWake(now: t0 + 1800) && g4.pendingDueAt == nil, "喚醒取消待補讀")

    // 系統時間往回調：上次觸發落在未來，當作到期
    var g5 = ReprobeGate()
    _ = g5.afterNetworkChange(home, now: t0)
    check(g5.afterWake(now: t0 + 90_000) && g5.afterWake(now: t0), "時間往回調後喚醒照樣重讀")
    check(g5.afterNetworkChange(office, now: t0 + 90_000) && g5.afterNetworkChange(home, now: t0 + 500), "時間往回調後換網路照樣重讀")
    check(!g5.afterNetworkChange(office, now: t0 + 600) && g5.afterPendingDue(now: t0 - 5000), "時間往回調後補讀不會等到舊的時間")

    // 讀閘道：外部輸出要先確認是 IP 才交給 arp；指令卡住或不存在都要能回來
    var asked: [[String]] = []
    func read(_ gateway: String) -> NetworkSignature {
        asked = []
        return NetworkSignature.readCurrent { path, args in
            asked.append(args)
            return path.hasSuffix("route") ? "gateway: \(gateway)\ninterface: en0\n" : "? (192.0.2.1) at 2:0:0:0:0:1 on en0"
        }
    }
    check(read("192.0.2.1") == NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "2:0:0:0:0:1") && asked.count == 2, "正常閘道")
    for odd in ["-ad", "link#12", "192.0.2.1 -d", "example.com"] {
        check(read(odd) == NetworkSignature() && asked.count == 1, "不是 IP 的閘道不交給 arp：\(odd)")
    }
    let began = Date()
    check(NetworkSignature.run("/bin/sleep", ["30"], timeout: 0.3) == nil && Date().timeIntervalSince(began) < 15, "指令卡住會逾時")
    // 不理會結束要求的指令：強制結束同一個行程，而且不會一直等
    let pidFile = FileManager.default.temporaryDirectory.appendingPathComponent("stubborn-\(UUID().uuidString)")
    let stubborn = Date()
    check(NetworkSignature.run("/bin/sh", ["-c", "trap '' TERM; echo $$ > \"$0\"; exec /bin/sleep 20", pidFile.path], timeout: 1, killDelay: 0.3) == nil
          && Date().timeIntervalSince(stubborn) < 15, "指令不理會結束要求也不會一直等")
    let stubbornPID = (try? String(contentsOf: pidFile, encoding: .utf8)).flatMap { Int32($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
    let killLimit = Date().addingTimeInterval(10)
    while let pid = stubbornPID, kill(pid, 0) == 0, Date() < killLimit { Thread.sleep(forTimeInterval: 0.02) }
    check(stubbornPID.map { kill($0, 0) } == -1, "不理會結束要求的指令會被強制結束")
    try? FileManager.default.removeItem(at: pidFile)
    check(NetworkSignature.run("/nonexistent/command", []) == nil, "指令無法啟動")
    check(NetworkSignature.run("/bin/echo", ["ok"]) == "ok\n", "指令正常結束")

    // route、arp 輸出解析 (macOS 格式)
    let route = """
       route to: default
    destination: default
           mask: default
        gateway: 192.168.2.1
      interface: en0
          flags: <UP,GATEWAY,DONE,STATIC,PRSCOPED>
    """
    let parsed = NetworkSignature.parseRoute(route)
    check(parsed.gateway == "192.168.2.1" && parsed.interface == "en0", "解析預設路由")
    check(NetworkSignature.parseRoute("route: writing to routing socket: not in table").gateway == nil, "沒有預設路由")
    check(NetworkSignature.parseARP("? (192.168.2.1) at 0:11:22:aa:BB:cc on en0 ifscope [ethernet]") == "0:11:22:aa:bb:cc", "解析閘道硬體位址")
    check(NetworkSignature.parseARP("? (192.168.2.1) at (incomplete) on en0 ifscope [ethernet]") == nil, "硬體位址尚未查到")
    check(NetworkSignature.parseARP("192.168.2.1 (192.168.2.1) -- no entry") == nil, "沒有硬體位址紀錄")
    check(NetworkSignature.isVirtualInterface("utun4") && NetworkSignature.isVirtualInterface("ipsec0") && !NetworkSignature.isVirtualInterface("en0"), "VPN 虛擬介面")
}

// MARK: - 更新檢查 (只認 v 前綴，忽略 linux-v、草稿、預覽版與外部網址)
do {
    let repo = "example/repo"
    func rel(_ tag: String, draft: Bool = false, pre: Bool = false, url: String? = nil) -> [String: Any] {
        ["tag_name": tag, "draft": draft, "prerelease": pre, "html_url": url ?? "https://github.com/\(repo)/releases/tag/\(tag)"]
    }
    func version(_ s: UpdateStatus) -> String? {
        if case .available(let v, _) = s { return v }
        return nil
    }
    let list = [rel("linux-v9.0.0"), rel("v1.9.0"), rel("v1.10.0"), rel("v2.0.0", draft: true), rel("v3.0.0", pre: true),
                rel("v4.0.0", url: "https://evil.example/x"), rel("vnext"),
                rel("v5.0.0", url: "https://github.com/\(repo)/../../evil/x"),
                rel("v6.0.0", url: "https://github.com/\(repo)/%2e%2e/%2e%2e/evil/x")]
    check(version(UpdateChecker.pickLatest(list, current: "1.9.0", repo: repo)) == "1.10.0", "挑出最新的 macOS 版")
    check(version(UpdateChecker.pickLatest([rel("linux-v9.0.0")], current: "1.9.0", repo: repo)) == nil, "Linux 版不算")
    check(version(UpdateChecker.pickLatest(list, current: "1.10.0", repo: repo)) == nil, "已是最新")
    if case .failed = UpdateChecker.pickLatest(["tag_name": "v1"], current: "1.0", repo: repo) {
        check(true, "格式錯誤")
    } else {
        check(false, "格式錯誤")
    }
}

// MARK: - 裝置內存的每小時歷史
do {
    // idx=5, ts=7200, 最高 25.3°C/60%, 最低 -1.5°C/40%
    let rec = DeviceHistory.parseRecord(hex("05000000201C0000FD003CF1FF28"))
    check(rec == HourlyRecord(index: 5, deviceTime: 7200, maxTemperature: 25.3, maxHumidity: 60,
                              minTemperature: -1.5, minHumidity: 40), "解析每小時紀錄")
    check(DeviceHistory.parseRecord(hex("05000000201C0000FD003C")) == nil, "紀錄長度不足")
    check(DeviceHistory.parseRecord(hex("05000000201C0000FD00FFF1FF28")) == nil, "濕度超過 100 丟掉")
    check(DeviceHistory.parseCount(hex("0A00000005000000"))! == (10, 5), "解析筆數")
    check(DeviceHistory.parseDeviceTime(hex("10270000")) == 10000, "解析裝置時間")
    check(DeviceHistory.uint32Data(258) == hex("02010000"), "起始 index 編碼")

    let now = Date(timeIntervalSince1970: 1_000_000)
    // 每 5 分鐘一筆的連續歷史 (最近 2 天)
    let steady = stride(from: 2 * 86400.0, through: 0, by: -300).map { now.addingTimeInterval(-$0) }
    check(DeviceHistory.gapStart(points: steady, now: now, coveredUntil: nil) == now.addingTimeInterval(-30 * 86400), "最前面沒資料：從 30 天前開始")
    let recent = steady.filter { now.timeIntervalSince($0) < 86400 }
    check(DeviceHistory.gapStart(points: recent, now: now, coveredUntil: now.addingTimeInterval(-86400 - 60)) == nil, "連續沒有空白不讀")
    var holed = recent.filter { !(now.addingTimeInterval(-10 * 3600)...now.addingTimeInterval(-7 * 3600)).contains($0) }
    let holeStart = holed.last { $0 < now.addingTimeInterval(-10 * 3600) }
    check(DeviceHistory.gapStart(points: holed, now: now, coveredUntil: now.addingTimeInterval(-86400 - 60)) == holeStart, "中間的舊空白也找得到")
    check(DeviceHistory.gapStart(points: holed, now: now, coveredUntil: now.addingTimeInterval(-6 * 3600)) == nil, "已完整讀過的時段不重讀")
    holed.removeAll { $0 > now.addingTimeInterval(-2 * 3600) }
    check(DeviceHistory.gapStart(points: holed, now: now, coveredUntil: now.addingTimeInterval(-6 * 3600)) != nil, "之後的新空白要讀")
    check(DeviceHistory.gapStart(points: [now.addingTimeInterval(-3 * 3600)], now: now, coveredUntil: now.addingTimeInterval(-3 * 3600 - 60),
                                 interval: 3 * 3600) == nil, "更新間隔很長時正常間隔不算空白")
    check(DeviceHistory.startIndex(total: 100, stored: 50, since: now.addingTimeInterval(-3 * 3600 - 60), now: now) == 95, "從空白起點讀到現在")
    check(DeviceHistory.startIndex(total: 100, stored: 3, since: now.addingTimeInterval(-10 * 3600), now: now) == 97, "不超過裝置存的筆數")
    check(DeviceHistory.startIndex(total: 1000, stored: 1000, since: now.addingTimeInterval(-60 * 86400), now: now) == 0, "裝置沒存那麼久就從最舊的開始")
    check(DeviceHistory.chunkEnd(start: 0, total: 1000) == 719 && DeviceHistory.chunkEnd(start: 900, total: 1000) == 999, "一次最多讀 720 筆")
    check(DeviceHistory.chunkEnd(start: UInt32.max - 1, total: UInt32.max) == UInt32.max - 1, "裝置回報的筆數接近上限也不會溢位")
    // 電腦時間曾經走快、之後調回來：留下的未來讀數與「已讀到」不能讓每次輪詢都重讀歷史，也不能讓空白永遠不補
    let future = now.addingTimeInterval(86400)
    check(DeviceHistory.gapStart(points: recent + [future], now: now, coveredUntil: now.addingTimeInterval(-86400 - 60)) == nil, "未來的讀數不算空白")
    check(DeviceHistory.gapStart(points: holed, now: now, coveredUntil: future) != nil, "未來的「已讀到」不採用")
    let ahead = [now.addingTimeInterval(-600), future].map { HistoryPoint(timestamp: $0, temperature: 20, humidity: 50, voltage: 3, batteryPercent: 90) }
    check(DeviceHistory.shouldSample(points: ahead, now: now, interval: 300), "有未來的讀數時廣播仍要記錄")
    check(!DeviceHistory.shouldSample(points: ahead, now: now, interval: 900), "未到間隔不記錄")
    check(DeviceHistory.gapStart(points: [], now: now, coveredUntil: nil, retentionDays: 90) == now.addingTimeInterval(-90 * 86400), "補空白範圍跟著保存天數")
    // 超過 30 天的部分每小時一筆，不算空白；超過 2 小時沒資料才算
    let hourlyOld = stride(from: 60 * 86400.0, through: 31 * 86400, by: -3600).map { now.addingTimeInterval(-$0) }
    let steadyRecent = stride(from: 31 * 86400.0 - 300, through: 0, by: -300).map { now.addingTimeInterval(-$0) }
    check(DeviceHistory.gapStart(points: hourlyOld + steadyRecent, now: now, coveredUntil: now.addingTimeInterval(-60 * 86400 - 60), retentionDays: 90) == nil,
          "超過 30 天每小時一筆不算空白")

    // 壓縮：超過保存天數刪除，超過 30 天合併成每小時一筆，最近 30 天不動
    let base = Date(timeIntervalSince1970: (now.timeIntervalSince1970 / 3600).rounded(.down) * 3600)
    func pt(_ ago: TimeInterval, _ t: Double) -> HistoryPoint {
        HistoryPoint(timestamp: base.addingTimeInterval(-ago), temperature: t, humidity: 50, voltage: 3, batteryPercent: 90)
    }
    let raw = [pt(100 * 86400, 1), pt(40 * 86400 - 600, 20), pt(40 * 86400 - 1200, 22), pt(86400, 25), pt(86400 - 300, 26)]
    let compacted = DeviceHistory.compact(raw, now: base, retentionDays: 90)
    check(compacted.count == 3, "過期刪除、同一小時合併")
    check(compacted[0].temperature == 21 && compacted[0].timestamp == base.addingTimeInterval(-40 * 86400 + 1800), "合併後放在該小時中間並取平均")
    check(Array(compacted[1...]) == [pt(86400, 25), pt(86400 - 300, 26)], "最近 30 天完整保留")
    check(DeviceHistory.compact(compacted, now: base, retentionDays: 90) == compacted, "重複壓縮結果不變")
    // 每次新增讀數都會壓縮一次：同一小時陸續超過 30 天，結果仍要是整小時的平均 (0…11 的平均 5.5)，不能偏向後面的讀數
    var rolling = (0..<12).map { pt(30 * 86400 - Double($0) * 300, Double($0)) }
    for step in 0...13 { rolling = DeviceHistory.compact(rolling, now: base.addingTimeInterval(Double(step) * 300), retentionDays: 90) }
    check(rolling.map(\.temperature) == [5.5], "逐步壓縮的平均與一次壓縮相同")
    check(DeviceHistory.startIndex(total: 0, stored: 0, since: now, now: now) == nil, "裝置沒有紀錄")
    check(DeviceHistory.recordIndex(hex("05000000201C0000FD00FFF1FF28")) == 5, "數值不合理仍取得 index")

    // 裝置時間 30000；兩筆分別在 2 小時前、6 小時前開始；已有讀數在 1.5 小時前附近
    let existing = [HistoryPoint(timestamp: now.addingTimeInterval(-3600 - 1800 + 300), temperature: 20, humidity: 50, voltage: 3, batteryPercent: 90)]
    let records = [
        HourlyRecord(index: 1, deviceTime: 30000 - 6 * 3600, maxTemperature: 22, maxHumidity: 60, minTemperature: 20, minHumidity: 50),
        HourlyRecord(index: 2, deviceTime: 30000 - 2 * 3600, maxTemperature: 30, maxHumidity: 70, minTemperature: 28, minHumidity: 60),
        HourlyRecord(index: 3, deviceTime: 40000, maxTemperature: 30, maxHumidity: 70, minTemperature: 28, minHumidity: 60),
    ]
    let merged = DeviceHistory.fill(existing: existing, records: records, deviceNow: 30000, now: now, voltage: 2.9, battery: 80)
    check(merged.count == 2, "已有讀數的時段與未來時間不補")
    check(merged.first?.timestamp == now.addingTimeInterval(-6 * 3600 + 1800) && merged.first?.temperature == 21
          && merged.first?.humidity == 55 && merged.first?.batteryPercent == 80, "補在該小時中間並取平均")
    check(merged.last == existing[0], "依時間排序且保留原讀數")
    check(DeviceHistory.fill(existing: existing, records: [], deviceNow: 0, now: now, voltage: 3, battery: 90) == existing, "沒有紀錄不變")
}

// MARK: - 折線圖時間範圍
do {
    let now = Date(timeIntervalSince1970: 1_700_000_000), day: TimeInterval = 86400
    func ago(_ hours: [Double]) -> [Date] { hours.map { now.addingTimeInterval(-$0 * 3600) } }
    func visible(_ hours: [Double], _ range: TimeInterval?) -> Range<Int> { ChartSampling.visible(ago(hours), range: range, now: now) }
    check(visible([30, 24, 12, 0], day) == 1..<4, "連線中：剛好 24 小時前與現在的那筆都算在內")
    check(visible([39, 30, 20, 16], day) == 2..<4, "離線 16 小時：範圍從現在往回推，不是從最後一筆")
    check(visible([72, 48], day).isEmpty, "離線超過範圍：沒有可見資料")
    check(visible([72, 48], nil) == 0..<2, "全部")
    check(visible([25, 1, 0.5, -72], day) == 1..<3, "時鐘曾調快 3 天：目前的資料照常顯示")
    check(visible([25, -72], nil) == 0..<1, "全部也不含未來的讀數")
    check(visible([-72], day).isEmpty && visible([], day).isEmpty, "只有未來的讀數或沒有資料")
}

// MARK: - 折線圖中斷處
do {
    func split(_ hours: [Double], _ gap: TimeInterval = DeviceHistory.hourlyGapThreshold) -> [Range<Int>] {
        ChartSampling.segments(hours.map { Date(timeIntervalSince1970: $0 * 3600) }, maxGap: gap)
    }
    check(split([0, 1, 2.9, 4]) == [0..<4], "每小時一筆不算中斷")
    check(split([0, 1, 6, 7, 20]) == [0..<2, 2..<4, 4..<5], "空白處斷開，單筆自成一段")
    let now = Date(timeIntervalSince1970: 1_700_000_000)
    let intervals: [TimeInterval] = [300, 3600, 7205, 9000, 43200]  // 7205：設 2 小時，加上連線耗時
    for interval in intervals {
        let raw = (0..<400).map { i in
            HistoryPoint(timestamp: now.addingTimeInterval(-60 * 86400 + Double(i) * interval), temperature: 24, humidity: 50, voltage: 3, batteryPercent: 90)
        }
        let times = DeviceHistory.compact(raw, now: now, retentionDays: 365).map(\.timestamp)
        check(ChartSampling.segments(times, maxGap: DeviceHistory.chartGap(interval: interval)).count == 1, "更新間隔 \(Int(interval)) 秒：壓縮後照樣連線")
    }
    check(split([]).isEmpty && split([5]) == [0..<1], "沒有資料或只有一筆")
}

// MARK: - 折線圖座標精簡
do {
    func xy(_ points: [CGPoint]) -> [[Double]] { points.map { [Double($0.x), Double($0.y)] } }
    let sparse = (0..<300).map { CGPoint(x: 58 + Double($0) * 2, y: Double($0 % 7)) }
    check(xy(ChartSampling.thin(sparse)) == xy(sparse), "點不密集時原樣保留")
    check(ChartSampling.thin([]).isEmpty, "沒有資料")
    let column = [5.0, 1, 7, 9, 6].enumerated().map { CGPoint(x: 10 + Double($0.offset) / 10, y: $0.element) }
    check(ChartSampling.thin(column).map { Double($0.y) } == [5, 1, 9, 6], "同一欄只留首、最低、最高、末")
    var dense = (0..<10_000).map { CGPoint(x: 58 + Double($0) / 100, y: 50 + Double($0 % 3) * 0.1) }
    dense[5_050].y = 99  // 同一欄中間的單點尖峰與低谷
    dense[5_060].y = 1
    let thinned = xy(ChartSampling.thin(dense)), original = xy(dense)
    check(thinned.contains(original[5_050]) && thinned.contains(original[5_060]), "尖峰與低谷保留")
    check(thinned.first == original.first && thinned.last == original.last, "首尾保留")
    check(zip(thinned, thinned.dropFirst()).allSatisfy { $0[0] <= $1[0] }, "x 維持由小到大")
    check(thinned.count <= 4 * 101, "每欄最多 4 點")
}

do {
    let cases: [(Double, Double, Double, Double?, Double, Double)] = [  // low, high, minStep, limit, 最小值, 間距
        (21, 27, 0.5, nil, 20, 2), (24, 24, 0.5, nil, 24, 0.5), (-3.2, 1.1, 0.5, nil, -4, 2),
        (46, 80, 5, 100, 40, 10), (0, 100, 5, 100, 0, 25), (98, 100, 5, 100, 80, 5), (2.89, 2.91, 0.005, nil, 2.89, 0.005)
    ]
    for (low, high, minStep, limit, start, step) in cases {
        let axis = ChartSampling.niceAxis(low: low, high: high, minStep: minStep, limit: limit)
        check(abs(axis.min - start) < 1e-9 && abs(axis.step - step) < 1e-9, "刻度 \(low)~\(high)")
        check(axis.min <= low + 1e-6 && axis.min + 4 * axis.step >= high - 1e-6, "刻度涵蓋資料 \(low)~\(high)")
    }
}

// CSV 匯出：系統用民國曆等其他曆法時，日期仍要是西元 (test_mac.sh 會以民國曆再跑一次)
do {
    let history = HistoryManager(storageURL: testRoot.appendingPathComponent("csv/history.json"))
    history.addPoint(temp: 24.5, hum: 50, volt: 3, battery: 90)
    let file = testRoot.appendingPathComponent("export.csv")
    try history.exportCSV(to: file)
    let row = try String(contentsOf: file, encoding: .utf8).split(separator: "\n")[1]
    let year = Calendar(identifier: .gregorian).component(.year, from: Date())
    check(row.hasPrefix("\(year)-") && row.hasSuffix(",24.50,50.0,3.000,90"), "CSV 日期為西元：\(row)")
} catch {
    check(false, "CSV 匯出失敗：\(error)")
}

// Discord：只送到 Discord 的 Webhook 網址 (以下網址都是虛構的)
do {
    let good = "https://discord.com/api/webhooks/" + "123/fake-token_1"
    for text in [good, " \(good)\n", "\(good)/", good.replacingOccurrences(of: "discord.com", with: "ptb.discord.com"),
                 good.replacingOccurrences(of: "discord.com/api", with: "discordapp.com/api/v10")] {
        check(DiscordWebhook.parse(text)?.absoluteString == good, "接受並統一格式：\(text)")
    }
    for text in ["", "https", good.replacingOccurrences(of: "https", with: "http"), good.replacingOccurrences(of: ".com", with: ".com.evil.test"),
                 good.replacingOccurrences(of: "discord.com", with: "discord.com@evil.test"), good.replacingOccurrences(of: "discord.com", with: "evil-discord.com"),
                 good.replacingOccurrences(of: ".com", with: ".com:8443"), "https://discord.com/api/webhooks/123", good + "/../../x", good + "?a=b", good + "\n" + good] {
        check(DiscordWebhook.parse(text) == nil, "拒絕：\(text)")
    }
    let payload = DiscordWebhook.payload(title: String(repeating: "@everyone", count: 500), body: "內容", date: Date(timeIntervalSince1970: 1_700_000_000))
    let content = payload["content"] as? String ?? ""
    check(content.count <= 2000 && content.hasSuffix("<t:1700000000:f>"), "過長的內容會截短，時間保留")
    check((payload["allowed_mentions"] as? [String: [String]]) == ["parse": []], "不會標記任何人")
    check(DiscordWebhook.failureMessage(status: 204) == nil && DiscordWebhook.failureMessage(status: 404)!.contains("失效")
          && DiscordWebhook.failureMessage(status: 429)!.contains("頻繁") && DiscordWebhook.failureMessage(status: 500)!.contains("500"), "狀態碼說明")
}

// 定時傳讀數：每個時段一次，對齊時鐘
do {
    let hour = Date(timeIntervalSince1970: 1_700_000_000 - 1_700_000_000.truncatingRemainder(dividingBy: 3600))
    func due(_ last: TimeInterval?, _ now: TimeInterval, _ minutes: Int = 60) -> Bool {
        ReadingPushPolicy.isDue(last: last.map { hour + $0 }, minutes: minutes, now: hour + now)
    }
    check(due(nil, 0) && !due(nil, 0, 0) && !due(0, 99_999, 0), "第一筆馬上傳；關閉時不傳")
    check(!due(1, 3599) && due(3599, 3600), "同一小時只傳一次，跨整點再傳")
    check(!due(3600 * 24 + 5, 3600 * 24 + 60) && due(3600 * 24 + 5, 60), "時鐘往回調不會停好幾小時")
    check(due(0, 600, 10) && !due(0, 599, 10), "10 分鐘間隔")
    check(ReadingPushPolicy.intervalMinutes.contains(ReadingPushPolicy.defaultMinutes), "預設值在選單裡")
}

try? FileManager.default.removeItem(at: testRoot)
print("通過 \(passed) 項，失敗 \(failures) 項")
exit(failures == 0 ? 0 : 1)
