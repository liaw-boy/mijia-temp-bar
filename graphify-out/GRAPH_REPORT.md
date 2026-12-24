# Graph Report - mijia-temp-bar  (2026-12-23)

## Corpus Check
- 88 files · ~54,855 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 1966 nodes · 4629 edges · 96 communities (51 shown, 45 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 336 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `cf33581b`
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
- NSView
- ChartView
- ReprobeTriggers
- AppKit
- update_check.py
- device_history.py
- StatusBarController
- HistoryManager
- test_retention_race.py
- ChartView
- icons.py
- DeviceRecord
- String
- Device
- due_for_auto_check
- test_options_and_device.py
- PollEngine
- .scheduleTick
- discovery.py
- LoginItemManager
- test
- SettingsSection
- notifications.py
- Switch
- Phase
- Candidate
- pick_next_due
- PollListener
- settings.py
- _HeaderTitles
- DiscoverySession
- .__init__
- Recorder
- bluetooth.py
- .add
- ._build_settings_page
- thin
- .didUpdateDeviceStatus
- DashboardWindow
- BluetoothManager
- .reload_settings
- logger.py
- test_migration.py
- options.py
- DiscoveryDialog
- DevicesSection
- autostart.py
- SingleInstance
- DeviceMenu
- BluetoothManagerDelegate
- device_dialogs.py
- devices.py
- parse_environmental_service_data
- MetricTrack
- DeviceStoreMigrationTests
- .centralManager
- updates
- parse_bthome
- file_id
- dashboard.py
- MijiaTempBar
- mijiaLog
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
- `StatusBarController` --uses--> `ReprobeTriggers`  [INFERRED]
  linux/mijia_temp_bar/status_bar.py → linux/mijia_temp_bar/presence.py
- `detail_lines()` --uses--> `DeviceState`  [INFERRED]
  linux/mijia_temp_bar/device_menu.py → linux/mijia_temp_bar/device_state.py
- `StatusBarController` --uses--> `DeviceState`  [INFERRED]
  linux/mijia_temp_bar/status_bar.py → linux/mijia_temp_bar/device_state.py

## Import Cycles
- None detected.

## Communities (96 total, 45 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "DeviceState"
Cohesion: 0.08
Nodes (19): BluetoothManagerDelegate, DeviceState, display_device_id(), _is_nearby(), should_hide_icon(), summary_text(), tray_values(), with_reading() (+11 more)

### Community 2 - "HistoryManager"
Cohesion: 0.05
Nodes (20): CoreGraphics, Foundation, renderIcon(), DeviceHistory, HourlyRecord, HistoryManager, .historyDir, .lastPoint (+12 more)

### Community 3 - "DashboardWindowController"
Cohesion: 0.06
Nodes (5): DashboardWindowController, .selectedHistory, WindowTab, dashboard, settings

### Community 4 - "StatusBarController"
Cohesion: 0.07
Nodes (4): StatusBarController, .displayedID, .globalStatus, .primaryID

### Community 5 - "test_update_check.py"
Cohesion: 0.20
Nodes (8): is_newer(), is_trusted_release_url(), parse_version(), pick_latest(), PickLatestTests, release(), UrlTests, VersionTests

### Community 6 - "LocationGatekeeper"
Cohesion: 0.10
Nodes (10): CoreLocation, LocationGatekeeper, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .isEnabled, .isWiFiOnlyEnabled (+2 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.07
Nodes (17): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, ago() (+9 more)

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
Cohesion: 0.15
Nodes (5): DeviceState, DisplayRules, Measurement, SensorReading, StatusItemRenderer

### Community 12 - "DeviceCoordinator"
Cohesion: 0.11
Nodes (4): ClosureMenuItem, DeviceCoordinator, DeviceDialogs, DeviceMenuBuilder

### Community 13 - "mijia_log"
Cohesion: 0.08
Nodes (6): BluetoothManager, run(), retry(), _BroadcastState, make_reading(), mijia_log()

### Community 14 - "NSView"
Cohesion: 0.11
Nodes (4): DashboardPanelViewController, FlippedView, .isFlipped, MetricTrackView

### Community 15 - "ChartView"
Cohesion: 0.14
Nodes (6): ChartView, draw_label(), Rect, layout_size(), make_layout(), show_layout()

### Community 16 - "ReprobeTriggers"
Cohesion: 0.11
Nodes (6): Network, NetworkSignature, .isKnown, ReprobeGate, .pendingDueAt, ReprobeTriggers

### Community 17 - "AppKit"
Cohesion: 0.12
Nodes (8): AppKit, CoreWLAN, DisplayStyle, compact, horizontal, stacked, statsBadge, tempOnly

### Community 18 - "update_check.py"
Cohesion: 0.17
Nodes (5): _idle(), check_async(), worker(), fetch_and_check(), UpdateResult

### Community 19 - "device_history.py"
Cohesion: 0.10
Nodes (12): on_record(), chunk_end(), gap_start(), HourlyRecord, parse_count(), parse_device_time(), parse_record(), real_end() (+4 more)

### Community 20 - "StatusBarController"
Cohesion: 0.08
Nodes (3): MijiaTempBarApp, DisplayStyle, StatusBarController

### Community 21 - "HistoryManager"
Cohesion: 0.06
Nodes (12): filter_recent(), compact(), flush(), fill(), HistoryManager, HistoryPoint, CompactTests, pt() (+4 more)

### Community 23 - "ChartView"
Cohesion: 0.06
Nodes (15): ChartSampling, ChartDataType, humidity, overview, temperature, voltage, ChartView, .dataType (+7 more)

### Community 24 - "icons.py"
Cohesion: 0.12
Nodes (14): digit_center(), format_hum(), format_temp(), _measure_context(), _panel_surface(), render_app_icon(), render_stacked(), render_stats_badge() (+6 more)

### Community 25 - "DeviceRecord"
Cohesion: 0.06
Nodes (21): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceList, DeviceNameError, blank (+13 more)

### Community 27 - "Device"
Cohesion: 0.16
Nodes (13): add_devices(), clean_name(), default_name(), Device, normalize_id(), parse_devices(), _parse_one(), remove_device() (+5 more)

### Community 28 - "due_for_auto_check"
Cohesion: 0.22
Nodes (4): dispatch_to_main(), auto_check_enabled(), due_for_auto_check(), WorkerTests

### Community 29 - "test_options_and_device.py"
Cohesion: 0.14
Nodes (14): _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments(), _text(), create_device_view() (+6 more)

### Community 30 - "PollEngine"
Cohesion: 0.11
Nodes (4): PollEngine, PollEngineTests, read(), quick_retry()

### Community 32 - "discovery.py"
Cohesion: 0.22
Nodes (4): broadcast_measurement(), is_stock_name(), make_candidate(), ClassifyTests

### Community 33 - "LoginItemManager"
Cohesion: 0.13
Nodes (12): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+4 more)

### Community 34 - "test"
Cohesion: 0.09
Nodes (24): run, jobs, macos, test, runs-on, steps, timeout-minutes, name (+16 more)

### Community 36 - "notifications.py"
Cohesion: 0.07
Nodes (21): retry_delay(), check_humidity(), check_reading(), humidity_enabled(), humidity_monitor_for(), humidity_thresholds(), HumidityMonitor, is_enabled() (+13 more)

### Community 38 - "Phase"
Cohesion: 0.40
Nodes (5): Phase, connected, connecting, history, locating

### Community 40 - "Candidate"
Cohesion: 0.35
Nodes (6): Candidate, candidate_label(), merge_candidate(), Measurement, LabelTests, MergeTests

### Community 43 - "settings.py"
Cohesion: 0.20
Nodes (5): atomic_write_text(), _runtime_dir(), Settings, xdg_dir(), write_status_json()

### Community 48 - "bluetooth.py"
Cohesion: 0.09
Nodes (9): adapter_error(), _is_plausible(), _parse_atc1441(), _parse_pvvx(), AdapterUnavailable, due_after_interval_change(), is_stale(), _Runtime (+1 more)

### Community 51 - "._build_settings_page"
Cohesion: 0.16
Nodes (3): _install_css(), _label(), _pixbuf_from_surface()

### Community 53 - "thin"
Cohesion: 0.14
Nodes (5): choose_time_step(), nice_axis(), thin(), NiceAxisTests, ThinTests

### Community 56 - "BluetoothManager"
Cohesion: 0.13
Nodes (10): BluetoothManager, BroadcastState, Outcome, cancelled, failure, success, Runtime, ScanReason (+2 more)

### Community 60 - "test_migration.py"
Cohesion: 0.26
Nodes (3): MigrationPlan, plan_migration(), PlanMigrationTests

### Community 61 - "options.py"
Cohesion: 0.22
Nodes (3): describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 64 - "autostart.py"
Cohesion: 0.36
Nodes (4): _exec_quote(), is_enabled(), launch_command(), set_enabled()

### Community 67 - "DeviceMenu"
Cohesion: 0.29
Nodes (3): detail_lines(), DeviceMenu, _item()

### Community 69 - "BluetoothManagerDelegate"
Cohesion: 0.24
Nodes (3): CoreBluetooth, BluetoothManagerDelegate, HistoryRun

### Community 70 - "device_dialogs.py"
Cohesion: 0.29
Nodes (3): ask_rename(), confirm_remove(), show_error()

### Community 71 - "devices.py"
Cohesion: 0.16
Nodes (4): copy_without_overwrite(), _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 72 - "parse_environmental_service_data"
Cohesion: 0.16
Nodes (8): battery_from_voltage(), parse_environmental_service_data(), parse_stock_gatt(), atc1441_packet(), BatteryTests, EnvironmentalServiceDataTests, pvvx_packet(), StockGattTests

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 88 - "mijiaLog"
Cohesion: 0.16
Nodes (4): AppPaths, mijiaLog(), rotateLogIfNeeded(), AppDelegate

## Knowledge Gaps
- **76 isolated node(s):** `compact`, `horizontal`, `stacked`, `statsBadge`, `tempOnly` (+71 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 537 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **45 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `StatusBarController` connect `StatusBarController` to `DashboardWindowController`, `LocationGatekeeper`, `DeviceSearchWindowController`, `DeviceState`, `DeviceCoordinator`, `.centralManager`, `NSView`, `AppKit`, `mijiaLog`, `DeviceRecord`?**
  _High betweenness centrality (0.052) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `compact`, `horizontal`, `stacked` to the rest of the system?**
  _76 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `ReprobeGate`, `DeviceState`, `DeviceMenu`, `device_dialogs.py`, `Candidate`, `mijia_log`, `.add`, `device_history.py`, `HistoryManager`, `DashboardWindow`, `icons.py`, `logger.py`, `Device`, `due_for_auto_check`?**
  _High betweenness centrality (0.046) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `DeviceState` be split into smaller, more focused modules?**
  _Cohesion score 0.08221153846153846 - nodes in this community are weakly interconnected._