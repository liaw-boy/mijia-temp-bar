import CoreLocation
import Foundation

// 測試用替身：同名類別會蓋過 CoreLocation 的，測試不會跳出定位授權視窗，也不碰藍牙與偏好設定檔

final class CLLocationManager {
    weak var delegate: CLLocationManagerDelegate?
    var desiredAccuracy = 0.0
    var distanceFilter = 0.0
    var authorizationStatus: CLAuthorizationStatus = .denied
    var location: CLLocation?
    func startUpdatingLocation() {}
    func stopUpdatingLocation() {}
    func requestWhenInUseAuthorization() {}
}

final class UserDefaults {
    static let standard = UserDefaults()
    var values: [String: Any] = [:]
    func object(forKey key: String) -> Any? { values[key] }
    func string(forKey key: String) -> String? { values[key] as? String }
    func bool(forKey key: String) -> Bool { values[key] as? Bool ?? false }
    func double(forKey key: String) -> Double { values[key] as? Double ?? 0 }
    func set(_ value: Any?, forKey key: String) { values[key] = value }
    func removeObject(forKey key: String) { values[key] = nil }
}

final class BluetoothManager {
    private(set) var isSuspended = false
    private(set) var reason = ""
    func suspend(reason: String) { isSuspended = true; self.reason = reason }
    func resume() { isSuspended = false }
}

func mijiaLog(_ message: String) {}

final class CWWiFiClient {
    static var currentSSID: String?
    static func shared() -> CWWiFiClient { CWWiFiClient() }
    func interface() -> CWWiFiClient? { self }
    func ssid() -> String? { CWWiFiClient.currentSSID }
}
