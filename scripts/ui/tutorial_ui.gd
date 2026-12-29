# ==========================================
# tutorial_ui.gd
# Banner langkah tutorial
# Dibuat: Tahap 10, 2026-12-29
# ==========================================
extends CanvasLayer
class_name TutorialUI

var panel: Panel
var label: Label
var btn_skip: Button

func _ready() -> void:
	layer = 22
	_build()
	add_to_group("tutorial_ui")

func _build() -> void:
	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 210
	panel.offset_right = -294
	panel.offset_top = 12
	panel.offset_bottom = 66
	UITheme.style_panel(panel, "walnut")
	add_child(panel)

	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 12
	h.offset_right = -12
	h.offset_top = 8
	h.offset_bottom = -8
	h.add_theme_constant_override("separation", 8)
	panel.add_child(h)

	h.add_child(UITheme.make_icon_rect("quest", Vector2(22, 22)))

	label = Label.new()
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", UITheme.COL_CREAM)
	h.add_child(label)

	btn_skip = Button.new()
	btn_skip.text = "Skip"
	UITheme.style_button(btn_skip, true)
	btn_skip.pressed.connect(func():
		TutorialSystem.skip()
		visible = false
	)
	h.add_child(btn_skip)

func _process(_delta: float) -> void:
	if not TutorialSystem.is_enabled():
		visible = false
		return
	visible = true
	label.text = "Tutorial (%d/%d): %s" % [
		TutorialSystem.step + 1,
		TutorialSystem.STEPS.size(),
		TutorialSystem.current_text()
	]
