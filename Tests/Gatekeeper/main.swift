import CoreLocation
import Foundation

// 居家感應：只在指定 Wi-Fi 時連線，但目前不在該網路 (虛構的 SSID 與座標)

var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { failures += 1 }
    print(ok ? "通過: \(name)" : "失敗: \(name)")
}

/// 等到條件成立 (讀路由器在背景執行)；最多 10 秒
func wait(_ name: String, until done: () -> Bool) {
    let deadline = Date().addingTimeInterval(10)
    while !done(), Date() < deadline { RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.01)) }
    if !done() { check(false, "等不到：\(name)") }
}

UserDefaults.standard.values = [
    "WiFiOnlyEnabled": true, "TargetWiFiSSID": "Example-\(UUID().uuidString.prefix(8))",
    "GeofenceEnabled": true, "HomeLatitude": 10.0, "HomeLongitude": 20.0
]

let gatekeeper = LocationGatekeeper.shared  // 初始化時就會判斷一次，這時還沒有藍牙管理員
let bluetooth = BluetoothManager()
gatekeeper.bluetoothManager = bluetooth
gatekeeper.checkCurrentStatus()
check(!gatekeeper.isInHomeArea && bluetooth.isSuspended, "啟動時不在指定 Wi-Fi 也要停機")

let homeLocation = CLLocation(latitude: 10.0, longitude: 20.0)
gatekeeper.locationManager(CLLocationManager(), didUpdateLocations: [homeLocation])
check(bluetooth.isSuspended, "定位更新不能蓋過指定 Wi-Fi 的判斷")

gatekeeper.clearHomeLocation()
check(bluetooth.isSuspended, "清除居家位置後，不在指定 Wi-Fi 仍要停機")

// 只記得居家路由器、沒有座標的地理圍欄
UserDefaults.standard.values = ["GeofenceEnabled": true, "HomeGatewayMAC": "02:00:00:00:00:01"]
var gatewayMAC: String? = "02:00:00:00:00:01"
gatekeeper.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: gatewayMAC) }
func settle(_ g: LocationGatekeeper = gatekeeper) { wait("判斷完") { !g.isReadingGateway } }
func stateAfterCheck() -> Bool { gatekeeper.checkCurrentStatus(); settle(); return bluetooth.isSuspended }
check(!stateAfterCheck(), "連著居家路由器：運作")
gatewayMAC = nil
check(!stateAfterCheck(), "剛喚醒、還查不到路由器：維持原狀")
gatewayMAC = "02:00:00:00:00:02"
check(stateAfterCheck(), "只有路由器特徵時，換到別的路由器要停機")
gatewayMAC = nil
check(stateAfterCheck(), "離家後斷網：維持停機")
gatewayMAC = "02:00:00:00:00:01"
check(!stateAfterCheck(), "回到居家路由器：恢復")

gatekeeper.matchesGateway = false
check(!stateAfterCheck(), "關掉 Wi-Fi 的路由器比對，不影響只靠路由器的地理圍欄")

gatekeeper.matchesGateway = true

// 剛到家還查不到路由器的 MAC：自己隔幾秒再查，查到就恢復；一直查不到也只查有限次
gatekeeper.macRetryDelay = 0.05
gatewayMAC = "02:00:00:00:00:02"
check(stateAfterCheck(), "先離家")
let readLock = NSLock()
var reads = 0
func readCount() -> Int { readLock.lock(); defer { readLock.unlock() }; return reads }
func count() -> Int { readLock.lock(); defer { readLock.unlock() }; reads += 1; return reads }
gatekeeper.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: count() < 3 ? nil : "02:00:00:00:00:01") }
gatekeeper.checkCurrentStatus()
wait("第三次讀到 MAC 後恢復") { !bluetooth.isSuspended }
settle()
reads = 0
gatekeeper.readGateway = { _ = count(); return NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: nil) }
gatekeeper.checkCurrentStatus()
wait("重查三次") { readCount() == 4 }
RunLoop.main.run(until: Date().addingTimeInterval(0.5))
check(readCount() == 4, "查不到 MAC 只重查三次：\(readCount())")

// 讀路由器的期間設定改了：舊結果丟掉，用新的重讀
let gate = DispatchSemaphore(value: 0)
gatekeeper.readGateway = { gate.wait(); return NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "02:00:00:00:00:02") }
gatekeeper.checkCurrentStatus()
check(gatekeeper.isReadingGateway && !bluetooth.isSuspended, "讀路由器不佔用主執行緒")
gatekeeper.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "02:00:00:00:00:01") }
gatekeeper.checkCurrentStatus()
gate.signal()
settle()
check(!bluetooth.isSuspended && gatekeeper.gateway?.gatewayMAC == "02:00:00:00:00:01", "過期的結果不採用")

// 暫停時按「設為目前位置」：讀到後才回報，並且真的恢復
func suspended(_ values: [String: Any]) -> (LocationGatekeeper, BluetoothManager) {
    UserDefaults.standard.values = values
    let g = LocationGatekeeper(), b = BluetoothManager()
    g.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "02:00:00:00:00:02") }
    g.bluetoothManager = b
    settle(g)
    g.checkCurrentStatus()
    settle(g)
    check(b.isSuspended, "先處於暫停")
    return (g, b)
}
do {
    let (g, b) = suspended(["GeofenceEnabled": true, "HomeGatewayMAC": "02:00:00:00:00:01"])
    g.locationManager(CLLocationManager(), didUpdateLocations: [homeLocation])
    settle(g)
    var result: Bool?
    g.recordCurrentAsHome { ok, _ in result = ok && !b.isSuspended }
    wait("設為目前位置") { result != nil }
    check(result == true && g.isInHomeArea, "設為目前位置後恢復讀取")
    check(g.homeGatewayMAC == "02:00:00:00:00:02", "記下新的路由器")
}

// 沒有位置也查不到這次的路由器：什麼都沒記下，不能因為以前記過就說已綁定
do {
    let (g, _) = suspended(["GeofenceEnabled": true, "HomeGatewayMAC": "02:00:00:00:00:01"])
    g.macRetryDelay = 0.05
    g.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: nil) }
    var result: Bool?
    g.recordCurrentAsHome { ok, _ in result = ok }
    wait("回報結果") { result != nil }
    check(result == false && g.homeGatewayMAC == "02:00:00:00:00:01", "沒有記下位置時要回報失敗")
}

// 讀路由器的期間又按一次、或按了清除：第一次按的一定要有回報，清除後不能再寫回去
do {
    let (g, _) = suspended(["GeofenceEnabled": true, "HomeGatewayMAC": "02:00:00:00:00:01"])
    g.locationManager(CLLocationManager(), didUpdateLocations: [homeLocation])
    settle(g)
    let gate = DispatchSemaphore(value: 0)
    g.readGateway = { gate.wait(); return NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "02:00:00:00:00:02") }
    var first: [Bool] = [], second: [Bool] = []
    g.recordCurrentAsHome { ok, _ in first.append(ok) }
    g.recordCurrentAsHome { ok, _ in second.append(ok) }
    gate.signal(); gate.signal()
    settle(g)
    check(first == [true] && second.isEmpty, "連按兩次由第一次回報：\(first) \(second)")

    g.recordCurrentAsHome { ok, _ in first.append(ok) }
    check(g.isReadingGateway, "還在讀路由器")
    g.clearHomeLocation()
    check(first == [true, false], "清除時要回報剛才的設定已取消：\(first)")
    gate.signal(); gate.signal()
    settle(g)
    check(!g.hasHomeLocation && !g.isEnabled && first == [true, false], "清除後不會又寫回居家位置")
}
do {  // 還在等座標時按清除，也要取消
    UserDefaults.standard.values = [:]
    let g = LocationGatekeeper()
    g.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "02:00:00:00:00:02") }
    var cancelled: [Bool] = [], again: [Bool] = []
    g.recordCurrentAsHome { ok, _ in cancelled.append(ok) }
    g.clearHomeLocation()
    check(cancelled == [false] && !g.hasHomeLocation, "等座標時清除要回報取消")
    g.recordCurrentAsHome { ok, _ in again.append(ok) }
    g.checkCurrentStatus(readingGateway: true)  // 例如網路剛好變了
    settle(g)
    check(again.isEmpty && !g.hasHomeLocation, "座標還沒等到，先不記")
    wait("再按一次會完成") { !again.isEmpty }
    check(again == [true] && cancelled == [false] && g.homeGatewayMAC != nil, "清除後再按一次照常完成")
}

// 只允許指定 Wi-Fi、讀不到名稱、又是新的路由器：說明仍然暫停與要怎麼做，也不自動認領
do {
    let wifi: [String: Any] = ["WiFiOnlyEnabled": true, "TargetWiFiSSID": "Example-A", "HomeGatewayMAC": "02:00:00:00:00:01"]
    let (g, b) = suspended(wifi)
    var message = ""
    for location in [nil, homeLocation] {
        if let location = location { g.locationManager(CLLocationManager(), didUpdateLocations: [location]) }
        settle(g)
        message = ""
        g.recordCurrentAsHome { ok, text in message = ok ? text : "" }
        wait("回報結果") { !message.isEmpty }
        check(b.isSuspended && message.contains("仍暫停讀取") && message.contains("重新設定"), "說明指定 Wi-Fi 要重新設定：\(message)")
    }
    g.setTargetWiFi(ssid: "Example-A")  // 照說明做就會恢復，之後也不再提示
    settle(g)
    message = ""
    g.recordCurrentAsHome { _, text in message = text }
    wait("回報結果") { !message.isEmpty }
    check(!b.isSuspended && !message.contains("暫停"), "重新設定後恢復，不再提示：\(message)")
}

// 離家的原因會寫進狀態檔與日誌：不能有距離；設定頁仍有
do {
    let (g, b) = suspended(["GeofenceEnabled": true, "HomeGatewayMAC": "02:00:00:00:00:01"])
    UserDefaults.standard.values["HomeLatitude"] = 11.0
    UserDefaults.standard.values["HomeLongitude"] = 20.0
    g.locationManager(CLLocationManager(), didUpdateLocations: [homeLocation])
    settle(g)
    check(b.isSuspended && b.reason == "已超出居家範圍" && (g.lastKnownDistance ?? 0) > 100_000, "離家的原因不含距離：\(b.reason)")
}

// 指定 Wi-Fi 從 A 改成 B：A 的路由器不能再算；1.10.3 記下的路由器屬於當時的指定 Wi-Fi
do {
    UserDefaults.standard.values = ["WiFiOnlyEnabled": true, "TargetWiFiSSID": "Example-A", "HomeGatewayMAC": "02:00:00:00:00:01"]
    let g = LocationGatekeeper(), b = BluetoothManager()
    g.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "02:00:00:00:00:01") }
    g.bluetoothManager = b
    settle(g)
    g.checkCurrentStatus()
    settle(g)
    check(!b.isSuspended, "讀不到名稱時，舊版記下的路由器仍然算連著指定 Wi-Fi")
    g.targetWiFiSSID = "Example-B"
    settle(g)
    check(b.isSuspended, "改成別的 Wi-Fi 後，舊的路由器不算")
    CWWiFiClient.currentSSID = "Example-A"
    g.setTargetWiFi(ssid: "Example-B")
    settle(g)
    check(b.isSuspended, "人在 A 時設定 B，不把 A 的路由器當成 B 的")
    CWWiFiClient.currentSSID = nil
    g.isEnabled = true
    g.isWiFiOnlyEnabled = false
    settle(g)
    check(!b.isSuspended, "地理圍欄仍用同一台路由器判斷")
    // 讀路由器的期間網路狀態又通知一次：綁定不能遺失
    let gate = DispatchSemaphore(value: 0)
    let direct = g.readGateway
    g.readGateway = { gate.wait(); return direct() }
    g.setTargetWiFi(ssid: "Example-B")
    g.readGateway = direct
    g.checkCurrentStatus()
    gate.signal()
    settle(g)
    check(!b.isSuspended && UserDefaults.standard.string(forKey: "HomeGatewayTarget") == "Example-B", "綁定時網路變動仍會綁定")
}
do {  // 只給地理圍欄用的路由器，之後才設定指定 Wi-Fi 並重開程式：不能被認領
    UserDefaults.standard.values = ["GeofenceEnabled": true, "HomeGatewayMAC": "02:00:00:00:00:01"]
    _ = LocationGatekeeper()
    UserDefaults.standard.values["WiFiOnlyEnabled"] = true
    UserDefaults.standard.values["TargetWiFiSSID"] = "Example-B"
    let g = LocationGatekeeper(), b = BluetoothManager()
    g.readGateway = { NetworkSignature(gatewayIP: "192.0.2.1", gatewayMAC: "02:00:00:00:00:01") }
    g.bluetoothManager = b
    settle(g)
    g.checkCurrentStatus()
    settle(g)
    check(b.isSuspended, "地理圍欄的路由器不會變成指定 Wi-Fi 的")

    // 關掉指定 Wi-Fi，地理圍欄卻讀不到位置：維持暫停，但說明原因
    UserDefaults.standard.values["HomeGatewayMAC"] = nil
    UserDefaults.standard.values["HomeLatitude"] = 10.0
    UserDefaults.standard.values["HomeLongitude"] = 20.0
    g.isWiFiOnlyEnabled = false
    settle(g)
    check(b.isSuspended && g.isLocationUnavailable && b.reason.contains("讀不到目前位置"), "讀不到位置要說明：\(b.reason)")
    g.locationManager(CLLocationManager(), didUpdateLocations: [homeLocation])
    settle(g)
    check(!b.isSuspended && !g.isLocationUnavailable, "讀到位置後恢復")
}

print("居家感應測試失敗 \(failures) 項")
exit(failures == 0 ? 0 : 1)
