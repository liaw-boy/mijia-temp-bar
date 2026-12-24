import CoreBluetooth
import Foundation

// 藍牙輪詢流程測試：用替身模擬藍牙開關、停機與連線，不碰真的裝置

var failures = 0
func check(_ ok: Bool, _ name: String, line: Int = #line) {
    if !ok { failures += 1; print("✗ \(name) (main.swift:\(line))") }
}

final class Recorder: BluetoothManagerDelegate {
    var status: [String: String] = [:]
    var reachable: [String: Bool] = [:]
    var readings: [SensorReading] = []
    var adapter = ""
    func didUpdateAdapterStatus(_ status: String, available: Bool) { adapter = status }
    func didUpdateDeviceStatus(_ s: String, deviceID: String, reachable r: Bool?) {
        status[deviceID] = s
        if let r = r { reachable[deviceID] = r }
    }
    func didUpdateReading(_ reading: SensorReading, deviceID: String) { readings.append(reading) }
    func didFailWithError(_ error: String) {}
    func historyGapStart(deviceID: String, interval: TimeInterval) -> Date? { nil }
    func didReceiveHourlyHistory(_ records: [HourlyRecord], deviceNow: UInt32, reading: SensorReading,
                                 deviceID: String, coveredThrough: Date?) {}
}

let serviceUUID = CBUUID(string: "EBE0CCB0-7A0A-4B0C-8A1A-6FF2997DA3A6")
let charUUID = CBUUID(string: "EBE0CCC1-7A0A-4B0C-8A1A-6FF2997DA3A6")
let stockID = "00000000-0000-0000-0000-0000000000A1"
let broadcastID = "00000000-0000-0000-0000-0000000000B2"

struct Rig {
    let manager = BluetoothManager()
    let recorder = Recorder()
    let central = CBCentralManager.last!
    let peripheral = CBPeripheral(UUID(uuidString: stockID)!)
    init(_ devices: [DeviceRecord]) {
        manager.delegate = recorder
        central.known = [peripheral]
        manager.setDevices(devices, order: devices.map(\.id))
        settle()
    }
    /// 等到馬上要做的排程檢查都做完 (下一次檢查在半秒以後)；最多等 5 秒
    func settle(line: Int = #line) {
        let deadline = Date().addingTimeInterval(5)
        while (manager.schedulerTimer?.fireDate.timeIntervalSinceNow ?? -1) < 0.5, Date() < deadline {
            RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.02))
        }
        check(Date() < deadline, "排程檢查沒有在時限內做完", line: line)
    }
    func power(_ state: CBManagerState) {
        central.state = state
        manager.centralManagerDidUpdateState(central)
    }
    /// 連上並回傳一筆讀數 (24.5°C、50%、3.0V)
    func answer() {
        let char = CBCharacteristic(charUUID)
        char.value = Data([0x92, 0x09, 50, 0xB8, 0x0B])
        peripheral.services = [CBService(serviceUUID, [char])]
        manager.centralManager(central, didConnect: peripheral)
        manager.peripheral(peripheral, didDiscoverServices: nil)
        manager.peripheral(peripheral, didDiscoverCharacteristicsFor: peripheral.services![0], error: nil)
        manager.peripheral(peripheral, didUpdateValueFor: char, error: nil)
    }
    func advertise(_ id: String = broadcastID) {
        let p = CBPeripheral(UUID(uuidString: id)!)
        // BTHome v2：溫度 25.0°C、濕度 50%、電量 80%
        let data = Data([0x40, 0x01, 80, 0x02, 0xC4, 0x09, 0x03, 0x88, 0x13])
        manager.centralManager(central, didDiscover: p,
                               advertisementData: [CBAdvertisementDataServiceDataKey: [CBUUID(string: "FCD2"): data]], rssi: -60)
    }
}
let stock = DeviceRecord(id: stockID, name: "測試書房", kind: .stock)
let broadcast = DeviceRecord(id: broadcastID, name: "測試臥室", kind: .broadcast)

// 正常讀取一次
let normal = Rig([stock])
check(normal.central.connects.count == 1, "加入後立刻連線")
normal.answer()
check(normal.recorder.readings.map(\.temperature) == [24.5] && normal.recorder.reachable[stockID] == true, "讀到數值")
check(normal.peripheral.state == .disconnected, "讀完就斷線")

// 連線途中停機或藍牙關閉：狀態不能一直停在「連線中」
for (name, interrupt) in [("離家停機", { (r: Rig) in r.manager.suspend() }), ("藍牙關閉", { $0.power(.poweredOff) })] {
    let r = Rig([stock])
    check(r.recorder.status[stockID] == "更新數據連線中...", "\(name)前正在連線")
    interrupt(r)
    check(r.recorder.status[stockID] == "已中斷，等待下次更新", "\(name)中斷後狀態要更新")
    check(r.recorder.reachable[stockID] == nil, "\(name)不算連不到")
}

// 系統時間往回調一天：原廠裝置立刻重排，不能等時鐘追上；廣播裝置照常更新
let clock = Rig([stock, broadcast])
clock.answer()
clock.advertise()
check(clock.recorder.readings.count == 2, "調時間前各有一筆讀數")
clock.manager.clock = { Date().addingTimeInterval(-86400) }
clock.manager.setDevices([stock, broadcast], order: [stockID])  // 觸發一次排程檢查
clock.settle()
check(clock.central.connects.count == 2, "時間往回調後立刻重新連線")
clock.manager.broadcastClock = { Date(timeIntervalSinceReferenceDate: ProcessInfo.processInfo.systemUptime + 11) }
clock.advertise()
check(clock.recorder.readings.count == 3, "時間往回調後仍接受廣播")

// 開源廣播：收到後掃描休息，歷史取樣不能變少；一小時內每 7 秒廣播一次，掃描中才收得到
for (interval, minSamples, maxScan) in [(10.0, 250, 3600), (30, 95, 1100), (60, 53, 500), (90, 37, 600), (300, 11, 500)] {
    let r = Rig([broadcast])
    r.manager.setRefreshInterval(interval)
    let start = r.manager.broadcastClock()
    var samples = 0, lastSample = -Double.infinity, scanned = 0
    for t in 0..<3600 {
        r.manager.broadcastClock = { start.addingTimeInterval(Double(t)) }
        r.manager.setDevices([broadcast], order: [])  // 觸發掃描判斷 (平常由計時器觸發)
        guard r.central.isScanning else { continue }
        scanned += 1
        let before = r.recorder.readings.count
        if t % 7 == 0 { r.advertise() }
        if r.recorder.readings.count > before, Double(t) - lastSample >= interval { samples += 1; lastSample = Double(t) }
    }
    check(samples >= minSamples && scanned <= maxScan, "間隔 \(Int(interval)) 秒：記 \(samples) 筆，掃描 \(scanned) 秒")
    if CommandLine.arguments.contains("-v") { print("間隔 \(Int(interval)) 秒：記 \(samples) 筆，掃描 \(scanned) 秒") }
}

// 上面每秒強制檢查一次；實際靠計時器醒來，休息結束時就要醒，不能等到下一次例行檢查
let wake = Rig([broadcast])
wake.manager.setRefreshInterval(30)
wake.settle()
wake.advertise()
wake.settle()
let wakeIn = wake.manager.schedulerTimer?.fireDate.timeIntervalSinceNow ?? .infinity
check(!wake.central.isScanning && wakeIn <= 30, "休息 30 秒後醒來再掃描：\(Int(wakeIn)) 秒後")

// 廣播休息時，搜尋新裝置照樣掃描；喚醒後立刻找；不在附近的裝置不會讓掃描一直開著
let rest = Rig([broadcast])
let restStart = rest.manager.broadcastClock()
var elapsed = 0.0
rest.manager.broadcastClock = { restStart.addingTimeInterval(elapsed) }
rest.advertise()
check(!rest.central.isScanning, "收到廣播後掃描休息")
rest.manager.startDiscovery(onUpdate: { _, _ in }, onFinish: { _ in })
check(rest.central.isScanning, "休息中仍能搜尋新裝置")
rest.manager.stopDiscovery()
check(!rest.central.isScanning, "搜尋結束後繼續休息")
rest.manager.reprobeAll(reason: "測試")
check(rest.central.isScanning, "喚醒後立刻掃描")
var searching = 0
for t in 0..<7200 {
    elapsed = Double(t)
    rest.manager.setDevices([broadcast], order: [])
    if t >= 3600, rest.central.isScanning { searching += 1 }
}
check(searching > 600 && searching <= 720, "不在附近時每 5 分鐘找 1 分鐘：\(searching) 秒")

// 系統時間往前跳一天：剛收到的廣播裝置不能變成「未收到廣播」
let forward = Rig([broadcast])
forward.advertise()
forward.manager.clock = { Date().addingTimeInterval(86400) }
forward.manager.setDevices([broadcast], order: [])
forward.settle()
check(forward.recorder.status[broadcastID] == nil, "時間往前跳不誤判收不到廣播")

// 藍牙關了一陣子再打開、按「全部更新」：立刻掃描，不等下一輪；離家停機時不掃描
for (name, act) in [("藍牙重新開啟", { (r: Rig) in r.power(.poweredOff); r.power(.poweredOn) }), ("全部更新", { $0.manager.refresh() })] {
    let r = Rig([broadcast])
    r.manager.setRefreshInterval(300)
    let start = r.manager.broadcastClock()
    r.manager.broadcastClock = { start.addingTimeInterval(700) }  // 超過 10 分鐘沒收到，正在休息
    r.manager.setDevices([broadcast], order: [])
    check(!r.central.isScanning, "\(name)前沒有在掃描")
    act(r)
    check(r.central.isScanning, "\(name)後立刻掃描")
    r.manager.suspend()
    act(r)
    check(!r.central.isScanning, "離家停機時\(name)不掃描")
}

// 連線原廠裝置的期間，廣播裝置的掃描休息照樣準時結束 (不能等連線結束)
let busy = Rig([stock, broadcast])
busy.manager.setRefreshInterval(30)
busy.settle()
busy.advertise()
busy.settle()
let busyWake = busy.manager.schedulerTimer?.fireDate.timeIntervalSinceNow ?? .infinity
check(busy.peripheral.state == .connecting && !busy.central.isScanning && busyWake > 0 && busyWake <= 30, "連線中也會在休息結束時醒來：\(busyWake) 秒後")

// 反過來：廣播先在休息，之後才開始連線
let later = Rig([broadcast])
later.manager.setRefreshInterval(30)
later.settle()
later.advertise()
later.settle()
later.manager.setDevices([stock, broadcast], order: [stockID])
later.settle()
let laterWake = later.manager.schedulerTimer?.fireDate.timeIntervalSinceNow ?? .infinity
check(later.peripheral.state == .connecting && !later.central.isScanning && laterWake > 0 && laterWake <= 30, "休息中開始連線也會準時醒來：\(laterWake) 秒後")

// 多台廣播裝置：全部收到才休息；只有沒出現的那台變成收不到
let secondID = "00000000-0000-0000-0000-0000000000C3"
let second = DeviceRecord(id: secondID, name: "測試客廳", kind: .broadcast)
let several = Rig([broadcast, second])
let severalStart = several.manager.broadcastClock()
var severalElapsed = 0.0
several.manager.broadcastClock = { severalStart.addingTimeInterval(severalElapsed) }
several.manager.setDevices([broadcast, second], order: [])
several.advertise()
check(several.central.isScanning, "還有一台沒收到：繼續掃描")
several.advertise(secondID)
check(!several.central.isScanning && several.recorder.readings.count == 2, "兩台都收到才休息")
severalElapsed = 601
several.advertise()
several.manager.setDevices([broadcast, second], order: [])
several.settle()
check(several.recorder.reachable == [secondID: false], "只有沒出現的那台變成收不到")

// 搜尋時附近有大量偽造廣播：候選有上限，已加入的裝置仍在
let flood = Rig([broadcast])
var found: [DiscoveredDevice] = []
flood.manager.startDiscovery(duration: 1, onUpdate: { _, _ in }, onFinish: { found = $0 })
for i in 0..<150 { flood.advertise(String(format: "00000000-0000-0000-0000-%012d", 1000 + i)) }
flood.advertise()
let floodEnd = Date().addingTimeInterval(10)
while found.isEmpty, Date() < floodEnd { RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.05)) }
check(found.count == DeviceDiscovery.maxCandidates + 1 && found.contains { $0.id == broadcastID }, "搜尋候選有上限：\(found.count) 台")

// 仍然暫停但原因變了：狀態列的說明跟著改
let paused = Rig([stock])
paused.manager.suspend(reason: "原因一")
paused.manager.suspend(reason: "原因二")
check(paused.recorder.adapter.hasPrefix("原因二"), "暫停原因更新：\(paused.recorder.adapter)")

print("藍牙流程測試失敗 \(failures) 項")
exit(failures == 0 ? 0 : 1)
