## counter.gd — 櫃檯主場景
##
## 《午夜失物招領》主遊戲場景：查看物品、詢問來客、交還。
## 邏輯與 native/src/lf_game.c 對應；之後會改由 GDExtension 的 C 核心驅動。

extends Control

# --- 案件資料（與 C 核心同步）---
const ITEM_NAME := "透明雨傘"

# 線索：{ id, 檢視描述, 是否真實存在 }
const CLUES := [
	{"id": "handle_color", "text": "傘柄是藍色的，漆面有些磨損。", "present": true},
	{"id": "thread", "text": "張開傘，傘骨接合處纏著一圈白色細線，像是有人仔細綁過。", "present": true},
	{"id": "name_sticker", "text": "你把傘柄翻來覆去地看，上面空空蕩蕩，沒有任何姓名貼。", "present": false},
]

# 來客：{ id, 稱呼, 聲稱, 對應線索 id }
const VISITORS := [
	{"id": "visitor_a", "name": "瘦高男人",
	 "claim": "「那把傘……傘骨壞過，我用牙線把骨架綁起來了。」", "clue": "thread"},
	{"id": "visitor_b", "name": "短髮女人",
	 "claim": "「傘柄上有我貼的姓名貼，寫著我的名字。」", "clue": "name_sticker"},
]

const CORRECT_OWNER := 0  # 瘦高男人
const CORRECT_ENDING := "瘦高男人接過傘，指腹摩娑著那圈牙線，小聲說：「這把傘陪我走過最狼狽的那個雨季。修好它，我好像也把那天修好了。」"
const WRONG_ENDING := "短髮女人接過傘，翻來覆去地找她的姓名貼，怎麼也找不到。她抬頭看你，眼神裡沒有失而復得的喜悅，只有一片茫然。"

# --- 執行期狀態 ---
var clue_seen := [false, false, false]
var visitor_asked := [false, false]
var phase := "investigate"  # investigate | resolved
var selected_visitor := -1

@onready var dialogue_box: RichTextLabel = $UI/DialogueBox
@onready var item_label: Label = $UI/ItemLabel
@onready var visitor_a_btn: Button = $UI/HBox/VisitorA
@onready var visitor_b_btn: Button = $UI/HBox/VisitorB
@onready var examine_btn: Button = $UI/HBox2/ExamineBtn
@onready var return_btn: Button = $UI/HBox2/ReturnBtn
@onready var status_label: Label = $UI/StatusLabel

func _ready() -> void:
	item_label.text = "失物：" + ITEM_NAME
	_set_dialogue("午夜的失物招領櫃檯。雨聲敲著窗。\\n\\n一位店員請你幫忙：有人遺失了一把傘，兩位來客都聲稱它是自己的。\\n\\n你要如何判斷誰才是真正物主？")
	_update_buttons()

func _set_dialogue(text: String) -> void:
	dialogue_box.text = text

func _update_buttons() -> void:
	var over := phase == "resolved"
	examine_btn.disabled = over
	return_btn.disabled = over or selected_visitor == -1
	visitor_a_btn.disabled = over
	visitor_b_btn.disabled = over

func _on_examine_pressed() -> void:
	# 循環檢視三條線索
	for i in range(CLUES.size()):
		if not clue_seen[i]:
			clue_seen[i] = true
			_set_dialogue(CLUES[i]["text"])
			return
	# 全部看過了
	_set_dialogue("你已經把傘翻來覆去檢查過，沒有更多發現了。")

func _on_visitor_a_pressed() -> void:
	_select_visitor(0)

func _on_visitor_b_pressed() -> void:
	_select_visitor(1)

func _select_visitor(idx: int) -> void:
	if phase == "resolved":
		return
	selected_visitor = idx
	visitor_asked[idx] = true
	var v = VISITORS[idx]
	_set_dialogue(v["name"] + "：" + v["claim"])
	_update_buttons()

func _on_return_pressed() -> void:
	if phase == "resolved" or selected_visitor == -1:
		return
	phase = "resolved"
	var correct := selected_visitor == CORRECT_OWNER
	_set_dialogue(CORRECT_ENDING if correct else WRONG_ENDING)
	status_label.text = "結局：" + ("交對人了" if correct else "交錯人了")
	_update_buttons()