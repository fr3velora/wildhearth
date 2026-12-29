# ==========================================
# rotate_overlay.gd
# Overlay "Putar perangkat ke mode horizontal"
# Dibuat: Tahap 1, 2026-12-29
# ==========================================
extends Control

var bg: ColorRect
var message_label: Label
var icon_label: Label

func _ready() -> void:
	_build_ui()
	# Pause tree saat portrait
	process_mode = Node.PROCESS_MODE_ALWAYS

func _build_ui() -> void:
	# Background gelap
	bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.05, 0.08, 0.92)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.size = Vector2(440, 200)
	panel.position = Vector2(-220, -100)
	UITheme.style_panel(panel, "carved")
	add_child(panel)

	var center := VBoxContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 20
	center.offset_right = -20
	center.offset_top = 18
	center.offset_bottom = -18
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 8)
	panel.add_child(center)

	var clk_icon := UITheme.make_icon_rect("timer", Vector2(36, 36))
	clk_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center.add_child(clk_icon)

	message_label = Label.new()
	message_label.text = "Putar perangkat ke mode horizontal\nuntuk melanjutkan"
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 16)
	message_label.add_theme_color_override("font_color", UITheme.COL_GOLD)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	center.add_child(message_label)

	var brand := Label.new()
	brand.text = "Wildhearth — © fr3velora"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_font_size_override("font_size", 11)
	brand.add_theme_color_override("font_color", UITheme.COL_MUTED)
	center.add_child(brand)

var _paused_by_overlay: bool = false

func _process(_delta: float) -> void:
	var screen_size := DisplayServer.window_get_size()
	var is_portrait := screen_size.y > screen_size.x

	if is_portrait:
		visible = true
		if not _paused_by_overlay:
			get_tree().paused = true
			_paused_by_overlay = true
	else:
		visible = false
		if _paused_by_overlay:
			get_tree().paused = false
			_paused_by_overlay = false
