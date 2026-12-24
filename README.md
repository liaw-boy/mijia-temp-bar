# MijiaTempBar

[![Release](https://img.shields.io/github/v/release/liaw-boy/mijia-temp-bar?color=blue&logo=github)](https://github.com/liaw-boy/mijia-temp-bar/releases)
[![Platform](https://img.shields.io/badge/platform-macOS%2012.0%2B-lightgrey?logo=apple)](https://www.apple.com/macos/)
[![Linux](https://img.shields.io/badge/platform-Linux-lightgrey?logo=linux)](linux/README.md)
[![Swift](https://img.shields.io/badge/Swift-6.0%2B-orange?logo=swift)](https://swift.org/)
[![Python](https://img.shields.io/badge/Python-3.10%2B-blue?logo=python)](https://www.python.org/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

專為 **小米 / 米家藍牙溫濕度計 2（LYWSD03MMC）** 打造的原生跨平台（macOS & Linux）狀態列監控與即時歷史儀表板工具。

支援出廠**原廠韌體**（免刷機、出廠即用）與 **第三方開源韌體**（ATC1441 / pvvx / BTHome），獨家採用「**即連即斷 (Connect-Read-Disconnect)**」超省電架構，單顆 CR2032 鈕扣電池續航可達一年以上！

---

## 介面預覽 (Showcase)

### 1. 雙行微型膠囊狀態列 (Menu Bar / Tray)
上下雙行微型膠囊設計（源自 [macbookBatteryMonitor](https://github.com/sgeric910601/macbookBatteryMonitor)），頂天立地吃滿選單列空間，兼顧大字體與極致橫向省空間：

```text
┌─────────────────────────┐
│  [TMP] 24.5°            │  <-- 上排：暖橙色圓角膠囊 TMP ＋ 即時溫度
│  [HUM] 68%              │  <-- 下排：湛藍色圓角膠囊 HUM ＋ 即時濕度
└─────────────────────────┘
      (寬度僅約 40px，極致節省 MacBook 瀏海螢幕選單列空間)
```

同時提供 **5 種顯示樣式** 自由切換：
- **樣式 1：雙行微型膠囊**（預設，最具辨識度）
- **樣式 2：純數字雙行堆疊**（極簡俐落）
- **樣式 3：橫向完整排列**（`24.5°C  68%`）
- **樣式 4：僅顯示溫度**（`24.5°`）
- **樣式 5：緊湊單行模式**（`24°/68%`）

### 2. 原生即時儀表板與歷史趨勢折線圖 (GUI Dashboard)
直接點選狀態列圖示，就會彈出完整儀表板面板（右鍵為「設定／結束」精簡選單）：

<p><img src="screenshots/macos-dashboard.png" alt="點狀態列彈出的即時儀表板" width="600"></p>

- **裝置示意圖**：標頭顯示 LYWSD03MMC 外觀示意圖（程式繪製，非官方產品照）與連線狀態指示燈。
- **三大指標數據卡片**（各附刻度軌：溫度在今日高低溫之間的位置、40–65% 舒適濕度區段、剩餘電量）：
  - **即時溫度**（附今日最低 / 最高溫統計）
  - **相對濕度**（附人體舒適度評估：舒適 / 偏濕 / 偏乾）
  - **電池電量**（附毫伏級精確即時電壓監控）
- **互動式向量折線圖**：
  - **綜合總覽**：同屏繪製 **溫度 (°C)**、**濕度 (%)** 與 **電量 (%)** 三條曲線，雙 Y 軸；電壓另有獨立分頁。可切換 6 小時／24 小時／7 天／全部的時間範圍（預設 24 小時）。
  - **分頁專題走勢**：支援切換「溫度 / 濕度 / 電壓」。
  - **智慧避讓懸停氣泡 (Hover HUD)**：滑鼠移動時同步標記三色圓點，當數值位於圖表頂端時自動翻轉避讓，確保資訊絕不遮蔽。
  - **CSV 數據匯出**：一鍵將完整採樣歷史匯出為標準 CSV 格式。
  - **自動補上空白**：電腦睡眠或不在家期間沒有讀數時，下次連上會讀回溫濕度計內存的每小時紀錄（原廠韌體，免綁定），把圖表的空白補起來；補上的點取該小時最高與最低的平均。平常只讀當下數值，只有空白超過 1 小時才多讀；保存天數內的舊空白也會分段補上。
  - **歷史保存天數**：設定頁可選 30／90／180 天或 1 年（預設 30 天）。最近 30 天完整保留，更舊的每小時留一筆，1 年約 2 MB。

### 3. 全新整合型原生偏好設定頁面 (Preferences & Settings)
在面板頂部切換「設定」分頁：

<p><img src="screenshots/macos-settings.png" alt="面板內的設定分頁" width="600"></p>

- **網路與居家在席感應**：
  - 指定 Wi-Fi (SSID) 綁定開關與目標名稱設定。
  - 路由器硬體特徵 (MAC) 雙重保險開關與即時檢測資訊。
  - GPS 居家大範圍地理圍欄開關、100m ~ 1000m 半徑調節、一鍵記錄目前座標為家。
  - **即時在席狀態指示卡片**：即時動態反饋當前在線與休眠停機狀態（例如 `狀態：已連上指定 Wi-Fi [Home_5G] · 藍牙輪詢正常運作中` 或 `狀態：未連線至指定 Wi-Fi [Home_5G] · 已徹底休眠停機 (0 耗電)`）。
- **採樣頻率與省電策略**：
  - 連線更新間隔下拉選單（30 秒 ~ 2 小時，支援任意分鐘自訂）。
  - 詳盡的秒讀休眠與指數退避策略說明。
- **狀態列外觀與警示通知**：
  - 5 種狀態列樣式即時下拉切換。
  - 僅連線時顯示開關。
  - 低電量（$\le 15\%$ 或 $\le 2.60\text{V}$）macOS 原生推播通知開關。
  - 濕度警示：可自訂濕度上限／下限（預設 70% / 30%，預設關閉），超出範圍時推播通知，回到範圍內才重新武裝，持續超標每 3 小時再提醒一次。
- **版本更新**：手動或每天自動檢查 GitHub release，有新版只提示、不自動安裝。
- **設備與系統資訊**：
  - 設備型號、雙模協議、版本與開源來源資訊。

---

## 核心特色 (Core Highlights)

### 獨家「即連即斷 (Connect-Read-Disconnect)」超省電架構
原廠韌體預設在 BLE GATT 連線期間會開啟 Notify，每 6 秒發送一次射頻訊號，導致微型 CR2032 鈕扣電池承受劇烈負載內阻壓降 (Voltage Sag)，幾天內電壓即從 2.9V 跌破 2.85V。

本專案研發「**即連即斷**」極致省電演算法：
```mermaid
flowchart LR
    A["休眠定時器觸發"] --> B["發起快速 BLE 連線 (~1秒)"]
    B --> C["一次性讀取 EBE0CCC1 特徵值"]
    C --> D["立即主動中斷藍牙連線"]
    D --> E["感測器回到 Deep Sleep (>99.7% 時間)"]
    E -->|等待設定間隔 e.g. 5分鐘| A
```
- **連線 1 秒即斷**：完全關閉 GATT Notify，讀取一次數據後立即調用 `cancelPeripheralConnection`。
- **電池電壓完美回彈**：感測器 99.7% 時間處於 Deep Sleep 休眠，鈕扣電池電壓顯著回升（實測從 2.854V 回彈至 2.880V+），續航延長至一年以上！

### 彈性可調連線間隔（支援自訂分鐘）
在「設定」分頁快速切換預設間隔，或輸入任意分鐘數：
- `30 秒`：即時調試模式
- `1 分鐘` / `3 分鐘`：一般動態監控
- `5 分鐘`：**推薦平衡模式**（預設）
- `10 分鐘` / `15 分鐘` / `30 分鐘`：深度省電模式
- `1 小時` / `2 小時`：**超省電休眠模式**（連線 1 秒、休眠 3599 秒）
- `自訂分鐘`：支援任意整數分鐘（如 45、90、120 分鐘等）。

### 低電量智慧預警與推播通知 (Low Battery Notification)
CR2032 鈕扣電池在壽命末期（電壓跌破 2.60V）會進入斷崖式崩塌放電，幾天內即會完全耗盡：
- **雙重健康門檻診斷**：當電量 $\le 15\%$ 或電壓 $\le 2.60\text{V}$ 時，自動觸發低電量預警。
- **macOS 原生系統橫幅推播 (UserNotifications)**：即時彈出 macOS 系統通知，提醒及早備妥並更換 CR2032 電池。
- **24 小時防干擾冷卻機制**：每日最多提醒一次，絕不產生通知轟炸。換上新電池後自動復位重置。
- **狀態列與選單視覺化警示**：儀表板電池卡片標記「電量過低，請更換電池」紅色醒目標籤，「設定」分頁提供獨立開關隨時關閉或啟用提醒。

### 居家與網路自動感應 (Wi-Fi SSID 綁定與大範圍地理圍欄)
業界領先的「**多層在席感知架構 (Multi-Tier Presence Pipeline)**」，完美解決筆電攜帶外出或遠離設備時的背景輪詢耗電疑慮：
- **指定 Wi-Fi (SSID) 綁定喚醒**：可指定家中的 Wi-Fi 名稱（如 `Home_5G`），僅在連上該 Wi-Fi 時喚醒連線；一旦中斷連線或切換至公司/手機熱點等外部網路，藍牙立即進入 0 射頻、0 CPU 負載的徹底休眠停機！更具備路由器硬體 MAC 雙重保險，免定位權限亦可精準運作。
- **GPS 居家大範圍地理圍欄**：結合 macOS 原生 `CoreLocation`（100m 粗定位）與居家網路閘道建立定位錨點，半徑 100m ~ 1000m 自由設定。
- **出門離家徹底斷電 (Away Mode)**：一旦帶著筆電離開居家範圍或脫離指定 Wi-Fi，軟體**完全終止一切藍牙連線與背景定時器**，徹底停機。
- **進門回家自動喚醒 (Home Mode)**：走入家門範圍或連回家中 Wi-Fi 瞬間，1 秒內自動喚醒藍牙連線，狀態列無感浮現最新數值！
- **離線指數退避 (Exponential Backoff)**：若在家中短暫將筆電移至藍牙死角，自動啟動 60 秒 $\to$ 300 秒 $\to$ 900 秒階梯退避，徹底杜絕藍牙空轉耗電！

### 多台溫濕度計
- 右鍵選單（Linux 為系統匣選單）或設定分頁的「**搜尋新裝置…**」掃描約 20 秒，勾選後加入；**不會自動加入鄰居的溫濕度計**。全新安裝時會自動開啟搜尋視窗。
- 狀態列顯示一台「**主裝置**」；選單第一層列出每一台的溫濕度，**直接點就切換狀態列顯示哪一台**（✓ 為主裝置）。「管理裝置」子選單裡可看每台的電量與狀態、立即更新、改名、移除（移除不刪歷史紀錄）。
- **帶筆電換地方**：主裝置不在附近、但別台在附近時，狀態列自動改顯示附近那台（不改你選的主裝置，回到主裝置附近就換回來）。電腦從睡眠喚醒或換到另一個網路（預設閘道不同）時，所有裝置立刻重新偵測一次，不必等下一次更新間隔；VPN、AirDrop 等虛擬介面的變動不算，避免多耗溫濕度計電池。
- 儀表板標題改為裝置下拉選單（只決定儀表板看哪一台），旁邊的「設為狀態列」按鈕才會改主裝置；卡片、圖表、CSV 匯出與「立即更新」都跟著所選裝置。對某台按「立即更新」時，若正在重試另一台連不到的裝置，會先中斷那次重試讓它插隊。
- 每台的讀取、歷史、離線退避與通知各自獨立；一次只連一台，一台連不到不會拖慢其他台。低電量與濕度通知的標題帶裝置名稱。
- 從單一裝置版本升級時，原本那台自動成為第一台裝置與主裝置，舊歷史複製到新的每台歷史檔；舊設定與舊檔都保留不動。

### 原廠出廠與開源韌體雙模自動相容
- **原廠官方韌體**：免刷機、出廠即用，直接透過 BLE GATT 協議精準讀取。
- **開源自製韌體**：自動嗅探並解析 ATC1441、pvvx、BTHome v2 廣播封包。

### 智慧隱藏與自動秒連
- 啟用「**僅連線時顯示**」後，帶著筆電外出、**所有裝置**都超出藍牙範圍時，選單列圖示會**自動完全隱藏**，保持桌面乾淨；未啟用時則顯示 `--`。
- 回到室內藍牙範圍內，數秒內**自動無感重連並重新浮現**。
- 啟動瞬間先讀取本機快取數據，徹底消除選單列閃爍。

---

## 跨平台支援 (macOS & Linux)

本專案提供兩個平台的原生實現：

| 平台 | 技術棧 | 系統匣實作 | 介面渲染 |
| :--- | :--- | :--- | :--- |
| **macOS** | Swift 6 + AppKit + CoreBluetooth | `NSStatusItem` | CoreGraphics 向量圖形 |
| **Linux** | Python 3.10+ + BlueZ + bleak | Ayatana AppIndicator (SNI) | GTK 3 + Cairo + Pango |

兩者功能保持 100% 一致（多台裝置、5 種狀態列樣式、即時儀表板、綜合折線圖、CSV 匯出、省電輪詢、登入時自動啟動）。

---

## 安裝與使用 (Installation)

### macOS 版本

#### 方式 1：直接下載發行版本（最推薦）
1. 前往 **[Releases 頁面](https://github.com/liaw-boy/mijia-temp-bar/releases)** 下載最新版 `MijiaTempBar-v1.10.3.zip`（Apple 晶片與 Intel Mac 皆可，需 macOS 12 以上）。
2. 解壓縮後將 `MijiaTempBar.app` 拖移至 `/Applications`（應用程式）資料夾。
3. 雙擊啟動即可！（首次啟動若系統跳出「想使用藍牙」，請點選允許）。

#### 方式 2：從原始碼自行編譯
本專案為純 Swift 原生專案，**零第三方套件依賴**：
```bash
git clone https://github.com/liaw-boy/mijia-temp-bar.git
cd mijia-temp-bar
./bundle.sh
open MijiaTempBar.app
```
純邏輯單元測試（解析、退避排程、裝置清單、遷移、通知規則）：`./test_mac.sh`

#### 開機自動啟動 (Launch at Login)
1. 先把 `MijiaTempBar.app` 放到 `/Applications`（應用程式）資料夾並從那裡開啟。
2. 在儀表板的「**設定**」分頁 > 「狀態列」勾選「**登入時自動啟動**」。macOS 13 以上使用系統登入項目（若系統要求核准，會自動開啟「登入項目」設定頁）；macOS 12 則在 `~/Library/LaunchAgents` 建立啟動設定檔。
3. 以前用「系統設定 > 登入項目」手動加過的話，請把手動加的那筆移除，避免重複（重複啟動時第二個會自動結束）。

---

### Linux 版本

詳細說明請參閱 **[linux/README.md](linux/README.md)**。

#### 1. 安裝系統相依套件
```bash
# Ubuntu / Debian
sudo apt install python3-venv python3-gi python3-gi-cairo gir1.2-gtk-3.0 gir1.2-ayatanaappindicator3-0.1 bluez

# Fedora
sudo dnf install python3-gobject python3-cairo gtk3 libayatana-appindicator-gtk3 bluez

# Arch Linux
sudo pacman -S python-gobject python-cairo gtk3 libayatana-appindicator bluez
```

#### 2. 一鍵安裝（安裝至 `~/.local`，無須 root 權限）
```bash
cd mijia-temp-bar/linux
./install.sh
```
安裝完成後可從應用程式選單啟動「**米家溫濕度狀態列**」，或在終端機輸入 `mijia-temp-bar`。
開機自動啟動可在儀表板的「設定」分頁打開「**開機自動啟動**」。

---

## 支援硬體規格 (Supported Hardware)

| 設備型號 | 官方名稱 | 支援方式 |
| :--- | :--- | :--- |
| **LYWSD03MMC** | 米家藍牙溫濕度計 2 (代工廠：秒秒測) | **完全支援**（原廠出廠 / 開源韌體雙模） |
| **MJWSD05MMC** | 米家溫濕度計 3 代 | 開源廣播模式完全相容 |
| **MHO-C401** | 秒秒測電子墨水屏溫濕度計 | 開源廣播模式完全相容 |
| **CGG1 / CGDK2** | 青萍藍牙溫濕度計系列 | 開源廣播模式完全相容 |

> **名詞解析（什麼是 LYWSD03MMC？）**：  
> `LYWSD03MMC` 是小米官方出廠在機身背面與藍牙廣播中所使用的正式硬體型號代碼：  
> `L`（藍牙 BLE）+ `Y`（溫）+ `W`（濕）+ `S`（感測器 Sensor）+ `D`（螢幕/電池 Display）+ `03`（第3代專案代號）+ `MMC`（小米生態鏈原廠製造商：北京秒秒測科技有限公司 Miaomiaoce）。  
> 全世界出廠的每一台「米家藍牙溫濕度計 2」都具備這個名稱。

---

## 專案目錄結構 (Project Structure)

```
mijia-temp-bar/
├── Sources/                          # macOS 原生 Swift 原始碼
│   ├── main.swift                    # AppKit 生命週期與常駐模式進入點
│   ├── StatusBarController.swift     # 狀態列介面、多裝置狀態協調、點擊彈出儀表板面板
│   ├── StatusItemRenderer.swift      # 雙行微型膠囊與各樣式的狀態列圖示 (連不到時顯示 --)
│   ├── BluetoothManager.swift        # CoreBluetooth 多裝置輪詢 (一次一台)、掃描與搜尋新裝置
│   ├── AdvertisementParser.swift     # 原廠 GATT / ATC / pvvx / BTHome 解析 (純函式)
│   ├── DeviceStore.swift             # 裝置清單、主裝置、絕不覆寫的檔案複製
│   ├── Migration.swift               # 單一裝置設定 → 裝置清單 (只新增、不改舊檔)
│   ├── Backoff.swift                 # 離線退避與輪詢排程規則
│   ├── DeviceDiscovery.swift         # 搜尋候選分類與排序
│   ├── DeviceMenuBuilder.swift       # 右鍵選單的裝置區段、改名與移除對話框
│   ├── DeviceSearchWindowController.swift # 搜尋新裝置視窗 (掃描 → 勾選加入)
│   ├── SensorModels.swift            # 讀數、每台狀態與顯示規則
│   ├── AlertPolicies.swift           # 低電量冷卻與濕度警示規則 (每台各自計算)
│   ├── StatusFile.swift              # 即時狀態 JSON (頂層為狀態列顯示的那台 + devices 陣列)
│   ├── LoginItemManager.swift        # 登入時自動啟動 (SMAppService / LaunchAgent)
│   ├── SingleInstance.swift          # 單一實例保護
│   ├── ReprobeTriggers.swift         # 喚醒、換網路時重新偵測 (換地方時改顯示附近那台)
│   ├── NetworkSignature.swift        # 比對預設閘道判斷是否換網路 (VPN 等虛擬介面變動不算)
│   ├── DashboardWindowController.swift # 即時儀表板視窗、裝置切換、硬體渲染卡片、舒適度評估
│   ├── DashboardSettingsPane.swift   # 儀表板的設定分頁
│   ├── DeviceView.swift              # 隨數據變化的裝置示意圖 (程式繪製)
│   ├── ChartView.swift               # CoreGraphics 雙 Y 軸、三線走勢圖、時間比例 X 軸、HUD 氣泡
│   ├── MetricTrackView.swift         # 指標卡片的刻度軌與共用指標顏色
│   ├── HistoryManager.swift          # 歷史資料持久化、JSON 儲存、CSV 匯出
│   ├── DeviceHistory.swift           # 讀回裝置內存的每小時紀錄並補空白
│   ├── NotificationManager.swift     # 低電量預警診斷、macOS 系統橫幅推播、24h 防干擾冷卻
│   ├── UpdateChecker.swift           # GitHub release 更新檢查 (只提示、不自動安裝)
│   ├── LocationGatekeeper.swift      # 居家大範圍地理圍欄、網路閘道錨點、離家停機與進門喚醒
│   └── Logger.swift                  # 輕量本機除錯日誌 (~/Library/Logs/MijiaTempBar)
├── generate_icon.swift               # Google Stitch Vibe Design 原生圖示生成腳本
├── bundle.sh                         # 一鍵編譯、資源打包與 Ad-hoc 本機簽名腳本
├── test_mac.sh / Tests/              # macOS 純邏輯單元測試 (不需要 AppKit)
├── linux/                            # Linux 移植版本 (Python + GTK + AppIndicator + BlueZ)
│   ├── README.md                     # Linux 版專屬使用與架構手冊
│   ├── install.sh / uninstall.sh     # Linux 一鍵安裝與解除安裝腳本
│   ├── requirements.txt              # Python 套件清單 (bleak)
│   ├── mijia_temp_bar/               # Linux 核心模組 (對應 macOS 各 Swift 元件)
│   ├── screenshots/                  # Linux 介面截圖
│   └── tests/                        # 單元測試 (解析、裝置清單、遷移、排程、搜尋、通知)
├── LICENSE                           # MIT 開源授權
└── README.md                         # 專案主說明文件
```

---

## 授權條款 (License)

本專案採用 [MIT License](LICENSE) 授權開放原始碼。歡迎社群提交 Issue 與 Pull Request！

貼出除錯日誌前請先檢查內容：舊版寫下的日誌可能含有離家的距離 (macOS) 或完整的藍牙位址 (Linux 的 `.log`、`.log.1`、`.log.2`)。
