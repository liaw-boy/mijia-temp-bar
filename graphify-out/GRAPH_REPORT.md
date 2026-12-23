# Graph Report - mijia-temp-bar  (2026-12-23)

## Corpus Check
- 88 files · ~54,829 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 1949 nodes · 4624 edges · 95 communities (55 shown, 40 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 338 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `51f24fdd`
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
- ReprobeTriggers
- HistoryPoint
- DisplayStyle
- device_history.py
- StatusBarController
- HistoryManager
- DeviceStore
- ChartView
- icons.py
- DeviceRecord
- DeviceHistory
- Device
- mijiaLog
- test_options_and_device.py
- PollEngine
- scheduler.py
- discovery.py
- LoginItemManager
- test
- SettingsSection
- notifications.py
- PlanTests
- Phase
- .peripheral
- Candidate
- AdapterUnavailable
- .run
- settings.py
- dashboard.py
- DeviceStore.swift
- SensorReading
- RetentionRaceTests
- bluetooth.py
- .add
- .payload
- ._build_settings_page
- pick_latest
- thin
- .didUpdateDeviceStatus
- DashboardWindow
- BluetoothManager
- .reload_settings
- logger.py
- HumidityMonitor
- test_migration.py
- options.py
- DiscoveryDialog
- DevicesSection
- autostart.py
- Foundation
- .reload_settings
- devices.py
- parse_stock_gatt
- BluetoothManagerDelegate
- notifications.py
- copy_without_overwrite
- parse_environmental_service_data
- MetricTrack
- .for_device
- DeviceStoreMigrationTests
- check_async
- .centralManager
- updates
- parse_bthome
- MemoryStore
- file_id
- DiscoverySession
- TrayIconWriter
- DictStore
- ChartDataType
- MijiaTempBar
- Logger.swift
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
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
- `make_reading()` --uses--> `Measurement`  [INFERRED]
  linux/mijia_temp_bar/bluetooth.py → linux/mijia_temp_bar/parsers.py

## Import Cycles
- None detected.

## Communities (95 total, 40 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "DeviceState"
Cohesion: 0.08
Nodes (20): detail_lines(), DeviceMenu, _item(), DeviceState, display_device_id(), _is_nearby(), should_hide_icon(), summary_text() (+12 more)

### Community 2 - "HistoryManager"
Cohesion: 0.12
Nodes (12): HistoryManager, .historyDir, .lastPoint, .legacyURL, .maxHumidity, .maxTemperature, .maxVoltage, .minHumidity (+4 more)

### Community 4 - "StatusBarController"
Cohesion: 0.07
Nodes (4): StatusBarController, .displayedID, .globalStatus, .primaryID

### Community 5 - "update_check.py"
Cohesion: 0.12
Nodes (8): auto_check_enabled(), due_for_auto_check(), is_newer(), is_trusted_release_url(), parse_version(), UrlTests, VersionTests, WorkerTests

### Community 6 - "LocationGatekeeper"
Cohesion: 0.09
Nodes (10): CoreLocation, LocationGatekeeper, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .isEnabled, .isWiFiOnlyEnabled (+2 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.07
Nodes (17): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, ago() (+9 more)

### Community 8 - "DeviceSearchWindowController"
Cohesion: 0.07
Nodes (4): AdvertisementParser, DeviceDiscovery, DiscoveredDevice, DeviceSearchWindowController

### Community 9 - "NotificationManager"
Cohesion: 0.06
Nodes (13): HumidityMonitor, Level, high, low, normal, LowBatteryPolicy, AppDelegate, NotificationManager (+5 more)

### Community 10 - "MijiaTempBar for Linux"
Cohesion: 0.05
Nodes (37): 1. 安裝系統套件, 2. 執行安裝腳本（安裝到 `~/.local`，不需要 root）, MijiaTempBar for Linux, 功能 (Features), 安裝 (Installation), 專案結構 (與 macOS 版對照), 常見問題 (Troubleshooting), 操作方式 (+29 more)

### Community 11 - "DeviceState"
Cohesion: 0.15
Nodes (5): DeviceState, DisplayRules, Measurement, SensorReading, StatusItemRenderer

### Community 12 - "DeviceCoordinator"
Cohesion: 0.13
Nodes (4): ClosureMenuItem, DeviceCoordinator, DeviceDialogs, DeviceMenuBuilder

### Community 13 - "mijia_log"
Cohesion: 0.10
Nodes (4): BluetoothManager, retry(), _BroadcastState, mijia_log()

### Community 14 - "NSView"
Cohesion: 0.12
Nodes (6): AppKit, CoreWLAN, DashboardPanelViewController, FlippedView, .isFlipped, MetricTrackView

### Community 16 - "ReprobeTriggers"
Cohesion: 0.11
Nodes (6): Network, NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt, ReprobeTriggers

### Community 17 - "HistoryPoint"
Cohesion: 0.16
Nodes (9): filter_recent(), compact(), flush(), fill(), HistoryPoint, CompactTests, pt(), FillTests (+1 more)

### Community 18 - "DisplayStyle"
Cohesion: 0.17
Nodes (9): WindowTab, dashboard, settings, DisplayStyle, compact, horizontal, stacked, statsBadge (+1 more)

### Community 19 - "device_history.py"
Cohesion: 0.19
Nodes (8): on_record(), HourlyRecord, parse_count(), parse_device_time(), parse_record(), real_end(), record_index(), ParseTests

### Community 20 - "StatusBarController"
Cohesion: 0.06
Nodes (6): MijiaTempBarApp, ask_rename(), confirm_remove(), show_error(), DisplayStyle, StatusBarController

### Community 23 - "ChartView"
Cohesion: 0.06
Nodes (15): ChartSampling, ChartDataType, humidity, overview, temperature, voltage, ChartView, .dataType (+7 more)

### Community 24 - "icons.py"
Cohesion: 0.15
Nodes (17): draw_label(), digit_center(), format_hum(), format_temp(), layout_size(), make_layout(), _measure_context(), _panel_surface() (+9 more)

### Community 25 - "DeviceRecord"
Cohesion: 0.20
Nodes (6): DeviceList, DeviceRecord, .dictionary, DeviceStore, .orderedIDs, .primary

### Community 27 - "Device"
Cohesion: 0.18
Nodes (10): add_devices(), default_name(), Device, normalize_id(), parse_devices(), _parse_one(), remove_device(), resolve_primary() (+2 more)

### Community 28 - "mijiaLog"
Cohesion: 0.22
Nodes (5): Outcome, cancelled, failure, success, mijiaLog()

### Community 29 - "test_options_and_device.py"
Cohesion: 0.14
Nodes (14): _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments(), _text(), create_device_view() (+6 more)

### Community 30 - "PollEngine"
Cohesion: 0.11
Nodes (5): PollEngine, _Runtime, PollEngineTests, read(), quick_retry()

### Community 31 - "scheduler.py"
Cohesion: 0.13
Nodes (6): due_after_interval_change(), is_stale(), pick_next_due(), PickNextDueTests, PolicyTests, Recorder

### Community 32 - "discovery.py"
Cohesion: 0.27
Nodes (3): broadcast_measurement(), make_candidate(), ClassifyTests

### Community 33 - "LoginItemManager"
Cohesion: 0.09
Nodes (13): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+5 more)

### Community 34 - "test"
Cohesion: 0.10
Nodes (20): run, jobs, test, name, permissions, contents, branches, working-directory (+12 more)

### Community 36 - "notifications.py"
Cohesion: 0.16
Nodes (7): retry_delay(), is_low(), next_low_battery_state(), should_alert(), LowBatteryTests, PerDeviceLowBatteryTests, RetryDelayTests

### Community 37 - "PlanTests"
Cohesion: 0.19
Nodes (4): chunk_end(), gap_start(), start_index(), PlanTests

### Community 38 - "Phase"
Cohesion: 0.40
Nodes (5): Phase, connected, connecting, history, locating

### Community 40 - "Candidate"
Cohesion: 0.35
Nodes (6): Candidate, candidate_label(), merge_candidate(), Measurement, LabelTests, MergeTests

### Community 41 - "AdapterUnavailable"
Cohesion: 0.14
Nodes (3): adapter_error(), AdapterUnavailable, PollListener

### Community 42 - ".run"
Cohesion: 0.23
Nodes (3): KeyValueStore, Migration, Plan

### Community 43 - "settings.py"
Cohesion: 0.20
Nodes (5): atomic_write_text(), _runtime_dir(), Settings, xdg_dir(), write_status_json()

### Community 45 - "DeviceStore.swift"
Cohesion: 0.12
Nodes (11): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceNameError, blank, .errorDescription (+3 more)

### Community 46 - "SensorReading"
Cohesion: 0.14
Nodes (4): run(), BluetoothManagerDelegate, make_reading(), SensorReading

### Community 48 - "bluetooth.py"
Cohesion: 0.13
Nodes (5): load_refresh_interval(), is_stock_name(), _is_plausible(), _parse_atc1441(), _parse_pvvx()

### Community 52 - "pick_latest"
Cohesion: 0.27
Nodes (6): worker(), fetch_and_check(), pick_latest(), UpdateResult, PickLatestTests, release()

### Community 53 - "thin"
Cohesion: 0.12
Nodes (5): choose_time_step(), nice_axis(), thin(), NiceAxisTests, ThinTests

### Community 56 - "BluetoothManager"
Cohesion: 0.14
Nodes (7): BluetoothManager, BroadcastState, Discovery, Runtime, ScanReason, discovery, rediscover

### Community 61 - "options.py"
Cohesion: 0.29
Nodes (3): describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 64 - "autostart.py"
Cohesion: 0.36
Nodes (3): _exec_quote(), launch_command(), set_enabled()

### Community 65 - "Foundation"
Cohesion: 0.18
Nodes (3): CoreGraphics, Foundation, renderIcon()

### Community 66 - ".reload_settings"
Cohesion: 0.22
Nodes (3): set_enabled(), set_humidity_enabled(), set_auto_check()

### Community 67 - "devices.py"
Cohesion: 0.24
Nodes (4): clean_name(), _exclusive_copy(), MigrationPlan, rename_device()

### Community 69 - "BluetoothManagerDelegate"
Cohesion: 0.24
Nodes (3): CoreBluetooth, BluetoothManagerDelegate, HistoryRun

### Community 70 - "notifications.py"
Cohesion: 0.15
Nodes (11): check_humidity(), check_reading(), humidity_enabled(), humidity_monitor_for(), humidity_thresholds(), is_enabled(), _low_battery_times(), reset_humidity_monitor() (+3 more)

### Community 72 - "parse_environmental_service_data"
Cohesion: 0.21
Nodes (6): battery_from_voltage(), parse_environmental_service_data(), atc1441_packet(), BatteryTests, EnvironmentalServiceDataTests, pvvx_packet()

### Community 76 - "check_async"
Cohesion: 0.22
Nodes (3): _idle(), dispatch_to_main(), check_async()

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 80 - "MemoryStore"
Cohesion: 0.42
Nodes (3): AppPaths, MemoryStore, mijiaLog()

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

## Knowledge Gaps
- **76 isolated node(s):** `normal`, `high`, `low`, `CoreBluetooth`, `locating` (+71 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 525 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **40 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `LoginItemManager`, `SettingsSection`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `DeviceSearchWindowController`, `DeviceState`, `DeviceCoordinator`, `NSView`, `DisplayStyle`, `ChartView`, `DeviceHistory`?**
  _High betweenness centrality (0.062) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _76 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `DashboardWindowController`, `LocationGatekeeper`, `DeviceSearchWindowController`, `NotificationManager`, `DeviceState`, `DeviceCoordinator`, `.centralManager`, `NSView`, `.payload`, `DeviceRecord`?**
  _High betweenness centrality (0.057) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `DeviceState` be split into smaller, more focused modules?**
  _Cohesion score 0.07536231884057971 - nodes in this community are weakly interconnected._