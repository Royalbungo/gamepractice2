## title.gd — 標題頁
##
## 《午夜失物招領》標題畫面。顯示遊戲名稱與開場旁白，
## 點擊 START 才進入櫃檯主場景。

extends Control

const NARRATION := "午夜，失物招領櫃檯。\n點擊物品查看、點擊來客詢問。\n決定後，交付或拒絕。"

@onready var narration: Label = $Narration
@onready var start_btn: Button = $StartBtn

func _ready() -> void:
	narration.text = NARRATION
	start_btn.pressed.connect(_on_start_pressed)
	if OS.get_environment("LF_SHOT") != "":
		_debug_capture()

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/counter.tscn")

# --- 除錯：截圖驗證版面（設 LF_SHOT 環境變數）---
func _debug_capture() -> void:
	for i in 3:
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("LF_SHOT"))
	get_tree().quit()