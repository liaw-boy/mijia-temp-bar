import CoreBluetooth
import Foundation

// 測試用替身：同名型別會蓋過 CoreBluetooth 的，測試不碰真的藍牙、不跳授權視窗，也不寫偏好設定檔

protocol CBCentralManagerDelegate: AnyObject {}
protocol CBPeripheralDelegate: AnyObject {}

final class CBCharacteristic {
    let uuid: CBUUID
    var value: Data?
    let properties: CBCharacteristicProperties = [.read, .write]
    init(_ uuid: CBUUID) { self.uuid = uuid }
}

final class CBService {
    let uuid: CBUUID
    var characteristics: [CBCharacteristic]?
    init(_ uuid: CBUUID, _ characteristics: [CBCharacteristic]) { self.uuid = uuid; self.characteristics = characteristics }
}

final class CBPeripheral {
    let identifier: UUID
    var name: String?
    var state: CBPeripheralState = .disconnected
    var services: [CBService]?
    weak var delegate: CBPeripheralDelegate?
    init(_ identifier: UUID) { self.identifier = identifier }
    func discoverServices(_ uuids: [CBUUID]?) {}
    func discoverCharacteristics(_ uuids: [CBUUID]?, for service: CBService) {}
    func readValue(for characteristic: CBCharacteristic) {}
    func setNotifyValue(_ enabled: Bool, for characteristic: CBCharacteristic) {}
    func writeValue(_ data: Data, for characteristic: CBCharacteristic, type: CBCharacteristicWriteType) {}
}

final class CBCentralManager {
    static var last: CBCentralManager!
    var state: CBManagerState = .poweredOn
    var known: [CBPeripheral] = []
    var connects: [UUID] = []
    var isScanning = false
    init(delegate: CBCentralManagerDelegate?, queue: DispatchQueue?) { CBCentralManager.last = self }
    func retrievePeripherals(withIdentifiers ids: [UUID]) -> [CBPeripheral] { known.filter { ids.contains($0.identifier) } }
    func connect(_ p: CBPeripheral, options: [String: Any]?) { connects.append(p.identifier); p.state = .connecting }
    func cancelPeripheralConnection(_ p: CBPeripheral) { p.state = .disconnected }
    func scanForPeripherals(withServices: [CBUUID]?, options: [String: Any]?) { isScanning = true }
    func stopScan() { isScanning = false }
}

final class UserDefaults {
    static let standard = UserDefaults()
    var values: [String: Any] = [:]
    func object(forKey key: String) -> Any? { values[key] }
    func integer(forKey key: String) -> Int { values[key] as? Int ?? 0 }
    func set(_ value: Any?, forKey key: String) { values[key] = value }
}

enum AppPaths {
    static let supportDir = FileManager.default.temporaryDirectory.appendingPathComponent("mijia-tests-bluetooth", isDirectory: true)
}

func mijiaLog(_ message: String) {}
