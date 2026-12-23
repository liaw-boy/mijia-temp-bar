# Graph Report - mijia-temp-bar  (2026-12-23)

## Corpus Check
- 88 files · ~54,594 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 1946 nodes · 4608 edges · 88 communities (53 shown, 35 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 338 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `bacc09f7`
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
- DeviceHistory
- mijia_log
- DeviceCoordinator
- ChartView
- ReprobeTriggers
- .reload_settings
- .run
- StatusBarController
- HistoryManager
- settings.py
- ChartView
- icons.py
- DeviceRecord
- DeviceStore
- Device
- mijiaLog
- test_options_and_device.py
- PollEngine
- DeviceStore.swift
- discovery.py
- LoginItemManager
- test
- SettingsSection
- notifications.py
- device_history.py
- Phase
- .peripheral
- Candidate
- AdvertisementParser
- settings.py
- .payload
- AppKit
- SensorReading
- RetentionRaceTests
- Foundation
- DeviceStoreMigrationTests
- ._ask_main
- ._build_settings_page
- DeviceMenu
- thin
- .didUpdateDeviceStatus
- DashboardWindow
- BluetoothManager
- .get
- logger.py
- HumidityMonitor
- test_migration.py
- options.py
- DiscoveryDialog
- DevicesSection
- autostart.py
- MemoryStore
- Switch
- DiscoverySession
- parse_stock_gatt
- BluetoothManagerDelegate
- notifications.py
- SingleInstance
- parse_environmental_service_data
- MetricTrack
- .centralManager
- updates
- parse_bthome
- MijiaTempBarApp
- file_id
- TrayIconWriter
- MijiaTempBar
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
- AppDelegate
- CLAUDE.md

## God Nodes (most connected - your core abstractions)
1. `DashboardWindowController` - 91 edges
2. `Device` - 65 edges
3. `StatusBarController` - 62 edges
4. `StatusBarController` - 61 edges
5. `BluetoothManager` - 58 edges
6. `DashboardWindow` - 54 edges
7. `mijia_log()` - 52 edges
8. `mijiaLog()` - 51 edges
9. `BluetoothManager` - 48 edges
10. `LocationGatekeeper` - 42 edges

## Surprising Connections (you probably didn't know these)
- `MemoryStore` --inherits--> `KeyValueStore`  [EXTRACTED]
  Tests/Stubs.swift → Sources/DeviceStore.swift
- `hex()` --references--> `UpdateStatus`  [INFERRED]
  Tests/main.swift → Sources/UpdateChecker.swift
- `.retentionDays` --references--> `DeviceHistory`  [EXTRACTED]
  Sources/HistoryManager.swift → Sources/DeviceHistory.swift
- `version()` --references--> `UpdateStatus`  [EXTRACTED]
  Tests/main.swift → Sources/UpdateChecker.swift
- `MijiaTempBarApp` --uses--> `StatusBarController`  [INFERRED]
  linux/mijia_temp_bar/app.py → linux/mijia_temp_bar/status_bar.py

## Import Cycles
- None detected.

## Communities (88 total, 35 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "DeviceState"
Cohesion: 0.10
Nodes (17): DeviceState, display_device_id(), _is_nearby(), should_hide_icon(), summary_text(), tray_values(), with_reading(), with_status() (+9 more)

### Community 2 - "HistoryManager"
Cohesion: 0.12
Nodes (12): HistoryManager, .historyDir, .lastPoint, .legacyURL, .maxHumidity, .maxTemperature, .maxVoltage, .minHumidity (+4 more)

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
Cohesion: 0.09
Nodes (10): CoreLocation, LocationGatekeeper, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .isEnabled, .isWiFiOnlyEnabled (+2 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.07
Nodes (16): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, ago() (+8 more)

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
Cohesion: 0.10
Nodes (12): DeviceState, DisplayRules, Measurement, SensorReading, .displayedID, DisplayStyle, compact, horizontal (+4 more)

### Community 13 - "mijia_log"
Cohesion: 0.11
Nodes (6): adapter_error(), BluetoothManager, retry(), _BroadcastState, mijia_log(), AdapterUnavailable

### Community 14 - "DeviceCoordinator"
Cohesion: 0.13
Nodes (4): ClosureMenuItem, DeviceCoordinator, DeviceDialogs, DeviceMenuBuilder

### Community 16 - "ReprobeTriggers"
Cohesion: 0.11
Nodes (6): Network, NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt, ReprobeTriggers

### Community 18 - ".run"
Cohesion: 0.23
Nodes (3): KeyValueStore, Migration, Plan

### Community 21 - "HistoryManager"
Cohesion: 0.10
Nodes (3): HistoryManager, HistoryManagerTests, PerDeviceHistoryTests

### Community 22 - "settings.py"
Cohesion: 0.17
Nodes (4): copy_without_overwrite(), _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 23 - "ChartView"
Cohesion: 0.05
Nodes (16): ChartSampling, ChartDataType, humidity, overview, temperature, voltage, ChartView, .dataType (+8 more)

### Community 24 - "icons.py"
Cohesion: 0.16
Nodes (17): draw_label(), digit_center(), format_hum(), format_temp(), layout_size(), make_layout(), _measure_context(), _panel_surface() (+9 more)

### Community 25 - "DeviceRecord"
Cohesion: 0.20
Nodes (6): DeviceList, DeviceRecord, .dictionary, DeviceStore, .orderedIDs, .primary

### Community 27 - "Device"
Cohesion: 0.16
Nodes (13): add_devices(), clean_name(), default_name(), Device, normalize_id(), parse_devices(), _parse_one(), remove_device() (+5 more)

### Community 28 - "mijiaLog"
Cohesion: 0.22
Nodes (3): AppPaths, mijiaLog(), rotateLogIfNeeded()

### Community 29 - "test_options_and_device.py"
Cohesion: 0.10
Nodes (17): choose_time_step(), filter_recent(), _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments() (+9 more)

### Community 30 - "PollEngine"
Cohesion: 0.05
Nodes (13): load_refresh_interval(), due_after_interval_change(), is_stale(), pick_next_due(), PollEngine, PollListener, _Runtime, PickNextDueTests (+5 more)

### Community 31 - "DeviceStore.swift"
Cohesion: 0.12
Nodes (11): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceNameError, blank, .errorDescription (+3 more)

### Community 32 - "discovery.py"
Cohesion: 0.22
Nodes (4): broadcast_measurement(), is_stock_name(), make_candidate(), ClassifyTests

### Community 33 - "LoginItemManager"
Cohesion: 0.13
Nodes (12): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+4 more)

### Community 34 - "test"
Cohesion: 0.10
Nodes (20): run, jobs, test, name, permissions, contents, branches, working-directory (+12 more)

### Community 36 - "notifications.py"
Cohesion: 0.16
Nodes (7): retry_delay(), is_low(), next_low_battery_state(), should_alert(), LowBatteryTests, PerDeviceLowBatteryTests, RetryDelayTests

### Community 37 - "device_history.py"
Cohesion: 0.08
Nodes (19): on_record(), chunk_end(), compact(), flush(), fill(), gap_start(), HourlyRecord, parse_count() (+11 more)

### Community 38 - "Phase"
Cohesion: 0.40
Nodes (5): Phase, connected, connecting, history, locating

### Community 40 - "Candidate"
Cohesion: 0.35
Nodes (6): Candidate, candidate_label(), merge_candidate(), Measurement, LabelTests, MergeTests

### Community 43 - "settings.py"
Cohesion: 0.19
Nodes (5): atomic_write_text(), _runtime_dir(), Settings, xdg_dir(), write_status_json()

### Community 45 - "AppKit"
Cohesion: 0.16
Nodes (5): AppKit, CoreWLAN, DashboardPanelViewController, FlippedView, .isFlipped

### Community 46 - "SensorReading"
Cohesion: 0.18
Nodes (3): BluetoothManagerDelegate, make_reading(), SensorReading

### Community 48 - "Foundation"
Cohesion: 0.17
Nodes (3): CoreGraphics, Foundation, renderIcon()

### Community 51 - "._build_settings_page"
Cohesion: 0.14
Nodes (4): _HeaderTitles, _install_css(), _label(), _pixbuf_from_surface()

### Community 52 - "DeviceMenu"
Cohesion: 0.29
Nodes (3): detail_lines(), DeviceMenu, _item()

### Community 53 - "thin"
Cohesion: 0.14
Nodes (5): ChartDataType, nice_axis(), thin(), NiceAxisTests, ThinTests

### Community 54 - ".didUpdateDeviceStatus"
Cohesion: 0.16
Nodes (5): Backoff, Outcome, cancelled, failure, success

### Community 56 - "BluetoothManager"
Cohesion: 0.18
Nodes (5): BluetoothManager, Discovery, ScanReason, discovery, rediscover

### Community 57 - ".get"
Cohesion: 0.32
Nodes (3): ask_rename(), confirm_remove(), show_error()

### Community 60 - "test_migration.py"
Cohesion: 0.29
Nodes (3): MigrationPlan, plan_migration(), PlanMigrationTests

### Community 61 - "options.py"
Cohesion: 0.22
Nodes (3): describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 64 - "autostart.py"
Cohesion: 0.33
Nodes (4): _exec_quote(), is_enabled(), launch_command(), set_enabled()

### Community 65 - "MemoryStore"
Cohesion: 0.42
Nodes (3): AppPaths, MemoryStore, mijiaLog()

### Community 68 - "parse_stock_gatt"
Cohesion: 0.27
Nodes (4): battery_from_voltage(), parse_stock_gatt(), BatteryTests, StockGattTests

### Community 69 - "BluetoothManagerDelegate"
Cohesion: 0.20
Nodes (5): CoreBluetooth, BluetoothManagerDelegate, BroadcastState, HistoryRun, Runtime

### Community 70 - "notifications.py"
Cohesion: 0.13
Nodes (12): check_humidity(), check_reading(), humidity_enabled(), humidity_monitor_for(), humidity_thresholds(), is_enabled(), _low_battery_times(), reset_humidity_monitor() (+4 more)

### Community 72 - "parse_environmental_service_data"
Cohesion: 0.20
Nodes (7): _is_plausible(), _parse_atc1441(), parse_environmental_service_data(), _parse_pvvx(), atc1441_packet(), EnvironmentalServiceDataTests, pvvx_packet()

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

## Knowledge Gaps
- **76 isolated node(s):** `normal`, `high`, `low`, `CoreBluetooth`, `locating` (+71 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 530 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **35 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `LoginItemManager`, `SettingsSection`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `DeviceSearchWindowController`, `DeviceState`, `DeviceHistory`, `AppKit`, `DeviceCoordinator`, `ChartView`?**
  _High betweenness centrality (0.058) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _76 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06298904538341157 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `DashboardWindowController`, `LocationGatekeeper`, `AppDelegate`, `DeviceSearchWindowController`, `DeviceState`, `.payload`, `AppKit`, `DeviceCoordinator`, `.centralManager`, `DeviceRecord`?**
  _High betweenness centrality (0.054) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `DeviceState` be split into smaller, more focused modules?**
  _Cohesion score 0.103424178895877 - nodes in this community are weakly interconnected._