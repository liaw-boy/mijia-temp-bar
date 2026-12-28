# Graph Report - mijia-temp-bar  (2026-12-28)

## Corpus Check
- 98 files · ~64,494 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 2346 nodes · 5482 edges · 105 communities (62 shown, 43 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 409 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `337adcda`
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
- .applySelectedState
- DeviceCoordinator
- ChartView
- status_bar.py
- icons.py
- DiscordWebhook
- AdvertisementParser
- HistoryPoint
- StatusBarController
- HistoryManager
- test_retention_race.py
- .next
- notifications.py
- DeviceRecord
- String
- Device
- NSAlert
- .apply
- PollEngine
- .scheduleTick
- bluetooth.py
- WindowTab
- test
- SettingsSection
- test_policies.py
- bluetooth.py
- Phase
- .peripheral
- Candidate
- pick_next_due
- PollListener
- Settings
- _HeaderTitles
- DiscoverySession
- .reload_settings
- DeviceView
- ChartDataType
- HumidityMonitor
- ReprobeTriggers
- .run
- chart.py
- .didUpdateDeviceStatus
- DashboardWindow
- BluetoothManager
- autostart.py
- logger.py
- parse_environmental_service_data
- test_migration.py
- options.py
- DiscoveryDialog
- DevicesSection
- MemoryStore
- AppKit
- DeviceStore.swift
- DeviceMenu
- file_id
- .payload
- AdapterUnavailable
- parse_environmental_service_data
- MetricTrack
- DeviceStore
- DeviceStoreMigrationTests
- .segments
- .centralManager
- updates
- parse_bthome
- ExportFileNameTests
- SensorReading
- LoginItemManager
- Foundation
- mijiaLog
- MijiaTempBar
- .centralManager
- BluetoothManager
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
- Switch
- NSRect
- NSColor
- HiddenPanel
- ChartDataType
- check
- DeviceHistory
- UInt8
- CLAUDE.md
- NSView

## God Nodes (most connected - your core abstractions)
1. `DashboardWindowController` - 104 edges
2. `BluetoothManager` - 67 edges
3. `Device` - 65 edges
4. `StatusBarController` - 63 edges
5. `StatusBarController` - 62 edges
6. `LocationGatekeeper` - 60 edges
7. `mijiaLog()` - 55 edges
8. `DashboardWindow` - 54 edges
9. `mijia_log()` - 54 edges
10. `BluetoothManager` - 48 edges

## Surprising Connections (you probably didn't know these)
- `saved()` --calls--> `HistoryManager`  [INFERRED]
  Tests/main.swift → Sources/HistoryManager.swift
- `suspended()` --calls--> `NetworkSignature`  [INFERRED]
  Tests/Gatekeeper/main.swift → Sources/NetworkSignature.swift
- `reading()` --calls--> `SensorReading`  [INFERRED]
  Tests/UI/main.swift → Sources/SensorModels.swift
- `choosePush()` --references--> `ReadingPushPolicy`  [EXTRACTED]
  Tests/UI/main.swift → Sources/AlertPolicies.swift
- `BluetoothManager` --references--> `BluetoothManagerDelegate`  [EXTRACTED]
  Tests/Gatekeeper/Stubs.swift → Sources/BluetoothManager.swift

## Import Cycles
- None detected.

## Communities (105 total, 43 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "DeviceState"
Cohesion: 0.11
Nodes (16): DeviceState, display_device_id(), _is_nearby(), should_hide_icon(), summary_text(), tray_values(), with_reading(), with_status() (+8 more)

### Community 2 - "HistoryManager"
Cohesion: 0.10
Nodes (13): BackfillProgress, HistoryManager, .historyDir, .lastPoint, .legacyURL, .maxHumidity, .maxTemperature, .maxVoltage (+5 more)

### Community 3 - "DashboardWindowController"
Cohesion: 0.06
Nodes (5): DashboardWindowController, .selectedHistory, WindowTab, dashboard, settings

### Community 4 - "StatusBarController"
Cohesion: 0.09
Nodes (3): StatusBarController, .globalStatus, .primaryID

### Community 5 - "update_check.py"
Cohesion: 0.08
Nodes (17): _idle(), dispatch_to_main(), auto_check_enabled(), check_async(), worker(), due_for_auto_check(), fetch_and_check(), is_newer() (+9 more)

### Community 6 - "LocationGatekeeper"
Cohesion: 0.06
Nodes (22): cancelled, LocationGatekeeper, .currentSSID, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .homeGatewayTarget (+14 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.07
Nodes (20): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, ago() (+12 more)

### Community 8 - "DeviceSearchWindowController"
Cohesion: 0.08
Nodes (3): DeviceDiscovery, DiscoveredDevice, DeviceSearchWindowController

### Community 9 - "NotificationManager"
Cohesion: 0.14
Nodes (8): NotificationManager, .awayDevices, .discordPushMinutes, .humidityHigh, .humidityLow, .isEnabled, .isHumidityAlertEnabled, UserNotifications

### Community 10 - "MijiaTempBar for Linux"
Cohesion: 0.05
Nodes (37): 1. 安裝系統套件, 2. 執行安裝腳本（安裝到 `~/.local`，不需要 root）, MijiaTempBar for Linux, 功能 (Features), 安裝 (Installation), 專案結構 (與 macOS 版對照), 常見問題 (Troubleshooting), 操作方式 (+29 more)

### Community 11 - ".applySelectedState"
Cohesion: 0.20
Nodes (5): DeviceState, DisplayRules, Measurement, SensorReading, .displayedID

### Community 12 - "DeviceCoordinator"
Cohesion: 0.17
Nodes (3): ClosureMenuItem, DeviceCoordinator, DeviceMenuBuilder

### Community 13 - "ChartView"
Cohesion: 0.12
Nodes (5): ChartView, .dataType, .graphRect, .latest, .timeRange

### Community 14 - "status_bar.py"
Cohesion: 0.09
Nodes (8): load_refresh_interval(), ask_rename(), confirm_remove(), show_error(), export_file_name(), is_stale(), _device_entry(), write_status_json()

### Community 15 - "icons.py"
Cohesion: 0.05
Nodes (32): ChartView, draw_label(), Rect, _build_widget(), _digit(), __init__(), _on_draw(), _rounded() (+24 more)

### Community 16 - "DiscordWebhook"
Cohesion: 0.08
Nodes (4): DiscordWebhook, .url, NoRedirect, AppDelegate

### Community 19 - "HistoryPoint"
Cohesion: 0.08
Nodes (20): on_record(), chunk_end(), compact(), flush(), fill(), gap_start(), HourlyRecord, parse_count() (+12 more)

### Community 20 - "StatusBarController"
Cohesion: 0.08
Nodes (3): TrayIconWriter, DisplayStyle, StatusBarController

### Community 21 - "HistoryManager"
Cohesion: 0.09
Nodes (3): HistoryManager, HistoryManagerTests, PerDeviceHistoryTests

### Community 23 - ".next"
Cohesion: 0.21
Nodes (7): HumidityMonitor, Level, high, low, normal, LowBatteryPolicy, ReadingPushPolicy

### Community 24 - "notifications.py"
Cohesion: 0.15
Nodes (10): check_reading(), humidity_monitor_for(), humidity_thresholds(), is_enabled(), _low_battery_times(), reset_humidity_monitor(), set_humidity_enabled(), set_humidity_thresholds() (+2 more)

### Community 25 - "DeviceRecord"
Cohesion: 0.20
Nodes (6): DeviceList, DeviceRecord, .dictionary, DeviceStore, .orderedIDs, .primary

### Community 26 - "String"
Cohesion: 0.22
Nodes (5): BluetoothManagerDelegate, HistoryRun, Outcome, failure, success

### Community 27 - "Device"
Cohesion: 0.15
Nodes (12): add_devices(), clean_name(), default_name(), Device, parse_devices(), _parse_one(), remove_device(), rename_device() (+4 more)

### Community 29 - ".apply"
Cohesion: 0.18
Nodes (7): DisplayStyle, compact, horizontal, stacked, statsBadge, tempOnly, StatusItemRenderer

### Community 30 - "PollEngine"
Cohesion: 0.08
Nodes (5): PollEngine, PollListener, _Runtime, PollEngineTests, read()

### Community 31 - ".scheduleTick"
Cohesion: 0.06
Nodes (9): AppPaths, CLLocationManager, CWWiFiClient, FakeCoordinator, .displayedID, FakeDiscord, mijiaLog(), NSAppleScript (+1 more)

### Community 32 - "bluetooth.py"
Cohesion: 0.19
Nodes (6): normalize_id(), broadcast_measurement(), is_stock_name(), make_candidate(), valid_rssi(), ClassifyTests

### Community 34 - "test"
Cohesion: 0.09
Nodes (24): run, jobs, macos, test, runs-on, steps, timeout-minutes, name (+16 more)

### Community 36 - "test_policies.py"
Cohesion: 0.15
Nodes (7): retry_delay(), is_low(), next_low_battery_state(), should_alert(), LowBatteryTests, PerDeviceLowBatteryTests, RetryDelayTests

### Community 37 - "bluetooth.py"
Cohesion: 0.13
Nodes (6): due_after_interval_change(), pick_next_due(), PickNextDueTests, PolicyTests, quick_retry(), Recorder

### Community 38 - "Phase"
Cohesion: 0.11
Nodes (15): descendants(), enter(), moves(), panelPicture(), paste(), picture(), presence(), readA() (+7 more)

### Community 39 - ".peripheral"
Cohesion: 0.16
Nodes (3): AppPaths, CBCharacteristic, CBService

### Community 40 - "Candidate"
Cohesion: 0.25
Nodes (7): Candidate, candidate_label(), merge_candidate(), new_candidates(), Measurement, LabelTests, MergeTests

### Community 41 - "pick_next_due"
Cohesion: 0.12
Nodes (7): Rig, CBCentralManager, CBCentralManagerDelegate, CBPeripheral, CBPeripheralDelegate, mijiaLog(), UserDefaults

### Community 47 - "DeviceView"
Cohesion: 0.17
Nodes (4): DeviceView, .batteryPercent, .humidity, .temperature

### Community 50 - "ReprobeTriggers"
Cohesion: 0.05
Nodes (14): CoreLocation, NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt, ReprobeTriggers, CLLocationManager, CWWiFiClient (+6 more)

### Community 52 - ".run"
Cohesion: 0.21
Nodes (3): KeyValueStore, Migration, Plan

### Community 53 - "chart.py"
Cohesion: 0.08
Nodes (10): choose_time_step(), filter_recent(), nice_axis(), thin(), describe_interval(), parse_interval_minutes(), NiceAxisTests, ThinTests (+2 more)

### Community 55 - "DashboardWindow"
Cohesion: 0.09
Nodes (4): DashboardWindow, _install_css(), _label(), _pixbuf_from_surface()

### Community 56 - "BluetoothManager"
Cohesion: 0.10
Nodes (14): Attempt, .isPoweredOn, BroadcastState, Discovery, Phase, connected, connecting, history (+6 more)

### Community 57 - "autostart.py"
Cohesion: 0.33
Nodes (4): _exec_quote(), is_enabled(), launch_command(), set_enabled()

### Community 58 - "logger.py"
Cohesion: 0.08
Nodes (11): main(), MijiaTempBarApp, mask_addresses(), _mask_record(), _PrivateFileHandler, setup_logging(), atomic_write_text(), _runtime_dir() (+3 more)

### Community 59 - "parse_environmental_service_data"
Cohesion: 0.21
Nodes (5): parse_environmental_service_data(), atc1441_packet(), EnvironmentalServiceDataTests, ImplausibleVoltageTests, pvvx_packet()

### Community 60 - "test_migration.py"
Cohesion: 0.31
Nodes (3): MigrationPlan, plan_migration(), PlanMigrationTests

### Community 61 - "options.py"
Cohesion: 0.12
Nodes (4): copy_without_overwrite(), _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 64 - "MemoryStore"
Cohesion: 0.42
Nodes (3): AppPaths, MemoryStore, mijiaLog()

### Community 65 - "AppKit"
Cohesion: 0.14
Nodes (7): AppKit, CoreWLAN, Network, ServiceManagement, FlippedView, .isFlipped, SingleInstance

### Community 66 - "DeviceStore.swift"
Cohesion: 0.12
Nodes (11): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceNameError, blank, .errorDescription (+3 more)

### Community 67 - "DeviceMenu"
Cohesion: 0.29
Nodes (3): detail_lines(), DeviceMenu, _item()

### Community 72 - "parse_environmental_service_data"
Cohesion: 0.16
Nodes (8): battery_from_voltage(), _is_plausible(), _parse_atc1441(), _parse_pvvx(), parse_stock_gatt(), _voltage_or_estimate(), BatteryTests, StockGattTests

### Community 77 - ".centralManager"
Cohesion: 0.14
Nodes (3): BackfillProgress, BackfillProgressTests, Store

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 82 - "LoginItemManager"
Cohesion: 0.14
Nodes (11): LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled, enabled (+3 more)

### Community 85 - "mijiaLog"
Cohesion: 0.22
Nodes (3): AppPaths, mijiaLog(), rotateLogIfNeeded()

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 89 - "BluetoothManager"
Cohesion: 0.08
Nodes (7): BluetoothManager, retry(), _BroadcastState, make_reading(), mijia_log(), check_humidity(), SensorReading

### Community 104 - "NSColor"
Cohesion: 0.14
Nodes (6): CardView, MetricTrackView, NSColor, PageView, PanelPalette, .isVivid

### Community 106 - "ChartDataType"
Cohesion: 0.29
Nodes (5): ChartDataType, humidity, overview, temperature, voltage

### Community 107 - "check"
Cohesion: 0.22
Nodes (6): brightness(), check(), choosePalette(), choosePush(), luminance(), waitForGateway()

### Community 108 - "DeviceHistory"
Cohesion: 0.14
Nodes (4): CoreGraphics, renderIcon(), DeviceHistory, HourlyRecord

## Knowledge Gaps
- **88 isolated node(s):** `normal`, `high`, `low`, `locating`, `connecting` (+83 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 629 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **43 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `AppKit`, `WindowTab`, `SettingsSection`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `DeviceSearchWindowController`, `NSColor`, `.applySelectedState`, `DeviceCoordinator`, `DeviceView`, `LoginItemManager`, `.makeMetricCard`, `NSView`, `String`, `NSAlert`, `.apply`?**
  _High betweenness centrality (0.064) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _88 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `AppKit`, `HistoryManager`, `DashboardWindowController`, `String`, `LocationGatekeeper`, `DeviceSearchWindowController`, `PollListener`, `.applySelectedState`, `DeviceCoordinator`, `DiscordWebhook`, `.makeMetricCard`, `.centralManager`, `DeviceRecord`, `NSAlert`?**
  _High betweenness centrality (0.046) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `DeviceState` be split into smaller, more focused modules?**
  _Cohesion score 0.10595065312046444 - nodes in this community are weakly interconnected._