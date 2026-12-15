## counter.gd — 櫃檯主場景
##
## 《午夜失物招領》主遊戲場景。遊戲邏輯由 C 核心（LostFoundCore，
## 透過 GDExtension）驅動；本腳本只負責 UI 與呈現。

extends Control

# --- 呈現用標籤（C 核心負責邏輯與故事文字，這裡只放 UI 標籤）---
const ITEM_NAME := "透明雨傘"
const VISITOR_NAMES := ["瘦高男人", "短髮女人"]
const VISITOR_CLUE_LABELS := ["牙線", "姓名貼"]

# --- C 核心實例 ---
var core: LostFoundCore = null

# --- 執行期狀態 ---
var clue_seen := [false, false, false]
var selected_visitor := -1
var examine_cycle := 0

@onready var dialogue_box: RichTextLabel = $UI/DialogueBox
@onready var item_label: Label = $UI/ItemLabel
@onready var visitor_a_btn: Button = $UI/HBox/VisitorA
@onready var visitor_b_btn: Button = $UI/HBox/VisitorB
@onready var examine_btn: Button = $UI/HBox2/ExamineBtn
@onready var return_btn: Button = $UI/HBox2/ReturnBtn
@onready var status_label: Label = $UI/StatusLabel

func _ready() -> void:
	item_label.text = "失物：" + ITEM_NAME
	visitor_a_btn.text = "詢問：" + VISITOR_NAMES[0]
	visitor_b_btn.text = "詢問：" + VISITOR_NAMES[1]

	core = LostFoundCore.new()
	if not core.load_umbrella_case():
		_set_dialogue("（錯誤：無法載入案件。）")
		return

	_set_dialogue("午夜的失物招領櫃檯。雨聲敲著窗。\n\n一位店員請你幫忙：有人遺失了一把傘，兩位來客都聲稱它是自己的。\n\n你要如何判斷誰才是真正物主？")
	_update_buttons()

func _set_dialogue(text: String) -> void:
	dialogue_box.text = text

func _update_buttons() -> void:
	var over := core != null and core.is_over()
	examine_btn.disabled = over
	return_btn.disabled = over or selected_visitor == -1
	visitor_a_btn.disabled = over
	visitor_b_btn.disabled = over

func _on_examine_pressed() -> void:
	if core == null or core.is_over():
		return
	# 循環檢視三條線索
	while examine_cycle < clue_seen.size():
		if not clue_seen[examine_cycle]:
			var idx := examine_cycle
			examine_cycle += 1
			clue_seen[idx] = true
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
	_set_dialogue(VISITOR_NAMES[idx] + "：" + core.ask(idx))
	_update_buttons()

func _on_return_pressed() -> void:
	if core == null or core.is_over() or selected_visitor == -1:
		return
	var ending := core.return_item(selected_visitor)
	var correct := selected_visitor == core.correct_owner()
	_set_dialogue(ending)
	status_label.text = "結局：" + ("交對人了" if correct else "交錯人了")
	_update_buttons()