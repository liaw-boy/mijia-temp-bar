import AppKit
import CoreLocation
import CoreWLAN
import Network

protocol LocationGatekeeperDelegate: AnyObject {
    /// 每次判斷完都會呼叫 (在家與否沒變時，路由器或定位狀態也可能變了)
    func locationGatekeeperDidCheck()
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
    private let homeGatewayTargetKey = "HomeGatewayTarget"
    private let targetSSIDKey = "TargetWiFiSSID"
    private let wifiOnlyEnabledKey = "WiFiOnlyEnabled"
    private let wifiMatchGatewayKey = "WiFiMatchGateway"

    weak var bluetoothManager: BluetoothManager?
    weak var delegate: LocationGatekeeperDelegate?

    // 狀態
    private(set) var isInHomeArea: Bool = true
    private(set) var lastKnownDistance: Double?
    private(set) var lastKnownLocation: CLLocation?
    private(set) var isLocationUnavailable = false  // 地理圍欄需要座標卻讀不到
    private(set) var gateway: NetworkSignature?  // 最近一次讀到的路由器 (設定頁顯示用)

    // 讀路由器要執行外部指令：在背景讀，一次一個；讀的期間設定或網路變了，結果就丟掉重讀
    private let gatewayQueue = DispatchQueue(label: "com.boywei.MijiaTempBar.homeGateway", qos: .utility)
    private(set) var isReadingGateway = false
    private var isReadOutdated = false
    /// 剛換網路時可能還查不到路由器的 MAC：隔幾秒再讀，次數有限
    var macRetryDelay: TimeInterval = 3
    private static let maxMACRetries = 3
    private var macRetriesLeft = 0
    private var macRetryTimer: Timer?
    // 等路由器讀到後才能完成的設定
    private var pendingWiFiBind: String?
    private var pendingHome: ((Bool, String) -> Void)?
    private var homeLocationWait: DispatchWorkItem?  // 還在等座標：這時讀到路由器也先不記
    private var isHomeReady: Bool { pendingHome != nil && homeLocationWait == nil }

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

    /// homeGatewayMAC 是在設定哪個指定 Wi-Fi 時記下的 (空字串 = 不屬於任何一個)。
    /// 指定 Wi-Fi 改了以後，舊的路由器不能再當成新的；地理圍欄不看這個
    private var homeGatewayTarget: String? { UserDefaults.standard.string(forKey: homeGatewayTargetKey) }

    private func isTarget(_ name: String?) -> Bool {
        guard let name = name, !name.isEmpty, let target = targetWiFiSSID else { return false }
        return name.caseInsensitiveCompare(target) == .orderedSame
    }

    private func rememberGateway(_ mac: String, ip: String?, target: String) {
        homeGatewayMAC = mac
        UserDefaults.standard.set(ip, forKey: homeGatewayIPKey)
        UserDefaults.standard.set(target, forKey: homeGatewayTargetKey)
    }

    private var currentSSID: String { CWWiFiClient.shared().interface()?.ssid() ?? "" }

    var hasHomeLocation: Bool {
        return homeCoordinate != nil || homeGatewayMAC != nil
    }

    override init() {
        super.init()
        if homeGatewayMAC != nil, homeGatewayTarget == nil {  // 1.10.3 以前沒有記：視為目前的指定 Wi-Fi
            UserDefaults.standard.set(targetWiFiSSID ?? "", forKey: homeGatewayTargetKey)
        }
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
        macRetryTimer?.invalidate()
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
        guard pendingHome == nil else { return }  // 上一次按的還沒完成，由那一次回報
        pendingHome = completion
        requestAuthorizationIfNeeded()
        guard locationManager.location ?? lastKnownLocation == nil else { return checkCurrentStatus(readingGateway: true) }
        // 若此時尚未獲得 GPS 座標，嘗試單次要求定位更新
        locationManager.startUpdatingLocation()
        let start = DispatchWorkItem { [weak self] in
            self?.homeLocationWait = nil
            self?.checkCurrentStatus(readingGateway: true)
        }
        homeLocationWait = start
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: start)
    }

    /// 讀到路由器後才記下居家位置；回傳要通知使用者的結果
    private func saveHome(_ gateway: NetworkSignature) -> (Bool, String) {
        if let mac = gateway.gatewayMAC {
            // 同一台路由器維持原本屬於的指定 Wi-Fi；不同台只有確定連著指定 Wi-Fi 才算
            let target = mac == homeGatewayMAC ? homeGatewayTarget : isTarget(currentSSID) ? targetWiFiSSID : nil
            rememberGateway(mac, ip: gateway.gatewayIP, target: target ?? "")
            mijiaLog("[Location] 已記錄居家網路閘道")
        }
        if let loc = locationManager.location ?? lastKnownLocation {
            saveHomeCoordinate(loc.coordinate)
            lastKnownDistance = 0.0
            isEnabled = true
            return (true, String(format: "已鎖定居家經緯度 (%.4f, %.4f)，半徑 %.0fm", loc.coordinate.latitude, loc.coordinate.longitude, geofenceRadius) + wifiRuleHint)
        }
        guard gateway.gatewayMAC != nil else { return (false, "尚未取得定位座標，請確保已開啟 Mac 定位服務並稍後再試。") }
        isEnabled = true
        return (true, "已綁定目前居家網路閘道 (未取得經緯度，以網路作為定位錨點)" + wifiRuleHint)
    }

    /// 居家位置記好了，但指定 Wi-Fi 優先，而且無法確定這台路由器就是它的：要說明為什麼仍然暫停
    private var wifiRuleHint: String {
        guard isWiFiOnlyEnabled, matchesGateway, let target = targetWiFiSSID, currentSSID.isEmpty, !isTarget(homeGatewayTarget) else { return "" }
        return "\n\n目前仍暫停讀取：讀不到 Wi-Fi 名稱，無法確認這台路由器屬於指定的「\(target)」。如果是，請在「Wi-Fi 名稱」按「儲存」重新設定。"
    }

    private func saveHomeCoordinate(_ coord: CLLocationCoordinate2D) {
        UserDefaults.standard.set(coord.latitude, forKey: homeLatKey)
        UserDefaults.standard.set(coord.longitude, forKey: homeLonKey)
        mijiaLog("[Location] 居家座標已儲存")
    }

    func clearHomeLocation() {
        let cancelled = pendingHome  // 還在讀路由器的「設為目前位置」不能在清除後又寫回去
        pendingHome = nil
        homeLocationWait?.cancel()
        homeLocationWait = nil
        UserDefaults.standard.removeObject(forKey: homeLatKey)
        UserDefaults.standard.removeObject(forKey: homeLonKey)
        UserDefaults.standard.removeObject(forKey: homeGatewayMACKey)
        UserDefaults.standard.removeObject(forKey: homeGatewayIPKey)
        UserDefaults.standard.removeObject(forKey: homeGatewayTargetKey)
        isEnabled = false
        isInHomeArea = true
        lastKnownDistance = nil
        bluetoothManager?.resume()
        mijiaLog("[Location] 已清除居家位置設定")
        checkCurrentStatus()  // 可能仍限定指定 Wi-Fi
        cancelled?(false, "已清除居家位置，剛才的設定已取消。")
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
        // 路由器在背景讀，讀到後才綁定 (bindTargetWiFi)
        pendingWiFiBind = matchesGateway ? targetWiFiSSID : nil
        mijiaLog("[WiFi] 已設定目標 Wi-Fi")
        self.isWiFiOnlyEnabled = true
    }

    /// 記下目前閘道 MAC，作為讀不到 SSID 時的備援硬體特徵 (因應 macOS 隱私防護)
    private func bindTargetWiFi(_ gateway: NetworkSignature) {
        guard let target = pendingWiFiBind else { return }
        // 讀得到 SSID 而且不是指定的那個：人在別的網路，眼前的路由器不能當成家裡的
        let ssid = currentSSID
        guard gateway.isKnown, matchesGateway, isTarget(target), ssid.isEmpty || isTarget(ssid) else {
            pendingWiFiBind = nil
            return
        }
        guard let mac = gateway.gatewayMAC else { return }  // 還查不到 MAC：留到重讀時
        rememberGateway(mac, ip: gateway.gatewayIP, target: target)
        pendingWiFiBind = nil
        mijiaLog("[WiFi] 已綁定目標 Wi-Fi 的閘道")
    }

    /// nil = 要先讀路由器才能判斷
    private func isConnectedToTargetWiFi(_ gateway: NetworkSignature?) -> Bool? {
        // 檢查 1：CoreWLAN SSID 比對 (若有定位權限可直接獲取)
        if isTarget(currentSSID) {
            // 自動學習閘道 MAC (若尚未綁定)
            if matchesGateway, homeGatewayMAC == nil {
                guard let gateway = gateway else { return nil }
                if let mac = gateway.gatewayMAC {
                    rememberGateway(mac, ip: gateway.gatewayIP, target: targetWiFiSSID ?? "")
                    mijiaLog("[WiFi] 自動學習並鎖定 Wi-Fi 閘道")
                }
            }
            return true
        }

        // 檢查 2：若目前網路閘道 MAC 吻合綁定時的路由器硬體 MAC
        guard matchesGateway, let homeMAC = homeGatewayMAC, isTarget(homeGatewayTarget) else { return false }
        guard let gateway = gateway else { return nil }
        return gateway.gatewayMAC.map { homeMAC.caseInsensitiveCompare($0) == .orderedSame } ?? false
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
    /// 設定或網路變了：重新判斷。需要路由器資訊時在背景讀，判斷完會呼叫 locationGatekeeperDidCheck
    func checkCurrentStatus(readingGateway: Bool = false) {
        macRetriesLeft = Self.maxMACRetries
        if isReadingGateway {
            isReadOutdated = true
        } else {
            check(readingGateway: readingGateway)
        }
    }

    private func check(readingGateway: Bool = false) {
        macRetryTimer?.invalidate()
        if !readingGateway, pendingWiFiBind == nil, !isHomeReady, evaluate(nil) {
            delegate?.locationGatekeeperDidCheck()
            return
        }
        isReadingGateway = true
        isReadOutdated = false
        gatewayQueue.async { [weak self, readGateway] in
            let result = readGateway()
            DispatchQueue.main.async { self?.apply(result) }
        }
    }

    private func apply(_ result: NetworkSignature) {
        isReadingGateway = false
        guard !isReadOutdated else { return check(readingGateway: true) }
        gateway = result
        bindTargetWiFi(result)
        let home = isHomeReady ? pendingHome : nil
        if home != nil { pendingHome = nil }
        let saved = home == nil ? nil : saveHome(result)
        _ = evaluate(result)
        scheduleMACRetry(result)
        delegate?.locationGatekeeperDidCheck()
        if let saved = saved { home?(saved.0, saved.1) }
    }

    /// 有閘道卻還查不到 MAC：稍後再讀，否則回到家也會一直停在暫停
    private func scheduleMACRetry(_ result: NetworkSignature) {
        guard result.isKnown, result.gatewayMAC == nil, isEnabled || isWiFiOnlyEnabled,
              homeGatewayMAC != nil || pendingWiFiBind != nil, macRetriesLeft > 0 else {
            pendingWiFiBind = nil
            return
        }
        macRetriesLeft -= 1
        let timer = Timer(timeInterval: macRetryDelay, repeats: false) { [weak self] _ in
            guard let self = self, !self.isReadingGateway else { return }
            self.check()
        }
        RunLoop.main.add(timer, forMode: .common)
        macRetryTimer = timer
    }

    /// 依目前的設定判斷是否在家；回傳 false 表示要先讀路由器 (gateway 為 nil 時才會)
    private func evaluate(_ gateway: NetworkSignature?) -> Bool {
        isLocationUnavailable = false
        // 1. 若開啟了「僅在指定 Wi-Fi SSID 時連線」
        if isWiFiOnlyEnabled {
            guard let target = targetWiFiSSID, !target.isEmpty else { return true }
            guard let matches = isConnectedToTargetWiFi(gateway) else { return false }
            updateHomeState(isHome: matches, reason: matches ? "已連上指定 Wi-Fi" : "未連線至指定 Wi-Fi")
            return true
        }

        // 2. 否則若開啟了 GPS 地理圍欄
        guard isEnabled, hasHomeLocation else {
            isInHomeArea = true
            bluetoothManager?.resume()
            return true
        }

        if let homeMAC = homeGatewayMAC {
            guard let gateway = gateway else { return false }
            // 優先檢查是否連在居家網路閘道上
            if homeMAC == gateway.gatewayMAC {
                updateHomeState(isHome: true, reason: "連線至居家網路閘道")
                return true
            }
            // 沒有座標時以閘道判斷；查不到閘道 (斷網、剛喚醒) 就維持原狀
            if homeCoordinate == nil {
                if gateway.gatewayMAC != nil { updateHomeState(isHome: false, reason: "未連線至居家網路閘道") }
                return true
            }
        }

        // 3. 檢查 CoreLocation 經緯度距離
        checkCurrentLocationDistance()
        return true
    }

    private func checkCurrentLocationDistance() {
        guard let homeCoord = homeCoordinate else { return }
        let location = locationManager.location ?? lastKnownLocation
        isLocationUnavailable = location == nil
        guard let currentLoc = location else {
            // 無法判斷就維持原狀；已經暫停時要說明原因，否則只會一直顯示不在家
            if !isInHomeArea { updateHomeState(isHome: false, reason: "讀不到目前位置，請開啟定位服務") }
            return
        }

        let homeLoc = CLLocation(latitude: homeCoord.latitude, longitude: homeCoord.longitude)
        let distance = currentLoc.distance(from: homeLoc)
        self.lastKnownDistance = distance  // 只在設定頁顯示；原因會寫進狀態檔與日誌，不含距離

        let isWithin = distance <= geofenceRadius
        updateHomeState(isHome: isWithin, reason: isWithin ? "已在居家範圍內" : "已超出居家範圍")
    }

    private func updateHomeState(isHome: Bool, reason: String) {
        if isHome != isInHomeArea {
            isInHomeArea = isHome
            mijiaLog("[LocationGatekeeper] 狀態切換 -> \(isHome ? "在家" : "離家"): \(reason)")
        }
        // 沒有切換時也要送：初始化時的判斷早於藍牙管理員，設定也可能先改了狀態；重複呼叫由藍牙管理員略過
        if isHome { bluetoothManager?.resume() } else { bluetoothManager?.suspend(reason: reason) }
    }

    /// 測試時可換成虛構的路由器；在背景執行緒呼叫
    var readGateway: () -> NetworkSignature = { NetworkSignature.readCurrent() }

    // MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        self.lastKnownLocation = loc
        if !isReadingGateway { check() }  // 指定 Wi-Fi 與居家閘道優先於座標；正在讀路由器時，判斷會用到這個位置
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
