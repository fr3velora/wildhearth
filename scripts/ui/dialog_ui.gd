# ==========================================
# dialog_ui.gd
# Panel dialog NPC + quest + shop cepat
# Dibuat: Tahap 7, 2026-12-29
# ==========================================
extends CanvasLayer
class_name DialogUI

var panel: Panel
var text_label: Label
var btn_box: HBoxContainer
var portrait_rect: TextureRect
var current_npc: WorldEntity = null
var line_idx: int = 0
var dialog: Dictionary = {}

func _ready() -> void:
	layer = 20
	_build()
	visible = false
	add_to_group("game_ui_panel")
	add_to_group("dialog_ui")

func _build() -> void:
	panel = Panel.new()
	panel.anchor_left = 0.18
	panel.anchor_right = 0.82
	panel.anchor_top = 0.64
	panel.anchor_bottom = 0.95
	UITheme.style_panel(panel, "carved")
	add_child(panel)

	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 18
	h.offset_top = 14
	h.offset_right = -18
	h.offset_bottom = -14
	h.add_theme_constant_override("separation", 12)
	panel.add_child(h)

	var frame := Panel.new()
	frame.custom_minimum_size = Vector2(96, 96)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UITheme.style_panel(frame, "avatar")
	h.add_child(frame)

	portrait_rect = TextureRect.new()
	portrait_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_rect.offset_left = 12
	portrait_rect.offset_top = 12
	portrait_rect.offset_right = -12
	portrait_rect.offset_bottom = -12
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.add_child(portrait_rect)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	h.add_child(v)

	text_label = Label.new()
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_label.add_theme_font_size_override("font_size", 14)
	text_label.add_theme_color_override("font_color", UITheme.COL_CREAM)
	v.add_child(text_label)

	btn_box = HBoxContainer.new()
	btn_box.add_theme_constant_override("separation", 8)
	v.add_child(btn_box)

func open_for(npc: WorldEntity) -> void:
	if not npc or not npc.data:
		return
	current_npc = npc
	dialog = DialogSystem.get_dialog(npc.data.dialog_id)
	if portrait_rect:
		portrait_rect.texture = SpriteAssets.entity_tex(npc.data.id)
	line_idx = 0
	visible = true
	# Progress quest tulang dari inventory
	var inv := _get_inv()
	if inv and npc.data.dialog_id == "npc_reruntuhan":
		var bones: int = inv.count_item("tulang")
		var q: Dictionary = DialogSystem.get_quest("q_bones")
		if q.get("status") == "active" and bones > 0:
			DialogSystem.add_quest_progress("q_bones", mini(bones, 3 - int(q.get("progress", 0))))
	_show_line()
	AchievementSystem.add_progress("talk_npc")
	AudioManager.on_event("npc")

func _show_line() -> void:
	for c in btn_box.get_children():
		c.queue_free()
	var lines: Array = dialog.get("lines", [])
	if line_idx >= lines.size():
		_show_actions()
		return
	var line: Dictionary = lines[line_idx]
	text_label.text = "%s:\n%s" % [current_npc.data.nama if current_npc else "?", line.get("text", "...")]
	var next_btn := Button.new()
	next_btn.text = "Lanjut"
	UITheme.style_button(next_btn)
	next_btn.pressed.connect(func():
		line_idx += 1
		_show_line()
	)
	btn_box.add_child(next_btn)
	var close_btn := Button.new()
	close_btn.text = "Tutup"
	UITheme.style_button(close_btn)
	close_btn.pressed.connect(close)
	btn_box.add_child(close_btn)

func _show_actions() -> void:
	text_label.text = "Apa yang ingin kamu lakukan?"
	if dialog.get("open_shop", false) and current_npc and current_npc.data.shop_id != "":
		var shop_btn := Button.new()
		shop_btn.text = "Buka toko"
		shop_btn.icon = UITheme.icon("coin")
		shop_btn.expand_icon = true
		UITheme.style_button(shop_btn)
		shop_btn.pressed.connect(_open_shop)
		btn_box.add_child(shop_btn)
	var qid: String = dialog.get("quest_offer", "")
	if qid != "":
		var q: Dictionary = DialogSystem.get_quest(qid)
		if q.get("status") == "available":
			var qb := Button.new()
			qb.text = "Terima quest: " + str(q.get("title", qid))
			qb.icon = UITheme.icon("quest")
			qb.expand_icon = true
			UITheme.style_button(qb)
			qb.pressed.connect(func():
				DialogSystem.start_quest(qid)
				close()
			)
			btn_box.add_child(qb)
		elif q.get("status") == "complete":
			var cb := Button.new()
			cb.text = "Ambil hadiah quest"
			cb.icon = UITheme.icon("star")
			cb.expand_icon = true
			UITheme.style_button(cb)
			cb.pressed.connect(func():
				var inv = _get_inv()
				DialogSystem.claim_quest(qid, inv)
				close()
			)
			btn_box.add_child(cb)
	var close_btn := Button.new()
	close_btn.text = "Tutup"
	UITheme.style_button(close_btn)
	close_btn.pressed.connect(close)
	btn_box.add_child(close_btn)

func _open_shop() -> void:
	var inv := _get_inv()
	if not inv or not current_npc:
		return
	var shop_id: String = current_npc.data.shop_id
	text_label.text = "Toko: ketuk item untuk beli (butuh koin).\nJual cepat: 1 kayu."
	for c in btn_box.get_children():
		c.queue_free()
	var shop: Dictionary = ShopSystem.get_shop(shop_id)
	for e in shop.get("buy", []):
		var b := Button.new()
		b.text = "%s (%d koin)" % [e.id, e.price]
		var itex := SpriteAssets.item_tex(e.id)
		if itex:
			b.icon = itex
			b.expand_icon = true
		UITheme.style_button(b)
		var iid: String = e.id
		b.pressed.connect(func():
			ShopSystem.buy(shop_id, iid, inv)
		)
		btn_box.add_child(b)
	var sell_b := Button.new()
	sell_b.text = "Jual 1 kayu"
	UITheme.style_button(sell_b, true)
	sell_b.pressed.connect(func():
		ShopSystem.sell(shop_id, "kayu", inv)
	)
	btn_box.add_child(sell_b)
	var back := Button.new()
	back.text = "Tutup"
	UITheme.style_button(back)
	back.pressed.connect(close)
	btn_box.add_child(back)

func close() -> void:
	visible = false
	current_npc = null

func _get_inv() -> PlayerInventory:
	var p = get_tree().get_first_node_in_group("player")
	if p and p is Player:
		return p.inventory
	return null
