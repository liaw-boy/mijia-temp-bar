import CoreLocation
import Foundation

// 居家感應：只在指定 Wi-Fi 時連線，但目前不在該網路 (虛構的 SSID 與座標)

var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { failures += 1 }
    print(ok ? "通過: \(name)" : "失敗: \(name)")
}

/// 命令列參數層：只存在記憶體，且優先於設定檔
func useSettings(_ values: [String: Any]) {
    UserDefaults.standard.removeVolatileDomain(forName: UserDefaults.argumentDomain)
    UserDefaults.standard.setVolatileDomain(values, forName: UserDefaults.argumentDomain)
}

useSettings([
    "WiFiOnlyEnabled": true, "TargetWiFiSSID": "Example-\(UUID().uuidString.prefix(8))",
    "GeofenceEnabled": true, "HomeLatitude": 10.0, "HomeLongitude": 20.0
])

let gatekeeper = LocationGatekeeper.shared  // 初始化時就會判斷一次，這時還沒有藍牙管理員
let bluetooth = BluetoothManager()
gatekeeper.bluetoothManager = bluetooth
gatekeeper.checkCurrentStatus()
check(!gatekeeper.isInHomeArea && bluetooth.isSuspended, "啟動時不在指定 Wi-Fi 也要停機")

let home = CLLocation(latitude: 10.0, longitude: 20.0)
gatekeeper.locationManager(CLLocationManager(), didUpdateLocations: [home])
check(bluetooth.isSuspended, "定位更新不能蓋過指定 Wi-Fi 的判斷")

gatekeeper.clearHomeLocation()
check(bluetooth.isSuspended, "清除居家位置後，不在指定 Wi-Fi 仍要停機")

// 只記得居家路由器、沒有座標的地理圍欄
useSettings(["WiFiOnlyEnabled": false, "GeofenceEnabled": true, "HomeGatewayMAC": "02:00:00:00:00:01"])
var gatewayMAC: String? = "02:00:00:00:00:01"
gatekeeper.readGateway = { ("192.0.2.1", gatewayMAC) }
func stateAfterCheck() -> Bool { gatekeeper.checkCurrentStatus(); return bluetooth.isSuspended }
check(!stateAfterCheck(), "連著居家路由器：運作")
gatewayMAC = nil
check(!stateAfterCheck(), "剛喚醒、還查不到路由器：維持原狀")
gatewayMAC = "02:00:00:00:00:02"
check(stateAfterCheck(), "只有路由器特徵時，換到別的路由器要停機")
gatewayMAC = nil
check(stateAfterCheck(), "離家後斷網：維持停機")
gatewayMAC = "02:00:00:00:00:01"
check(!stateAfterCheck(), "回到居家路由器：恢復")

UserDefaults.standard.removePersistentDomain(forName: ProcessInfo.processInfo.processName)
print("居家感應測試失敗 \(failures) 項")
exit(failures == 0 ? 0 : 1)
