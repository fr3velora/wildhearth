# ==========================================
# crafting_ui.gd
# UI crafting: daftar resep, filter stasiun, progress
# Dibuat: Tahap 3, 2026-12-29
# ==========================================
extends Control
class_name CraftingUI

var panel: Panel
var list_box: VBoxContainer
var detail_label: Label
var progress_bar: ProgressBar
var btn_craft: Button
var btn_cancel: Button
var filter_station: String = "hands"
var player: Player
var crafting: CraftingSystem
var selected_recipe: RecipeData = null
var is_open: bool = false

const STATIONS := ["hands", "workbench", "furnace", "anvil", "millstone", "oven", "cooking_pot", "alchemy", "bonfire", "sawmill"]

func _ready() -> void:
	add_to_group("game_ui_panel")
	add_to_group("crafting_ui")
	_build()
	visible = false
	crafting = CraftingSystem.new()
	add_child(crafting)
	crafting.craft_progress.connect(_on_progress)
	crafting.craft_finished.connect(_on_finished)
	crafting.craft_cancelled.connect(_on_cancelled)

	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as Player
	if player and player.inventory:
		crafting.set_inventory(player.inventory)

func toggle() -> void:
	is_open = not is_open
	visible = is_open
	if is_open:
		# Deteksi stasiun terdekat
		filter_station = _detect_station()
		crafting.set_station(filter_station)
		_refresh_list()

func open_at_station(station: String) -> void:
	filter_station = station
	crafting.set_station(station)
	is_open = true
	visible = true
	_refresh_list()

func _detect_station() -> String:
	if not player:
		return "hands"
	var best := "hands"
	var best_d := 40.0
	for n in get_tree().get_nodes_in_group("craft_station"):
		if n is CraftStation:
			var d: float = player.global_position.distance_to(n.global_position)
			if d < best_d:
				best_d = d
				best = n.get_station_type()
	return best

func _build() -> void:
	set_anchors_preset(Control.PRESET_CENTER)
	position = Vector2(-240, -198)
	size = Vector2(480, 396)

	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	UITheme.style_panel(panel, "carved")
	add_child(panel)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18
	root.offset_top = 14
	root.offset_right = -18
	root.offset_bottom = -14
	root.add_theme_constant_override("separation", 6)
	add_child(root)

	root.add_child(UITheme.make_header_label("Crafting — Wildhearth", 16))
	root.add_child(UITheme.make_divider())

	# Filter buttons (2 baris x 5 kolom agar tidak overflow)
	var filters := GridContainer.new()
	filters.columns = 5
	filters.add_theme_constant_override("h_separation", 4)
	filters.add_theme_constant_override("v_separation", 4)
	root.add_child(filters)
	for s in STATIONS:
		var b := Button.new()
		b.text = s
		b.custom_minimum_size = Vector2(0, 28)
		UITheme.style_button(b, true)
		b.pressed.connect(func():
			filter_station = s
			crafting.set_station(s)
			_refresh_list()
		)
		filters.add_child(b)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 8)
	root.add_child(split)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(220, 180)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(scroll)

	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 4)
	scroll.add_child(list_box)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(190, 0)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	split.add_child(right)

	detail_label = Label.new()
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	detail_label.custom_minimum_size = Vector2(180, 110)
	detail_label.add_theme_color_override("font_color", UITheme.COL_CREAM)
	right.add_child(detail_label)

	progress_bar = ProgressBar.new()
	progress_bar.max_value = 1.0
	progress_bar.value = 0.0
	progress_bar.show_percentage = true
	progress_bar.custom_minimum_size = Vector2(0, 20)
	UITheme.style_bar(progress_bar, "stamina")
	right.add_child(progress_bar)

	btn_craft = Button.new()
	btn_craft.text = "Craft"
	UITheme.style_button(btn_craft)
	btn_craft.pressed.connect(_on_craft)
	right.add_child(btn_craft)

	btn_cancel = Button.new()
	btn_cancel.text = "Batal"
	UITheme.style_button(btn_cancel)
	btn_cancel.pressed.connect(func(): crafting.cancel_craft())
	right.add_child(btn_cancel)

	var close_btn := Button.new()
	close_btn.text = "Tutup"
	UITheme.style_button(close_btn, true)
	close_btn.pressed.connect(toggle)
	right.add_child(close_btn)

	var footer := Label.new()
	footer.text = "© fr3velora  ·  Dekati stasiun untuk resep station"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", UITheme.COL_MUTED)
	root.add_child(footer)

func _refresh_list() -> void:
	for c in list_box.get_children():
		c.queue_free()
	selected_recipe = null
	detail_label.text = "Stasiun: %s\nPilih resep." % filter_station

	var recipes: Array = []
	# Tampilkan hands + stasiun aktif
	for r in RecipeRegistry.get_all():
		if r.station == filter_station or (filter_station == "hands" and r.station == "hands"):
			recipes.append(r)
		elif filter_station != "hands" and r.station == filter_station:
			recipes.append(r)

	# Dedup
	var seen: Dictionary = {}
	for r in recipes:
		if seen.has(r.id):
			continue
		seen[r.id] = true
		var can := crafting.can_craft(r)
		var btn := Button.new()
		var hasil: ItemData = ItemRegistry.get_item(r.hasil_id)
		var nama: String = hasil.nama if hasil else r.hasil_id
		btn.text = nama + (" ✓" if can else " ✗")
		btn.modulate = Color(1, 1, 1) if can else Color(0.6, 0.6, 0.6)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func(): _select(r))
		list_box.add_child(btn)

func _select(r: RecipeData) -> void:
	selected_recipe = r
	var hasil: ItemData = ItemRegistry.get_item(r.hasil_id)
	var lines: PackedStringArray = []
	lines.append("Hasil: %s x%d" % [hasil.nama if hasil else r.hasil_id, r.hasil_jumlah])
	lines.append("Stasiun: %s" % r.station)
	lines.append("Waktu: %.1fs" % r.waktu_craft)
	lines.append("Bahan:")
	for b in r.bahan:
		var idata: ItemData = ItemRegistry.get_item(b.id)
		var have := 0
		if player and player.inventory:
			have = player.inventory.count_item(b.id)
		var nm: String = idata.nama if idata else b.id
		lines.append("  - %s %d/%d" % [nm, have, b.jumlah])
	var can := crafting.can_craft(r)
	lines.append("")
	lines.append("Bisa craft: " + ("Ya" if can else "Tidak"))
	detail_label.text = "\n".join(lines)
	btn_craft.disabled = not can or crafting.is_crafting

func _on_craft() -> void:
	if not selected_recipe:
		return
	if crafting.start_craft(selected_recipe):
		btn_craft.disabled = true
		_refresh_list()

func _on_progress(_id: String, ratio: float) -> void:
	progress_bar.value = ratio

func _on_finished(_id: String, _ok: bool) -> void:
	progress_bar.value = 0.0
	btn_craft.disabled = false
	_refresh_list()
	if player and player.inventory:
		# refresh hotbar via signal already
		pass

func _on_cancelled(_id: String) -> void:
	progress_bar.value = 0.0
	btn_craft.disabled = false
	_refresh_list()
