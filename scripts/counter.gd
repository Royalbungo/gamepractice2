## counter.gd — 櫃檯主場景
##
## 《午夜失物招領》主遊戲場景。遊戲邏輯由 C 核心（LostFoundCore，
## 透過 GDExtension）驅動；本腳本只負責 UI 與呈現。
##
## 版面：來客從右側向左平移走進、停在櫃檯前（貼著桌緣）；人物到中央後
## 對話框才浮出、才能互動。決定交付／拒絕後來客向左平移離開。
## 雨傘放在前景桌面（點擊撐開／收起，純視覺）。

extends Control

# --- 呈現用標籤 ---
const ITEM_NAME := "紅色雨傘"
const VISITOR_NAMES := ["瘦高男人", "短髮女人"]
const GREETINGS := ["你好。", "晚上好。", "我是來尋找遺失物的。"]

# --- 視窗裁剪範圍（螢幕座標）：來客只在框內可見，從框邊走出 ---
const CLIP_L := 283.0
const CLIP_T := 86.0

# --- 來客水平移動几何（只動 x，y 固定貼著桌緣；皆為螢幕座標）---
const VISITOR_W := 341.0         # 來客圖寬
const VISITOR_TOP := 112.0       # 來客上緣（固定）
const VISITOR_BOTTOM := 560.0    # 來客下緣（固定，貼著桌緣）
const VISITOR_CENTER_L := 472.0  # 中央位置的左緣
const VISITOR_OFF_R := 1280.0    # 右側螢幕外（走進起始點）
const WALK_TIME := 1.6           # 走進／走出秒數（放慢）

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
var umbrella_open := false     # 雨傘目前是否撐開
var current_visitor := 0       # 目前站在櫃檯前的來客索引
var visitor_present := true    # 目前是否有人站在櫃檯前
var visitor_centered := false  # 來客是否已走到中央（可互動）
var game_over := false

@onready var dialogue_frame: Control = $DialogueFrame
@onready var dialogue_text: RichTextLabel = $DialogueFrame/DialogueText
@onready var umbrella_btn: TextureButton = $UmbrellaBtn
@onready var visitor_btn: TextureButton = $WindowClip/Visitor
@onready var reject_btn: Button = $Buttons/RejectBtn
@onready var deliver_btn: Button = $Buttons/DeliverBtn
@onready var status_label: Label = $StatusLabel

func _ready() -> void:
	core = LostFoundCore.new()
	if not core.load_umbrella_case():
		_set_dialogue("（錯誤：無法載入案件。）")
		return
	_walk_in(0)
	_update_buttons()
	if OS.get_environment("LF_SHOT") != "":
		_debug_capture()

# --- 對話框 ---
func _set_dialogue(text: String) -> void:
	dialogue_text.text = text
	dialogue_frame.visible = true

func _hide_dialogue() -> void:
	dialogue_frame.visible = false

# --- 來客水平定位（輸入為螢幕座標，換算成裁剪容器內的相對座標）---
func _set_visitor_x(x: float) -> void:
	visitor_btn.offset_left = x - CLIP_L
	visitor_btn.offset_right = x - CLIP_L + VISITOR_W
	visitor_btn.offset_top = VISITOR_TOP - CLIP_T
	visitor_btn.offset_bottom = VISITOR_BOTTOM - CLIP_T

# 讓索引 idx 的來客從右側走進、停在中央
func _walk_in(idx: int) -> void:
	current_visitor = idx
	visitor_present = true
	visitor_centered = false
	visitor_btn.texture_normal = TEX_VISITOR[idx]
	_set_visitor_x(VISITOR_OFF_R)
	visitor_btn.visible = true
	_hide_dialogue()
	_update_buttons()
	var tween := create_tween()
	tween.tween_method(_set_visitor_x, VISITOR_OFF_R, VISITOR_CENTER_L, WALK_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_visitor_centered)

# 來客走到中央：浮出對話框（問候）、開放互動
func _on_visitor_centered() -> void:
	visitor_centered = true
	_set_dialogue(GREETINGS.pick_random())
	_update_buttons()

# 目前來客向左側離開，結束後執行 callback
func _walk_out(callback: Callable) -> void:
	visitor_centered = false
	_hide_dialogue()
	_update_buttons()
	var tween := create_tween()
	tween.tween_method(_set_visitor_x, VISITOR_CENTER_L, -VISITOR_W, WALK_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(callback)

func _update_buttons() -> void:
	umbrella_btn.disabled = game_over
	var can_interact := not game_over and visitor_present and visitor_centered
	visitor_btn.disabled = not can_interact
	reject_btn.disabled = not can_interact
	deliver_btn.disabled = not can_interact

# 點擊面前的來客 → 詢問
func _on_visitor_pressed() -> void:
	if game_over or not visitor_present or not visitor_centered or core == null:
		return
	_set_dialogue(VISITOR_NAMES[current_visitor] + "：" + core.ask(current_visitor))

# 點擊雨傘 → 撐開／收起循環（純視覺，不切換文字）
func _on_umbrella_pressed() -> void:
	if core == null or game_over:
		return
	umbrella_open = not umbrella_open
	umbrella_btn.texture_normal = TEX_UMBRELLA_OPEN if umbrella_open else TEX_UMBRELLA_CLOSED

# 拒絕目前來客 → 向左離開；下一位從右側走進；若已無人 → 結局「沒人能領」
func _on_reject_pressed() -> void:
	if core == null or game_over or not visitor_present or not visitor_centered:
		return
	var next := current_visitor + 1
	if next >= VISITOR_NAMES.size():
		# 兩位都拒絕了 → 沒有人能領
		game_over = true
		visitor_present = false
		_walk_out(func() -> void:
			visitor_btn.visible = false
			_set_dialogue("兩位來客都失望地離開了。\n雨傘還留在櫃檯上，\n直到最後，也沒有人來領取……")
			status_label.text = "結局：沒人能領"
			_update_buttons()
		)
	else:
		_walk_out(func() -> void:
			_walk_in(next)
		)

# 交付給目前來客 → 來客向左離開，之後顯示結局
func _on_return_pressed() -> void:
	if core == null or game_over or not visitor_present or not visitor_centered:
		return
	var ending := core.return_item(current_visitor)
	var correct := current_visitor == core.correct_owner()
	game_over = true
	_walk_out(func() -> void:
		_set_dialogue(ending)
		status_label.text = "結局：" + ("交對人了" if correct else "交錯人了")
		_update_buttons()
	)

# --- 除錯：截圖驗證版面（設 LF_SHOT 環境變數）---
func _debug_capture() -> void:
	while not visitor_centered:
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var base := OS.get_environment("LF_SHOT")
	img.save_png(base)
	# 第二張：撐開傘
	_on_umbrella_pressed()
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