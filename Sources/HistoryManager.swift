import Foundation

struct HistoryPoint: Codable, Equatable {
    let timestamp: Date
    let temperature: Double
    let humidity: Double
    let voltage: Double
    let batteryPercent: Int
}

/// 歷史採樣點 (每台裝置一個檔：Application Support/MijiaTempBar/history/<裝置>.json) 與 CSV 匯出
final class HistoryManager {
    /// 舊版單一裝置的歷史檔 (只讀取來遷移，不再寫入)
    static var legacyURL: URL { AppPaths.supportDir.appendingPathComponent("history.json") }
    static var historyDir: URL { AppPaths.supportDir.appendingPathComponent("history", isDirectory: true) }

    private static var instances: [URL: HistoryManager] = [:]

    /// 同一台裝置共用同一個實例 (儀表板與狀態列看到的是同一份資料)
    static func forDevice(_ id: String, in dir: URL = HistoryManager.historyDir) -> HistoryManager {
        let url = dir.appendingPathComponent("\(DeviceList.fileID(id)).json")
        if let existing = instances[url] { return existing }
        let manager = HistoryManager(storageURL: url)
        instances[url] = manager
        return manager
    }

    private(set) var points: [HistoryPoint] = []
    let storageURL: URL
    private var readOnly = false  // 讀不到或無法另存原檔時不寫入，避免蓋掉使用者的歷史
    /// 筆數保險上限：更新間隔最短 10 秒時，最近 30 天的完整資料約 26 萬筆，加上壓縮後的舊資料
    private let maxPoints = 300_000

    /// 編碼與寫檔都在這裡排隊，不佔用主執行緒；依序執行，舊內容不會蓋掉新的
    private static let io = DispatchQueue(label: "com.boywei.MijiaTempBar.history", qos: .utility)
    /// 每次都要重寫整個檔案：更新間隔很短時最多每分鐘寫一次 (當機最多少這一分鐘，正常結束由 flush 補寫)
    private static let saveInterval: TimeInterval = 60
    private var lastSave: TimeInterval?  // 開機後的秒數，不受調整時間影響
    private var savePending = false
    private var lastSaveFailed = false  // 只在 io 佇列讀寫

    static let retentionKey = "HistoryRetentionDays"
    /// 歷史保存天數 (設定頁可選)；最近 30 天完整保留，更舊的每小時留一筆
    static var retentionDays: Int {
        get {
            let d = UserDefaults.standard.integer(forKey: retentionKey)
            return DeviceHistory.retentionOptions.contains(d) ? d : DeviceHistory.retentionOptions[0]
        }
        set { UserDefaults.standard.set(newValue, forKey: retentionKey) }
    }

    init(storageURL: URL) {
        self.storageURL = storageURL
        loadHistory()
    }

    var lastPoint: HistoryPoint? { points.last }

    func addPoint(temp: Double, hum: Double, volt: Double, battery: Int, at date: Date = Date()) {
        points.append(HistoryPoint(timestamp: date, temperature: temp, humidity: hum, voltage: volt, batteryPercent: battery))
        guard !savePending else { return }
        let wait = lastSave.map { $0 + Self.saveInterval - ProcessInfo.processInfo.systemUptime } ?? 0
        guard wait > 0 else { return compactAndSave() }
        savePending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + wait) { [self] in
            if savePending { compactAndSave() }
        }
    }

    /// 結束程式前：補寫還沒存的讀數，並等寫檔完成
    static func flush() {
        for manager in instances.values where manager.savePending { manager.compactAndSave() }
        io.sync {}
    }

    /// 遷移回填或用裝置歷史補空白後整批寫回；回傳時已寫完，false 表示沒有寫進檔案
    @discardableResult
    func replaceAll(_ newPoints: [HistoryPoint]) -> Bool {
        points = newPoints
        compactAndSave()
        return Self.io.sync { !readOnly && !lastSaveFailed }
    }

    /// 依保存天數清掉過期資料、超過 30 天的合併成每小時一筆，再寫檔
    private func compactAndSave(now: Date = Date()) {
        savePending = false
        lastSave = ProcessInfo.processInfo.systemUptime
        points = DeviceHistory.compact(points, now: now, retentionDays: Self.retentionDays)
        if points.count > maxPoints {
            points.removeFirst(points.count - maxPoints)
        }
        saveHistory()
    }

    private func saveHistory() {
        guard !readOnly else { return }
        Self.io.async { [self, points, storageURL] in
            do {
                let data = try JSONEncoder().encode(points)
                try FileManager.default.createDirectory(at: storageURL.deletingLastPathComponent(),
                                                        withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
                try data.write(to: storageURL, options: .atomic)
                lastSaveFailed = false
            } catch {
                lastSaveFailed = true
                DispatchQueue.main.async { mijiaLog("無法寫入歷史檔 \(storageURL.lastPathComponent)：\(error.localizedDescription)") }
            }
        }
    }

    private func loadHistory() {
        guard FileManager.default.fileExists(atPath: storageURL.path) else { return }
        guard let data = try? Data(contentsOf: storageURL) else {
            readOnly = true
            mijiaLog("無法讀取歷史檔 \(storageURL.lastPathComponent)，本次不寫入")
            return
        }
        guard let loaded = try? JSONDecoder().decode([HistoryPoint].self, from: data) else {
            setAsideCorrupted()
            return
        }
        points = loaded
    }

    /// 損毀的檔案先另存一份，避免下次寫入時被默默覆蓋
    private func setAsideCorrupted() {
        let name = storageURL.deletingPathExtension().lastPathComponent
        let backup = storageURL.deletingLastPathComponent()
            .appendingPathComponent("\(name).corrupt-\(Int(Date().timeIntervalSince1970)).json")
        do {
            if try FileOps.copyWithoutOverwrite(from: storageURL, to: backup) {
                mijiaLog("歷史檔損毀，已另存為 \(backup.lastPathComponent)")
            } else {
                readOnly = true  // 同一秒的備份已存在，保守起見不覆蓋原檔
            }
        } catch {
            readOnly = true
            mijiaLog("歷史檔損毀且無法另存，本次不寫入: \(error.localizedDescription)")
        }
    }

    // MARK: - 統計指標
    private func todayPoints(now: Date) -> [HistoryPoint] {
        let start = Calendar.current.startOfDay(for: now)
        return points.filter { $0.timestamp >= start }
    }

    func todayTemperatureRange(now: Date = Date()) -> (min: Double, max: Double)? {
        let temps = todayPoints(now: now).map(\.temperature)
        guard let lo = temps.min(), let hi = temps.max() else { return nil }
        return (lo, hi)
    }

    var minTemperature: Double? { points.map { $0.temperature }.min() }
    var maxTemperature: Double? { points.map { $0.temperature }.max() }
    var minHumidity: Double? { points.map { $0.humidity }.min() }
    var maxHumidity: Double? { points.map { $0.humidity }.max() }
    var minVoltage: Double? { points.map { $0.voltage }.min() }
    var maxVoltage: Double? { points.map { $0.voltage }.max() }

    // MARK: - 匯出 CSV
    func exportCSV(to url: URL) throws {
        var csv = "時間,溫度 (°C),濕度 (%),電壓 (V),電量百分比 (%)\n"
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")  // 固定西元年與 24 小時制，不隨系統曆法改變
        df.dateFormat = "yyyy-MM-dd HH:mm:ss"

        for p in points {
            let row = "\(df.string(from: p.timestamp)),\(String(format: "%.2f", p.temperature)),\(String(format: "%.1f", p.humidity)),\(String(format: "%.3f", p.voltage)),\(p.batteryPercent)\n"
            csv.append(row)
        }
        try csv.write(to: url, atomically: true, encoding: .utf8)
    }
}

/// 裝置歷史補到哪裡 (每台裝置)。寫進歷史檔才記，否則那段空白再也不會補；
/// 寫不進去時先停一陣子不讀，否則同一段空白每次輪詢都會重讀，耗溫濕度計的電池
struct BackfillProgress {
    static let key = "HistoryBackfillCoveredUntil"  // [裝置 id: 上次完整讀過裝置歷史的時間]
    static let retryInterval: TimeInterval = 3 * 3600

    let store: KeyValueStore
    private var failedAt: [String: TimeInterval] = [:]  // 開機後的秒數

    init(store: KeyValueStore) { self.store = store }

    func covered(_ id: String) -> Date? { (store.object(forKey: Self.key) as? [String: Date])?[id] }

    func isPaused(_ id: String, uptime: TimeInterval = ProcessInfo.processInfo.systemUptime) -> Bool {
        failedAt[id].map { uptime - $0 < Self.retryInterval } ?? false
    }

    /// 寫入補好的歷史，成功才記下補到 through；回傳是否寫成功
    mutating func save(_ points: [HistoryPoint], to history: HistoryManager, id: String, through: Date?,
                       uptime: TimeInterval = ProcessInfo.processInfo.systemUptime) -> Bool {
        guard history.replaceAll(points) else {
            failedAt[id] = uptime
            return false
        }
        failedAt[id] = nil
        if let through = through {
            var all = store.object(forKey: Self.key) as? [String: Date] ?? [:]
            all[id] = through
            store.set(all, forKey: Self.key)
        }
        return true
    }

    /// 保存天數變長：從頭再補
    mutating func reset() {
        failedAt = [:]
        store.set(nil, forKey: Self.key)
    }
}
