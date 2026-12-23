import CoreLocation
import Foundation

// 測試用替身：同名類別會蓋過 CoreLocation 的，測試不會跳出定位授權視窗，也不碰藍牙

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

final class BluetoothManager {
    private(set) var isSuspended = false
    func suspend(reason: String) { isSuspended = true }
    func resume() { isSuspended = false }
}

func mijiaLog(_ message: String) {}
