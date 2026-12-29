# ==========================================
# inventory_ui.gd
# Panel inventory grid (toggle dengan I)
# Dibuat: Tahap 2, 2026-12-29
# ==========================================
extends Control
class_name InventoryUI

var panel: Panel
var grid: GridContainer
var slot_uis: Array = []
var player: Player
var visible_inv: bool = false

func _ready() -> void:
	add_to_group("game_ui_panel")
	add_to_group("inventory_ui")
	_build()
	visible = false
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as Player
	if player and player.inventory:
		player.inventory.inventory_changed.connect(refresh)

func toggle() -> void:
	visible_inv = not visible_inv
	visible = visible_inv
	if visible_inv:
		refresh()

func _build() -> void:
	set_anchors_preset(Control.PRESET_CENTER)
	position = Vector2(-200, -184)
	size = Vector2(400, 368)

	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	UITheme.style_panel(panel, "carved")
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 18
	vbox.offset_top = 16
	vbox.offset_right = -18
	vbox.offset_bottom = -16
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)

	var title := UITheme.make_header_label("Inventory — Wildhearth", 16)
	vbox.add_child(title)
	vbox.add_child(UITheme.make_divider())

	grid = GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(grid)

	slot_uis.clear()
	for i in range(PlayerInventory.GRID_SIZE):
		var s := Panel.new()
		s.custom_minimum_size = Vector2(44, 44)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.add_theme_stylebox_override("panel", UITheme.slot_style(false, 48))

		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.custom_minimum_size = Vector2(30, 30)
		icon.size = Vector2(30, 30)
		icon.position = Vector2(7, 7)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.add_child(icon)

		var amt := Label.new()
		amt.name = "Amount"
		amt.position = Vector2(2, 27)
		amt.size = Vector2(39, 14)
		amt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		amt.add_theme_font_size_override("font_size", 10)
		amt.add_theme_color_override("font_color", UITheme.COL_GOLD)
		amt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		s.add_child(amt)

		grid.add_child(s)
		slot_uis.append(s)

	var close_btn := Button.new()
	close_btn.text = "Tutup"
	close_btn.custom_minimum_size = Vector2(140, 32)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UITheme.style_button(close_btn, true)
	close_btn.pressed.connect(toggle)
	vbox.add_child(close_btn)

	var footer := Label.new()
	footer.text = "© fr3velora"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", UITheme.COL_MUTED)
	vbox.add_child(footer)

func refresh() -> void:
	if not player or not player.inventory:
		return
	var inv: PlayerInventory = player.inventory
	for i in range(PlayerInventory.GRID_SIZE):
		var ui: Panel = slot_uis[i]
		var icon: TextureRect = ui.get_node("Icon")
		var amt: Label = ui.get_node("Amount")
		var s = inv.get_slot(i)
		if s == null:
			icon.texture = null
			icon.modulate = Color(1, 1, 1, 0)
			amt.text = ""
		else:
			var tex: Texture2D = SpriteAssets.item_tex(s.id)
			if tex:
				icon.texture = tex
				icon.modulate = Color.WHITE
			else:
				icon.texture = null
				var data := ItemRegistry.get_item(s.id)
				# fallback: tinted slot bg via modulate on empty texture - show color panel
				icon.modulate = data.color if data else Color.WHITE
			amt.text = str(s.amount) if s.amount > 1 else ""
