# ==========================================
# welcome.gd
# Layar "Selamat datang" first launch + instruksi landscape (Wildbound UI)
# ==========================================
extends Control

var btn_ok: Button
var is_landscape: bool = false

func _ready() -> void:
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	_build_ui()
	process_mode = Node.PROCESS_MODE_ALWAYS

func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = UITheme.tex("res://assets/ui/menu_backdrop.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.modulate = Color(0.75, 0.75, 0.80)
	add_child(bg)

	var frame := Panel.new()
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.size = Vector2(540, 340)
	frame.position = Vector2(-270, -170)
	UITheme.style_panel(frame, "carved")
	add_child(frame)

	var center := VBoxContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 28
	center.offset_right = -28
	center.offset_top = 22
	center.offset_bottom = -22
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 10)
	frame.add_child(center)

	var title := Label.new()
	title.text = "Selamat datang di"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", UITheme.COL_MUTED)
	center.add_child(title)

	center.add_child(UITheme.make_header_label("WILDHEARTH", 40))

	var creator := Label.new()
	creator.text = "© fr3velora"
	creator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	creator.add_theme_font_size_override("font_size", 12)
	creator.add_theme_color_override("font_color", UITheme.COL_MUTED)
	center.add_child(creator)

	center.add_child(UITheme.make_divider())

	var info := Label.new()
	info.text = "Game ini dimainkan dalam mode horizontal (landscape).\nPutar perangkat Anda ke posisi tidur/horizontal."
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 14)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD
	info.add_theme_color_override("font_color", UITheme.COL_CREAM)
	center.add_child(info)

	var icon := Label.new()
	icon.text = "↻  Mode Horizontal (Landscape)"
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.add_theme_font_size_override("font_size", 16)
	icon.add_theme_color_override("font_color", UITheme.COL_GOLD)
	center.add_child(icon)

	btn_ok = Button.new()
	btn_ok.text = "Saya Mengerti"
	btn_ok.custom_minimum_size = Vector2(200, 42)
	btn_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_ok.disabled = true
	UITheme.style_button(btn_ok)
	btn_ok.pressed.connect(_on_ok_pressed)
	center.add_child(btn_ok)

	var lang_hint := Label.new()
	lang_hint.text = "Bahasa dapat diubah di Settings"
	lang_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lang_hint.add_theme_font_size_override("font_size", 11)
	lang_hint.add_theme_color_override("font_color", UITheme.COL_MUTED)
	center.add_child(lang_hint)

func _process(_delta: float) -> void:
	var screen_size := DisplayServer.window_get_size()
	is_landscape = screen_size.x >= screen_size.y
	if btn_ok:
		btn_ok.disabled = not is_landscape
		btn_ok.text = "Saya Mengerti" if is_landscape else "Putar perangkat dulu..."

func _on_ok_pressed() -> void:
	if GameSettings:
		GameSettings.mark_first_launch_done()
		GameSettings.save_settings()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
