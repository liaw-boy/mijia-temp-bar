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

/// 備用通知：測試不跳真的通知
final class NSAppleScript {
    init?(source: String) {}
    func executeAndReturnError(_ error: inout NSDictionary?) {}
}

/// 代替 Discord 回應：記下請求，不連網。status 為 nil 時模擬斷線
final class FakeDiscord: URLProtocol {
    static var status: Int? = 204
    static var holds = false            // 先不回應，模擬傳送中
    static var held: FakeDiscord?
    static var stopped = 0
    static var requests: [(url: String, method: String, content: String)] = []
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        var body = Data()
        if let stream = request.httpBodyStream {
            stream.open()
            var buffer = [UInt8](repeating: 0, count: 4096)
            while case let n = stream.read(&buffer, maxLength: buffer.count), n > 0 { body.append(contentsOf: buffer[0..<n]) }
            stream.close()
        }
        let json = (try? JSONSerialization.jsonObject(with: body)) as? [String: Any]
        let entry = (request.url!.absoluteString, request.httpMethod ?? "", json?["content"] as? String ?? "")
        let hold = DispatchQueue.main.sync { () -> Bool in
            FakeDiscord.requests.append(entry)
            if FakeDiscord.holds { FakeDiscord.held = self }
            return FakeDiscord.holds
        }
        if !hold { respond() }
    }
    func respond() {
        guard let status = FakeDiscord.status else {
            client?.urlProtocol(self, didFailWithError: URLError(.networkConnectionLost))
            return
        }
        let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
        if status == 307 {
            client?.urlProtocol(self, wasRedirectedTo: URLRequest(url: URL(string: "https://example.com/elsewhere")!), redirectResponse: response)
        } else {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() { DispatchQueue.main.async { FakeDiscord.stopped += 1 } }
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
