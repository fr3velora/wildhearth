# ==========================================
# achievement_ui.gd
# Toast unlock + daftar achievement (dari pause/settings)
# Dibuat: Tahap 11, 2026-12-29
# ==========================================
extends CanvasLayer
class_name AchievementUI

var toast: Panel
var toast_label: Label
var toast_timer: float = 0.0
var list_panel: Panel
var list_box: VBoxContainer

func _ready() -> void:
	layer = 35
	add_to_group("achievement_ui")
	_build_toast()
	_build_list()
	list_panel.visible = false

func _build_toast() -> void:
	toast = Panel.new()
	toast.visible = false
	toast.anchor_left = 0.5
	toast.anchor_right = 0.5
	toast.anchor_top = 0.0
	toast.anchor_bottom = 0.0
	toast.offset_left = -135
	toast.offset_right = 135
	toast.offset_top = 74
	toast.offset_bottom = 136
	UITheme.style_panel(toast, "carved")
	add_child(toast)
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 12
	h.offset_right = -12
	h.offset_top = 8
	h.offset_bottom = -8
	h.add_theme_constant_override("separation", 8)
	toast.add_child(h)
	h.add_child(UITheme.make_icon_rect("star", Vector2(26, 26)))
	toast_label = Label.new()
	toast_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	toast_label.add_theme_font_size_override("font_size", 11)
	toast_label.add_theme_color_override("font_color", UITheme.COL_GOLD)
	h.add_child(toast_label)

func _build_list() -> void:
	list_panel = Panel.new()
	list_panel.set_anchors_preset(Control.PRESET_CENTER)
	list_panel.custom_minimum_size = Vector2(390, 420)
	list_panel.size = Vector2(390, 420)
	list_panel.position = Vector2(-195, -210)
	UITheme.style_panel(list_panel, "carved")
	add_child(list_panel)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 20
	v.offset_right = -20
	v.offset_top = 16
	v.offset_bottom = -16
	v.add_theme_constant_override("separation", 6)
	list_panel.add_child(v)
	v.add_child(UITheme.make_header_label(Loc.t("achievement"), 16))
	v.add_child(UITheme.make_divider())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)
	list_box = VBoxContainer.new()
	scroll.add_child(list_box)
	var close_b := Button.new()
	close_b.text = Loc.t("close")
	UITheme.style_button(close_b)
	close_b.pressed.connect(func(): list_panel.visible = false)
	v.add_child(close_b)

func show_unlock(id: String, title: String) -> void:
	toast_label.text = "%s\n%s" % [Loc.t("achievement"), title]
	toast.visible = true
	toast_timer = 3.5
	AudioManager.on_event("ui")

func toggle_list() -> void:
	list_panel.visible = not list_panel.visible
	if list_panel.visible:
		_refresh_list()

func _refresh_list() -> void:
	for c in list_box.get_children():
		c.queue_free()
	for id in AchievementSystem.get_all_ids():
		var l := Label.new()
		var mark := "[x]" if AchievementSystem.is_unlocked(id) else "[ ]"
		l.text = "%s %s — %s" % [mark, AchievementSystem.get_title(id), AchievementSystem.get_desc(id)]
		l.add_theme_font_size_override("font_size", 11)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		list_box.add_child(l)
	var sum := Label.new()
	sum.text = "%d / %d" % [AchievementSystem.get_unlocked_count(), AchievementSystem.get_all_ids().size()]
	list_box.add_child(sum)

func _process(delta: float) -> void:
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast.visible = false
