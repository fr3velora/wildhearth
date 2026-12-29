# ==========================================
# splash.gd
# Splash screen: Wildbound theme + logo Wildhearth + © fr3velora
# ==========================================
extends Control

const SPLASH_DURATION := 2.5

func _ready() -> void:
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	_build_ui()
	await get_tree().create_timer(SPLASH_DURATION).timeout
	_go_next()

func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = UITheme.tex("res://assets/ui/menu_backdrop.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.modulate = Color(0.85, 0.85, 0.90)
	add_child(bg)

	var frame := Panel.new()
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.size = Vector2(440, 220)
	frame.position = Vector2(-220, -110)
	UITheme.style_panel(frame, "carved")
	add_child(frame)

	var center := VBoxContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 24
	center.offset_right = -24
	center.offset_top = 18
	center.offset_bottom = -18
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 8)
	frame.add_child(center)

	var crest := TextureRect.new()
	crest.texture = UITheme.icon("crest")
	crest.custom_minimum_size = Vector2(48, 36)
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	center.add_child(crest)

	var title := UITheme.make_header_label("WILDHEARTH", 42)
	center.add_child(title)

	center.add_child(UITheme.make_divider())

	var subtitle := Label.new()
	subtitle.text = "Survival · Mining · Pixel Art"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", UITheme.COL_CREAM)
	center.add_child(subtitle)

	var creator := Label.new()
	creator.text = "© fr3velora"
	creator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	creator.add_theme_font_size_override("font_size", 12)
	creator.add_theme_color_override("font_color", UITheme.COL_MUTED)
	center.add_child(creator)

func _go_next() -> void:
	if GameSettings and not GameSettings.first_launch_done:
		get_tree().change_scene_to_file("res://scenes/welcome.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
