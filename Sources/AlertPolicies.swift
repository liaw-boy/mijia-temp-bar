import Foundation

/// 低電量與濕度通知的判斷規則 (純邏輯，每台裝置各自一份狀態)
enum LowBatteryPolicy {
    static let lowPercent = 15
    static let lowVoltage = 2.60
    static let recoveredPercent = 30            // 換新電池 (電量與電壓都回升到此值以上) 重置冷卻
    static let recoveredVoltage = 2.70          // 電壓隨溫度與負載跳動，要明顯高於低電壓門檻
    static let cooldown: TimeInterval = 86400   // 24 小時內不重複提醒

    static func isLow(percent: Int, voltage: Double) -> Bool {
        percent <= lowPercent || voltage <= lowVoltage
    }

    /// 回傳 (是否通知, 新的上次通知時間)
    static func next(lastAlert: Date?, percent: Int, voltage: Double, now: Date) -> (notify: Bool, lastAlert: Date?) {
        guard isLow(percent: percent, voltage: voltage) else {
            return (false, percent > recoveredPercent && voltage > recoveredVoltage ? nil : lastAlert)
        }
        // 上次時間在未來 (系統時間往回調)：當作已經到期，否則可能好幾天都不提醒
        if let last = lastAlert, (0..<cooldown).contains(now.timeIntervalSince(last)) {
            return (false, last)
        }
        return (true, now)
    }
}

/// 濕度上下限警示的狀態機：進入超標狀態通知一次，持續超標每 3 小時再提醒；回到範圍內 (含 2% 緩衝) 才重新武裝
struct HumidityMonitor {
    enum Level { case normal, high, low }

    static let repeatInterval: TimeInterval = 3 * 3600
    static let hysteresis = 2.0

    private(set) var state: Level = .normal
    private(set) var lastAlert: Date?

    /// 回傳 .high / .low 表示此刻應通知，nil 表示不通知
    mutating func check(humidity: Double, high: Double, low: Double, now: Date) -> Level? {
        let current: Level = humidity > high ? .high : (humidity < low ? .low : .normal)
        if current == .normal {
            let margin = min(Self.hysteresis, high - low)  // 上下限很近時緩衝跟著縮小，才回得到正常
            if state == .high ? humidity <= high - margin : humidity >= low + margin {
                state = .normal
                lastAlert = nil
            }
            return nil
        }
        let newExcursion = current != state
        let repeatDue = lastAlert.map { !(0..<Self.repeatInterval).contains(now.timeIntervalSince($0)) } ?? true
        guard newExcursion || repeatDue else { return nil }
        state = current
        lastAlert = now
        return current
    }
}

/// 定時把目前讀數傳到 Discord：對齊時鐘的固定時段 (例如每個整點)，每台裝置每個時段傳第一筆讀數
enum ReadingPushPolicy {
    static let intervalMinutes = [0, 10, 30, 60, 180, 360, 720]  // 0 = 關閉
    static let defaultMinutes = 60
    static let missingGrace: TimeInterval = 300  // 偶爾一次逾時很常見，持續連不到這麼久才算不在範圍內

    static func isDue(last: Date?, minutes: Int, now: Date) -> Bool {
        guard minutes > 0 else { return false }
        guard let last else { return true }
        let slot = { (date: Date) in (date.timeIntervalSince1970 / Double(minutes * 60)).rounded(.down) }
        return slot(now) != slot(last)
    }
}
