# Graph Report - mijia-temp-bar  (2026-12-09)

## Corpus Check
- 83 files · ~52,772 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 4)

## Summary
- 1883 nodes · 4458 edges · 71 communities (49 shown, 22 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 326 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `571020b6`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- ReprobeGate
- status_bar.py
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
- ChartView
- BluetoothManager
- DeviceCoordinator
- icons.py
- ReprobeTriggers
- DashboardWindow
- parse_environmental_service_data
- status_bar.py
- StatusBarController
- HistoryManager
- history.py
- Candidate
- notifications.py
- AdvertisementParser
- BluetoothManagerDelegate
- Device
- mijiaLog
- PollEngineTests
- LoginItemManager
- bluetooth.py
- DeviceView
- test
- SettingsSection
- AppKit
- device_history.py
- test_parsers.py
- DeviceRecord
- .didUpdateDeviceStatus
- BluetoothManager
- RetentionRaceTests
- PollEngine
- NSView
- DiscoverySession
- AdapterUnavailable
- .peripheral
- DeviceStoreMigrationTests
- BluetoothManagerDelegate
- test_policies.py
- logger.py
- scheduler.py
- DiscoveryDialog
- AppDelegate
- copy_without_overwrite
- .centralManager
- MemoryStore
- updates
- parse_bthome
- pick_next_due
- MijiaTempBar
- Recorder
- Phase
- run
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh

## God Nodes (most connected - your core abstractions)
1. `DashboardWindowController` - 88 edges
2. `Device` - 65 edges
3. `StatusBarController` - 62 edges
4. `StatusBarController` - 61 edges
5. `BluetoothManager` - 58 edges
6. `mijia_log()` - 52 edges
7. `mijiaLog()` - 51 edges
8. `DashboardWindow` - 51 edges
9. `BluetoothManager` - 48 edges
10. `LocationGatekeeper` - 42 edges

## Surprising Connections (you probably didn't know these)
- `MemoryStore` --inherits--> `KeyValueStore`  [EXTRACTED]
  Tests/Stubs.swift → Sources/DeviceStore.swift
- `hex()` --references--> `UpdateStatus`  [INFERRED]
  Tests/main.swift → Sources/UpdateChecker.swift
- `version()` --references--> `UpdateStatus`  [EXTRACTED]
  Tests/main.swift → Sources/UpdateChecker.swift
- `BluetoothManagerDelegate` --uses--> `SensorReading`  [INFERRED]
  linux/mijia_temp_bar/bluetooth.py → linux/mijia_temp_bar/parsers.py
- `make_reading()` --uses--> `Measurement`  [INFERRED]
  linux/mijia_temp_bar/bluetooth.py → linux/mijia_temp_bar/parsers.py

## Import Cycles
- None detected.

## Communities (71 total, 22 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "status_bar.py"
Cohesion: 0.10
Nodes (17): DeviceState, display_device_id(), _is_nearby(), should_hide_icon(), summary_text(), tray_values(), with_reading(), with_status() (+9 more)

### Community 2 - "HistoryManager"
Cohesion: 0.06
Nodes (17): CoreGraphics, Foundation, renderIcon(), DeviceHistory, HourlyRecord, HistoryManager, .historyDir, .lastPoint (+9 more)

### Community 3 - "DashboardWindowController"
Cohesion: 0.06
Nodes (5): DashboardWindowController, .selectedHistory, WindowTab, dashboard, settings

### Community 4 - "StatusBarController"
Cohesion: 0.07
Nodes (4): StatusBarController, .displayedID, .globalStatus, .primaryID

### Community 5 - "update_check.py"
Cohesion: 0.08
Nodes (18): _idle(), dispatch_to_main(), auto_check_enabled(), check_async(), worker(), due_for_auto_check(), fetch_and_check(), is_newer() (+10 more)

### Community 6 - "LocationGatekeeper"
Cohesion: 0.10
Nodes (9): LocationGatekeeper, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .isEnabled, .isWiFiOnlyEnabled, .targetWiFiSSID (+1 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.08
Nodes (13): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, check() (+5 more)

### Community 8 - "DeviceSearchWindowController"
Cohesion: 0.08
Nodes (3): DeviceDiscovery, DiscoveredDevice, DeviceSearchWindowController

### Community 9 - "NotificationManager"
Cohesion: 0.08
Nodes (12): HumidityMonitor, Level, high, low, normal, LowBatteryPolicy, NotificationManager, .humidityHigh (+4 more)

### Community 10 - "MijiaTempBar for Linux"
Cohesion: 0.05
Nodes (37): 1. 安裝系統套件, 2. 執行安裝腳本（安裝到 `~/.local`，不需要 root）, MijiaTempBar for Linux, 功能 (Features), 安裝 (Installation), 專案結構 (與 macOS 版對照), 常見問題 (Troubleshooting), 操作方式 (+29 more)

### Community 11 - "DeviceState"
Cohesion: 0.12
Nodes (11): DeviceState, DisplayRules, Measurement, SensorReading, DisplayStyle, compact, horizontal, stacked (+3 more)

### Community 12 - "ChartView"
Cohesion: 0.12
Nodes (8): ChartDataType, humidity, overview, temperature, voltage, ChartView, .dataType, .timeRange

### Community 13 - "BluetoothManager"
Cohesion: 0.12
Nodes (5): BluetoothManager, retry(), _BroadcastState, make_reading(), SensorReading

### Community 14 - "DeviceCoordinator"
Cohesion: 0.14
Nodes (4): ClosureMenuItem, DeviceCoordinator, DeviceDialogs, DeviceMenuBuilder

### Community 15 - "icons.py"
Cohesion: 0.06
Nodes (31): ChartView, draw_label(), Rect, _build_widget(), _digit(), __init__(), _on_draw(), _rounded() (+23 more)

### Community 16 - "ReprobeTriggers"
Cohesion: 0.12
Nodes (5): NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt, ReprobeTriggers

### Community 17 - "DashboardWindow"
Cohesion: 0.05
Nodes (7): ChartDataType, DashboardWindow, _install_css(), _label(), _pixbuf_from_surface(), set_enabled(), DevicesSection

### Community 18 - "parse_environmental_service_data"
Cohesion: 0.20
Nodes (7): _is_plausible(), _parse_atc1441(), parse_environmental_service_data(), _parse_pvvx(), atc1441_packet(), EnvironmentalServiceDataTests, pvvx_packet()

### Community 19 - "status_bar.py"
Cohesion: 0.08
Nodes (5): choose_time_step(), detail_lines(), describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 20 - "StatusBarController"
Cohesion: 0.05
Nodes (11): MijiaTempBarApp, ask_rename(), confirm_remove(), show_error(), DeviceMenu, _item(), format_hum(), format_temp() (+3 more)

### Community 21 - "HistoryManager"
Cohesion: 0.06
Nodes (14): filter_recent(), compact(), flush(), fill(), HourlyRecord, real_end(), HistoryManager, HistoryPoint (+6 more)

### Community 22 - "history.py"
Cohesion: 0.18
Nodes (5): atomic_write_text(), _runtime_dir(), Settings, xdg_dir(), write_status_json()

### Community 23 - "Candidate"
Cohesion: 0.35
Nodes (6): Candidate, candidate_label(), merge_candidate(), Measurement, LabelTests, MergeTests

### Community 24 - "notifications.py"
Cohesion: 0.11
Nodes (13): is_enabled(), file_id(), check_humidity(), check_reading(), humidity_enabled(), humidity_thresholds(), is_enabled(), _low_battery_times() (+5 more)

### Community 27 - "Device"
Cohesion: 0.10
Nodes (15): add_devices(), clean_name(), default_name(), Device, DeviceStore, normalize_id(), parse_devices(), _parse_one() (+7 more)

### Community 28 - "mijiaLog"
Cohesion: 0.22
Nodes (3): AppPaths, mijiaLog(), rotateLogIfNeeded()

### Community 30 - "PollEngineTests"
Cohesion: 0.13
Nodes (4): _Runtime, PollEngineTests, read(), quick_retry()

### Community 31 - "LoginItemManager"
Cohesion: 0.09
Nodes (13): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+5 more)

### Community 32 - "bluetooth.py"
Cohesion: 0.22
Nodes (4): broadcast_measurement(), is_stock_name(), make_candidate(), ClassifyTests

### Community 33 - "DeviceView"
Cohesion: 0.17
Nodes (4): DeviceView, .batteryPercent, .humidity, .temperature

### Community 34 - "test"
Cohesion: 0.10
Nodes (20): run, jobs, test, name, permissions, contents, branches, working-directory (+12 more)

### Community 36 - "AppKit"
Cohesion: 0.17
Nodes (6): AppKit, CoreLocation, CoreWLAN, Network, FlippedView, .isFlipped

### Community 37 - "device_history.py"
Cohesion: 0.10
Nodes (11): on_record(), chunk_end(), gap_start(), parse_count(), parse_device_time(), parse_record(), record_index(), retention_days() (+3 more)

### Community 38 - "test_parsers.py"
Cohesion: 0.27
Nodes (4): battery_from_voltage(), parse_stock_gatt(), BatteryTests, StockGattTests

### Community 39 - "DeviceRecord"
Cohesion: 0.06
Nodes (21): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceList, DeviceNameError, blank (+13 more)

### Community 40 - ".didUpdateDeviceStatus"
Cohesion: 0.16
Nodes (5): Backoff, Outcome, cancelled, failure, success

### Community 41 - "BluetoothManager"
Cohesion: 0.18
Nodes (5): BluetoothManager, Discovery, ScanReason, discovery, rediscover

### Community 43 - "PollEngine"
Cohesion: 0.15
Nodes (3): load_refresh_interval(), PollEngine, PollListener

### Community 49 - "DeviceStoreMigrationTests"
Cohesion: 0.12
Nodes (5): MigrationPlan, plan_migration(), DeviceStoreMigrationTests, DictStore, PlanMigrationTests

### Community 50 - "BluetoothManagerDelegate"
Cohesion: 0.20
Nodes (5): CoreBluetooth, BluetoothManagerDelegate, BroadcastState, HistoryRun, Runtime

### Community 52 - "test_policies.py"
Cohesion: 0.09
Nodes (11): retry_delay(), humidity_monitor_for(), HumidityMonitor, is_low(), next_low_battery_state(), should_alert(), HumidityMonitorTests, LowBatteryTests (+3 more)

### Community 58 - "logger.py"
Cohesion: 0.16
Nodes (3): main(), mijia_log(), setup_logging()

### Community 61 - "scheduler.py"
Cohesion: 0.18
Nodes (3): due_after_interval_change(), is_stale(), PolicyTests

### Community 68 - "copy_without_overwrite"
Cohesion: 0.13
Nodes (7): _exec_quote(), launch_command(), set_enabled(), copy_without_overwrite(), _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 77 - "MemoryStore"
Cohesion: 0.42
Nodes (3): AppPaths, MemoryStore, mijiaLog()

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 88 - "Phase"
Cohesion: 0.40
Nodes (5): Phase, connected, connecting, history, locating

## Knowledge Gaps
- **75 isolated node(s):** `normal`, `high`, `low`, `CoreBluetooth`, `locating` (+70 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 509 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **22 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `DeviceView`, `HistoryManager`, `SettingsSection`, `AppKit`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `DeviceSearchWindowController`, `DeviceState`, `NSView`, `DeviceCoordinator`, `LoginItemManager`?**
  _High betweenness centrality (0.061) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _75 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `AppDelegate`, `DashboardWindowController`, `AppKit`, `LocationGatekeeper`, `DeviceRecord`, `DeviceSearchWindowController`, `.centralManager`, `DeviceState`, `DeviceCoordinator`?**
  _High betweenness centrality (0.055) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `status_bar.py` be split into smaller, more focused modules?**
  _Cohesion score 0.103424178895877 - nodes in this community are weakly interconnected._