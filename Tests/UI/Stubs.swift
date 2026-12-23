import AppKit
import CoreLocation

// 測試用替身：同名類別會蓋過系統的，測試不跳對話框與授權視窗，也不讀真的 Wi-Fi、偏好設定與歷史

final class NSAlert {
    static var shown: [String] = []
    var messageText = ""
    var informativeText = ""
    var alertStyle = AppKit.NSAlert.Style.informational
    var accessoryView: NSView?
    var window = NSWindow()
    var buttons: [NSButton] = []
    @discardableResult func addButton(withTitle title: String) -> NSButton {
        buttons.append(NSButton(title: title, target: nil, action: nil))
        return buttons.last!
    }
    @discardableResult func runModal() -> NSApplication.ModalResponse {
        NSAlert.shown.append(messageText)
        return .alertSecondButtonReturn
    }
}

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

final class CWWiFiClient {
    static var currentSSID: String?
    static func shared() -> CWWiFiClient { CWWiFiClient() }
    func interface() -> CWWiFiClient? { self }
    func ssid() -> String? { CWWiFiClient.currentSSID }
}

final class UserDefaults {
    static let standard = UserDefaults()
    var values: [String: Any] = [:]
    func object(forKey key: String) -> Any? { values[key] }
    func string(forKey key: String) -> String? { values[key] as? String }
    func bool(forKey key: String) -> Bool { values[key] as? Bool ?? false }
    func double(forKey key: String) -> Double { values[key] as? Double ?? 0 }
    func integer(forKey key: String) -> Int { values[key] as? Int ?? 0 }
    func dictionary(forKey key: String) -> [String: Any]? { values[key] as? [String: Any] }
    func set(_ value: Any?, forKey key: String) { values[key] = value }
    func removeObject(forKey key: String) { values[key] = nil }
}

enum AppPaths {
    static let supportDir = FileManager.default.temporaryDirectory.appendingPathComponent("mijia-tests-ui-\(UUID().uuidString)", isDirectory: true)
    static let logFile = supportDir.appendingPathComponent("test.log")
    static let statusJSON = supportDir.appendingPathComponent("status.json")
}

func mijiaLog(_ message: String) {}

/// 虛構的裝置資料
final class FakeCoordinator: DeviceCoordinator {
    var devices: [DeviceRecord] = []
    var primaryID: String?
    var displayedID: String? { primaryID }
    var globalStatus: String?
    var states: [String: DeviceState] = [:]
    func state(for id: String) -> DeviceState { states[id] ?? DeviceState() }
    func setPrimary(_ id: String) {}
    func refresh(_ id: String?) {}
    func renameDevice(_ id: String) {}
    func removeDevice(_ id: String) {}
    func openDeviceSearch() {}
    func historyRetentionExtended() {}
    func openSettings() {}
    func quit() {}
}
