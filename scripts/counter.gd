## counter.gd — 櫃檯主場景
##
## 《午夜失物招領》主遊戲場景。遊戲邏輯由 C 核心（LostFoundCore，
## 透過 GDExtension）驅動；本腳本只負責 UI 與呈現。
##
## 版面：來客站在視窗裡（一次一位、自動輪流）、雨傘放在前景桌面
## （點擊查看）、下方寬版羊皮紙書頁顯示對話、最下方「拒絕／交付」。

extends Control

# --- 呈現用標籤 ---
const ITEM_NAME := "紅色雨傘"
const VISITOR_NAMES := ["瘦高男人", "短髮女人"]

# --- 圖片資源 ---
const TEX_UMBRELLA_CLOSED := preload("res://assets/umbrella_closed.png")
const TEX_UMBRELLA_OPEN := preload("res://assets/umbrella_open.png")
const TEX_VISITOR := [
	preload("res://assets/visitor_man.png"),
	preload("res://assets/visitor_woman.png"),
]

# --- C 核心實例 ---
var core: LostFoundCore = null

# --- 執行期狀態 ---
const EXAMINE_COUNT := 3    # 雨傘檢視線索數量
var umbrella_open := false  # 雨傘目前是否撐開
var examine_index := 0      # 點擊文字框時，下一個要顯示的線索索引
var current_visitor := 0    # 目前站在櫃檯前的來客索引
var visitor_present := true # 目前是否有人站在櫃檯前
var game_over := false

# --- 對話框狀態（控制「文字跑完再點一次就消失」）---
var dialogue_is_examine := false # 對話框目前顯示的是否為檢視敘述
var examine_complete := false    # 檢視敘述是否已跑完（含「沒有更多發現」）

@onready var dialogue_text: RichTextLabel = $DialogueFrame/DialogueText
@onready var umbrella_btn: TextureButton = $UmbrellaBtn
@onready var visitor_btn: TextureButton = $Visitor
@onready var visitor_name: Label = $VisitorName
@onready var reject_btn: Button = $Buttons/RejectBtn
@onready var deliver_btn: Button = $Buttons/DeliverBtn
@onready var status_label: Label = $StatusLabel

func _ready() -> void:
	core = LostFoundCore.new()
	if not core.load_umbrella_case():
		_set_dialogue("（錯誤：無法載入案件。）")
		return

	_show_visitor(0)
	_set_dialogue("午夜，失物招領櫃檯。\n\n點擊雨傘撐開／收起，\n點擊文字框檢視雨傘、點擊來客詢問。\n決定後，交付或拒絕。")
	_update_buttons()

	if OS.get_environment("LF_SHOT") != "":
		_debug_capture()

func _set_dialogue(text: String) -> void:
	# 一般訊息（開場、來客說法、結局）：重新顯示對話框、非檢視內容
	dialogue_text.text = text
	dialogue_is_examine = false
	$DialogueFrame.visible = true

func _set_examine_dialogue(text: String) -> void:
	# 檢視敘述內容：標記為檢視、保持對話框可見
	dialogue_text.text = text
	dialogue_is_examine = true
	$DialogueFrame.visible = true

# 讓索引 idx 的來客站到櫃檯前（更新大圖與名牌）
func _show_visitor(idx: int) -> void:
	current_visitor = idx
	visitor_present = true
	visitor_btn.visible = true
	visitor_btn.texture_normal = TEX_VISITOR[idx]
	visitor_name.text = VISITOR_NAMES[idx]

func _update_buttons() -> void:
	umbrella_btn.disabled = game_over
	visitor_btn.disabled = game_over or not visitor_present
	reject_btn.disabled = game_over or not visitor_present
	deliver_btn.disabled = game_over or not visitor_present

# 點擊面前的來客 → 詢問
func _on_visitor_pressed() -> void:
	if game_over or not visitor_present or core == null:
		return
	_set_dialogue(VISITOR_NAMES[current_visitor] + "：" + core.ask(current_visitor))

# 點擊雨傘 → 撐開／收起循環（純視覺，不切換文字）
func _on_umbrella_pressed() -> void:
	if core == null or game_over:
		return
	umbrella_open = not umbrella_open
	umbrella_btn.texture_normal = TEX_UMBRELLA_OPEN if umbrella_open else TEX_UMBRELLA_CLOSED

# 點擊文字框 → 推進雨傘的檢視敘述；敘述跑完後再點一次就讓對話框消失
func _on_dialogue_pressed() -> void:
	if core == null or game_over:
		return
	if dialogue_is_examine:
		# 目前顯示的是檢視敘述：一條一條推進
		if examine_index < EXAMINE_COUNT:
			_set_examine_dialogue(core.examine(examine_index))
			examine_index += 1
		elif not examine_complete:
			# 三條線索都看過了 → 收尾句（文字跑完）
			_set_examine_dialogue("你已經把雨傘翻來覆去檢查過，沒有更多發現了。")
			examine_complete = true
		else:
			# 文字跑完後再點一次 → 對話框消失
			$DialogueFrame.visible = false
			dialogue_is_examine = false
	else:
		# 目前不是檢視敘述（開場／來客說法／結局）→ 重新開始檢視
		examine_index = 0
		examine_complete = false
		_set_examine_dialogue(core.examine(0))
		examine_index = 1

# 拒絕目前來客 → 下一位自動走上前；若已無人 → 結局「沒人能領」
func _on_reject_pressed() -> void:
	if core == null or game_over or not visitor_present:
		return
	var next := current_visitor + 1
	if next >= VISITOR_NAMES.size():
		# 兩位都拒絕了 → 沒有人能領
		game_over = true
		visitor_present = false
		visitor_btn.visible = false
		visitor_name.text = ""
		_set_dialogue("兩位來客都失望地離開了。\n雨傘還留在櫃檯上，\n直到最後，也沒有人來領取……")
		status_label.text = "結局：沒人能領"
	else:
		_set_dialogue("（" + VISITOR_NAMES[current_visitor] + "轉身離開。）\n\n（" + VISITOR_NAMES[next] + "走到櫃檯前，等待著。）")
		_show_visitor(next)
	_update_buttons()

# 交付給目前來客 → 結局
func _on_return_pressed() -> void:
	if core == null or game_over or not visitor_present:
		return
	var ending := core.return_item(current_visitor)
	var correct := current_visitor == core.correct_owner()
	game_over = true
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
	# 第二張：撐開傘＋點文字框檢視到「牙線」線索
	_on_umbrella_pressed()
	_on_dialogue_pressed()
	_on_dialogue_pressed()
	for i in 3:
		await get_tree().process_frame
	img = get_viewport().get_texture().get_image()
	img.save_png(base.replace(".png", "_2.png"))
	# 第三張：詢問目前來客（瘦高男人）
	_on_visitor_pressed()
	for i in 3:
		await get_tree().process_frame
	img = get_viewport().get_texture().get_image()
	img.save_png(base.replace(".png", "_3.png"))
	get_tree().quit()