# Graph Report - mijia-temp-bar  (2026-12-22)

## Corpus Check
- 86 files · ~53,244 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 1899 nodes · 4488 edges · 83 communities (52 shown, 31 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 326 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2579e2c2`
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
- ChartView
- ReprobeTriggers
- DashboardWindow
- parse_environmental_service_data
- StatusBarController
- HistoryManager
- history.py
- Candidate
- notifications.py
- AdvertisementParser
- icons.py
- Device
- mijiaLog
- test_options_and_device.py
- PollEngineTests
- DeviceView
- bluetooth.py
- DeviceView
- test
- SettingsSection
- DeviceStore
- parse_record
- test_parsers.py
- DeviceRecord
- .didUpdateDeviceStatus
- BluetoothManager
- device_history.py
- PollEngine
- NSView
- display_device_id
- DiscoverySession
- make_layout
- .peripheral
- DeviceStoreMigrationTests
- BluetoothManagerDelegate
- ._build_settings_page
- test_policies.py
- chart.py
- PlanTests
- RetentionRaceTests
- test_migration.py
- logger.py
- HumidityMonitor
- SensorReading
- scheduler.py
- DiscoveryDialog
- .for_device
- AppDelegate
- DevicesSection
- _parse_atc1441
- autostart.py
- .__init__
- Switch
- Recorder
- .centralManager
- ._ask_main
- updates
- parse_bthome
- MijiaTempBar
- Phase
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
- `ReprobeTriggers` --calls--> `ReprobeGate`  [INFERRED]
  Sources/ReprobeTriggers.swift → Sources/NetworkSignature.swift
- `version()` --references--> `UpdateStatus`  [EXTRACTED]
  Tests/main.swift → Sources/UpdateChecker.swift
- `make_reading()` --uses--> `Measurement`  [INFERRED]
  linux/mijia_temp_bar/bluetooth.py → linux/mijia_temp_bar/parsers.py

## Import Cycles
- None detected.

## Communities (83 total, 31 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "status_bar.py"
Cohesion: 0.15
Nodes (15): detail_lines(), DeviceState, should_hide_icon(), summary_text(), tray_values(), with_reading(), with_status(), build_status_payload() (+7 more)

### Community 2 - "HistoryManager"
Cohesion: 0.06
Nodes (19): Foundation, ChartSampling, DeviceHistory, HourlyRecord, HistoryManager, .historyDir, .lastPoint, .legacyURL (+11 more)

### Community 3 - "DashboardWindowController"
Cohesion: 0.06
Nodes (5): DashboardWindowController, .selectedHistory, WindowTab, dashboard, settings

### Community 4 - "StatusBarController"
Cohesion: 0.07
Nodes (3): StatusBarController, .globalStatus, .primaryID

### Community 5 - "update_check.py"
Cohesion: 0.08
Nodes (17): _idle(), dispatch_to_main(), auto_check_enabled(), check_async(), worker(), due_for_auto_check(), fetch_and_check(), is_newer() (+9 more)

### Community 6 - "LocationGatekeeper"
Cohesion: 0.10
Nodes (9): LocationGatekeeper, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .isEnabled, .isWiFiOnlyEnabled, .targetWiFiSSID (+1 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.08
Nodes (14): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, check() (+6 more)

### Community 8 - "DeviceSearchWindowController"
Cohesion: 0.09
Nodes (3): DeviceDiscovery, DiscoveredDevice, DeviceSearchWindowController

### Community 9 - "NotificationManager"
Cohesion: 0.08
Nodes (12): HumidityMonitor, Level, high, low, normal, LowBatteryPolicy, NotificationManager, .humidityHigh (+4 more)

### Community 10 - "MijiaTempBar for Linux"
Cohesion: 0.05
Nodes (37): 1. 安裝系統套件, 2. 執行安裝腳本（安裝到 `~/.local`，不需要 root）, MijiaTempBar for Linux, 功能 (Features), 安裝 (Installation), 專案結構 (與 macOS 版對照), 常見問題 (Troubleshooting), 操作方式 (+29 more)

### Community 11 - "DeviceState"
Cohesion: 0.11
Nodes (12): DeviceState, DisplayRules, Measurement, SensorReading, .displayedID, DisplayStyle, compact, horizontal (+4 more)

### Community 12 - "ChartView"
Cohesion: 0.11
Nodes (8): ChartDataType, humidity, overview, temperature, voltage, ChartView, .dataType, .timeRange

### Community 13 - "BluetoothManager"
Cohesion: 0.12
Nodes (6): adapter_error(), BluetoothManager, retry(), _BroadcastState, make_reading(), mijia_log()

### Community 14 - "DeviceCoordinator"
Cohesion: 0.13
Nodes (4): ClosureMenuItem, DeviceCoordinator, DeviceDialogs, DeviceMenuBuilder

### Community 15 - "ChartView"
Cohesion: 0.16
Nodes (4): ChartView, draw_label(), Rect, layout_size()

### Community 16 - "ReprobeTriggers"
Cohesion: 0.23
Nodes (4): NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt

### Community 18 - "parse_environmental_service_data"
Cohesion: 0.23
Nodes (6): battery_from_voltage(), parse_environmental_service_data(), atc1441_packet(), BatteryTests, EnvironmentalServiceDataTests, pvvx_packet()

### Community 20 - "StatusBarController"
Cohesion: 0.05
Nodes (9): MijiaTempBarApp, ask_rename(), confirm_remove(), show_error(), DeviceMenu, _item(), TrayIconWriter, DisplayStyle (+1 more)

### Community 22 - "history.py"
Cohesion: 0.20
Nodes (5): atomic_write_text(), _runtime_dir(), Settings, xdg_dir(), write_status_json()

### Community 23 - "Candidate"
Cohesion: 0.35
Nodes (6): Candidate, candidate_label(), merge_candidate(), Measurement, LabelTests, MergeTests

### Community 24 - "notifications.py"
Cohesion: 0.11
Nodes (14): is_enabled(), retention_days(), check_humidity(), check_reading(), humidity_enabled(), humidity_monitor_for(), humidity_thresholds(), is_enabled() (+6 more)

### Community 26 - "icons.py"
Cohesion: 0.21
Nodes (13): digit_center(), format_hum(), format_temp(), _measure_context(), _panel_surface(), render_app_icon(), render_stacked(), render_stats_badge() (+5 more)

### Community 27 - "Device"
Cohesion: 0.10
Nodes (14): add_devices(), clean_name(), default_name(), Device, normalize_id(), parse_devices(), _parse_one(), remove_device() (+6 more)

### Community 28 - "mijiaLog"
Cohesion: 0.22
Nodes (3): AppPaths, mijiaLog(), rotateLogIfNeeded()

### Community 29 - "test_options_and_device.py"
Cohesion: 0.13
Nodes (9): digit_units(), face_for_humidity(), format_humidity(), format_temperature(), should_show_low_battery(), describe_interval(), parse_interval_minutes(), DeviceViewLogicTests (+1 more)

### Community 30 - "PollEngineTests"
Cohesion: 0.13
Nodes (3): PollEngineTests, read(), quick_retry()

### Community 31 - "DeviceView"
Cohesion: 0.18
Nodes (4): DeviceView, .batteryPercent, .humidity, .temperature

### Community 32 - "bluetooth.py"
Cohesion: 0.24
Nodes (4): broadcast_measurement(), is_stock_name(), make_candidate(), ClassifyTests

### Community 33 - "DeviceView"
Cohesion: 0.05
Nodes (20): AppKit, CoreGraphics, CoreLocation, CoreWLAN, renderIcon(), Network, ServiceManagement, LoginItemManager (+12 more)

### Community 34 - "test"
Cohesion: 0.10
Nodes (20): run, jobs, test, name, permissions, contents, branches, working-directory (+12 more)

### Community 36 - "DeviceStore"
Cohesion: 0.12
Nodes (5): copy_without_overwrite(), DeviceStore, _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 37 - "parse_record"
Cohesion: 0.18
Nodes (7): on_record(), parse_count(), parse_device_time(), parse_record(), real_end(), record_index(), ParseTests

### Community 39 - "DeviceRecord"
Cohesion: 0.06
Nodes (21): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceList, DeviceNameError, blank (+13 more)

### Community 40 - ".didUpdateDeviceStatus"
Cohesion: 0.16
Nodes (5): Backoff, Outcome, cancelled, failure, success

### Community 41 - "BluetoothManager"
Cohesion: 0.18
Nodes (5): BluetoothManager, Discovery, ScanReason, discovery, rediscover

### Community 42 - "device_history.py"
Cohesion: 0.16
Nodes (10): filter_recent(), compact(), flush(), fill(), HourlyRecord, HistoryPoint, CompactTests, pt() (+2 more)

### Community 44 - "NSView"
Cohesion: 0.13
Nodes (3): DashboardPanelViewController, FlippedView, .isFlipped

### Community 45 - "display_device_id"
Cohesion: 0.23
Nodes (3): display_device_id(), _is_nearby(), DisplayDeviceTests

### Community 47 - "make_layout"
Cohesion: 0.17
Nodes (10): _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments(), _text(), create_device_view() (+2 more)

### Community 50 - "BluetoothManagerDelegate"
Cohesion: 0.20
Nodes (5): CoreBluetooth, BluetoothManagerDelegate, BroadcastState, HistoryRun, Runtime

### Community 51 - "._build_settings_page"
Cohesion: 0.18
Nodes (3): _install_css(), _label(), _pixbuf_from_surface()

### Community 52 - "test_policies.py"
Cohesion: 0.16
Nodes (7): retry_delay(), is_low(), next_low_battery_state(), should_alert(), LowBatteryTests, PerDeviceLowBatteryTests, RetryDelayTests

### Community 53 - "chart.py"
Cohesion: 0.14
Nodes (4): ChartDataType, choose_time_step(), thin(), ThinTests

### Community 54 - "PlanTests"
Cohesion: 0.19
Nodes (4): chunk_end(), gap_start(), start_index(), PlanTests

### Community 57 - "test_migration.py"
Cohesion: 0.29
Nodes (3): MigrationPlan, plan_migration(), PlanMigrationTests

### Community 61 - "scheduler.py"
Cohesion: 0.13
Nodes (7): AdapterUnavailable, due_after_interval_change(), is_stale(), pick_next_due(), _Runtime, PickNextDueTests, PolicyTests

### Community 67 - "_parse_atc1441"
Cohesion: 0.40
Nodes (3): _is_plausible(), _parse_atc1441(), _parse_pvvx()

### Community 68 - "autostart.py"
Cohesion: 0.19
Nodes (5): _exec_quote(), launch_command(), set_enabled(), file_id(), IdTests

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
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 514 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **31 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `DeviceView`, `HistoryManager`, `SettingsSection`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `DeviceSearchWindowController`, `DeviceState`, `NSView`, `DeviceCoordinator`, `DeviceView`?**
  _High betweenness centrality (0.065) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _75 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `AppDelegate`, `DeviceView`, `DashboardWindowController`, `LocationGatekeeper`, `DeviceRecord`, `DeviceSearchWindowController`, `.centralManager`, `DeviceState`, `NSView`, `DeviceCoordinator`?**
  _High betweenness centrality (0.054) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `HistoryManager` be split into smaller, more focused modules?**
  _Cohesion score 0.05507246376811594 - nodes in this community are weakly interconnected._