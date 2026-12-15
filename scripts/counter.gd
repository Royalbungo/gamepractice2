## counter.gd — 櫃檯主場景
##
## 《午夜失物招領》主遊戲場景。遊戲邏輯由 C 核心（LostFoundCore，
## 透過 GDExtension）驅動；本腳本只負責 UI 與呈現。
##
## 版面：雨傘放在桌上（點擊查看）、右邊羊皮紙顯示對話、
## 左邊兩位來客肖像（點擊詢問）、下方「拒絕／交付」兩顆按鈕。

extends Control

# --- 呈現用標籤 ---
const ITEM_NAME := "紅色雨傘"
const VISITOR_NAMES := ["瘦高男人", "短髮女人"]

# --- 圖片資源 ---
const TEX_UMBRELLA_CLOSED := preload("res://assets/umbrella_closed.png")
const TEX_UMBRELLA_OPEN := preload("res://assets/umbrella_open.png")
const TEX_PORTRAIT := [
	preload("res://assets/visitor_man.png"),
	preload("res://assets/visitor_woman.png"),
]

# --- C 核心實例 ---
var core: LostFoundCore = null

# --- 執行期狀態 ---
var clue_seen := [false, false, false]
var selected_visitor := -1
var examine_cycle := 0

@onready var dialogue_text: RichTextLabel = $DialogueFrame/DialogueText
@onready var speaker_portrait: TextureRect = $SpeakerPortrait
@onready var umbrella_btn: TextureButton = $UmbrellaBtn
@onready var visitor_a_btn: TextureButton = $VisitorA
@onready var visitor_b_btn: TextureButton = $VisitorB
@onready var reject_btn: Button = $Buttons/RejectBtn
@onready var deliver_btn: Button = $Buttons/DeliverBtn
@onready var status_label: Label = $StatusLabel

func _ready() -> void:
	core = LostFoundCore.new()
	if not core.load_umbrella_case():
		_set_dialogue("（錯誤：無法載入案件。）")
		return

	_set_dialogue("午夜，失物招領櫃檯。\n\n點擊桌上的傘查看、點擊來客詢問。\n最後決定交付給誰。")
	_update_buttons()

	if OS.get_environment("LF_SHOT") != "":
		_debug_capture()

func _set_dialogue(text: String) -> void:
	dialogue_text.text = text

func _update_buttons() -> void:
	var over := core != null and core.is_over()
	umbrella_btn.disabled = over
	visitor_a_btn.disabled = over
	visitor_b_btn.disabled = over
	reject_btn.disabled = over
	deliver_btn.disabled = over or selected_visitor == -1

func _on_examine_pressed() -> void:
	if core == null or core.is_over():
		return
	# 循環檢視三條線索
	while examine_cycle < clue_seen.size():
		if not clue_seen[examine_cycle]:
			var idx := examine_cycle
			examine_cycle += 1
			clue_seen[idx] = true
			# 第一次查看就撐開傘，露出傘骨上的牙線
			if examine_cycle == 1:
				umbrella_btn.texture_normal = TEX_UMBRELLA_OPEN
			_set_dialogue(core.examine(idx))
			return
		examine_cycle += 1
	_set_dialogue("你已經把傘翻來覆去檢查過，沒有更多發現了。")

func _on_visitor_a_pressed() -> void:
	_select_visitor(0)

func _on_visitor_b_pressed() -> void:
	_select_visitor(1)

func _select_visitor(idx: int) -> void:
	if core == null or core.is_over():
		return
	selected_visitor = idx
	speaker_portrait.visible = true
	speaker_portrait.texture = TEX_PORTRAIT[idx]
	_set_dialogue(VISITOR_NAMES[idx] + "：" + core.ask(idx))
	_update_buttons()

func _on_reject_pressed() -> void:
	if core == null or core.is_over() or selected_visitor == -1:
		return
	_set_dialogue("你請" + VISITOR_NAMES[selected_visitor] + "先離開。傘還在你手上，你仍要決定交付給誰。")
	selected_visitor = -1
	speaker_portrait.visible = false
	_update_buttons()

func _on_return_pressed() -> void:
	if core == null or core.is_over() or selected_visitor == -1:
		return
	var ending := core.return_item(selected_visitor)
	var correct := selected_visitor == core.correct_owner()
	_set_dialogue(ending)
	status_label.text = "結局：" + ("交對人了" if correct else "交錯人了")
	_update_buttons()

# --- 除錯：截圖驗證版面（設 LF_SHOT 環境變數）---
func _debug_capture() -> void:
	for i in 3:
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var base := OS.get_environment("LF_SHOT")
	img.save_png(base)
	# 第二張：查看傘＋詢問瘦高男人後的狀態
	_on_examine_pressed()
	_select_visitor(0)
	for i in 3:
		await get_tree().process_frame
	img = get_viewport().get_texture().get_image()
	img.save_png(base.replace(".png", "_2.png"))
	get_tree().quit()