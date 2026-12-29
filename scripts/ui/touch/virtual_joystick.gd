# ==========================================
# virtual_joystick.gd
# Joystick analog virtual berbasis pixel-art (selalu aktif)
# Mendukung multi-touch Android dan drag mouse untuk uji coba
# ==========================================
extends Control
class_name VirtualJoystick

signal direction_changed(direction: Vector2)

const BASE_TEX_PATH := "res://assets/ui/touch/joystick_base.png"
const KNOB_TEX_PATH := "res://assets/ui/touch/joystick_knob.png"
const DEADZONE := 0.12

var base_rect: TextureRect
var knob_rect: TextureRect
var joystick_size: float = 144.0
var knob_size: float = 72.0
var max_distance: float = 42.0

var active_touch_index: int = -1
var mouse_dragging: bool = false
var current_dir: Vector2 = Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build()

func _build() -> void:
	custom_minimum_size = Vector2(joystick_size, joystick_size)
	size = Vector2(joystick_size, joystick_size)

	base_rect = TextureRect.new()
	base_rect.texture = UITheme.tex(BASE_TEX_PATH)
	base_rect.size = Vector2(joystick_size, joystick_size)
	base_rect.position = Vector2.ZERO
	base_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	base_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	base_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	base_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base_rect)

	knob_rect = TextureRect.new()
	knob_rect.texture = UITheme.tex(KNOB_TEX_PATH)
	knob_rect.size = Vector2(knob_size, knob_size)
	knob_rect.position = (size - knob_rect.size) * 0.5
	knob_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	knob_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	knob_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	knob_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(knob_rect)

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		_release()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	# Multi-touch asli (Android / layar sentuh)
	if event is InputEventScreenTouch:
		if event.pressed and active_touch_index == -1:
			var local := _to_local(event.position)
			if _in_hit_zone(local):
				active_touch_index = event.index
				mouse_dragging = false
				_update_knob(local)
				get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == active_touch_index:
			active_touch_index = -1
			_reset_knob()
			get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag and event.index == active_touch_index:
		var local := _to_local(event.position)
		_update_knob(local)
		get_viewport().set_input_as_handled()

	# Dukungan drag mouse biasa (abaikan event hasil emulasi dari touch)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if event.pressed and active_touch_index == -1:
			var local := _to_local(event.position)
			if _in_hit_zone(local):
				mouse_dragging = true
				_update_knob(local)
				get_viewport().set_input_as_handled()
		elif not event.pressed and mouse_dragging:
			mouse_dragging = false
			_reset_knob()
			get_viewport().set_input_as_handled()

	elif event is InputEventMouseMotion and mouse_dragging:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		var local := _to_local(event.position)
		_update_knob(local)
		get_viewport().set_input_as_handled()

func _to_local(global_pos: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * global_pos

func _in_hit_zone(local_pos: Vector2) -> bool:
	var center := size * 0.5
	return local_pos.distance_to(center) <= joystick_size * 0.62

func _update_knob(local_pos: Vector2) -> void:
	var center := size * 0.5
	var offset := local_pos - center
	if offset.length() > max_distance:
		offset = offset.normalized() * max_distance
	knob_rect.position = center + offset - knob_rect.size * 0.5

	var raw_dir := offset / max_distance
	if raw_dir.length() < DEADZONE:
		current_dir = Vector2.ZERO
	else:
		current_dir = raw_dir

	emit_signal("direction_changed", current_dir)
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.set_touch_direction(current_dir)

func _reset_knob() -> void:
	if knob_rect:
		knob_rect.position = (size - knob_rect.size) * 0.5
	current_dir = Vector2.ZERO
	emit_signal("direction_changed", Vector2.ZERO)
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.set_touch_direction(Vector2.ZERO)

func _release() -> void:
	active_touch_index = -1
	mouse_dragging = false
	_reset_knob()
