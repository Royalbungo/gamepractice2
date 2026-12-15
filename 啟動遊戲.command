#!/bin/bash
# 《午夜失物招領》— 雙擊啟動
# 雙擊這個檔案就會開啟遊戲（會順便開一個「終端機」視窗，那是正常的）

# 切到這個檔案所在的資料夾（也就是專案根目錄）
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR" || exit 1

# 找 Godot：先試 Homebrew 的預設位置，找不到再用系統 PATH
GODOT="/opt/homebrew/bin/godot"
if [ ! -x "$GODOT" ]; then
    GODOT="$(command -v godot 2>/dev/null)"
fi

if [ -z "$GODOT" ]; then
    echo "✗ 找不到 Godot 4，無法啟動遊戲。"
    echo "  請先安裝 Godot 4.8：https://godotengine.org/"
    echo "  （按任意鍵關閉這個視窗）"
    read -n 1 -s
    exit 1
fi

echo "▶ 啟動《午夜失物招領》…"
"$GODOT" --path "$DIR"
