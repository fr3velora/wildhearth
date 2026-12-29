# ==========================================
# touch_action_button.gd
# Tombol bulat pixel-art untuk kontrol sentuh (multi-touch + mouse)
# ==========================================
extends Control
class_name TouchActionButton

signal pressed
signal toggled_state(active: bool)

const TEX_NORMAL := "res://assets/ui/touch/btn_circle_normal.png"
const TEX_PRESSED := "res://assets/ui/touch/btn_circle_pressed.png"
const TEX_ACTIVE := "res://assets/ui/touch/btn_circle_active.png"
const TEX_ACTION := "res://assets/ui/touch/btn_circle_action.png"
const TEX_ACTION_PRESSED := "res://assets/ui/touch/btn_circle_action_pressed.png"

var bg_rect: TextureRect
var icon_rect: TextureRect
var caption_label: Label

var is_primary: bool = false
var toggle_mode: bool = false
var is_active: bool = false
var is_down: bool = false
var active_touch_index: int = -1
var icon_path: String = ""
var caption_text: String = ""
var btn_size: float = 56.0

func setup(p_icon_path: String, p_size: float = 56.0, p_primary: bool = false, p_toggle: bool = false, p_caption: String = "") -> void:
	icon_path = p_icon_path
	btn_size = p_size
	is_primary = p_primary
	toggle_mode = p_toggle
	caption_text = p_caption
	if is_node_ready():
		_apply_layout()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build()
	_apply_layout()
	_refresh_visual()

func _build() -> void:
	bg_rect = TextureRect.new()
	bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg_rect)

	icon_rect = TextureRect.new()
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icon_rect)

	caption_label = Label.new()
	caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_label.add_theme_font_size_override("font_size", 10)
	caption_label.add_theme_color_override("font_color", UITheme.COL_CREAM)
	caption_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	caption_label.add_theme_constant_override("shadow_offset_y", 1)
	caption_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caption_label)

func _apply_layout() -> void:
	custom_minimum_size = Vector2(btn_size, btn_size)
	size = Vector2(btn_size, btn_size)
	if bg_rect:
		bg_rect.position = Vector2.ZERO
		bg_rect.size = Vector2(btn_size, btn_size)
	if icon_rect:
		var ic_sz := floorf(btn_size * 0.5)
		icon_rect.size = Vector2(ic_sz, ic_sz)
		icon_rect.position = (size - icon_rect.size) * 0.5
		icon_rect.texture = UITheme.tex(icon_path)
	if caption_label:
		caption_label.text = caption_text
		caption_label.visible = caption_text != ""
		caption_label.position = Vector2(-10, btn_size - 2)
		caption_label.size = Vector2(btn_size + 20, 14)

func set_active(val: bool) -> void:
	is_active = val
	_refresh_visual()

func _refresh_visual() -> void:
	if not bg_rect:
		return
	var tex_path := TEX_NORMAL
	if is_primary:
		tex_path = TEX_ACTION_PRESSED if is_down else TEX_ACTION
	elif is_down:
		tex_path = TEX_PRESSED
	elif toggle_mode and is_active:
		tex_path = TEX_ACTIVE
	bg_rect.texture = UITheme.tex(tex_path)
	if icon_rect:
		icon_rect.position = (size - icon_rect.size) * 0.5 + (Vector2(0, 1) if is_down else Vector2.ZERO)

func _trigger_press() -> void:
	if toggle_mode:
		is_active = not is_active
		emit_signal("toggled_state", is_active)
	emit_signal("pressed")

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		if is_down:
			is_down = false
			active_touch_index = -1
			_refresh_visual()
		return

	# Multi-touch asli
	if event is InputEventScreenTouch:
		if event.pressed and active_touch_index == -1:
			var local := _to_local(event.position)
			if _in_circle(local):
				active_touch_index = event.index
				is_down = true
				_refresh_visual()
				_trigger_press()
				get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == active_touch_index:
			active_touch_index = -1
			is_down = false
			_refresh_visual()
			get_viewport().set_input_as_handled()

	# Mouse biasa (abaikan event hasil emulasi dari touch)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if event.pressed and active_touch_index == -1:
			var local := _to_local(event.position)
			if _in_circle(local):
				is_down = true
				_refresh_visual()
				_trigger_press()
				get_viewport().set_input_as_handled()
		elif not event.pressed and is_down:
			is_down = false
			_refresh_visual()
			get_viewport().set_input_as_handled()

func _to_local(global_pos: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * global_pos

func _in_circle(local_pos: Vector2) -> bool:
	var center := size * 0.5
	return local_pos.distance_to(center) <= btn_size * 0.54
