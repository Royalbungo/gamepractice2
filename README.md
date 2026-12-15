# 午夜失物招領（Midnight Lost & Found）

一款 10 分鐘的單人推理遊戲。你是午夜失物招領櫃檯的店員，
必須透過檢視物品、詢問來客，判斷誰才是真正物主，把失物交對人。

## 技術架構

- **純 C 核心**（`native/src/`）：案件資料、線索比對、物主判斷邏輯。
  不依賴 Godot，可獨立編譯與測試。
- **C++ 包裝層**（godot-cpp）：把 C 核心接進 Godot。
- **GDScript + 場景**：對話、查看物品、交還的 UI。

## 第一案：透明雨傘

兩位來客都聲稱那把透明雨傘是自己的：

- **瘦高男人**：「傘骨壞過，我用牙線把骨架綁起來了。」
- **短髮女人**：「傘柄上有我貼的姓名貼。」

兩人都知道傘柄是藍色的（不具鑑別力）。玩家張開傘檢視，
發現傘骨上纏著白色細線（牙線）——但傘柄上**沒有**任何姓名貼。

→ 聲稱牙線的人說的是真話，**瘦高男人**才是真正物主。

## 開發

### 測試 C 核心

```sh
cd native
make test
```

### 建置 GDExtension（Godot）

待補：需要 godot-cpp 與 scons 環境。

## 目錄結構

```
gamepractice2/
├── project.godot          # Godot 專案設定
├── lostfound.gdextension  # GDExtension 設定
├── scenes/                # 場景：櫃檯、對話、物品檢視 UI
├── scripts/               # GDScript：對話邏輯、UI 控制
├── assets/                # 字型（中文）、傘的圖
├── native/                # C/C++ 核心
│   ├── Makefile           # 純 C 核心建置
│   ├── godot-cpp/         # Godot C++ 介接
│   └── src/
│       ├── lf_data.c/.h   # 案件資料（劇本）
│       ├── lf_game.c/.h   # 遊戲邏輯（狀態、判斷）
│       └── register_types.cpp  # C++ 註冊到 Godot
└── README.md
```