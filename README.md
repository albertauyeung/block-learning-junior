# 方塊學園（Block Learning Junior）

俾小朋友用嘅學習 app（原生 SwiftUI，iOS／iPadOS 17+），方塊世界風格，全部介面用繁體中文／廣東話。

開 app 先到**大廳**，入面每一格係一門課程（小 app）。而家有：

| 課程 | 學乜 |
| --- | --- |
| 學字樂園 | 中文字：11 關、128 個字、80 個詞語、48 句句子；間隔重溫、小測驗、打地鼠、配對、28 本像素故事書、貼紙簿 |

之後可以加其他語言或者常識課程（睇下面「加新課程」）。

要用 Google 帳戶登入先用得，進度儲喺 Firebase，同一個帳戶喺幾部機之間同步。
（學字樂園由 [junior-chinese-learning](https://github.com/albertauyeung/junior-chinese-learning) 搬過嚟。呢個係一個新 app（Bundle ID `dev.ayeung.blocklearningjunior`），
但用返同一個 Firebase project 同進度格式，所以用同一個 Google 帳戶登入，舊 app 嘅進度照樣出現。）

## 結構
```
BlockLearningJunior/
  App/                      外殼：成個 app 共用
    BlockLearningJuniorApp.swift   入口
    RootView.swift          登入閘 → 大廳 → 揀咗嘅課程
    HubView.swift           大廳
    MiniApp.swift           課程名單（MiniApps.all）
    SettingsView.swift      大廳嘅家長設定（讀音、帳戶）
    GateView.swift          登入畫面
    AppConfig.swift         app 名、`-demo` 參數
  Shared/                   每門課程都用得嘅嘢
    Theme.swift             方塊世界嘅顏色同元件（方塊掣、介面板、背景、特效）
    PixelArt.swift / Art.swift   像素圖同場景
    Sound.swift             廣東話讀音、音效、震動
    Cloud.swift             Google 登入 + Firestore
    ParentGate.swift        要長按先入到嘅家長掣
    Resources/              字體（芫荽 Iansui）、art.json
  Apps/
    Hanzi/                  學字樂園
      Core/                 字庫、進度、學習邏輯（Engine）、Store、故事書
      UI/                   HanziRootView（畫面切換）、主頁、上堂、測驗、遊戲、故事書、貼紙、家長頁
      Resources/            curriculum.json、stories.json
BlockLearningJuniorTests/   單元測試
tools/make_art.py           生成像素圖同故事書
project.yml                 XcodeGen 設定（BlockLearningJunior.xcodeproj 由佢生成）
```

## 加新課程
1. 喺 `BlockLearningJunior/Apps/` 開一個新資料夾（例如 `English/`），放佢自己嘅 `Core/`、`UI/`、`Resources/`，
   入口係一個收 `onExit`（返大廳）嘅 View，好似 `HanziRootView` 咁。共用元件喺 `Shared/` 直接用。
2. 喺 `App/MiniApp.swift` 嘅 `MiniApps` 加一項（名、一句簡介、圖示、顏色）。
3. 喺 `App/RootView.swift` 嘅 `content(_:)` 加一個 case 開佢嘅入口；想喺大廳顯示進度就喺 `HubView.status(for:)` 加一個 case。
4. 進度：而家 `Store`／`Progress` 係學字樂園專用（Firestore `users/{uid}` 嘅 `json` 欄）。新課程建議用自己嘅進度類別，
   儲喺同一份文件嘅另一個欄（例如 `english`），到時先將 `Store` 嘅同步部分抽去 `Shared/`。
5. 行 `xcodegen generate`（加減咗檔案）。介面文字一律用繁體中文／廣東話。

## 你需要
- Mac + Xcode 26 或以上
- Apple Developer Program 帳戶（TestFlight 用）

Firebase 同 Google 登入係 Xcode 用 Swift Package Manager 自己下載嘅。

## 喺自己部 Mac 開
```bash
brew install xcodegen
```
```bash
xcodegen generate
```
```bash
open BlockLearningJunior.xcodeproj
```
`BlockLearningJunior/GoogleService-Info.plist` 同 `Config/Google.xcconfig` 已經喺 repo。要換 Firebase project 就行
`./setup.sh ~/Downloads/GoogleService-Info.plist`（Firebase 嗰個 iOS app 嘅 Bundle ID 要係 `dev.ayeung.blocklearningjunior`）。

開 app 加參數 `-demo hub`（或者 `home`、`quiz`、`stories`、`settings`…）會唔使登入、用示範進度，方便喺模擬器直接睇某個畫面。

## 廣東話把聲
用系統嘅廣東話聲。想自然啲：iPad 設定 → 輔助使用 → 朗讀內容 → 聲音 → 中文（香港），下載「增強版」或者「高級版」，app 會自動用最好嗰把。

## 學字樂園：改字庫
改 `BlockLearningJunior/Apps/Hanzi/Resources/curriculum.json`。詞語同句子入面每個字都要喺之前出現過（單元測試會檢查）。

注意：**唔好喺已經有人學緊嘅關加新字／詞語**。「而家第幾關」係睇第一個未學嘅字喺邊關，
喺舊關加字會令學到後面嘅小朋友跌返去嗰關（故事書都會鎖返）。改例詞（`say`）同圖（`e`）就冇問題；新字加喺最後或者開新一關。

## 學字樂園：改故事書同插畫
故事書嘅句子、每頁嘅場景同所有像素圖都喺 `tools/make_art.py`。改完行：
```bash
python3 tools/make_art.py --preview /tmp/art
```
會寫出 `Shared/Resources/art.json` 同 `Apps/Hanzi/Resources/stories.json`，並喺 `/tmp/art` 畫 PNG 出嚟睇（要 Pillow）。
每本書只可以用解鎖嗰關之前學過嘅字，用錯會即刻報錯。

## 自動 build
- `.github/workflows/ios.yml`：每次 push，喺 macOS 機 build、行測試，再喺 iPad 模擬器試開一次 app 睇有冇 crash。
- `.github/workflows/ios-screenshots.yml`：`claude/` 開頭嘅 branch 會影每個畫面嘅截圖。

## 自動上 TestFlight
`.github/workflows/testflight.yml`：`main` 每次有 app 嘅改動就 build release 版、簽名、上載去 TestFlight（都可以喺 Actions 手動撳 Run workflow）。
build 號自動用 UTC 時間；版本號（`MARKETING_VERSION`）喺 `project.yml` 改。

呢個 repo 要設定一次三個 secret（Settings → Secrets and variables → Actions）：
`ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_KEY_P8`（[App Store Connect API key](https://appstoreconnect.apple.com/access/integrations/api)，Access 要 **Admin**；
`ASC_KEY_P8` 係成個 `.p8` 檔嘅內容）。個 `.p8` 檔唔好放入 repo。
