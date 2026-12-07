# MijiaTempBar

Menu bar / tray monitor for Xiaomi Mijia BLE temperature & humidity sensors (macOS Swift 6 + Linux Python 3.10+).

## Build & Verify
- macOS pure-logic tests (fast, no AppKit/CoreBluetooth required): `./test_mac.sh`
- macOS app bundle build: `./bundle.sh`
- Linux tests: `python3 -m pytest linux/tests` (or `python3 -m unittest discover -s linux/tests`)

## Layout
- `Sources/` — macOS Swift sources (BLE parsing, backoff, device store, history, alerts, menu bar UI)
- `Tests/` — Standalone Swift test harness (`Stubs.swift`, `main.swift`) compiled by `test_mac.sh`
- `linux/mijia_temp_bar/` & `linux/tests/` — Linux Python implementation & tests
- `bundle.sh` — Compiles and packages `MijiaTempBar.app`

## Conventions
- Keep core parsing, state, backoff, alert, and history logic decoupled from `AppKit` / `CoreBluetooth` so `./test_mac.sh` stays self-contained and fast.
- When adding new pure-logic Swift files to `Sources/`, update `test_mac.sh` if tests depend on them.
- Avoid committing build artifacts (`MijiaTempBar`, `MijiaTempBar.app`, release `.zip` files) unless intentionally cutting a release.
