# Graph Report - mijia-temp-bar  (2026-12-24)

## Corpus Check
- 97 files · ~62,097 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 5 file(s) not represented in the graph (top: (none) 5)

## Summary
- 2279 nodes · 5345 edges · 111 communities (60 shown, 51 thin omitted)
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 405 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2cfba506`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- ReprobeGate
- DeviceState
- HistoryManager
- DashboardWindowController
- StatusBarController
- test_update_check.py
- LocationGatekeeper
- UpdateChecker
- DeviceSearchWindowController
- NotificationManager
- MijiaTempBar for Linux
- DeviceState
- DeviceCoordinator
- mijia_log
- AppKit
- ChartView
- ReprobeTriggers
- ChartDataType
- update_check.py
- HistoryPoint
- StatusBarController
- HistoryManager
- RetentionRaceTests
- DeviceView
- icons.py
- DeviceRecord
- String
- Device
- .__init__
- test_options_and_device.py
- PollEngine
- String
- make_candidate
- LoginItemManager
- test
- SettingsSection
- notifications.py
- Switch
- UI/main.swift
- .peripheral
- Candidate
- CBPeripheral
- Recorder
- Settings
- _HeaderTitles
- DiscoverySession
- AdvertisementParser
- ChartView
- status_bar.py
- .add
- String
- ._build_settings_page
- .run
- chart.py
- Backoff
- DashboardWindow
- BluetoothManager
- .reload_settings
- dashboard.py
- parse_environmental_service_data
- test_migration.py
- DeviceStore
- DiscoveryDialog
- DevicesSection
- autostart.py
- SingleInstance
- DeviceStore.swift
- DeviceMenu
- .startHistory
- ask_rename
- copy_without_overwrite
- parsers.py
- MetricTrack
- NSAlert
- DeviceStoreMigrationTests
- .saveHome
- BackfillProgress
- updates
- parse_bthome
- PlanTests
- file_id
- .payload
- Gatekeeper/main.swift
- .segments
- Foundation
- MijiaTempBar
- ReprobeGate
- mijiaLog
- SensorReading
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
- .fade
- NetworkSignature
- MemoryStore
- MijiaTempBarApp
- RuntimeDirTests
- parse_devices
- NSColor
- CLLocationManager
- Process
- DeviceHistory
- ._ask_main
- CLAUDE.md

## God Nodes (most connected - your core abstractions)
1. `DashboardWindowController` - 97 edges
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

## Communities (111 total, 51 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "DeviceState"
Cohesion: 0.10
Nodes (17): DeviceState, display_device_id(), _is_nearby(), should_hide_icon(), summary_text(), tray_values(), with_reading(), with_status() (+9 more)

### Community 2 - "HistoryManager"
Cohesion: 0.11
Nodes (13): BackfillProgress, HistoryManager, .historyDir, .lastPoint, .legacyURL, .maxHumidity, .maxTemperature, .maxVoltage (+5 more)

### Community 3 - "DashboardWindowController"
Cohesion: 0.06
Nodes (5): DashboardWindowController, .selectedHistory, WindowTab, dashboard, settings

### Community 4 - "StatusBarController"
Cohesion: 0.07
Nodes (3): StatusBarController, .globalStatus, .primaryID

### Community 5 - "test_update_check.py"
Cohesion: 0.17
Nodes (9): is_newer(), is_trusted_release_url(), parse_version(), pick_latest(), PickLatestTests, release(), UrlTests, VersionTests (+1 more)

### Community 6 - "LocationGatekeeper"
Cohesion: 0.10
Nodes (14): cancelled, LocationGatekeeper, .currentSSID, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .homeGatewayTarget (+6 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.07
Nodes (19): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, ago() (+11 more)

### Community 8 - "DeviceSearchWindowController"
Cohesion: 0.08
Nodes (3): DeviceDiscovery, DiscoveredDevice, DeviceSearchWindowController

### Community 9 - "NotificationManager"
Cohesion: 0.06
Nodes (13): HumidityMonitor, Level, high, low, normal, LowBatteryPolicy, AppDelegate, NotificationManager (+5 more)

### Community 10 - "MijiaTempBar for Linux"
Cohesion: 0.05
Nodes (37): 1. 安裝系統套件, 2. 執行安裝腳本（安裝到 `~/.local`，不需要 root）, MijiaTempBar for Linux, 功能 (Features), 安裝 (Installation), 專案結構 (與 macOS 版對照), 常見問題 (Troubleshooting), 操作方式 (+29 more)

### Community 11 - "DeviceState"
Cohesion: 0.11
Nodes (12): DeviceState, DisplayRules, Measurement, SensorReading, .displayedID, DisplayStyle, compact, horizontal (+4 more)

### Community 12 - "DeviceCoordinator"
Cohesion: 0.17
Nodes (3): ClosureMenuItem, DeviceCoordinator, DeviceMenuBuilder

### Community 13 - "mijia_log"
Cohesion: 0.10
Nodes (8): adapter_error(), BluetoothManager, retry(), _BroadcastState, load_refresh_interval(), make_reading(), mijia_log(), AdapterUnavailable

### Community 14 - "AppKit"
Cohesion: 0.11
Nodes (9): AppKit, CoreWLAN, Network, DashboardPanelViewController, FlippedView, .isFlipped, CardView, MetricTrackView (+1 more)

### Community 17 - "ChartDataType"
Cohesion: 0.29
Nodes (5): ChartDataType, humidity, overview, temperature, voltage

### Community 18 - "update_check.py"
Cohesion: 0.14
Nodes (7): _idle(), auto_check_enabled(), check_async(), worker(), due_for_auto_check(), fetch_and_check(), UpdateResult

### Community 19 - "HistoryPoint"
Cohesion: 0.12
Nodes (15): on_record(), compact(), flush(), fill(), HourlyRecord, parse_count(), parse_device_time(), parse_record() (+7 more)

### Community 21 - "HistoryManager"
Cohesion: 0.09
Nodes (3): HistoryManager, HistoryManagerTests, PerDeviceHistoryTests

### Community 23 - "DeviceView"
Cohesion: 0.17
Nodes (4): DeviceView, .batteryPercent, .humidity, .temperature

### Community 24 - "icons.py"
Cohesion: 0.11
Nodes (17): draw_label(), digit_center(), format_hum(), format_temp(), layout_size(), make_layout(), _measure_context(), _panel_surface() (+9 more)

### Community 25 - "DeviceRecord"
Cohesion: 0.20
Nodes (6): DeviceList, DeviceRecord, .dictionary, DeviceStore, .orderedIDs, .primary

### Community 26 - "String"
Cohesion: 0.17
Nodes (4): BluetoothManagerDelegate, Outcome, failure, success

### Community 27 - "Device"
Cohesion: 0.16
Nodes (12): add_devices(), clean_name(), default_name(), Device, export_file_name(), MigrationPlan, normalize_id(), _parse_one() (+4 more)

### Community 29 - "test_options_and_device.py"
Cohesion: 0.10
Nodes (17): choose_time_step(), filter_recent(), _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments() (+9 more)

### Community 30 - "PollEngine"
Cohesion: 0.05
Nodes (12): due_after_interval_change(), is_stale(), pick_next_due(), PollEngine, PollListener, _Runtime, PickNextDueTests, PolicyTests (+4 more)

### Community 31 - "String"
Cohesion: 0.08
Nodes (7): AppPaths, CLLocationManager, CWWiFiClient, FakeCoordinator, .displayedID, mijiaLog(), UserDefaults

### Community 32 - "make_candidate"
Cohesion: 0.24
Nodes (4): broadcast_measurement(), is_stock_name(), make_candidate(), ClassifyTests

### Community 33 - "LoginItemManager"
Cohesion: 0.13
Nodes (12): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+4 more)

### Community 34 - "test"
Cohesion: 0.09
Nodes (24): run, jobs, macos, test, runs-on, steps, timeout-minutes, name (+16 more)

### Community 36 - "notifications.py"
Cohesion: 0.07
Nodes (20): retry_delay(), check_humidity(), check_reading(), humidity_enabled(), humidity_monitor_for(), humidity_thresholds(), HumidityMonitor, is_enabled() (+12 more)

### Community 37 - "Switch"
Cohesion: 0.20
Nodes (3): set_enabled(), set_humidity_enabled(), set_auto_check()

### Community 38 - "UI/main.swift"
Cohesion: 0.09
Nodes (13): brightness(), check(), descendants(), enter(), HiddenPanel, .isVisible, luminance(), moves() (+5 more)

### Community 40 - "Candidate"
Cohesion: 0.25
Nodes (7): Candidate, candidate_label(), merge_candidate(), new_candidates(), Measurement, LabelTests, MergeTests

### Community 41 - "CBPeripheral"
Cohesion: 0.13
Nodes (8): CoreBluetooth, AppPaths, CBCentralManager, CBCentralManagerDelegate, CBPeripheral, CBPeripheralDelegate, mijiaLog(), UserDefaults

### Community 42 - "Recorder"
Cohesion: 0.15
Nodes (3): check(), Recorder, Rig

### Community 47 - "ChartView"
Cohesion: 0.12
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

### Community 53 - "chart.py"
Cohesion: 0.09
Nodes (8): ChartDataType, nice_axis(), thin(), describe_interval(), parse_interval_minutes(), NiceAxisTests, ThinTests, IntervalInputTests

### Community 56 - "BluetoothManager"
Cohesion: 0.11
Nodes (14): Attempt, .isPoweredOn, BroadcastState, Discovery, Phase, connected, connecting, history (+6 more)

### Community 58 - "dashboard.py"
Cohesion: 0.07
Nodes (11): main(), mask_addresses(), _mask_record(), _PrivateFileHandler, setup_logging(), atomic_write_text(), _runtime_dir(), xdg_dir() (+3 more)

### Community 59 - "parse_environmental_service_data"
Cohesion: 0.22
Nodes (5): parse_environmental_service_data(), atc1441_packet(), EnvironmentalServiceDataTests, ImplausibleVoltageTests, pvvx_packet()

### Community 61 - "DeviceStore"
Cohesion: 0.18
Nodes (3): DeviceStore, resolve_primary(), serialize_devices()

### Community 64 - "autostart.py"
Cohesion: 0.39
Nodes (3): _exec_quote(), launch_command(), set_enabled()

### Community 66 - "DeviceStore.swift"
Cohesion: 0.12
Nodes (11): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceNameError, blank, .errorDescription (+3 more)

### Community 67 - "DeviceMenu"
Cohesion: 0.29
Nodes (3): detail_lines(), DeviceMenu, _item()

### Community 70 - "ask_rename"
Cohesion: 0.40
Nodes (3): ask_rename(), confirm_remove(), show_error()

### Community 71 - "copy_without_overwrite"
Cohesion: 0.18
Nodes (4): copy_without_overwrite(), _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 72 - "parsers.py"
Cohesion: 0.15
Nodes (8): battery_from_voltage(), _is_plausible(), _parse_atc1441(), _parse_pvvx(), parse_stock_gatt(), _voltage_or_estimate(), BatteryTests, StockGattTests

### Community 77 - "BackfillProgress"
Cohesion: 0.14
Nodes (3): BackfillProgress, BackfillProgressTests, Store

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 80 - "PlanTests"
Cohesion: 0.18
Nodes (5): chunk_end(), gap_start(), should_sample(), start_index(), PlanTests

### Community 83 - "Gatekeeper/main.swift"
Cohesion: 0.28
Nodes (7): check(), count(), readCount(), settle(), stateAfterCheck(), suspended(), wait()

### Community 85 - "Foundation"
Cohesion: 0.20
Nodes (3): CoreGraphics, Foundation, renderIcon()

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 88 - "mijiaLog"
Cohesion: 0.21
Nodes (4): AppPaths, mijiaLog(), rotateLogIfNeeded(), .devices

### Community 97 - "MemoryStore"
Cohesion: 0.42
Nodes (3): AppPaths, MemoryStore, mijiaLog()

### Community 106 - "Process"
Cohesion: 0.29
Nodes (3): Process, TerminationReason, exit

## Knowledge Gaps
- **84 isolated node(s):** `normal`, `high`, `low`, `locating`, `connecting` (+79 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 611 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **51 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `LoginItemManager`, `SettingsSection`, `StatusBarController`, `UpdateChecker`, `DeviceSearchWindowController`, `String`, `NSAlert`, `DeviceState`, `DeviceCoordinator`, `AppKit`, `DeviceView`, `.fade`?**
  _High betweenness centrality (0.059) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _84 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `HistoryManager`, `DashboardWindowController`, `DeviceSearchWindowController`, `NotificationManager`, `Recorder`, `DeviceState`, `DeviceCoordinator`, `.saveHome`, `AppKit`, `NSAlert`, `mijiaLog`, `DeviceRecord`?**
  _High betweenness centrality (0.054) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `DeviceState` be split into smaller, more focused modules?**
  _Cohesion score 0.103424178895877 - nodes in this community are weakly interconnected._