# Graph Report - mijia-temp-bar  (2026-12-27)

## Corpus Check
- 98 files · ~63,364 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 2321 nodes · 5418 edges · 114 communities (67 shown, 47 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 406 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f5eb7a6e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- ReprobeGate
- DeviceState
- HistoryManager
- DashboardWindowController
- StatusBarController
- update_check.py
- LocationGatekeeper
- UpdateChecker
- DeviceSearchWindowController
- NotificationManager
- MijiaTempBar for Linux
- DeviceState
- DeviceCoordinator
- mijia_log
- NSView
- ChartView
- DiscordWebhook
- AppKit
- scheduler.py
- device_history.py
- StatusBarController
- HistoryManager
- test_retention_race.py
- ChartView
- icons.py
- DeviceRecord
- String
- Device
- display_device_id
- test_options_and_device.py
- PollEngineTests
- .scheduleTick
- bluetooth.py
- LoginItemManager
- test
- SettingsSection
- test_policies.py
- Switch
- Phase
- .peripheral
- Candidate
- pick_next_due
- PollListener
- settings.py
- _HeaderTitles
- DiscoverySession
- AdapterUnavailable
- Recorder
- status_bar.py
- PollEngine
- String
- ._build_settings_page
- .run
- math
- .didUpdateDeviceStatus
- DashboardWindow
- BluetoothManager
- .for_device
- logger.py
- parse_environmental_service_data
- test_migration.py
- options.py
- DiscoveryDialog
- DevicesSection
- HistoryPoint
- AppKit
- DeviceStore.swift
- DeviceMenu
- HumidityMonitor
- device_dialogs.py
- devices.py
- parse_environmental_service_data
- MetricTrack
- NSAlert
- DeviceStoreMigrationTests
- filter_recent
- .centralManager
- updates
- parse_bthome
- PlanTests
- notifications.py
- .payload
- Gatekeeper/main.swift
- .segments
- Foundation
- MijiaTempBar
- ReprobeGate
- .centralManager
- SensorReading
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
- parse_interval_minutes
- NetworkSignature
- MemoryStore
- MijiaTempBarApp
- NSRect
- _parse_atc1441
- mijiaLog
- ChartDataType
- NSTextField
- SensorReading
- URL
- UInt32
- UInt8
- CLAUDE.md
- Recorder
- Phase

## God Nodes (most connected - your core abstractions)
1. `DashboardWindowController` - 102 edges
2. `BluetoothManager` - 67 edges
3. `Device` - 65 edges
4. `StatusBarController` - 62 edges
5. `StatusBarController` - 62 edges
6. `LocationGatekeeper` - 60 edges
7. `DashboardWindow` - 54 edges
8. `mijia_log()` - 54 edges
9. `mijiaLog()` - 53 edges
10. `BluetoothManager` - 48 edges

## Surprising Connections (you probably didn't know these)
- `saved()` --calls--> `HistoryManager`  [INFERRED]
  Tests/main.swift → Sources/HistoryManager.swift
- `suspended()` --calls--> `NetworkSignature`  [INFERRED]
  Tests/Gatekeeper/main.swift → Sources/NetworkSignature.swift
- `reading()` --calls--> `SensorReading`  [INFERRED]
  Tests/UI/main.swift → Sources/SensorModels.swift
- `BluetoothManager` --references--> `BluetoothManagerDelegate`  [EXTRACTED]
  Tests/Gatekeeper/Stubs.swift → Sources/BluetoothManager.swift
- `FakeCoordinator` --inherits--> `DeviceCoordinator`  [EXTRACTED]
  Tests/UI/Stubs.swift → Sources/DeviceMenuBuilder.swift

## Import Cycles
- None detected.

## Communities (114 total, 47 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "DeviceState"
Cohesion: 0.16
Nodes (14): DeviceState, _is_nearby(), should_hide_icon(), summary_text(), tray_values(), with_reading(), with_status(), build_status_payload() (+6 more)

### Community 2 - "HistoryManager"
Cohesion: 0.10
Nodes (13): BackfillProgress, HistoryManager, .historyDir, .lastPoint, .legacyURL, .maxHumidity, .maxTemperature, .maxVoltage (+5 more)

### Community 3 - "DashboardWindowController"
Cohesion: 0.05
Nodes (5): DashboardWindowController, .selectedHistory, WindowTab, dashboard, settings

### Community 4 - "StatusBarController"
Cohesion: 0.07
Nodes (3): StatusBarController, .globalStatus, .primaryID

### Community 5 - "update_check.py"
Cohesion: 0.08
Nodes (17): _idle(), dispatch_to_main(), auto_check_enabled(), check_async(), worker(), due_for_auto_check(), fetch_and_check(), is_newer() (+9 more)

### Community 6 - "LocationGatekeeper"
Cohesion: 0.05
Nodes (17): cancelled, LocationGatekeeper, .currentSSID, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .homeGatewayTarget (+9 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.07
Nodes (19): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, ago() (+11 more)

### Community 8 - "DeviceSearchWindowController"
Cohesion: 0.07
Nodes (4): AdvertisementParser, DeviceDiscovery, DiscoveredDevice, DeviceSearchWindowController

### Community 9 - "NotificationManager"
Cohesion: 0.08
Nodes (12): HumidityMonitor, Level, high, low, normal, LowBatteryPolicy, NotificationManager, .humidityHigh (+4 more)

### Community 10 - "MijiaTempBar for Linux"
Cohesion: 0.05
Nodes (37): 1. 安裝系統套件, 2. 執行安裝腳本（安裝到 `~/.local`，不需要 root）, MijiaTempBar for Linux, 功能 (Features), 安裝 (Installation), 專案結構 (與 macOS 版對照), 常見問題 (Troubleshooting), 操作方式 (+29 more)

### Community 11 - "DeviceState"
Cohesion: 0.22
Nodes (5): DeviceState, DisplayRules, Measurement, SensorReading, .displayedID

### Community 12 - "DeviceCoordinator"
Cohesion: 0.16
Nodes (3): ClosureMenuItem, DeviceCoordinator, DeviceMenuBuilder

### Community 13 - "mijia_log"
Cohesion: 0.13
Nodes (3): BluetoothManager, retry(), mijia_log()

### Community 14 - "NSView"
Cohesion: 0.16
Nodes (6): DashboardPanelViewController, FlippedView, .isFlipped, CardView, MetricTrackView, PageView

### Community 16 - "DiscordWebhook"
Cohesion: 0.08
Nodes (4): DiscordWebhook, .url, NoRedirect, AppDelegate

### Community 17 - "AppKit"
Cohesion: 0.33
Nodes (5): ChartDataType, humidity, overview, temperature, voltage

### Community 18 - "scheduler.py"
Cohesion: 0.17
Nodes (6): due_after_interval_change(), is_stale(), pick_next_due(), _Runtime, PickNextDueTests, PolicyTests

### Community 19 - "device_history.py"
Cohesion: 0.18
Nodes (8): on_record(), HourlyRecord, parse_count(), parse_device_time(), parse_record(), real_end(), record_index(), ParseTests

### Community 20 - "StatusBarController"
Cohesion: 0.10
Nodes (3): TrayIconWriter, DisplayStyle, StatusBarController

### Community 23 - "ChartView"
Cohesion: 0.17
Nodes (4): DeviceView, .batteryPercent, .humidity, .temperature

### Community 24 - "icons.py"
Cohesion: 0.12
Nodes (17): draw_label(), _text(), digit_center(), format_hum(), format_temp(), layout_size(), make_layout(), _measure_context() (+9 more)

### Community 25 - "DeviceRecord"
Cohesion: 0.20
Nodes (6): DeviceList, DeviceRecord, .dictionary, DeviceStore, .orderedIDs, .primary

### Community 26 - "String"
Cohesion: 0.19
Nodes (4): BluetoothManagerDelegate, Outcome, failure, success

### Community 27 - "Device"
Cohesion: 0.10
Nodes (14): add_devices(), clean_name(), default_name(), Device, parse_devices(), _parse_one(), remove_device(), rename_device() (+6 more)

### Community 29 - "test_options_and_device.py"
Cohesion: 0.14
Nodes (13): _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments(), create_device_view(), digit_units() (+5 more)

### Community 31 - ".scheduleTick"
Cohesion: 0.06
Nodes (9): AppPaths, CLLocationManager, CWWiFiClient, FakeCoordinator, .displayedID, FakeDiscord, mijiaLog(), NSAppleScript (+1 more)

### Community 32 - "bluetooth.py"
Cohesion: 0.12
Nodes (9): _BroadcastState, load_refresh_interval(), make_reading(), normalize_id(), broadcast_measurement(), is_stock_name(), make_candidate(), valid_rssi() (+1 more)

### Community 33 - "LoginItemManager"
Cohesion: 0.13
Nodes (12): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+4 more)

### Community 34 - "test"
Cohesion: 0.09
Nodes (24): run, jobs, macos, test, runs-on, steps, timeout-minutes, name (+16 more)

### Community 36 - "test_policies.py"
Cohesion: 0.15
Nodes (7): retry_delay(), is_low(), next_low_battery_state(), should_alert(), LowBatteryTests, PerDeviceLowBatteryTests, RetryDelayTests

### Community 38 - "Phase"
Cohesion: 0.09
Nodes (15): brightness(), check(), descendants(), enter(), HiddenPanel, .isVisible, luminance(), moves() (+7 more)

### Community 39 - ".peripheral"
Cohesion: 0.12
Nodes (5): Attempt, Rig, CBCharacteristic, CBPeripheral, CBService

### Community 40 - "Candidate"
Cohesion: 0.24
Nodes (7): Candidate, candidate_label(), merge_candidate(), new_candidates(), Measurement, LabelTests, MergeTests

### Community 41 - "pick_next_due"
Cohesion: 0.13
Nodes (7): CoreBluetooth, AppPaths, CBCentralManager, CBCentralManagerDelegate, CBPeripheralDelegate, mijiaLog(), UserDefaults

### Community 43 - "settings.py"
Cohesion: 0.13
Nodes (7): atomic_write_text(), _runtime_dir(), Settings, xdg_dir(), _device_entry(), write_status_json(), SettingsFileTests

### Community 46 - "AdapterUnavailable"
Cohesion: 0.14
Nodes (3): adapter_error(), AdapterUnavailable, PollListener

### Community 47 - "Recorder"
Cohesion: 0.13
Nodes (5): ChartView, .dataType, .graphRect, .latest, .timeRange

### Community 50 - "String"
Cohesion: 0.17
Nodes (4): CoreLocation, CWWiFiClient, mijiaLog(), UserDefaults

### Community 51 - "._build_settings_page"
Cohesion: 0.18
Nodes (3): _install_css(), _label(), _pixbuf_from_surface()

### Community 52 - ".run"
Cohesion: 0.23
Nodes (3): KeyValueStore, Migration, Plan

### Community 53 - "math"
Cohesion: 0.21
Nodes (4): nice_axis(), thin(), NiceAxisTests, ThinTests

### Community 56 - "BluetoothManager"
Cohesion: 0.13
Nodes (9): .isPoweredOn, BroadcastState, Discovery, HistoryRun, Runtime, ScanReason, discovery, rediscover (+1 more)

### Community 58 - "logger.py"
Cohesion: 0.09
Nodes (11): main(), _exec_quote(), is_enabled(), launch_command(), set_enabled(), mask_addresses(), _mask_record(), _PrivateFileHandler (+3 more)

### Community 59 - "parse_environmental_service_data"
Cohesion: 0.22
Nodes (5): parse_environmental_service_data(), atc1441_packet(), EnvironmentalServiceDataTests, ImplausibleVoltageTests, pvvx_packet()

### Community 60 - "test_migration.py"
Cohesion: 0.31
Nodes (3): MigrationPlan, plan_migration(), PlanMigrationTests

### Community 64 - "HistoryPoint"
Cohesion: 0.25
Nodes (7): compact(), flush(), fill(), HistoryPoint, CompactTests, pt(), FillTests

### Community 65 - "AppKit"
Cohesion: 0.07
Nodes (13): AppKit, CoreWLAN, Network, Motion, .reduceMotion, SingleInstance, DisplayStyle, compact (+5 more)

### Community 66 - "DeviceStore.swift"
Cohesion: 0.12
Nodes (11): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceNameError, blank, .errorDescription (+3 more)

### Community 70 - "device_dialogs.py"
Cohesion: 0.28
Nodes (3): ask_rename(), confirm_remove(), show_error()

### Community 71 - "devices.py"
Cohesion: 0.15
Nodes (3): copy_without_overwrite(), _exclusive_copy(), CopyWithoutOverwriteTests

### Community 72 - "parse_environmental_service_data"
Cohesion: 0.24
Nodes (4): battery_from_voltage(), parse_stock_gatt(), BatteryTests, StockGattTests

### Community 76 - "filter_recent"
Cohesion: 0.25
Nodes (3): choose_time_step(), filter_recent(), ChartLogicTests

### Community 77 - ".centralManager"
Cohesion: 0.14
Nodes (3): BackfillProgress, BackfillProgressTests, Store

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 80 - "PlanTests"
Cohesion: 0.20
Nodes (4): chunk_end(), gap_start(), start_index(), PlanTests

### Community 81 - "notifications.py"
Cohesion: 0.09
Nodes (15): retention_days(), file_id(), check_humidity(), check_reading(), humidity_enabled(), humidity_monitor_for(), humidity_thresholds(), is_enabled() (+7 more)

### Community 83 - "Gatekeeper/main.swift"
Cohesion: 0.28
Nodes (7): check(), count(), readCount(), settle(), stateAfterCheck(), suspended(), wait()

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 89 - "SensorReading"
Cohesion: 0.20
Nodes (3): BluetoothManagerDelegate, should_sample(), SensorReading

### Community 95 - "parse_interval_minutes"
Cohesion: 0.29
Nodes (3): describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 97 - "MemoryStore"
Cohesion: 0.42
Nodes (3): AppPaths, MemoryStore, mijiaLog()

### Community 101 - "_parse_atc1441"
Cohesion: 0.33
Nodes (4): _is_plausible(), _parse_atc1441(), _parse_pvvx(), _voltage_or_estimate()

### Community 102 - "mijiaLog"
Cohesion: 0.38
Nodes (3): AppPaths, mijiaLog(), rotateLogIfNeeded()

### Community 106 - "URL"
Cohesion: 0.29
Nodes (3): Process, TerminationReason, exit

### Community 108 - "UInt32"
Cohesion: 0.14
Nodes (4): CoreGraphics, renderIcon(), DeviceHistory, HourlyRecord

### Community 112 - "Phase"
Cohesion: 0.40
Nodes (5): Phase, connected, connecting, history, locating

## Knowledge Gaps
- **85 isolated node(s):** `normal`, `high`, `low`, `locating`, `connecting` (+80 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 623 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **47 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `AppKit`, `LoginItemManager`, `SettingsSection`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `DeviceSearchWindowController`, `NSAlert`, `DeviceCoordinator`, `NSView`, `ChartView`?**
  _High betweenness centrality (0.068) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _85 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `AppKit`, `HistoryManager`, `DashboardWindowController`, `LocationGatekeeper`, `DeviceSearchWindowController`, `PollListener`, `DeviceState`, `DeviceCoordinator`, `DiscordWebhook`, `.centralManager`, `DeviceRecord`?**
  _High betweenness centrality (0.052) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `HistoryManager` be split into smaller, more focused modules?**
  _Cohesion score 0.0951219512195122 - nodes in this community are weakly interconnected._