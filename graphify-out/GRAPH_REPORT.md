# Graph Report - mijia-temp-bar  (2026-12-22)

## Corpus Check
- 88 files · ~54,185 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 1950 nodes · 4580 edges · 114 communities (58 shown, 56 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 338 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `4024e20b`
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
- mijia_log
- DeviceCoordinator
- ChartView
- ReprobeTriggers
- DashboardWindow
- DeviceHistory
- StatusBarController
- HistoryManager
- settings.py
- NSColor
- icons.py
- .run
- String
- Device
- mijiaLog
- test_options_and_device.py
- PollEngine
- DeviceRecord
- discovery.py
- LoginItemManager
- test
- SettingsSection
- notifications.py
- unittest
- .payload
- PlanTests
- Candidate
- AppKit
- AdvertisementParser
- settings.py
- AppKit
- device_history.py
- RetentionRaceTests
- MetricTrack
- DeviceStoreMigrationTests
- .reload_settings
- ._build_settings_page
- mijia_log
- thin
- .didUpdateDeviceStatus
- .startDiscovery
- test_migration.py
- logger.py
- DeviceMenu
- MemoryStore
- options.py
- DiscoveryDialog
- .for_device
- autostart.py
- DevicesSection
- DeviceStore.swift
- .peripheral
- parse_stock_gatt
- BluetoothManagerDelegate
- SensorReading
- TrayIconWriter
- parsers.py
- Outcome
- _HeaderTitles
- .remove_device
- file_id
- ChartDataType
- updates
- parse_bthome
- MijiaTempBar
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
- DeviceStore
- AppDelegate
- DiscoverySession
- MetricTrackView
- .centralManager
- .niceAxis
- .applyRange
- Logger.swift
- CLAUDE.md
- ScanReason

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
- `BluetoothManager` --uses--> `SensorReading`  [INFERRED]
  linux/mijia_temp_bar/bluetooth.py → linux/mijia_temp_bar/parsers.py
- `DashboardWindow` --uses--> `SensorReading`  [INFERRED]
  linux/mijia_temp_bar/dashboard.py → linux/mijia_temp_bar/parsers.py
- `DeviceState` --uses--> `SensorReading`  [INFERRED]
  linux/mijia_temp_bar/device_state.py → linux/mijia_temp_bar/parsers.py

## Import Cycles
- None detected.

## Communities (114 total, 56 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "status_bar.py"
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
Nodes (18): _idle(), dispatch_to_main(), auto_check_enabled(), check_async(), worker(), due_for_auto_check(), fetch_and_check(), is_newer() (+10 more)

### Community 6 - "LocationGatekeeper"
Cohesion: 0.10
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
Nodes (12): DeviceState, DisplayRules, Measurement, SensorReading, .displayedID, DisplayStyle, compact, horizontal (+4 more)

### Community 12 - "ChartView"
Cohesion: 0.24
Nodes (3): ChartView, .dataType, .graphRect

### Community 13 - "mijia_log"
Cohesion: 0.11
Nodes (5): adapter_error(), BluetoothManager, retry(), _BroadcastState, AdapterUnavailable

### Community 14 - "DeviceCoordinator"
Cohesion: 0.13
Nodes (4): ClosureMenuItem, DeviceCoordinator, DeviceDialogs, DeviceMenuBuilder

### Community 16 - "ReprobeTriggers"
Cohesion: 0.11
Nodes (6): Network, NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt, ReprobeTriggers

### Community 22 - "settings.py"
Cohesion: 0.18
Nodes (4): copy_without_overwrite(), _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 23 - "NSColor"
Cohesion: 0.19
Nodes (5): DeviceView, .batteryPercent, .humidity, .temperature, NSColor

### Community 24 - "icons.py"
Cohesion: 0.17
Nodes (17): draw_label(), digit_center(), format_hum(), format_temp(), layout_size(), make_layout(), _measure_context(), _panel_surface() (+9 more)

### Community 25 - ".run"
Cohesion: 0.23
Nodes (3): KeyValueStore, Migration, Plan

### Community 26 - "String"
Cohesion: 0.25
Nodes (3): DeviceStore, .orderedIDs, .primary

### Community 27 - "Device"
Cohesion: 0.16
Nodes (12): add_devices(), clean_name(), default_name(), Device, normalize_id(), parse_devices(), _parse_one(), remove_device() (+4 more)

### Community 29 - "test_options_and_device.py"
Cohesion: 0.10
Nodes (17): choose_time_step(), filter_recent(), _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments() (+9 more)

### Community 30 - "PollEngine"
Cohesion: 0.05
Nodes (13): load_refresh_interval(), due_after_interval_change(), is_stale(), pick_next_due(), PollEngine, PollListener, _Runtime, PickNextDueTests (+5 more)

### Community 31 - "DeviceRecord"
Cohesion: 0.21
Nodes (7): DeviceKind, broadcast, stock, .title, DeviceList, DeviceRecord, .dictionary

### Community 32 - "discovery.py"
Cohesion: 0.22
Nodes (4): broadcast_measurement(), is_stock_name(), make_candidate(), ClassifyTests

### Community 33 - "LoginItemManager"
Cohesion: 0.13
Nodes (12): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+4 more)

### Community 34 - "test"
Cohesion: 0.10
Nodes (20): run, jobs, test, name, permissions, contents, branches, working-directory (+12 more)

### Community 35 - "SettingsSection"
Cohesion: 0.16
Nodes (3): CoreWLAN, PaddedLabelCell, SettingsSection

### Community 36 - "notifications.py"
Cohesion: 0.07
Nodes (22): retry_delay(), check_humidity(), check_reading(), humidity_enabled(), humidity_monitor_for(), humidity_thresholds(), HumidityMonitor, is_enabled() (+14 more)

### Community 37 - "unittest"
Cohesion: 0.19
Nodes (8): on_record(), HourlyRecord, parse_count(), parse_device_time(), parse_record(), real_end(), record_index(), ParseTests

### Community 39 - "PlanTests"
Cohesion: 0.19
Nodes (4): chunk_end(), gap_start(), start_index(), PlanTests

### Community 40 - "Candidate"
Cohesion: 0.23
Nodes (7): Candidate, candidate_label(), merge_candidate(), new_candidates(), Measurement, LabelTests, MergeTests

### Community 41 - "AppKit"
Cohesion: 0.12
Nodes (4): AppKit, CoreGraphics, renderIcon(), SingleInstance

### Community 43 - "settings.py"
Cohesion: 0.20
Nodes (5): atomic_write_text(), _runtime_dir(), Settings, xdg_dir(), write_status_json()

### Community 44 - "AppKit"
Cohesion: 0.15
Nodes (3): DashboardPanelViewController, FlippedView, .isFlipped

### Community 46 - "device_history.py"
Cohesion: 0.28
Nodes (7): compact(), flush(), fill(), HistoryPoint, CompactTests, pt(), FillTests

### Community 51 - "._build_settings_page"
Cohesion: 0.16
Nodes (3): _install_css(), _label(), _pixbuf_from_surface()

### Community 53 - "thin"
Cohesion: 0.14
Nodes (5): ChartDataType, nice_axis(), thin(), NiceAxisTests, ThinTests

### Community 57 - "test_migration.py"
Cohesion: 0.31
Nodes (3): MigrationPlan, plan_migration(), PlanMigrationTests

### Community 58 - "logger.py"
Cohesion: 0.17
Nodes (3): main(), MijiaTempBarApp, setup_logging()

### Community 59 - "DeviceMenu"
Cohesion: 0.29
Nodes (3): detail_lines(), DeviceMenu, _item()

### Community 60 - "MemoryStore"
Cohesion: 0.22
Nodes (4): Foundation, AppPaths, MemoryStore, mijiaLog()

### Community 61 - "options.py"
Cohesion: 0.22
Nodes (3): describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 64 - "autostart.py"
Cohesion: 0.33
Nodes (4): _exec_quote(), is_enabled(), launch_command(), set_enabled()

### Community 66 - "DeviceStore.swift"
Cohesion: 0.17
Nodes (7): DeviceKeys, DeviceNameError, blank, .errorDescription, tooLong, FileOps, UserDefaults

### Community 67 - ".peripheral"
Cohesion: 0.17
Nodes (7): Attempt, BluetoothManager, Phase, connected, connecting, history, locating

### Community 68 - "parse_stock_gatt"
Cohesion: 0.16
Nodes (8): battery_from_voltage(), parse_environmental_service_data(), parse_stock_gatt(), atc1441_packet(), BatteryTests, EnvironmentalServiceDataTests, pvvx_packet(), StockGattTests

### Community 69 - "BluetoothManagerDelegate"
Cohesion: 0.20
Nodes (5): CoreBluetooth, BluetoothManagerDelegate, BroadcastState, HistoryRun, Runtime

### Community 70 - "SensorReading"
Cohesion: 0.14
Nodes (4): run(), BluetoothManagerDelegate, make_reading(), SensorReading

### Community 72 - "parsers.py"
Cohesion: 0.40
Nodes (3): _is_plausible(), _parse_atc1441(), _parse_pvvx()

### Community 73 - "Outcome"
Cohesion: 0.25
Nodes (4): Outcome, cancelled, failure, success

### Community 75 - ".remove_device"
Cohesion: 0.38
Nodes (3): ask_rename(), confirm_remove(), show_error()

### Community 77 - "ChartDataType"
Cohesion: 0.29
Nodes (5): ChartDataType, humidity, overview, temperature, voltage

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 101 - "DeviceStore"
Cohesion: 0.14
Nodes (3): DeviceStore, resolve_primary(), DeviceStoreOperationTests

### Community 112 - "ScanReason"
Cohesion: 0.67
Nodes (3): ScanReason, discovery, rediscover

## Knowledge Gaps
- **76 isolated node(s):** `connected`, `connecting`, `history`, `locating`, `compact` (+71 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 541 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **56 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `LoginItemManager`, `SettingsSection`, `StatusBarController`, `UpdateChecker`, `DeviceSearchWindowController`, `MetricTrackView`, `DeviceState`, `AppKit`, `DeviceCoordinator`, `NSColor`, `String`, `mijiaLog`?**
  _High betweenness centrality (0.045) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `connected`, `connecting`, `history` to the rest of the system?**
  _76 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `DashboardWindowController`, `SettingsSection`, `LocationGatekeeper`, `AppDelegate`, `DeviceSearchWindowController`, `.payload`, `.centralManager`, `DeviceState`, `DeviceCoordinator`, `DeviceRecord`?**
  _High betweenness centrality (0.042) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `status_bar.py` be split into smaller, more focused modules?**
  _Cohesion score 0.1 - nodes in this community are weakly interconnected._