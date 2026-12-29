# ==========================================
# pause_menu.gd
# Pause: resume, settings, save, quit ke menu
# Dibuat: polish pre-11, 2026-12-29
# ==========================================
extends CanvasLayer
class_name PauseMenu

var panel: Panel

func _ready() -> void:
	layer = 30
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("pause_menu")
	add_to_group("game_ui_panel")
	_build()

func _build() -> void:
	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(300, 356)
	panel.size = Vector2(300, 356)
	panel.position = Vector2(-150, -178)
	UITheme.style_panel(panel, "carved")
	add_child(panel)

	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 24
	v.offset_right = -24
	v.offset_top = 20
	v.offset_bottom = -18
	v.add_theme_constant_override("separation", 7)
	panel.add_child(v)

	v.add_child(UITheme.make_header_label("Pause", 22))
	v.add_child(UITheme.make_divider())

	var items: Array = [
		["Lanjut", "play", _on_resume],
		["Settings", "gear", _on_settings],
		["%s" % Loc.t("achievement"), "star", _on_achievements],
		["Simpan", "tick", _on_save],
		["Muat Save", "restart", _on_load],
		["Ke Main Menu", "home", _on_main_menu],
	]
	for item in items:
		var b := Button.new()
		b.text = item[0]
		b.icon = UITheme.icon(item[1])
		b.expand_icon = true
		b.custom_minimum_size = Vector2(0, 36)
		UITheme.style_button(b)
		b.pressed.connect(item[2])
		v.add_child(b)

	var brand := Label.new()
	brand.text = "© fr3velora"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_color_override("font_color", UITheme.COL_MUTED)
	brand.add_theme_font_size_override("font_size", 11)
	v.add_child(brand)

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func open() -> void:
	visible = true
	get_tree().paused = true
	AudioManager.on_event("ui")

func close() -> void:
	visible = false
	get_tree().paused = false

func _on_resume() -> void:
	close()

func _on_settings() -> void:
	close()
	var s = get_tree().get_first_node_in_group("settings_ui")
	if s and s.has_method("open"):
		s.open()

func _on_achievements() -> void:
	var a = get_tree().get_first_node_in_group("achievement_ui")
	if a and a.has_method("toggle_list"):
		a.toggle_list()

func _on_save() -> void:
	var p = get_tree().get_first_node_in_group("player")
	if p and p.has_method("perform_save"):
		p.perform_save()

func _on_load() -> void:
	var p = get_tree().get_first_node_in_group("player")
	if p and p.has_method("perform_load"):
		p.perform_load()
	close()

func _on_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
