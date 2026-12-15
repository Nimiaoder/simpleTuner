# 簡易調音器

## 建置
需先安裝 Flutter SDK (iOS 另需 macOS + Xcode)。在專案根目錄執行：

    dart tool/setupPlatforms.dart   # 只需一次：產生 android/ios 並設定名稱、權限
    flutter pub get
    flutter run                     # 實機測試
    flutter build apk --release     # Android
    flutter build ipa               # iOS (需 Apple 開發者簽章)

## 結構
    lib/app         主題與顏色
    lib/model       資料模型
    lib/data        樂器/調弦/琴頭清單 (擴充改這裡)
    lib/audio       麥克風與音高偵測
    lib/service     設定儲存
    lib/controller  狀態與調音邏輯
    lib/ui          畫面

## 命名
檔案、類別、變數採 camelCase / PascalCase。
例外：Dart 套件名稱只能小寫，故為 simpletuner；Flutter 產生的原生檔案與指令參數維持官方命名。

## 平台差異
共用邏輯 (音高偵測、濾波、畫面) 不分平台。需要分平台處理的設定集中在
`lib/audio/micService.dart` 的 `_config`，其中 Android 與 iOS 各有獨立區塊；
新增與平台相關的設定時請放在同一處，並確認兩個平台都有對應處理。
