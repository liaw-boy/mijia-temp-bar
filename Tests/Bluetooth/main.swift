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
    func didUpdateAdapterStatus(_ status: String, available: Bool) {}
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
        spin()
    }
    func spin(_ seconds: TimeInterval = 0.15) { RunLoop.main.run(until: Date().addingTimeInterval(seconds)) }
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
    func advertise() {
        let p = CBPeripheral(UUID(uuidString: broadcastID)!)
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
clock.spin()
check(clock.central.connects.count == 2, "時間往回調後立刻重新連線")
clock.advertise()
check(clock.recorder.readings.count == 3, "時間往回調後仍接受廣播")

print("藍牙流程測試失敗 \(failures) 項")
exit(failures == 0 ? 0 : 1)
