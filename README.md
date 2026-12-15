# 午夜失物招領（Midnight Lost & Found）

一款 10 分鐘的單人推理遊戲。你是午夜失物招領櫃檯的店員，
必須聽來客的證詞、觀察物品，判斷誰才是真正物主，把失物交對人。

## 技術架構

- **純 C 核心**（`native/src/`）：案件資料、線索比對、物主判斷邏輯。
  不依賴 Godot，可獨立編譯與測試。
- **C++ 包裝層**（godot-cpp）：把 C 核心接進 Godot。
- **GDScript + 場景**：對話、物品開合、交還的 UI。

## 如何遊玩

> 需要：**macOS** ＋ **Godot 4.8.stable**（[下載點](https://godotengine.org/)）。
> 編譯好的函式庫已隨 repo 附上（`native/bin/`），**不需要自己編譯**就能玩。

**方法 1：雙擊啟動（最簡單）** — 雙擊專案裡的 `啟動遊戲.command`。
（若 macOS 擋下來：對檔案按右鍵 →「打開」，或到「系統設定 → 隱私權與安全性」允許。）

**方法 2：指令列**
```sh
godot --path .
```

**方法 3：Godot 編輯器**
```sh
godot -e --path .
```
開啟後按右上角 **▶**（或 `F5`）執行。

### 遊戲進行方式
- 從標題頁按 **START** 進入櫃檯。
- 來客從視窗外走上前，走到中央後才能對話、互動。
- 聽證詞、開合雨傘觀察，決定「交付」給誰或「拒絕」。
- 交對真正物主即過關；交錯或拒絕則進入結局。

## 第一案：紅色雨傘

兩位來客都聲稱那把紅色雨傘是自己的：

- **瘦高男人**：聲稱用線把壞掉的傘骨綁起來。
- **短髮女人**：聲稱傘柄上有她貼的姓名貼。

玩家開合雨傘觀察，發現傘骨上纏著白色細線——但傘柄上**沒有**任何姓名貼。

→ 說「線」的人說的是真話，**瘦高男人**才是真正物主。

## 開發

### 測試 C 核心

```sh
cd native
make test
```

### 建置 GDExtension（Godot）

> 一般玩遊戲**不需要**這節；只有改了 `native/src/` 的 C 程式才需要重建。

1. 取得 godot-cpp（若 `native/godot-cpp/` 不存在）。需與 **Godot 4.8** 對應（目前為 `10.0.1-stable`）：
   ```sh
   git clone https://github.com/godotengine/godot-cpp native/godot-cpp
   ```
2. 用 scons 建置（需先備好含 scons 的 Python 環境）：
   ```sh
   cd native
   scons platform=macos
   ```
   產物會在 `native/bin/`。

> ⚠️ 改了 C 程式後，**只跑 `make` 不會更新 Godot 載入的函式庫**，一定要再跑 scons 重建。
> 若要「匯出」獨立執行檔，需另外建 release 版：`scons platform=macos target=template_release`。

## 目錄結構

```
gamepractice2/
├── project.godot          # Godot 專案設定
├── lostfound.gdextension  # GDExtension 設定
├── 啟動遊戲.command        # 雙擊啟動
├── scenes/                # 場景：標題頁、櫃檯
├── scripts/               # GDScript：標題、櫃檯邏輯
├── assets/                # 字型（中文）、場景／來客／傘的圖
├── native/                # C/C++ 核心
│   ├── Makefile           # 純 C 核心測試
│   ├── SConstruct         # GDExtension 建置腳本
│   ├── godot-cpp/         # Godot C++ 介接（不入庫）
│   ├── src/               # C 核心＋C++ 包裝
│   ├── test/              # C 核心單元測試
│   └── bin/               # 編譯好的函式庫（已入庫，clone 即玩）
└── README.md
```