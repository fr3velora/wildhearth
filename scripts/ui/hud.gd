# ==========================================
# hud.gd
# HUD Wildbound Fantasy Pixel UI:
# - Kanan atas: Minimap bulat (di MinimapUI) + Jam & FPS di sebelah kirinya
# - Kanan atas bawah minimap: tombol cepat (Craft, Bangun, Peta, Pause)
# - Bawah tengah: Hotbar 8 slot + tombol Tas/Inventory di sebelah kanannya
# - Atas hotbar (ala Minecraft Java): HP & Stamina di kiri, Hunger & Energy di kanan
# - Kontrol sentuh pixel-art: Joystick kiri bawah + tombol Aksi/Lari/Makan/Ikan kanan bawah
# ==========================================
extends Control

var player: Player
var stats: PlayerStats

var hp_bar: ProgressBar
var stamina_bar: ProgressBar
var hunger_bar: ProgressBar
var energy_bar: ProgressBar
var hp_val_label: Label
var time_label: Label
var date_label: Label
var season_label: Label
var fps_label: Label
var chunk_label: Label
var branding_label: Label
var hotbar_container: HBoxContainer
var hotbar_slots: Array = []
var inv_label: Label

# Kontrol layar sentuh (selalu tampil saat gameplay normal)
var controls_root: Control
var joystick: VirtualJoystick
var btn_action: TouchActionButton
var btn_sprint: TouchActionButton
var btn_eat: TouchActionButton
var btn_fish: TouchActionButton
var _fps_accum: float = 0.0

func _ready() -> void:
	add_to_group("game_hud")
	_build_ui()
	_build_touch_controls()
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as Player
	if not player:
		var world := get_parent().get_parent()
		if world:
			player = world.get_node_or_null("Player") as Player

	if player and player.stats:
		stats = player.stats
		stats.hp_changed.connect(_on_hp_changed)
		stats.stamina_changed.connect(_on_stamina_changed)
		stats.hunger_changed.connect(_on_hunger_changed)
		stats.energy_changed.connect(_on_energy_changed)
		_on_hp_changed(stats.hp, PlayerStats.MAX_HP)
		_on_stamina_changed(stats.stamina, PlayerStats.MAX_STAMINA)
		_on_hunger_changed(stats.hunger, PlayerStats.MAX_HUNGER)
		_on_energy_changed(stats.energy, PlayerStats.MAX_ENERGY)

	if TimeSync:
		TimeSync.time_updated.connect(_on_time_updated)
		_on_time_updated(TimeSync.current_hour, TimeSync.current_minute, TimeSync.current_second)

	if player and player.inventory:
		player.inventory.inventory_changed.connect(_refresh_hotbar)
		player.inventory.hotbar_changed.connect(func(_s): _refresh_hotbar())
		player.inventory.item_picked.connect(_on_item_picked)
		_refresh_hotbar()

	apply_controls_opacity(GameSettings.controls_opacity if GameSettings else 0.85)

func _build_touch_controls() -> void:
	controls_root = Control.new()
	controls_root.name = "TouchControls"
	controls_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	controls_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(controls_root)

	# Virtual Joystick pixel-art (kiri bawah)
	joystick = VirtualJoystick.new()
	joystick.name = "VirtualJoystick"
	joystick.anchor_left = 0.0
	joystick.anchor_right = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 28
	joystick.offset_right = 172
	joystick.offset_top = -172
	joystick.offset_bottom = -28
	controls_root.add_child(joystick)

	# Tombol Aksi Utama (kanan bawah — Interaksi / Tambang / Serang / Bicara / Bertani)
	btn_action = TouchActionButton.new()
	btn_action.name = "BtnAction"
	btn_action.setup("res://assets/ui/touch/icon_action.png", 78.0, true, false, "Aksi")
	btn_action.anchor_left = 1.0
	btn_action.anchor_right = 1.0
	btn_action.anchor_top = 1.0
	btn_action.anchor_bottom = 1.0
	btn_action.offset_left = -106
	btn_action.offset_right = -28
	btn_action.offset_top = -114
	btn_action.offset_bottom = -36
	btn_action.pressed.connect(func():
		if player:
			player.perform_primary_action()
	)
	controls_root.add_child(btn_action)

	# Tombol Lari / Sprint ON-OFF (sebelah kiri tombol Aksi)
	btn_sprint = TouchActionButton.new()
	btn_sprint.name = "BtnSprint"
	btn_sprint.setup("res://assets/ui/touch/icon_sprint.png", 54.0, false, true, "Lari")
	btn_sprint.anchor_left = 1.0
	btn_sprint.anchor_right = 1.0
	btn_sprint.anchor_top = 1.0
	btn_sprint.anchor_bottom = 1.0
	btn_sprint.offset_left = -180
	btn_sprint.offset_right = -126
	btn_sprint.offset_top = -88
	btn_sprint.offset_bottom = -34
	btn_sprint.toggled_state.connect(func(active: bool):
		if player:
			player.set_sprint_toggled(active)
	)
	controls_root.add_child(btn_sprint)

	# Tombol Makan (kiri atas tombol Aksi)
	btn_eat = TouchActionButton.new()
	btn_eat.name = "BtnEat"
	btn_eat.setup("res://assets/ui/touch/icon_eat.png", 50.0, false, false, "Makan")
	btn_eat.anchor_left = 1.0
	btn_eat.anchor_right = 1.0
	btn_eat.anchor_top = 1.0
	btn_eat.anchor_bottom = 1.0
	btn_eat.offset_left = -168
	btn_eat.offset_right = -118
	btn_eat.offset_top = -164
	btn_eat.offset_bottom = -114
	btn_eat.pressed.connect(func():
		if player:
			player.perform_eat()
	)
	controls_root.add_child(btn_eat)

	# Tombol Mancing (atas tombol Aksi)
	btn_fish = TouchActionButton.new()
	btn_fish.name = "BtnFish"
	btn_fish.setup("res://assets/ui/touch/icon_fish.png", 50.0, false, false, "Ikan")
	btn_fish.anchor_left = 1.0
	btn_fish.anchor_right = 1.0
	btn_fish.anchor_top = 1.0
	btn_fish.anchor_bottom = 1.0
	btn_fish.offset_left = -92
	btn_fish.offset_right = -42
	btn_fish.offset_top = -186
	btn_fish.offset_bottom = -136
	btn_fish.pressed.connect(func():
		if player:
			player.perform_fish()
	)
	controls_root.add_child(btn_fish)

func apply_controls_opacity(alpha: float) -> void:
	if controls_root:
		controls_root.modulate.a = clampf(alpha, 0.35, 1.0)

func _make_badge_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.12, 0.10, 0.72)
	sb.border_color = Color(0.78, 0.67, 0.45, 0.80)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb

func _build_ui() -> void:
	# Kiri atas: badge ringkas cuaca & chunk (rapi, tidak menutupi layar)
	var weather_badge := PanelContainer.new()
	weather_badge.position = Vector2(12, 12)
	weather_badge.add_theme_stylebox_override("panel", _make_badge_style())
	add_child(weather_badge)

	chunk_label = Label.new()
	chunk_label.text = "Cuaca: -"
	chunk_label.add_theme_font_size_override("font_size", 11)
	chunk_label.add_theme_color_override("font_color", UITheme.COL_CREAM)
	chunk_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	chunk_label.add_theme_constant_override("shadow_offset_y", 1)
	weather_badge.add_child(chunk_label)

	# Notifikasi pickup item tepat di bawah badge cuaca
	inv_label = Label.new()
	inv_label.position = Vector2(14, 46)
	inv_label.add_theme_font_size_override("font_size", 12)
	inv_label.add_theme_color_override("font_color", UITheme.COL_GOLD)
	inv_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	inv_label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(inv_label)

	# Jam, Tanggal, Musim, dan FPS di SEBELAH KIRI minimap bulat (tanpa kotak jam besar)
	var info_strip := PanelContainer.new()
	info_strip.anchor_left = 1.0
	info_strip.anchor_right = 1.0
	info_strip.anchor_top = 0.0
	info_strip.anchor_bottom = 0.0
	info_strip.offset_left = -280
	info_strip.offset_right = -142
	info_strip.offset_top = 18
	info_strip.offset_bottom = 104
	info_strip.add_theme_stylebox_override("panel", _make_badge_style())
	add_child(info_strip)

	var time_box := VBoxContainer.new()
	time_box.alignment = BoxContainer.ALIGNMENT_CENTER
	time_box.add_theme_constant_override("separation", 1)
	info_strip.add_child(time_box)

	var clk_row := HBoxContainer.new()
	clk_row.alignment = BoxContainer.ALIGNMENT_END
	clk_row.add_theme_constant_override("separation", 5)
	time_box.add_child(clk_row)
	clk_row.add_child(UITheme.make_icon_rect("clock", Vector2(18, 18)))
	time_label = Label.new()
	time_label.text = "00:00"
	time_label.add_theme_font_size_override("font_size", 19)
	time_label.add_theme_color_override("font_color", UITheme.COL_GOLD)
	time_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	time_label.add_theme_constant_override("shadow_offset_y", 1)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clk_row.add_child(time_label)

	var date_row := HBoxContainer.new()
	date_row.alignment = BoxContainer.ALIGNMENT_END
	date_row.add_theme_constant_override("separation", 4)
	time_box.add_child(date_row)
	date_row.add_child(UITheme.make_icon_rect("calendar", Vector2(12, 12)))
	date_label = Label.new()
	date_label.text = ""
	date_label.add_theme_font_size_override("font_size", 10)
	date_label.add_theme_color_override("font_color", UITheme.COL_CREAM)
	date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	date_row.add_child(date_label)

	season_label = Label.new()
	season_label.text = ""
	season_label.add_theme_font_size_override("font_size", 9)
	season_label.add_theme_color_override("font_color", UITheme.COL_MUTED)
	season_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_box.add_child(season_label)

	# FPS tepat di bawah jam
	fps_label = Label.new()
	fps_label.text = "FPS: 60"
	fps_label.add_theme_font_size_override("font_size", 11)
	fps_label.add_theme_color_override("font_color", Color(0.55, 0.92, 0.52))
	fps_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	fps_label.add_theme_constant_override("shadow_offset_y", 1)
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_box.add_child(fps_label)

	# Tombol menu cepat rapi tepat di bawah area jam & minimap bulat (Craft, Bangun, Peta, Pause)
	# Catatan: tombol Tas/Inventory sudah dipindah ke sebelah KANAN hotbar bawah tengah
	var quick_row := HBoxContainer.new()
	quick_row.anchor_left = 1.0
	quick_row.anchor_right = 1.0
	quick_row.anchor_top = 0.0
	quick_row.anchor_bottom = 0.0
	quick_row.offset_left = -180
	quick_row.offset_right = -12
	quick_row.offset_top = 140
	quick_row.offset_bottom = 178
	quick_row.alignment = BoxContainer.ALIGNMENT_END
	quick_row.add_theme_constant_override("separation", 5)
	add_child(quick_row)

	var _toggle_crafting := func(): _call_group_method("crafting_ui", "toggle")
	var _toggle_build := func(): _call_group_method("building_manager", "toggle_build_mode")
	var _toggle_map := func():
		TutorialSystem.complete("map")
		_call_group_method("world_map_ui", "toggle")
	var _toggle_pause := func(): _call_group_method("pause_menu", "toggle")

	for entry in [
		["res://assets/ui/touch/icon_craft.png", "Craft", _toggle_crafting],
		["res://assets/ui/touch/icon_build.png", "Bangun", _toggle_build],
		["res://assets/ui/touch/icon_map.png", "Peta", _toggle_map],
		["res://assets/ui/touch/icon_pause.png", "Pause", _toggle_pause],
	]:
		var qb := Button.new()
		qb.custom_minimum_size = Vector2(38, 38)
		qb.tooltip_text = entry[1]
		qb.icon = UITheme.tex(entry[0])
		qb.expand_icon = true
		qb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		UITheme.style_button(qb)
		qb.pressed.connect(entry[2])
		quick_row.add_child(qb)

	# =========================================================
	# Bar Survival ala Minecraft Java tepat di ATAS HOTBAR
	# Kiri atas hotbar: Darah (HP) + Stamina
	# Kanan atas hotbar: Lapar (Hunger) + Energi (Energy)
	# =========================================================
	var bars_left := VBoxContainer.new()
	bars_left.anchor_left = 0.5
	bars_left.anchor_right = 0.5
	bars_left.anchor_top = 1.0
	bars_left.anchor_bottom = 1.0
	bars_left.offset_left = -214
	bars_left.offset_right = -6
	bars_left.offset_top = -132
	bars_left.offset_bottom = -89
	bars_left.alignment = BoxContainer.ALIGNMENT_END
	bars_left.add_theme_constant_override("separation", 3)
	bars_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bars_left)

	stamina_bar = _make_bar_row(bars_left, "stamina", UITheme.icon("heal"), "Stamina", false, false)
	hp_bar = _make_bar_row(bars_left, "hp", UITheme.icon("heart"), "Darah (HP)", false, true)

	var bars_right := VBoxContainer.new()
	bars_right.anchor_left = 0.5
	bars_right.anchor_right = 0.5
	bars_right.anchor_top = 1.0
	bars_right.anchor_bottom = 1.0
	bars_right.offset_left = 6
	bars_right.offset_right = 214
	bars_right.offset_top = -132
	bars_right.offset_bottom = -89
	bars_right.alignment = BoxContainer.ALIGNMENT_END
	bars_right.add_theme_constant_override("separation", 3)
	bars_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bars_right)

	energy_bar = _make_bar_row(bars_right, "energy", UITheme.icon("energy"), "Energy", true, false)
	hunger_bar = _make_bar_row(bars_right, "hunger", UITheme.tex("res://assets/ui/touch/icon_eat.png"), "Hunger", true, false)

	# Hotbar (8 slot) bawah tengah dengan Wildbound slot frame
	var hotbar_bg := Panel.new()
	hotbar_bg.anchor_left = 0.5
	hotbar_bg.anchor_right = 0.5
	hotbar_bg.anchor_top = 1.0
	hotbar_bg.anchor_bottom = 1.0
	hotbar_bg.offset_left = -214
	hotbar_bg.offset_right = 214
	hotbar_bg.offset_top = -84
	hotbar_bg.offset_bottom = -24
	UITheme.style_panel(hotbar_bg, "oak")
	add_child(hotbar_bg)

	hotbar_container = HBoxContainer.new()
	hotbar_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	hotbar_container.offset_left = 8
	hotbar_container.offset_right = -8
	hotbar_container.offset_top = 6
	hotbar_container.offset_bottom = -6
	hotbar_container.alignment = BoxContainer.ALIGNMENT_CENTER
	hotbar_container.add_theme_constant_override("separation", 4)
	hotbar_bg.add_child(hotbar_container)

	hotbar_slots.clear()
	for i in range(8):
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(48, 48)
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot.add_theme_stylebox_override("panel", UITheme.slot_style(false, 48))

		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.custom_minimum_size = Vector2(32, 32)
		icon.size = Vector2(32, 32)
		icon.position = Vector2(8, 8)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)

		var amt := Label.new()
		amt.name = "Amount"
		amt.position = Vector2(4, 29)
		amt.size = Vector2(40, 14)
		amt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		amt.add_theme_font_size_override("font_size", 10)
		amt.add_theme_color_override("font_color", UITheme.COL_GOLD)
		amt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		slot.add_child(amt)

		# Ketuk / klik slot untuk memilih
		var slot_idx := i
		slot.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				if player and player.inventory:
					player.inventory.select_hotbar(slot_idx)
					TutorialSystem.complete("inventory")
		)

		hotbar_container.add_child(slot)
		hotbar_slots.append(slot)

	# Tombol Inventory (Tas) tepat di sebelah KANAN kotak hotbar (bukan di kiri / atas lagi)
	var btn_inv := Button.new()
	btn_inv.name = "BtnInventory"
	btn_inv.tooltip_text = "Inventory (Tas)"
	btn_inv.icon = UITheme.tex("res://assets/ui/touch/icon_bag.png")
	btn_inv.expand_icon = true
	btn_inv.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn_inv.anchor_left = 0.5
	btn_inv.anchor_right = 0.5
	btn_inv.anchor_top = 1.0
	btn_inv.anchor_bottom = 1.0
	btn_inv.offset_left = 222
	btn_inv.offset_right = 276
	btn_inv.offset_top = -81
	btn_inv.offset_bottom = -27
	UITheme.style_button(btn_inv)
	btn_inv.pressed.connect(func():
		TutorialSystem.complete("inventory")
		_call_group_method("inventory_ui", "toggle")
	)
	add_child(btn_inv)

	# Branding footer
	branding_label = Label.new()
	branding_label.text = "Wildhearth — © fr3velora"
	branding_label.anchor_left = 0.0
	branding_label.anchor_right = 1.0
	branding_label.anchor_top = 1.0
	branding_label.anchor_bottom = 1.0
	branding_label.offset_left = 0
	branding_label.offset_right = 0
	branding_label.offset_top = -20
	branding_label.offset_bottom = -2
	branding_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	branding_label.add_theme_font_size_override("font_size", 10)
	branding_label.add_theme_color_override("font_color", UITheme.COL_MUTED)
	branding_label.modulate = Color(1, 1, 1, 0.55)
	add_child(branding_label)

func _make_bar_row(parent: VBoxContainer, kind: String, icon_tex: Texture2D, tooltip: String, icon_on_right: bool = false, show_hp_text: bool = false) -> ProgressBar:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)

	var ic := TextureRect.new()
	ic.texture = icon_tex
	ic.custom_minimum_size = Vector2(16, 16)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bar := ProgressBar.new()
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(140, 16 if show_hp_text else 14)
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	bar.tooltip_text = tooltip
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.style_bar(bar, kind)

	if show_hp_text:
		hp_val_label = Label.new()
		hp_val_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		hp_val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hp_val_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hp_val_label.text = "100/100"
		hp_val_label.add_theme_font_size_override("font_size", 9)
		hp_val_label.add_theme_color_override("font_color", Color(1, 0.98, 0.92))
		hp_val_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
		hp_val_label.add_theme_constant_override("shadow_offset_y", 1)
		hp_val_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(hp_val_label)

	if icon_on_right:
		row.add_child(bar)
		row.add_child(ic)
	else:
		row.add_child(ic)
		row.add_child(bar)
	return bar

func _call_group_method(group_name: String, method_name: String) -> void:
	var n := get_tree().get_first_node_in_group(group_name)
	if n and n.has_method(method_name):
		n.call(method_name)

func _is_blocking_ui_open() -> bool:
	for n in get_tree().get_nodes_in_group("game_ui_panel"):
		if n is BuildingUI:
			continue
		if n is Control and n.visible:
			return true
		if n is CanvasLayer and n.visible:
			return true
	return false

func _process(delta: float) -> void:
	var modal_open := _is_blocking_ui_open()
	var bm = get_tree().get_first_node_in_group("building_manager")
	var build_open: bool = bm != null and bool(bm.get("build_mode_active"))
	if controls_root:
		controls_root.visible = not modal_open
	for ab in [btn_action, btn_sprint, btn_eat, btn_fish]:
		if ab:
			ab.visible = (not modal_open) and (not build_open)

	# Update FPS (tiap 0.25 detik agar angka nyaman dibaca)
	_fps_accum += delta
	if _fps_accum >= 0.25 and fps_label:
		_fps_accum = 0.0
		var fps := Engine.get_frames_per_second()
		fps_label.text = "FPS: %d" % fps
		if fps >= 50:
			fps_label.add_theme_color_override("font_color", Color(0.55, 0.92, 0.52))
		elif fps >= 30:
			fps_label.add_theme_color_override("font_color", UITheme.COL_GOLD)
		else:
			fps_label.add_theme_color_override("font_color", Color(0.95, 0.42, 0.36))

	if chunk_label:
		chunk_label.text = "Cuaca: %s" % WeatherSystem.get_weather_name()
	var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	if not cm:
		var world := get_parent().get_parent()
		if world:
			cm = world.get_node_or_null("ChunkManager") as ChunkManager
	if cm and chunk_label:
		chunk_label.text = "Cuaca: %s | Chunks: %d" % [WeatherSystem.get_weather_name(), cm.get_active_count()]

func _on_hp_changed(current: float, max_val: float) -> void:
	if hp_bar:
		hp_bar.max_value = max_val
		hp_bar.value = current
	if hp_val_label:
		hp_val_label.text = "%d/%d" % [int(round(current)), int(round(max_val))]

func _on_stamina_changed(current: float, max_val: float) -> void:
	if stamina_bar:
		stamina_bar.max_value = max_val
		stamina_bar.value = current

func _on_hunger_changed(current: float, max_val: float) -> void:
	if hunger_bar:
		hunger_bar.max_value = max_val
		hunger_bar.value = current

func _on_energy_changed(current: float, max_val: float) -> void:
	if energy_bar:
		energy_bar.max_value = max_val
		energy_bar.value = current

func _on_time_updated(hour: int, minute: int, _second: int) -> void:
	if time_label:
		time_label.text = "%02d:%02d" % [hour, minute]
	if date_label and TimeSync:
		date_label.text = TimeSync.get_date_string(GameSettings.language if GameSettings else "id")
	if season_label and TimeSync:
		season_label.text = TimeSync.get_season_name(GameSettings.language if GameSettings else "id")

func _refresh_hotbar() -> void:
	if not player or not player.inventory:
		return
	var inv: PlayerInventory = player.inventory
	for i in range(8):
		var slot: Panel = hotbar_slots[i]
		var icon: TextureRect = slot.get_node("Icon")
		var amt: Label = slot.get_node("Amount")
		var s = inv.get_slot(i)
		slot.add_theme_stylebox_override("panel", UITheme.slot_style(i == inv.hotbar_selected, 48))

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
				var data: ItemData = ItemRegistry.get_item(s.id)
				icon.modulate = data.color if data else Color.WHITE
			amt.text = str(s.amount) if s.amount > 1 else ""

func _on_item_picked(item_id: String, amount: int) -> void:
	if inv_label:
		var data: ItemData = ItemRegistry.get_item(item_id)
		var nama: String = data.nama if data else item_id
		inv_label.text = "+%d %s" % [amount, nama]
		var tw := create_tween()
		inv_label.modulate.a = 1.0
		tw.tween_property(inv_label, "modulate:a", 0.0, 2.0)
