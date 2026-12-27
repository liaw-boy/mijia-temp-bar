# Graph Report - mijia-temp-bar  (2026-12-27)

## Corpus Check
- 98 files · ~64,229 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 5, .TAG 1)

## Summary
- 2338 nodes · 5467 edges · 114 communities (65 shown, 49 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 409 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `a4753add`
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
- history.py
- ChartView
- DiscordWebhook
- AdvertisementParser
- PollEngine
- device_history.py
- StatusBarController
- HistoryManager
- test_retention_race.py
- .next
- icons.py
- DeviceRecord
- String
- Device
- .apply
- test_options_and_device.py
- PollEngineTests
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
- .__init__
- DiscoverySession
- .reload_settings
- ChartView
- status_bar.py
- .startHistory
- String
- ._build_settings_page
- .run
- math
- .didUpdateDeviceStatus
- DashboardWindow
- BluetoothManager
- .for_device
- logger.py
- parse_environmental_service_data
- test_migration.py
- options.py
- DiscoveryDialog
- DevicesSection
- HistoryPoint
- AppKit
- DeviceStore.swift
- DeviceMenu
- Foundation
- .payload
- device_dialogs.py
- parse_environmental_service_data
- MetricTrack
- DeviceStore
- DeviceStoreMigrationTests
- .add
- .centralManager
- updates
- parse_bthome
- PlanTests
- notifications.py
- LoginItemManager
- Gatekeeper/main.swift
- ReprobeGate
- autostart.py
- MijiaTempBar
- NetworkSignature
- mijiaLog
- BluetoothManager
- install.sh
- bundle.sh
- uninstall.sh
- test_mac.sh
- parse_interval_minutes
- Switch
- pick_next_due
- NSRect
- CLLocationManager
- Process
- filter_recent
- NSColor
- HiddenPanel
- Recorder
- brightness
- DeviceHistory
- UInt8
- CLAUDE.md
- .__init__
- TrayIconWriter

## God Nodes (most connected - your core abstractions)
1. `DashboardWindowController` - 103 edges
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

## Communities (114 total, 49 thin omitted)

### Community 0 - "ReprobeGate"
Cohesion: 0.06
Nodes (17): after_network_change(), after_pending_due(), after_wake(), _default_route(), is_different_place(), NetworkSignature, _next_baseline(), parse_arp_mac() (+9 more)

### Community 1 - "DeviceState"
Cohesion: 0.08
Nodes (19): BluetoothManagerDelegate, DeviceState, display_device_id(), _is_nearby(), should_hide_icon(), summary_text(), tray_values(), with_reading() (+11 more)

### Community 2 - "HistoryManager"
Cohesion: 0.10
Nodes (13): BackfillProgress, HistoryManager, .historyDir, .lastPoint, .legacyURL, .maxHumidity, .maxTemperature, .maxVoltage (+5 more)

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
Cohesion: 0.05
Nodes (16): cancelled, LocationGatekeeper, .currentSSID, .geofenceRadius, .hasHomeLocation, .homeCoordinate, .homeGatewayMAC, .homeGatewayTarget (+8 more)

### Community 7 - "UpdateChecker"
Cohesion: 0.07
Nodes (20): UpdateChecker, .autoCheckEnabled, .currentVersion, UpdateStatus, available, failed, upToDate, ago() (+12 more)

### Community 8 - "DeviceSearchWindowController"
Cohesion: 0.09
Nodes (3): DeviceDiscovery, DiscoveredDevice, DeviceSearchWindowController

### Community 9 - "NotificationManager"
Cohesion: 0.17
Nodes (6): NotificationManager, .awayDevices, .humidityHigh, .humidityLow, .isEnabled, .isHumidityAlertEnabled

### Community 10 - "MijiaTempBar for Linux"
Cohesion: 0.05
Nodes (37): 1. 安裝系統套件, 2. 執行安裝腳本（安裝到 `~/.local`，不需要 root）, MijiaTempBar for Linux, 功能 (Features), 安裝 (Installation), 專案結構 (與 macOS 版對照), 常見問題 (Troubleshooting), 操作方式 (+29 more)

### Community 11 - ".applySelectedState"
Cohesion: 0.19
Nodes (5): DeviceState, DisplayRules, Measurement, SensorReading, .displayedID

### Community 12 - "DeviceCoordinator"
Cohesion: 0.09
Nodes (5): ClosureMenuItem, DeviceCoordinator, DeviceDialogs, DeviceMenuBuilder, NSAlert

### Community 14 - "history.py"
Cohesion: 0.12
Nodes (4): atomic_write_text(), _runtime_dir(), xdg_dir(), write_status_json()

### Community 15 - "ChartView"
Cohesion: 0.14
Nodes (3): ChartDataType, ChartView, Rect

### Community 16 - "DiscordWebhook"
Cohesion: 0.08
Nodes (4): DiscordWebhook, .url, NoRedirect, AppDelegate

### Community 18 - "PollEngine"
Cohesion: 0.16
Nodes (3): PollEngine, PollListener, quick_retry()

### Community 19 - "device_history.py"
Cohesion: 0.12
Nodes (11): on_record(), chunk_end(), HourlyRecord, parse_count(), parse_device_time(), parse_record(), real_end(), record_index() (+3 more)

### Community 23 - ".next"
Cohesion: 0.20
Nodes (8): HumidityMonitor, Level, high, low, normal, LowBatteryPolicy, ReadingPushPolicy, .discordPushMinutes

### Community 24 - "icons.py"
Cohesion: 0.14
Nodes (16): draw_label(), digit_center(), format_hum(), format_temp(), layout_size(), make_layout(), _measure_context(), _panel_surface() (+8 more)

### Community 25 - "DeviceRecord"
Cohesion: 0.20
Nodes (6): DeviceList, DeviceRecord, .dictionary, DeviceStore, .orderedIDs, .primary

### Community 26 - "String"
Cohesion: 0.17
Nodes (4): BluetoothManagerDelegate, Outcome, failure, success

### Community 27 - "Device"
Cohesion: 0.12
Nodes (14): add_devices(), clean_name(), default_name(), Device, normalize_id(), parse_devices(), _parse_one(), remove_device() (+6 more)

### Community 28 - ".apply"
Cohesion: 0.18
Nodes (7): DisplayStyle, compact, horizontal, stacked, statsBadge, tempOnly, StatusItemRenderer

### Community 29 - "test_options_and_device.py"
Cohesion: 0.14
Nodes (14): _build_widget(), _digit(), __init__(), _on_draw(), _rounded(), _segments(), _text(), create_device_view() (+6 more)

### Community 30 - "PollEngineTests"
Cohesion: 0.12
Nodes (4): due_after_interval_change(), _Runtime, PollEngineTests, read()

### Community 31 - ".scheduleTick"
Cohesion: 0.06
Nodes (9): AppPaths, CLLocationManager, CWWiFiClient, FakeCoordinator, .displayedID, FakeDiscord, mijiaLog(), NSAppleScript (+1 more)

### Community 32 - "bluetooth.py"
Cohesion: 0.20
Nodes (5): make_reading(), broadcast_measurement(), make_candidate(), valid_rssi(), ClassifyTests

### Community 34 - "test"
Cohesion: 0.09
Nodes (24): run, jobs, macos, test, runs-on, steps, timeout-minutes, name (+16 more)

### Community 36 - "test_policies.py"
Cohesion: 0.09
Nodes (11): retry_delay(), humidity_monitor_for(), HumidityMonitor, is_low(), next_low_battery_state(), should_alert(), HumidityMonitorTests, LowBatteryTests (+3 more)

### Community 38 - "Phase"
Cohesion: 0.11
Nodes (15): check(), choosePush(), descendants(), enter(), moves(), paste(), picture(), presence() (+7 more)

### Community 40 - "Candidate"
Cohesion: 0.22
Nodes (8): Candidate, candidate_label(), is_stock_name(), merge_candidate(), new_candidates(), Measurement, LabelTests, MergeTests

### Community 41 - "pick_next_due"
Cohesion: 0.13
Nodes (8): CoreBluetooth, AppPaths, CBCentralManager, CBCentralManagerDelegate, CBPeripheral, CBPeripheralDelegate, mijiaLog(), UserDefaults

### Community 42 - "PollListener"
Cohesion: 0.15
Nodes (3): check(), Recorder, Rig

### Community 44 - ".__init__"
Cohesion: 0.22
Nodes (3): _HeaderTitles, _install_css(), _pixbuf_from_surface()

### Community 46 - ".reload_settings"
Cohesion: 0.18
Nodes (3): retention_days(), reset_humidity_monitor(), set_humidity_enabled()

### Community 47 - "ChartView"
Cohesion: 0.05
Nodes (16): ChartSampling, ChartDataType, humidity, overview, temperature, voltage, ChartView, .dataType (+8 more)

### Community 50 - "String"
Cohesion: 0.17
Nodes (4): CoreLocation, CWWiFiClient, mijiaLog(), UserDefaults

### Community 52 - ".run"
Cohesion: 0.25
Nodes (3): KeyValueStore, Migration, Plan

### Community 53 - "math"
Cohesion: 0.13
Nodes (5): choose_time_step(), nice_axis(), thin(), NiceAxisTests, ThinTests

### Community 56 - "BluetoothManager"
Cohesion: 0.11
Nodes (14): Attempt, .isPoweredOn, BroadcastState, Discovery, Phase, connected, connecting, history (+6 more)

### Community 58 - "logger.py"
Cohesion: 0.10
Nodes (8): main(), MijiaTempBarApp, mask_addresses(), _mask_record(), _PrivateFileHandler, setup_logging(), LogFileTests, MaskTests

### Community 59 - "parse_environmental_service_data"
Cohesion: 0.21
Nodes (5): parse_environmental_service_data(), atc1441_packet(), EnvironmentalServiceDataTests, ImplausibleVoltageTests, pvvx_packet()

### Community 60 - "test_migration.py"
Cohesion: 0.31
Nodes (3): MigrationPlan, plan_migration(), PlanMigrationTests

### Community 61 - "options.py"
Cohesion: 0.18
Nodes (4): copy_without_overwrite(), _exclusive_copy(), history_path_for(), CopyWithoutOverwriteTests

### Community 64 - "HistoryPoint"
Cohesion: 0.25
Nodes (7): compact(), flush(), fill(), HistoryPoint, CompactTests, pt(), FillTests

### Community 65 - "AppKit"
Cohesion: 0.10
Nodes (9): AppKit, CoreGraphics, CoreWLAN, renderIcon(), Network, FlippedView, .isFlipped, LocationGatekeeperDelegate (+1 more)

### Community 66 - "DeviceStore.swift"
Cohesion: 0.12
Nodes (11): DeviceKeys, DeviceKind, broadcast, stock, .title, DeviceNameError, blank, .errorDescription (+3 more)

### Community 67 - "DeviceMenu"
Cohesion: 0.29
Nodes (3): detail_lines(), DeviceMenu, _item()

### Community 68 - "Foundation"
Cohesion: 0.24
Nodes (4): Foundation, AppPaths, MemoryStore, mijiaLog()

### Community 70 - "device_dialogs.py"
Cohesion: 0.29
Nodes (3): ask_rename(), confirm_remove(), show_error()

### Community 72 - "parse_environmental_service_data"
Cohesion: 0.16
Nodes (8): battery_from_voltage(), _is_plausible(), _parse_atc1441(), _parse_pvvx(), parse_stock_gatt(), _voltage_or_estimate(), BatteryTests, StockGattTests

### Community 77 - ".centralManager"
Cohesion: 0.14
Nodes (3): BackfillProgress, BackfillProgressTests, Store

### Community 78 - "updates"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 80 - "PlanTests"
Cohesion: 0.25
Nodes (3): gap_start(), should_sample(), PlanTests

### Community 81 - "notifications.py"
Cohesion: 0.14
Nodes (10): file_id(), check_humidity(), check_reading(), humidity_enabled(), humidity_thresholds(), is_enabled(), _low_battery_times(), set_humidity_thresholds() (+2 more)

### Community 82 - "LoginItemManager"
Cohesion: 0.09
Nodes (13): ServiceManagement, LoginItemManager, .agentLabel, .agentURL, .bundleLocationProblem, State, .caption, disabled (+5 more)

### Community 83 - "Gatekeeper/main.swift"
Cohesion: 0.28
Nodes (7): check(), count(), readCount(), settle(), stateAfterCheck(), suspended(), wait()

### Community 85 - "autostart.py"
Cohesion: 0.33
Nodes (4): _exec_quote(), is_enabled(), launch_command(), set_enabled()

### Community 86 - "MijiaTempBar"
Cohesion: 0.40
Nodes (4): Build & Verify, Conventions, Layout, MijiaTempBar

### Community 88 - "mijiaLog"
Cohesion: 0.21
Nodes (4): AppPaths, mijiaLog(), rotateLogIfNeeded(), .devices

### Community 89 - "BluetoothManager"
Cohesion: 0.12
Nodes (5): adapter_error(), BluetoothManager, retry(), _BroadcastState, AdapterUnavailable

### Community 95 - "parse_interval_minutes"
Cohesion: 0.29
Nodes (3): describe_interval(), parse_interval_minutes(), IntervalInputTests

### Community 102 - "Process"
Cohesion: 0.29
Nodes (3): Process, TerminationReason, exit

### Community 104 - "NSColor"
Cohesion: 0.15
Nodes (4): DashboardPanelViewController, CardView, MetricTrackView, PageView

## Knowledge Gaps
- **86 isolated node(s):** `normal`, `high`, `low`, `locating`, `connecting` (+81 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 626 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **49 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DashboardWindowController` connect `DashboardWindowController` to `AppKit`, `WindowTab`, `SettingsSection`, `StatusBarController`, `LocationGatekeeper`, `UpdateChecker`, `NSColor`, `DeviceSearchWindowController`, `.applySelectedState`, `DeviceCoordinator`, `ChartView`, `LoginItemManager`, `.apply`?**
  _High betweenness centrality (0.063) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `Device` (e.g. with `BluetoothManager` and `detail_lines()`) actually correct?**
  _`Device` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `normal`, `high`, `low` to the rest of the system?**
  _86 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ReprobeGate` be split into smaller, more focused modules?**
  _Cohesion score 0.06293965198074787 - nodes in this community are weakly interconnected._
- **Why does `StatusBarController` connect `StatusBarController` to `AppKit`, `HistoryManager`, `DashboardWindowController`, `DeviceSearchWindowController`, `PollListener`, `.applySelectedState`, `DeviceCoordinator`, `DiscordWebhook`, `mijiaLog`, `DeviceRecord`?**
  _High betweenness centrality (0.055) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `StatusBarController` (e.g. with `MijiaTempBarApp` and `BluetoothManager`) actually correct?**
  _`StatusBarController` has 13 INFERRED edges - model-reasoned connections that need verification._
- **Should `DeviceState` be split into smaller, more focused modules?**
  _Cohesion score 0.08448540706605223 - nodes in this community are weakly interconnected._