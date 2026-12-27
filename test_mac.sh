#!/bin/sh
# 編譯並執行純邏輯測試 (解析、退避排程、裝置清單、遷移、歷史、通知規則、顯示規則)
# macOS 與 Linux 的 Swift 工具鏈都能執行；不需要 AppKit / CoreBluetooth。
set -e
cd "$(dirname "$0")"

OUT="${TMPDIR:-/tmp}/mijia-temp-bar-tests"
SWIFTC="${SWIFTC:-swiftc}"

"$SWIFTC" -module-cache-path "${TMPDIR:-/tmp}/clang_cache" \
    Sources/SensorModels.swift \
    Sources/AdvertisementParser.swift \
    Sources/Backoff.swift \
    Sources/DeviceStore.swift \
    Sources/Migration.swift \
    Sources/HistoryManager.swift \
    Sources/AlertPolicies.swift \
    Sources/DeviceDiscovery.swift \
    Sources/StatusFile.swift \
    Sources/NetworkSignature.swift \
    Sources/UpdateChecker.swift \
    Sources/DiscordWebhook.swift \
    Sources/DeviceHistory.swift \
    Sources/ChartSampling.swift \
    Tests/Stubs.swift \
    Tests/main.swift \
    -o "$OUT"

"$OUT"
"$OUT" -AppleLocale zh_TW@calendar=roc  # 系統改用民國曆時結果要一樣

# 居家感應、藍牙流程與介面用到 AppKit / CoreLocation / CoreWLAN / CoreBluetooth，只有 macOS 能編譯
if [ "$(uname)" = Darwin ]; then
    "$SWIFTC" -module-cache-path "${TMPDIR:-/tmp}/clang_cache" \
        Sources/LocationGatekeeper.swift \
        Sources/NetworkSignature.swift \
        Tests/Gatekeeper/Stubs.swift \
        Tests/Gatekeeper/main.swift \
        -o "$OUT-gatekeeper"
    "$OUT-gatekeeper"
    "$SWIFTC" -module-cache-path "${TMPDIR:-/tmp}/clang_cache" \
        Sources/BluetoothManager.swift \
        Sources/SensorModels.swift \
        Sources/AdvertisementParser.swift \
        Sources/Backoff.swift \
        Sources/DeviceDiscovery.swift \
        Sources/DeviceHistory.swift \
        Sources/DeviceStore.swift \
        Sources/HistoryManager.swift \
        Tests/Bluetooth/Stubs.swift \
        Tests/Bluetooth/main.swift \
        -o "$OUT-bluetooth"
    "$OUT-bluetooth"
    # 介面：除了進入點與日誌 (換成替身) 之外的全部原始檔
    "$SWIFTC" -module-cache-path "${TMPDIR:-/tmp}/clang_cache" \
        $(ls Sources/*.swift | grep -v -e /main.swift -e /Logger.swift) \
        Tests/UI/Stubs.swift \
        Tests/UI/main.swift \
        -o "$OUT-ui"
    "$OUT-ui"
fi
