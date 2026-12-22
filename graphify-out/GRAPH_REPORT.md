# Graph Report - mijia-temp-bar  (2026-12-22)

## Corpus Check
- 88 files · ~54,134 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 1933 nodes · 4578 edges · 90 communities (56 shown, 34 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 338 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `736b03e8`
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
- parse_environmental_service_data
- status_bar.py
- StatusBarController
- HistoryManager
- settings.py
- Candidate
- icons.py
- history.py
- .run
- Device
- mijiaLog
- test_options_and_device.py
- PollEngineTests
- Foundation
- bluetooth.py
- LoginItemManager
- test
- SettingsSection
- notifications.py
- device_history.py
- test_parsers.py
- DeviceRecord
- DeviceNameError
- .payload
- AdvertisementParser
- PollEngine
- AppKit
- options.py
- RetentionRaceTests
- MetricTrack
- DeviceStoreMigrationTests
- .reload_settings
- ._build_settings_page
- notifications.py
- thin
- .didUpdateDeviceStatus
- Recorder
- BluetoothManager
- test_migration.py
- logger.py
- make_layout
- scheduler.py
- DiscoveryDialog
- MemoryStore
- DevicesSection
- .peripheral
- BluetoothManagerDelegate
- DiscoverySession
- .copyWithoutOverwrite
- ._ask_main
- _HeaderTitles
- .__init__
- updates
- parse_bthome
- ChartDataType
- MijiaTempBar
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
- PlanTests
- DeviceStore
- DeviceStore
- AppDelegate
- .centralManager
- Switch
- filter_recent
- Phase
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
- `version()` --references--> `UpdateStatus`  [EXTRACTED]
  Tests/main.swift → Sources/UpdateChecker.swift
- `make_reading()` --uses--> `Measurement`  [INFERRED]
  linux/mijia_temp_bar/bluetooth.py → linux/mijia_temp_bar/parsers.py
- `BluetoothManager` --uses--> `Device`  [INFERRED]
  linux/mijia_temp_bar/bluetooth.py → linux/mijia_temp_bar/devices.py

## Import Cycles
- None detected.

## Communities (90 total, 34 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "status_bar.py"
Cohesion: 0.08
Nodes (19): BluetoothManagerDelegate, DeviceState, display_device_id(), _is_nearby(), should_hide_icon(), summary_text(), tray_values(), with_reading() (+11 more)

### Community 2 - "HistoryManager"
Cohesion: 0.07
Nodes (14): DeviceHistory, HourlyRecord, HistoryManager, .historyDir, .lastPoint, .legacyURL, .maxHumidity, .maxTemperature (+6 more)

### Community 3 - "DashboardWindowController"
Cohesion: 0.06
Nodes (5): DashboardWindowController, .selectedHistory, WindowTab, dashboard, settings

### Community 4 - "StatusBarController"
Cohesion: 0.08
Nodes (3): StatusBarController, .globalStatus, .primaryID

### Community 5 - "update_check.py"
Cohesion: 0.09
Nodes (17): _idle(), dispatch_to_main(), auto_check_enabled(), check_async(), worker(), due_for_auto_check(), fetch_and_check(), is_newer() (+9 more)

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
Nodes (12): DeviceState, DisplayRules, Measurement, SensorReading, .displayedID, DisplayStyle, compact, horizontal (+4 more)

### Community 12 - "ChartView"
Cohesion: 0.06
Nodes (15): ChartSampling, ChartDataType, humidity, overview, temperature, voltage, ChartView, .dataType (+7 more)

### Community 13 - "mijia_log"
Cohesion: 0.12
Nodes (6): adapter_error(), BluetoothManager, retry(), _BroadcastState, make_reading(), mijia_log()

### Community 14 - "DeviceCoordinator"
Cohesion: 0.13
Nodes (4): ClosureMenuItem, DeviceCoordinator, DeviceDialogs, DeviceMenuBuilder

### Community 16 - "ReprobeTriggers"
Cohesion: 0.11
Nodes (6): Network, NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt, ReprobeTriggers

### Community 18 - "parse_environmental_service_data"
Cohesion: 0.16
Nodes (9): battery_from_voltage(), _is_plausible(), _parse_atc1441(), parse_environmental_service_data(), _parse_pvvx(), atc1441_packet(), BatteryTests, EnvironmentalServiceDataTests (+1 more)

### Community 20 - "StatusBarController"
Cohesion: 0.05
Nodes (9): MijiaTempBarApp, ask_rename(), confirm_remove(), show_error(), DeviceMenu, _item(), TrayIconWriter, DisplayStyle (+1 more)

### Community 21 - "HistoryManager"
Cohesion: 0.07
Nodes (12): compact(), flush(), fill(), HourlyRecord, real_end(), HistoryManager, HistoryPoint, CompactTests (+4 more)

### Community 22 - "settings.py"
Cohesion: 0.13
Nodes (7): _exec_quote(), is_enabled(), launch_command(), set_enabled(), copy_without_overwrite(), _exclusive_copy(), CopyWithoutOverwriteTests

### Community 23 - "Candidate"
Cohesion: 0.35
Nodes (6): Candidate, candidate_label(), merge_candidate(), Measurement, LabelTests, MergeTests

### Community 24 - "icons.py"
Cohesion: 0.22
Nodes (12): digit_center(), format_hum(), format_temp(), _measure_context(), _panel_surface(), render_app_icon(), render_stacked(), render_stats_badge() (+4 more)

### Community 25 - "history.py"
Cohesion: 0.16
Nodes (5): atomic_write_text(), _runtime_dir(), Settings, xdg_dir(), write_status_json()

### Community 26 - ".run"
Cohesion: 0.25
Nodes (3): KeyValueStore, Migration, Plan

### Community 27 - "Device"
Cohesion: 0.14
Nodes (13): add_devices(), clean_name(), default_name(), Device, normalize_id(), parse_devices(), _parse_one(), remove_device() (+5 more)

### Community 28 - "mijiaLog"
Cohesion: 0.22
Nodes (3): AppPaths, mijiaLog(), rotateLogIfNeeded()

### Community 29 - "test_options_and_device.py"
Cohesion: 0.14
Nodes (13): _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments(), create_device_view(), digit_units() (+5 more)

### Community 30 - "PollEngineTests"
Cohesion: 0.13
Nodes (3): PollEngineTests, read(), quick_retry()

### Community 31 - "Foundation"
Cohesion: 0.20
Nodes (3): CoreGraphics, Foundation, renderIcon()

### Community 32 - "bluetooth.py"
Cohesion: 0.22
Nodes (4): broadcast_measurement(), is_stock_name(), make_candidate(), ClassifyTests

### Community 33 - "LoginItemManager"
Cohesion: 0.09
Nodes (13): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+5 more)

### Community 34 - "test"
Cohesion: 0.10
Nodes (20): run, jobs, test, name, permissions, contents, branches, working-directory (+12 more)

### Community 36 - "notifications.py"
Cohesion: 0.16
Nodes (8): file_id(), check_humidity(), check_reading(), humidity_enabled(), humidity_thresholds(), is_enabled(), _low_battery_times(), IdTests

### Community 37 - "device_history.py"
Cohesion: 0.13
Nodes (6): on_record(), parse_count(), parse_device_time(), parse_record(), record_index(), ParseTests

### Community 39 - "DeviceRecord"
Cohesion: 0.20
Nodes (9): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceList, DeviceRecord, .dictionary (+1 more)

### Community 40 - "DeviceNameError"
Cohesion: 0.33
Nodes (4): DeviceNameError, blank, .errorDescription, tooLong

### Community 44 - "AppKit"
Cohesion: 0.12
Nodes (6): AppKit, CoreWLAN, DashboardPanelViewController, FlippedView, .isFlipped, MetricTrackView

### Community 46 - "options.py"
Cohesion: 0.22
Nodes (3): describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 51 - "._build_settings_page"
Cohesion: 0.16
Nodes (3): _install_css(), _label(), _pixbuf_from_surface()

### Community 52 - "notifications.py"
Cohesion: 0.08
Nodes (14): retry_delay(), humidity_monitor_for(), HumidityMonitor, is_low(), next_low_battery_state(), reset_humidity_monitor(), set_humidity_thresholds(), should_alert() (+6 more)

### Community 53 - "thin"
Cohesion: 0.17
Nodes (4): nice_axis(), thin(), NiceAxisTests, ThinTests

### Community 54 - ".didUpdateDeviceStatus"
Cohesion: 0.16
Nodes (5): Backoff, Outcome, cancelled, failure, success

### Community 56 - "BluetoothManager"
Cohesion: 0.18
Nodes (5): BluetoothManager, Discovery, ScanReason, discovery, rediscover

### Community 57 - "test_migration.py"
Cohesion: 0.29
Nodes (3): MigrationPlan, plan_migration(), PlanMigrationTests

### Community 59 - "make_layout"
Cohesion: 0.28
Nodes (6): draw_label(), _text(), layout_size(), make_layout(), show_layout(), ui_font_family()

### Community 61 - "scheduler.py"
Cohesion: 0.13
Nodes (7): AdapterUnavailable, due_after_interval_change(), is_stale(), pick_next_due(), _Runtime, PickNextDueTests, PolicyTests

### Community 64 - "MemoryStore"
Cohesion: 0.42
Nodes (3): AppPaths, MemoryStore, mijiaLog()

### Community 69 - "BluetoothManagerDelegate"
Cohesion: 0.20
Nodes (5): CoreBluetooth, BluetoothManagerDelegate, BroadcastState, HistoryRun, Runtime

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 100 - "PlanTests"
Cohesion: 0.19
Nodes (4): chunk_end(), gap_start(), start_index(), PlanTests

### Community 101 - "DeviceStore"
Cohesion: 0.14
Nodes (3): DeviceStore, history_path_for(), DeviceStoreOperationTests

### Community 102 - "DeviceStore"
Cohesion: 0.26
Nodes (3): DeviceStore, .orderedIDs, .primary

### Community 107 - "Switch"
Cohesion: 0.22
Nodes (3): set_enabled(), set_humidity_enabled(), set_auto_check()

### Community 108 - "filter_recent"
Cohesion: 0.25
Nodes (3): choose_time_step(), filter_recent(), ChartLogicTests

### Community 109 - "Phase"
Cohesion: 0.40
Nodes (5): Phase, connected, connecting, history, locating

## Knowledge Gaps
- **76 isolated node(s):** `normal`, `high`, `low`, `CoreBluetooth`, `locating` (+71 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 525 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **34 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `StatusBarController` connect `StatusBarController` to `DashboardWindowController`, `LocationGatekeeper`, `AppDelegate`, `DeviceSearchWindowController`, `DeviceRecord`, `.centralManager`, `DeviceState`, `AppKit`, `.payload`, `DeviceCoordinator`?**
  _High betweenness centrality (0.059) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _76 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06298904538341157 - nodes in this community are weakly interconnected._
- **Why does `DashboardWindowController` connect `DashboardWindowController` to `LoginItemManager`, `HistoryManager`, `SettingsSection`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `DeviceSearchWindowController`, `DeviceState`, `AppKit`, `ChartView`, `DeviceCoordinator`?**
  _High betweenness centrality (0.056) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `status_bar.py` be split into smaller, more focused modules?**
  _Cohesion score 0.08448540706605223 - nodes in this community are weakly interconnected._