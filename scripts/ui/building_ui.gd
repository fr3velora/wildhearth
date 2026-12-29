# ==========================================
# building_ui.gd
# UI palette building (tampil saat build mode)
# Dibuat: Tahap 4, 2026-12-29
# ==========================================
extends Control
class_name BuildingUI

var panel: Panel
var list_box: VBoxContainer
var status_label: Label
var bm: BuildingManager
var layer_filter: int = 0  # 0 floor, 1 wall, 2 object

func _ready() -> void:
	add_to_group("game_ui_panel")
	_build()
	visible = false
	await get_tree().process_frame
	bm = get_tree().get_first_node_in_group("building_manager") as BuildingManager
	if bm:
		bm.build_mode_changed.connect(_on_mode)
		_refresh()

func _on_mode(active: bool) -> void:
	visible = active
	if active:
		_refresh()

func _build() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(12, 54)
	size = Vector2(216, 476)

	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	UITheme.style_panel(panel, "walnut")
	add_child(panel)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 10
	root.offset_top = 8
	root.offset_right = -10
	root.offset_bottom = -8
	root.add_theme_constant_override("separation", 4)
	add_child(root)

	root.add_child(UITheme.make_header_label("Building — Abad Pertengahan", 12))
	root.add_child(UITheme.make_divider())

	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 3)
	root.add_child(filters)
	for i in range(3):
		var names := ["Lantai", "Dinding", "Objek"]
		var b := Button.new()
		b.text = names[i]
		UITheme.style_button(b, true)
		var layer_i: int = i
		b.pressed.connect(func():
			layer_filter = layer_i
			_refresh()
		)
		filters.add_child(b)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 150)
	root.add_child(scroll)

	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 4)
	scroll.add_child(list_box)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 3)
	root.add_child(actions)

	var btn_build := Button.new()
	btn_build.text = "Bangun"
	UITheme.style_button(btn_build, true)
	btn_build.pressed.connect(func():
		if bm: bm.set_mode(BuildingManager.Mode.BUILD)
	)
	actions.add_child(btn_build)

	var btn_erase := Button.new()
	btn_erase.icon = UITheme.tex("res://assets/ui/touch/icon_erase.png")
	btn_erase.expand_icon = true
	btn_erase.tooltip_text = "Hapus"
	btn_erase.custom_minimum_size = Vector2(36, 30)
	UITheme.style_button(btn_erase, true)
	btn_erase.pressed.connect(func():
		if bm: bm.set_mode(BuildingManager.Mode.ERASE)
	)
	actions.add_child(btn_erase)

	var btn_rot := Button.new()
	btn_rot.icon = UITheme.tex("res://assets/ui/touch/icon_rotate.png")
	btn_rot.expand_icon = true
	btn_rot.tooltip_text = "Rotasi"
	btn_rot.custom_minimum_size = Vector2(36, 30)
	UITheme.style_button(btn_rot, true)
	btn_rot.pressed.connect(func():
		if bm: bm.rotate_piece()
	)
	actions.add_child(btn_rot)

	var tools_row := HBoxContainer.new()
	tools_row.add_theme_constant_override("separation", 3)
	root.add_child(tools_row)

	var btn_undo := Button.new()
	btn_undo.icon = UITheme.tex("res://assets/ui/touch/icon_undo.png")
	btn_undo.expand_icon = true
	btn_undo.tooltip_text = "Undo"
	btn_undo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_button(btn_undo, true)
	btn_undo.pressed.connect(func():
		if bm: bm.undo()
	)
	tools_row.add_child(btn_undo)

	var btn_redo := Button.new()
	btn_redo.icon = UITheme.tex("res://assets/ui/touch/icon_redo.png")
	btn_redo.expand_icon = true
	btn_redo.tooltip_text = "Redo"
	btn_redo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_button(btn_redo, true)
	btn_redo.pressed.connect(func():
		if bm: bm.redo()
	)
	tools_row.add_child(btn_redo)

	var btn_snap := Button.new()
	btn_snap.icon = UITheme.tex("res://assets/ui/touch/icon_snap.png")
	btn_snap.expand_icon = true
	btn_snap.tooltip_text = "Geser 1/2 petak"
	btn_snap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_button(btn_snap, true)
	btn_snap.pressed.connect(func():
		if bm: bm.half_offset = not bm.half_offset
	)
	tools_row.add_child(btn_snap)

	var btn_free := Button.new()
	btn_free.text = "Bangun Bebas: OFF"
	UITheme.style_button(btn_free, true)
	btn_free.pressed.connect(func():
		if bm:
			bm.free_build = not bm.free_build
			btn_free.text = "Bangun Bebas: ON" if bm.free_build else "Bangun Bebas: OFF"
			_refresh()
	)
	root.add_child(btn_free)

	var btn_close := Button.new()
	btn_close.text = "Selesai Bangun"
	UITheme.style_button(btn_close, true)
	btn_close.pressed.connect(func():
		if bm and bm.build_mode_active:
			bm.toggle_build_mode()
	)
	root.add_child(btn_close)

	status_label = Label.new()
	status_label.text = "Ketuk tanah untuk pasang / hapus.\nGunakan tombol di atas untuk rotasi & undo."
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", UITheme.COL_CREAM)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	root.add_child(status_label)

	var brand := Label.new()
	brand.text = "© fr3velora"
	brand.add_theme_font_size_override("font_size", 10)
	brand.add_theme_color_override("font_color", UITheme.COL_MUTED)
	root.add_child(brand)

func _refresh() -> void:
	for c in list_box.get_children():
		c.queue_free()
	var is_free: bool = bm != null and bm.free_build
	var pieces: Array = BuildCatalog.get_by_layer(layer_filter as BuildPiece.Layer) if is_free else BuildCatalog.get_unlocked_by_layer(layer_filter as BuildPiece.Layer)
	for p in pieces:
		var piece: BuildPiece = p
		var btn := Button.new()
		var cost_txt := " (Bebas)" if is_free else (" (%dx %s)" % [piece.cost_amount, piece.cost_item] if piece.cost_amount > 0 else "")
		btn.text = piece.nama + cost_txt
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		UITheme.style_button(btn)
		var ptex: Texture2D = SpriteAssets.build_tex(piece.id)
		if ptex:
			btn.icon = ptex
			btn.expand_icon = true
		var pid: String = piece.id
		btn.pressed.connect(func():
			if bm:
				bm.set_mode(BuildingManager.Mode.BUILD)
				bm.select_piece(pid)
		)
		list_box.add_child(btn)
