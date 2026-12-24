import AppKit
import CoreLocation
import CoreWLAN
import Network

protocol LocationGatekeeperDelegate: AnyObject {
    func locationGatekeeperDidChangeState(isHome: Bool, reason: String)
}

final class LocationGatekeeper: NSObject, CLLocationManagerDelegate {
    static let shared = LocationGatekeeper()

    private var locationManager: CLLocationManager!
    private var pathMonitor: NWPathMonitor?
    private let monitorQueue = DispatchQueue(label: "com.boywei.MijiaTempBar.networkMonitor")

    // 偏好設定鍵值
    private let enabledKey = "GeofenceEnabled"
    private let homeLatKey = "HomeLatitude"
    private let homeLonKey = "HomeLongitude"
    private let radiusKey = "GeofenceRadius"
    private let homeGatewayMACKey = "HomeGatewayMAC"
    private let homeGatewayIPKey = "HomeGatewayIP"
    private let targetSSIDKey = "TargetWiFiSSID"
    private let wifiOnlyEnabledKey = "WiFiOnlyEnabled"
    private let wifiMatchGatewayKey = "WiFiMatchGateway"

    weak var bluetoothManager: BluetoothManager?
    weak var delegate: LocationGatekeeperDelegate?

    // 狀態
    private(set) var isInHomeArea: Bool = true
    private(set) var lastKnownDistance: Double?
    private(set) var lastKnownLocation: CLLocation?

    var isWiFiOnlyEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: wifiOnlyEnabledKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: wifiOnlyEnabledKey)
            if newValue {
                startMonitoring()
            } else if !isEnabled {
                stopMonitoring()
                isInHomeArea = true
                bluetoothManager?.resume()
            }
            checkCurrentStatus()
        }
    }

    var targetWiFiSSID: String? {
        get { UserDefaults.standard.string(forKey: targetSSIDKey) }
        set {
            if let val = newValue, !val.trimmingCharacters(in: .whitespaces).isEmpty {
                UserDefaults.standard.set(val.trimmingCharacters(in: .whitespaces), forKey: targetSSIDKey)
            } else {
                UserDefaults.standard.removeObject(forKey: targetSSIDKey)
            }
            checkCurrentStatus()
        }
    }

    /// 指定 Wi-Fi 是否也用路由器 MAC 判斷；另外記，因為 homeGatewayMAC 地理圍欄也在用，不能靠清掉它來關閉
    var matchesGateway: Bool {
        get { UserDefaults.standard.object(forKey: wifiMatchGatewayKey) as? Bool ?? true }
        set {
            UserDefaults.standard.set(newValue, forKey: wifiMatchGatewayKey)
            checkCurrentStatus()
        }
    }

    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: enabledKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: enabledKey)
            if newValue {
                startMonitoring()
            } else if !isWiFiOnlyEnabled {
                stopMonitoring()
                isInHomeArea = true
                bluetoothManager?.resume()
            }
        }
    }

    var geofenceRadius: Double {
        get {
            let r = UserDefaults.standard.double(forKey: radiusKey)
            return r > 0 ? r : 200.0 // 預設 200 公尺半徑
        }
        set {
            UserDefaults.standard.set(newValue, forKey: radiusKey)
            checkCurrentStatus()
        }
    }

    var homeCoordinate: CLLocationCoordinate2D? {
        guard UserDefaults.standard.object(forKey: homeLatKey) != nil,
              UserDefaults.standard.object(forKey: homeLonKey) != nil else { return nil }
        let lat = UserDefaults.standard.double(forKey: homeLatKey)
        let lon = UserDefaults.standard.double(forKey: homeLonKey)
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    var homeGatewayMAC: String? {
        get { UserDefaults.standard.string(forKey: homeGatewayMACKey) }
        set { UserDefaults.standard.set(newValue, forKey: homeGatewayMACKey) }
    }

    var hasHomeLocation: Bool {
        return homeCoordinate != nil || homeGatewayMAC != nil
    }

    override init() {
        super.init()
        locationManager = CLLocationManager()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters // 100m 粗定位，極省電
        locationManager.distanceFilter = 50.0 // 移動 50 公尺才觸發更新

        if isEnabled || isWiFiOnlyEnabled {
            startMonitoring()
        }
    }

    func startMonitoring() {
        requestAuthorizationIfNeeded()
        locationManager.startUpdatingLocation()
        startNetworkMonitoring()
        checkCurrentStatus()
    }

    func stopMonitoring() {
        locationManager.stopUpdatingLocation()
        pathMonitor?.cancel()
        pathMonitor = nil
    }

    func requestAuthorizationIfNeeded() {
        if #available(macOS 10.15, *) {
            if locationManager.authorizationStatus == .notDetermined {
                locationManager.requestWhenInUseAuthorization()
            }
        }
    }

    // MARK: - 讀取目前連線的 Wi-Fi 名稱 (macOS 需定位授權才讀得到 SSID)
    private var pendingSSIDCompletion: ((String?, String?) -> Void)?

    func readCurrentSSID(completion: @escaping (String?, String?) -> Void) {
        switch locationManager.authorizationStatus {
        case .denied, .restricted:
            completion(nil, "定位權限被拒絕：請至 系統設定 > 隱私權與安全性 > 定位服務 開啟")
        case .notDetermined:
            pendingSSIDCompletion = completion
            locationManager.requestWhenInUseAuthorization()
            DispatchQueue.main.asyncAfter(deadline: .now() + 30) { [weak self] in
                guard let pending = self?.pendingSSIDCompletion else { return }
                self?.pendingSSIDCompletion = nil
                pending(nil, "尚未回應定位授權，請再按一次")
            }
        default:
            deliverCurrentSSID(completion)
        }
    }

    private func deliverCurrentSSID(_ completion: (String?, String?) -> Void) {
        if let ssid = CWWiFiClient.shared().interface()?.ssid(), !ssid.isEmpty {
            completion(ssid, nil)
        } else {
            completion(nil, "讀不到目前的 Wi-Fi，請確認已連上")
        }
    }

    /// 設定目前所在位置與目前網路閘道為「居家位置」
    func recordCurrentAsHome(completion: @escaping (Bool, String) -> Void) {
        requestAuthorizationIfNeeded()

        // 1. 抓取目前網路 Gateway MAC
        let gateway = getCurrentGatewayInfo()
        if let mac = gateway.mac {
            self.homeGatewayMAC = mac
            UserDefaults.standard.set(gateway.ip, forKey: homeGatewayIPKey)
            mijiaLog("[Location] 已記錄居家網路閘道")
        }

        // 2. 抓取目前 GPS/Wi-Fi 定位座標
        if let loc = locationManager.location ?? lastKnownLocation {
            saveHomeCoordinate(loc.coordinate)
            self.lastKnownDistance = 0.0
            self.isInHomeArea = true
            self.isEnabled = true
            completion(true, String(format: "已鎖定居家經緯度 (%.4f, %.4f)，半徑 %.0fm", loc.coordinate.latitude, loc.coordinate.longitude, geofenceRadius))
        } else {
            // 若此時尚未獲得 GPS 座標，嘗試單次要求定位更新
            locationManager.startUpdatingLocation()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                guard let self = self else { return }
                if let loc = self.locationManager.location ?? self.lastKnownLocation {
                    self.saveHomeCoordinate(loc.coordinate)
                    self.lastKnownDistance = 0.0
                    self.isInHomeArea = true
                    self.isEnabled = true
                    completion(true, String(format: "已鎖定居家經緯度 (%.4f, %.4f)，半徑 %.0fm", loc.coordinate.latitude, loc.coordinate.longitude, self.geofenceRadius))
                } else if self.homeGatewayMAC != nil {
                    self.isEnabled = true
                    self.isInHomeArea = true
                    completion(true, "已綁定目前居家網路閘道 (未取得經緯度，以網路作為定位錨點)")
                } else {
                    completion(false, "尚未取得定位座標，請確保已開啟 Mac 定位服務並稍後再試。")
                }
            }
        }
    }

    private func saveHomeCoordinate(_ coord: CLLocationCoordinate2D) {
        UserDefaults.standard.set(coord.latitude, forKey: homeLatKey)
        UserDefaults.standard.set(coord.longitude, forKey: homeLonKey)
        mijiaLog("[Location] 居家座標已儲存")
    }

    func clearHomeLocation() {
        UserDefaults.standard.removeObject(forKey: homeLatKey)
        UserDefaults.standard.removeObject(forKey: homeLonKey)
        UserDefaults.standard.removeObject(forKey: homeGatewayMACKey)
        UserDefaults.standard.removeObject(forKey: homeGatewayIPKey)
        isEnabled = false
        isInHomeArea = true
        lastKnownDistance = nil
        bluetoothManager?.resume()
        mijiaLog("[Location] 已清除居家位置設定")
        checkCurrentStatus()  // 可能仍限定指定 Wi-Fi
    }

    // MARK: - 網路狀態監控 (NWPathMonitor)
    private func startNetworkMonitoring() {
        pathMonitor?.cancel()
        let monitor = NWPathMonitor()
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.handleNetworkPathUpdate(path)
            }
        }
        monitor.start(queue: monitorQueue)
        self.pathMonitor = monitor
    }

    private func handleNetworkPathUpdate(_ path: NWPath) {
        guard isEnabled || isWiFiOnlyEnabled else { return }
        checkCurrentStatus()
    }

    /// 綁定指定 Wi-Fi SSID
    func setTargetWiFi(ssid: String) {
        self.targetWiFiSSID = ssid
        // 讀得到 SSID 而且不是指定的那個：人在別的網路，眼前的路由器不能當成家裡的
        let current = CWWiFiClient.shared().interface()?.ssid() ?? ""
        if matchesGateway, current.isEmpty || current.caseInsensitiveCompare(ssid) == .orderedSame {
            // 同步記下當前閘道 MAC，作為備援硬體特徵 (因應 macOS 隱私防護)
            let gateway = getCurrentGatewayInfo()
            if let mac = gateway.mac {
                self.homeGatewayMAC = mac
                UserDefaults.standard.set(gateway.ip, forKey: homeGatewayIPKey)
                mijiaLog("[WiFi] 已設定目標 Wi-Fi，並同步記錄閘道")
            } else {
                mijiaLog("[WiFi] 已設定目標 Wi-Fi")
            }
        } else {
            mijiaLog("[WiFi] 已設定目標 Wi-Fi (未綁定當前閘道)")
        }
        self.isWiFiOnlyEnabled = true
        checkCurrentStatus()
    }

    func isConnectedToTargetWiFi() -> Bool {
        guard let target = targetWiFiSSID, !target.isEmpty else { return false }

        // 檢查 1：CoreWLAN SSID 比對 (若有定位權限可直接獲取)
        if let currentSSID = CWWiFiClient.shared().interface()?.ssid(), !currentSSID.isEmpty {
            if currentSSID.caseInsensitiveCompare(target) == .orderedSame {
                // 自動學習並更新閘道 MAC (若尚未綁定)
                if matchesGateway, self.homeGatewayMAC == nil, let currentMAC = getCurrentGatewayInfo().mac {
                    self.homeGatewayMAC = currentMAC
                    mijiaLog("[WiFi] 自動學習並鎖定 Wi-Fi 閘道")
                }
                return true
            }
        }

        // 檢查 2：若目前網路閘道 MAC 吻合綁定時的路由器硬體 MAC
        if matchesGateway, let homeMAC = homeGatewayMAC, let currentMAC = getCurrentGatewayInfo().mac, homeMAC.caseInsensitiveCompare(currentMAC) == .orderedSame {
            return true
        }

        return false
    }

    func clearWiFiSettings() {
        UserDefaults.standard.removeObject(forKey: targetSSIDKey)
        UserDefaults.standard.removeObject(forKey: wifiOnlyEnabledKey)
        if !isEnabled {
            isInHomeArea = true
            bluetoothManager?.resume()
        }
        mijiaLog("[WiFi] 已清除指定 Wi-Fi 設定")
        checkCurrentStatus()
    }

    // MARK: - 綜合狀態檢查 (指定 Wi-Fi / GPS 地理圍欄 / 網路閘道)
    func checkCurrentStatus() {
        // 1. 若開啟了「僅在指定 Wi-Fi SSID 時連線」
        if isWiFiOnlyEnabled {
            guard let target = targetWiFiSSID, !target.isEmpty else { return }

            let matches = isConnectedToTargetWiFi()
            if matches {
                updateHomeState(isHome: true, reason: "已連上指定 Wi-Fi")
            } else {
                updateHomeState(isHome: false, reason: "未連線至指定 Wi-Fi")
            }
            return
        }

        // 2. 否則若開啟了 GPS 地理圍欄
        guard isEnabled, hasHomeLocation else {
            if !isInHomeArea {
                isInHomeArea = true
                bluetoothManager?.resume()
            }
            return
        }

        // 1. 優先檢查是否連在居家網路閘道上
        let gateway = getCurrentGatewayInfo()
        if let homeMAC = homeGatewayMAC, let currentMAC = gateway.mac, homeMAC == currentMAC {
            updateHomeState(isHome: true, reason: "連線至居家網路閘道")
            return
        }

        // 2. 沒有座標時以閘道判斷；查不到閘道 (斷網、剛喚醒) 就維持原狀
        if homeCoordinate == nil {
            if gateway.mac != nil { updateHomeState(isHome: false, reason: "未連線至居家網路閘道") }
            return
        }

        // 3. 檢查 CoreLocation 經緯度距離
        checkCurrentLocationDistance()
    }

    private func checkCurrentLocationDistance() {
        guard let homeCoord = homeCoordinate else { return }
        guard let currentLoc = locationManager.location ?? lastKnownLocation else { return }

        let homeLoc = CLLocation(latitude: homeCoord.latitude, longitude: homeCoord.longitude)
        let distance = currentLoc.distance(from: homeLoc)
        self.lastKnownDistance = distance

        let isWithin = distance <= geofenceRadius
        let reason = isWithin ? String(format: "已在居家範圍內 (距離約 %.0fm)", distance) : String(format: "已超出居家範圍 (距離約 %.0fm，半徑 %.0fm)", distance, geofenceRadius)
        updateHomeState(isHome: isWithin, reason: reason)
    }

    private func updateHomeState(isHome: Bool, reason: String) {
        if isHome && !isInHomeArea {
            isInHomeArea = true
            mijiaLog("[LocationGatekeeper] 狀態切換 -> 在家: \(reason)")
            bluetoothManager?.resume()
            delegate?.locationGatekeeperDidChangeState(isHome: true, reason: reason)
        } else if !isHome && isInHomeArea {
            isInHomeArea = false
            mijiaLog("[LocationGatekeeper] 狀態切換 -> 離家: \(reason)")
            bluetoothManager?.suspend(reason: reason)
            delegate?.locationGatekeeperDidChangeState(isHome: false, reason: reason)
        } else if !isHome {
            bluetoothManager?.suspend(reason: reason)  // 初始化時的判斷早於藍牙管理員，那次停機沒有送到
        }
    }

    // MARK: - 輔助工具：獲取 Gateway IP 與 MAC
    /// 測試時可換成虛構的路由器
    var readGateway: () -> (ip: String?, mac: String?) = LocationGatekeeper.systemGateway

    func getCurrentGatewayInfo() -> (ip: String?, mac: String?) { readGateway() }

    private static func systemGateway() -> (ip: String?, mac: String?) {
        let pipe = Pipe()
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/sbin/route")
        process.arguments = ["get", "default"]
        process.standardOutput = pipe
        try? process.run()
        process.waitUntilExit()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: data, encoding: .utf8) else { return (nil, nil) }

        var gatewayIP: String?
        for line in output.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("gateway:") {
                gatewayIP = trimmed.replacingOccurrences(of: "gateway:", with: "").trimmingCharacters(in: .whitespaces)
                break
            }
        }

        guard let ip = gatewayIP else { return (nil, nil) }

        // 使用 arp 取得 MAC
        let arpPipe = Pipe()
        let arpProcess = Process()
        arpProcess.executableURL = URL(fileURLWithPath: "/usr/sbin/arp")
        arpProcess.arguments = ["-n", ip]
        arpProcess.standardOutput = arpPipe
        try? arpProcess.run()
        arpProcess.waitUntilExit()

        let arpData = arpPipe.fileHandleForReading.readDataToEndOfFile()
        guard let arpOutput = String(data: arpData, encoding: .utf8) else { return (ip, nil) }

        let parts = arpOutput.components(separatedBy: " ")
        if let atIdx = parts.firstIndex(of: "at"), atIdx + 1 < parts.count {
            let mac = parts[atIdx + 1]
            if mac.contains(":") {
                return (ip, mac.lowercased())
            }
        }

        return (ip, nil)
    }

    // MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        self.lastKnownLocation = loc
        checkCurrentStatus()  // 指定 Wi-Fi 與居家閘道優先於座標
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        mijiaLog("[Location] 定位讀取失敗: \(error.localizedDescription)")
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if #available(macOS 11.0, *) {
            mijiaLog("[Location] 定位授權狀態: \(manager.authorizationStatus.rawValue)")
            if let pending = pendingSSIDCompletion, manager.authorizationStatus != .notDetermined {
                pendingSSIDCompletion = nil
                if manager.authorizationStatus == .denied || manager.authorizationStatus == .restricted {
                    pending(nil, "定位權限被拒絕：請至 系統設定 > 隱私權與安全性 > 定位服務 開啟")
                } else {
                    deliverCurrentSSID(pending)
                }
            }
            if manager.authorizationStatus == .authorizedAlways || manager.authorizationStatus == .authorized {
                manager.startUpdatingLocation()
            }
        }
    }
}
