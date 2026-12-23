# Graph Report - mijia-temp-bar  (2026-12-23)

## Corpus Check
- 88 files · ~54,462 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 1953 nodes · 4592 edges · 112 communities (51 shown, 61 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 338 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7ac9a587`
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
- HistoryPoint
- mijia_log
- DeviceCoordinator
- ChartView
- ReprobeTriggers
- .reload_settings
- display_device_id
- status_bar.py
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
- ChartDataType
- discovery.py
- LoginItemManager
- test
- SettingsSection
- notifications.py
- unittest
- Phase
- .peripheral
- Candidate
- AdvertisementParser
- dashboard.py
- NSView
- AppKit
- SensorReading
- RetentionRaceTests
- check_async
- Device
- ._maybe_read_history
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
- String
- .for_device
- parse_stock_gatt
- BluetoothManagerDelegate
- notifications.py
- ._update_title
- devices.py
- status_file.py
- _HeaderTitles
- .centralManager
- updates
- parse_bthome
- MijiaTempBarApp
- PlanTests
- file_id
- TrayIconWriter
- MijiaTempBar
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
- .applySelectedState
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
- `hex()` --references--> `UpdateStatus`  [INFERRED]
  Tests/main.swift → Sources/UpdateChecker.swift
- `MemoryStore` --inherits--> `KeyValueStore`  [EXTRACTED]
  Tests/Stubs.swift → Sources/DeviceStore.swift
- `version()` --references--> `UpdateStatus`  [EXTRACTED]
  Tests/main.swift → Sources/UpdateChecker.swift
- `detail_lines()` --uses--> `DeviceState`  [INFERRED]
  linux/mijia_temp_bar/device_menu.py → linux/mijia_temp_bar/device_state.py
- `DeviceState` --uses--> `SensorReading`  [INFERRED]
  linux/mijia_temp_bar/device_state.py → linux/mijia_temp_bar/parsers.py

## Import Cycles
- None detected.

## Communities (112 total, 61 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "status_bar.py"
Cohesion: 0.22
Nodes (11): DeviceState, should_hide_icon(), summary_text(), tray_values(), with_reading(), with_status(), DeviceStateTests, reading() (+3 more)

### Community 2 - "HistoryManager"
Cohesion: 0.05
Nodes (20): CoreGraphics, Foundation, renderIcon(), DeviceHistory, HourlyRecord, HistoryManager, .historyDir, .lastPoint (+12 more)

### Community 4 - "StatusBarController"
Cohesion: 0.12
Nodes (4): StatusBarController, .displayedID, .globalStatus, .primaryID

### Community 5 - "update_check.py"
Cohesion: 0.11
Nodes (12): worker(), fetch_and_check(), is_newer(), is_trusted_release_url(), parse_version(), pick_latest(), set_auto_check(), UpdateResult (+4 more)

### Community 6 - "LocationGatekeeper"
Cohesion: 0.09
Nodes (10): CoreLocation, LocationGatekeeper, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .isEnabled, .isWiFiOnlyEnabled (+2 more)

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
Nodes (11): DeviceState, DisplayRules, Measurement, SensorReading, DisplayStyle, compact, horizontal, stacked (+3 more)

### Community 12 - "HistoryPoint"
Cohesion: 0.17
Nodes (10): filter_recent(), compact(), flush(), fill(), HourlyRecord, HistoryPoint, CompactTests, pt() (+2 more)

### Community 13 - "mijia_log"
Cohesion: 0.11
Nodes (6): adapter_error(), BluetoothManager, retry(), _BroadcastState, mijia_log(), AdapterUnavailable

### Community 14 - "DeviceCoordinator"
Cohesion: 0.18
Nodes (3): ClosureMenuItem, DeviceCoordinator, DeviceMenuBuilder

### Community 16 - "ReprobeTriggers"
Cohesion: 0.11
Nodes (6): Network, NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt, ReprobeTriggers

### Community 22 - "settings.py"
Cohesion: 0.19
Nodes (4): copy_without_overwrite(), _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 23 - "ChartView"
Cohesion: 0.06
Nodes (15): ChartSampling, ChartDataType, humidity, overview, temperature, voltage, ChartView, .dataType (+7 more)

### Community 24 - "icons.py"
Cohesion: 0.19
Nodes (15): draw_label(), digit_center(), layout_size(), make_layout(), _measure_context(), _panel_surface(), render_app_icon(), render_stacked() (+7 more)

### Community 25 - "DeviceRecord"
Cohesion: 0.06
Nodes (21): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceList, DeviceNameError, blank (+13 more)

### Community 26 - "DeviceStore"
Cohesion: 0.12
Nodes (3): DeviceStore, resolve_primary(), DeviceStoreOperationTests

### Community 27 - "Device"
Cohesion: 0.13
Nodes (10): add_devices(), clean_name(), default_name(), parse_devices(), _parse_one(), remove_device(), rename_device(), serialize_devices() (+2 more)

### Community 28 - "mijiaLog"
Cohesion: 0.22
Nodes (3): AppPaths, mijiaLog(), rotateLogIfNeeded()

### Community 29 - "test_options_and_device.py"
Cohesion: 0.14
Nodes (14): _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments(), _text(), create_device_view() (+6 more)

### Community 30 - "PollEngine"
Cohesion: 0.05
Nodes (13): load_refresh_interval(), due_after_interval_change(), is_stale(), pick_next_due(), PollEngine, PollListener, _Runtime, PickNextDueTests (+5 more)

### Community 32 - "discovery.py"
Cohesion: 0.15
Nodes (6): make_reading(), normalize_id(), broadcast_measurement(), is_stock_name(), make_candidate(), ClassifyTests

### Community 33 - "LoginItemManager"
Cohesion: 0.14
Nodes (11): LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled, enabled (+3 more)

### Community 34 - "test"
Cohesion: 0.10
Nodes (20): run, jobs, test, name, permissions, contents, branches, working-directory (+12 more)

### Community 36 - "notifications.py"
Cohesion: 0.16
Nodes (7): retry_delay(), is_low(), next_low_battery_state(), should_alert(), LowBatteryTests, PerDeviceLowBatteryTests, RetryDelayTests

### Community 37 - "unittest"
Cohesion: 0.20
Nodes (6): on_record(), parse_count(), parse_device_time(), parse_record(), record_index(), ParseTests

### Community 38 - "Phase"
Cohesion: 0.40
Nodes (5): Phase, connected, connecting, history, locating

### Community 40 - "Candidate"
Cohesion: 0.19
Nodes (6): Candidate, DiscoverySession, merge_candidate(), new_candidates(), MergeTests, NewCandidatesTests

### Community 43 - "dashboard.py"
Cohesion: 0.10
Nodes (11): _exec_quote(), is_enabled(), launch_command(), set_enabled(), _install_css(), _pixbuf_from_surface(), atomic_write_text(), _runtime_dir() (+3 more)

### Community 45 - "AppKit"
Cohesion: 0.12
Nodes (6): AppKit, CoreWLAN, ServiceManagement, FlippedView, .isFlipped, SingleInstance

### Community 48 - "check_async"
Cohesion: 0.14
Nodes (6): _idle(), dispatch_to_main(), auto_check_enabled(), check_async(), due_for_auto_check(), WorkerTests

### Community 49 - "Device"
Cohesion: 0.17
Nodes (3): Device, DevicesSection, DeviceStoreMigrationTests

### Community 50 - "._maybe_read_history"
Cohesion: 0.16
Nodes (4): run(), chunk_end(), real_end(), start_index()

### Community 52 - "DeviceMenu"
Cohesion: 0.29
Nodes (3): detail_lines(), DeviceMenu, _item()

### Community 53 - "thin"
Cohesion: 0.14
Nodes (5): choose_time_step(), nice_axis(), thin(), NiceAxisTests, ThinTests

### Community 54 - ".didUpdateDeviceStatus"
Cohesion: 0.16
Nodes (5): Backoff, Outcome, cancelled, failure, success

### Community 56 - "BluetoothManager"
Cohesion: 0.18
Nodes (5): BluetoothManager, Discovery, ScanReason, discovery, rediscover

### Community 57 - ".get"
Cohesion: 0.24
Nodes (3): ask_rename(), confirm_remove(), show_error()

### Community 60 - "test_migration.py"
Cohesion: 0.17
Nodes (4): MigrationPlan, plan_migration(), DictStore, PlanMigrationTests

### Community 61 - "options.py"
Cohesion: 0.22
Nodes (3): describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 68 - "parse_stock_gatt"
Cohesion: 0.16
Nodes (8): battery_from_voltage(), parse_environmental_service_data(), parse_stock_gatt(), atc1441_packet(), BatteryTests, EnvironmentalServiceDataTests, pvvx_packet(), StockGattTests

### Community 69 - "BluetoothManagerDelegate"
Cohesion: 0.20
Nodes (5): CoreBluetooth, BluetoothManagerDelegate, BroadcastState, HistoryRun, Runtime

### Community 70 - "notifications.py"
Cohesion: 0.13
Nodes (12): check_humidity(), check_reading(), humidity_enabled(), humidity_monitor_for(), humidity_thresholds(), is_enabled(), _low_battery_times(), reset_humidity_monitor() (+4 more)

### Community 72 - "devices.py"
Cohesion: 0.18
Nodes (6): candidate_label(), _is_plausible(), Measurement, _parse_atc1441(), _parse_pvvx(), LabelTests

### Community 73 - "status_file.py"
Cohesion: 0.29
Nodes (3): build_status_payload(), _device_entry(), StatusPayloadTests

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 99 - ".applySelectedState"
Cohesion: 0.19
Nodes (3): WindowTab, dashboard, settings

## Knowledge Gaps
- **76 isolated node(s):** `.isFlipped`, `dashboard`, `settings`, `.selectedHistory`, `.primaryID` (+71 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 542 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **61 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `LoginItemManager`, `HistoryManager`, `.buildDeviceRows`, `SettingsSection`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `DeviceSearchWindowController`, `.applySelectedState`, `DeviceState`, `NSView`, `AppKit`, `DeviceCoordinator`, `ChartView`, `.applySelectedState`?**
  _High betweenness centrality (0.052) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `.isFlipped`, `dashboard`, `settings` to the rest of the system?**
  _76 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `mijiaLog()` connect `mijiaLog` to `.init`, `LoginItemManager`, `HistoryManager`, `DashboardWindowController`, `.didReceiveHourlyHistory`, `BluetoothManagerDelegate`, `LocationGatekeeper`, `.peripheral`, `AppDelegate`, `NotificationManager`, `StatusBarController`, `.centralManager`, `.didUpdateDeviceStatus`, `BluetoothManager`, `DeviceRecord`?**
  _High betweenness centrality (0.041) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `HistoryManager` be split into smaller, more focused modules?**
  _Cohesion score 0.050721954831543875 - nodes in this community are weakly interconnected._