# ==========================================
# main_menu.gd
# Main Menu dengan branding Wildhearth + Wildbound Fantasy UI
# ==========================================
extends Control

var settings_ui: SettingsUI

func _ready() -> void:
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	_build_ui()

func _build_ui() -> void:
	# Backdrop pixel-art hutan malam dengan ksatria & api unggun
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = UITheme.tex("res://assets/ui/menu_backdrop.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg)

	# Panel tengah gaya CarvedWood Wildbound
	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.size = Vector2(380, 420)
	panel.position = Vector2(-190, -210)
	UITheme.style_panel(panel, "carved")
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 28
	vbox.offset_right = -28
	vbox.offset_top = 22
	vbox.offset_bottom = -20
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	# Emblem atas
	var badge := TextureRect.new()
	badge.texture = UITheme.icon("badge_1")
	badge.custom_minimum_size = Vector2(44, 44)
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vbox.add_child(badge)

	vbox.add_child(UITheme.make_header_label("WILDHEARTH", 40))

	var subtitle := Label.new()
	subtitle.text = "Survival-Mining Pixel Art Dunia Tanpa Batas"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", UITheme.COL_CREAM)
	vbox.add_child(subtitle)

	vbox.add_child(UITheme.make_divider())

	var btn_new := _make_button(Loc.t("menu_new"), "play")
	btn_new.pressed.connect(_on_new_game)
	vbox.add_child(btn_new)

	var btn_continue := _make_button(Loc.t("menu_continue"), "restart")
	btn_continue.disabled = not SaveSystem.has_save()
	btn_continue.tooltip_text = "Muat save terakhir" if SaveSystem.has_save() else "Belum ada save"
	btn_continue.pressed.connect(_on_continue)
	vbox.add_child(btn_continue)

	var btn_settings := _make_button(Loc.t("menu_settings"), "gear")
	btn_settings.pressed.connect(_on_settings)
	vbox.add_child(btn_settings)

	var btn_quit := _make_button(Loc.t("menu_quit"), "cross")
	btn_quit.pressed.connect(_on_quit)
	vbox.add_child(btn_quit)

	# Footer branding di bawah layar
	var footer := Label.new()
	footer.text = "Created by © fr3velora  ·  v1.0.0"
	footer.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	footer.position = Vector2(0, -28)
	footer.size = Vector2(0, 22)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", UITheme.COL_CREAM)
	footer.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	footer.add_theme_constant_override("shadow_offset_y", 1)
	add_child(footer)

	# Panel jam pixel pojok kanan atas di menu utama
	if TimeSync:
		var clk_panel := Panel.new()
		clk_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		clk_panel.size = Vector2(148, 44)
		clk_panel.position = Vector2(-160, 12)
		UITheme.style_panel(clk_panel, "walnut")
		add_child(clk_panel)
		var clk_h := HBoxContainer.new()
		clk_h.set_anchors_preset(Control.PRESET_FULL_RECT)
		clk_h.offset_left = 10
		clk_h.offset_right = -10
		clk_h.alignment = BoxContainer.ALIGNMENT_CENTER
		clk_h.add_theme_constant_override("separation", 8)
		clk_panel.add_child(clk_h)
		clk_h.add_child(UITheme.make_icon_rect("clock", Vector2(22, 22)))
		var clk_lbl := Label.new()
		clk_lbl.text = "%02d:%02d" % [TimeSync.current_hour, TimeSync.current_minute]
		clk_lbl.add_theme_font_size_override("font_size", 16)
		clk_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		clk_h.add_child(clk_lbl)
		TimeSync.time_updated.connect(func(h, m, _s):
			if is_instance_valid(clk_lbl):
				clk_lbl.text = "%02d:%02d" % [h, m]
		)

	# SettingsUI terintegrasi langsung di main menu
	settings_ui = SettingsUI.new()
	settings_ui.name = "SettingsUI"
	add_child(settings_ui)

func _make_button(text: String, icon_name: String = "") -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(220, 42)
	UITheme.style_button(btn)
	if icon_name != "":
		var t := UITheme.icon(icon_name)
		if t:
			btn.icon = t
			btn.expand_icon = true
	return btn

func _on_continue() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")

func _on_new_game() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")

func _on_settings() -> void:
	if settings_ui:
		settings_ui.open()

func _on_quit() -> void:
	get_tree().quit()
