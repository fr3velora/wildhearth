# ==========================================
# minimap_ui.gd
# Minimap bulat real-time di pojok kanan atas (menggantikan kotak jam lama)
# Ketuk minimap untuk membuka peta dunia penuh
# ==========================================
extends Control
class_name MinimapUI

const MAP_SIZE := 120.0
const IMG_SIZE := 64
const CLIP_RADIUS := 24.5
const VIEW_RADIUS_TILES := 48.0
const TILE := 16.0
const FRAME_TEX_PATH := "res://assets/ui/touch/minimap_circle_frame.png"

var player: Node2D
var map_tex: TextureRect
var bezel_rect: TextureRect
var _img: Image
var _tex: ImageTexture
var compass_label: Label
var _redraw_accum: float = 0.0

func _ready() -> void:
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = -MAP_SIZE - 12
	offset_right = -12
	offset_top = 12
	offset_bottom = 12 + MAP_SIZE
	z_index = 30
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			var local_pos: Vector2 = ev.position
			if local_pos.distance_to(Vector2(MAP_SIZE, MAP_SIZE) * 0.5) <= MAP_SIZE * 0.5:
				var wm = get_tree().get_first_node_in_group("world_map_ui")
				if wm and wm.has_method("toggle"):
					TutorialSystem.complete("map")
					wm.toggle()
	)

	map_tex = TextureRect.new()
	map_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_tex.stretch_mode = TextureRect.STRETCH_SCALE
	map_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(map_tex)

	bezel_rect = TextureRect.new()
	bezel_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bezel_rect.texture = UITheme.tex(FRAME_TEX_PATH)
	bezel_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bezel_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bezel_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bezel_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bezel_rect)

	compass_label = Label.new()
	compass_label.anchor_left = 0.0
	compass_label.anchor_right = 1.0
	compass_label.anchor_top = 1.0
	compass_label.anchor_bottom = 1.0
	compass_label.offset_left = -6
	compass_label.offset_right = 6
	compass_label.offset_top = -18
	compass_label.offset_bottom = 2
	compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_label.add_theme_font_size_override("font_size", 10)
	compass_label.add_theme_color_override("font_color", UITheme.COL_GOLD)
	compass_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	compass_label.add_theme_constant_override("shadow_offset_y", 1)
	compass_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(compass_label)

	_img = Image.create(IMG_SIZE, IMG_SIZE, false, Image.FORMAT_RGBA8)
	_tex = ImageTexture.create_from_image(_img)
	map_tex.texture = _tex

	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as Node2D
	_redraw()

func _process(delta: float) -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player") as Node2D
		if not player:
			return
	_redraw_accum += delta
	if _redraw_accum >= 0.1:
		_redraw_accum = 0.0
		_redraw()

func _in_circle(x: int, y: int) -> bool:
	var c := (IMG_SIZE - 1) * 0.5
	return Vector2(x - c, y - c).length() <= CLIP_RADIUS

func _redraw() -> void:
	var bg_col := Color(0.06, 0.08, 0.07, 0.92)
	var clear_col := Color(0, 0, 0, 0)
	var c := (IMG_SIZE - 1) * 0.5

	for y in range(IMG_SIZE):
		for x in range(IMG_SIZE):
			if Vector2(x - c, y - c).length() <= CLIP_RADIUS:
				_img.set_pixel(x, y, bg_col)
			else:
				_img.set_pixel(x, y, clear_col)

	var center: Vector2 = player.global_position
	var scale_v := float(IMG_SIZE) / (VIEW_RADIUS_TILES * 2.0 * TILE)
	var half := Vector2(IMG_SIZE, IMG_SIZE) * 0.5

	# Chunk yang sudah dijelajahi
	for key in MapSystem.discovered.keys():
		var parts: PackedStringArray = key.split(",")
		if parts.size() < 2:
			continue
		var cx := int(parts[0])
		var cy := int(parts[1])
		var img: Image = MapSystem.get_chunk_image(cx, cy)
		if img == null:
			continue
		var chunk_origin := Vector2(cx * 32.0 * TILE, cy * 32.0 * TILE)
		for ty in range(0, 32, 2):
			for tx in range(0, 32, 2):
				var world_pos := chunk_origin + Vector2((tx + 0.5) * TILE, (ty + 0.5) * TILE)
				var local := (world_pos - center) * scale_v + half
				var ix := int(local.x)
				var iy := int(local.y)
				if ix < 0 or iy < 0 or ix >= IMG_SIZE or iy >= IMG_SIZE:
					continue
				if not _in_circle(ix, iy):
					continue
				var col: Color = img.get_pixel(mini(tx, 31), mini(ty, 31))
				_img.set_pixel(ix, iy, col)

	# Markers
	for m in MapSystem.markers:
		_plot_dot(center, m.pos, scale_v, Color(0.95, 0.80, 0.25))

	# Waypoints
	for id in MapSystem.waypoints.keys():
		var wp: Dictionary = MapSystem.waypoints[id]
		var col := Color(0.3, 0.85, 1.0) if id != "home" else Color(1.0, 0.4, 0.3)
		_plot_dot(center, wp.pos, scale_v, col)

	# Entities
	for n in get_tree().get_nodes_in_group("world_entity"):
		if not n is Node2D:
			continue
		var col := Color(0.9, 0.3, 0.3)
		if n.is_in_group("npc"):
			col = Color(0.4, 0.85, 0.5)
		elif n.is_in_group("animal"):
			col = Color(0.95, 0.85, 0.4)
		_plot_dot(center, n.global_position, scale_v, col)

	# Titik pemain di tengah
	var cx_p := int(IMG_SIZE * 0.5)
	var cy_p := int(IMG_SIZE * 0.5)
	for ox in range(-1, 2):
		for oy in range(-1, 2):
			var px := cx_p + ox
			var py := cy_p + oy
			if px >= 0 and py >= 0 and px < IMG_SIZE and py < IMG_SIZE:
				_img.set_pixel(px, py, Color(1, 1, 1))

	_tex.update(_img)

	# Label kompas ke rumah / petunjuk singkat
	if MapSystem.has_home():
		var bearing := MapSystem.bearing_to(center, MapSystem.get_home())
		var dir := _bearing_name(bearing)
		var dist := center.distance_to(MapSystem.get_home()) / TILE
		compass_label.text = "%s %.0fm" % [dir, dist]
	else:
		compass_label.text = "U"

func _plot_dot(center: Vector2, world: Vector2, scale_v: float, col: Color) -> void:
	var local := (world - center) * scale_v + Vector2(IMG_SIZE, IMG_SIZE) * 0.5
	var ix := int(local.x)
	var iy := int(local.y)
	for ox in range(0, 2):
		for oy in range(0, 2):
			var px := ix + ox
			var py := iy + oy
			if px >= 0 and py >= 0 and px < IMG_SIZE and py < IMG_SIZE and _in_circle(px, py):
				_img.set_pixel(px, py, col)

func _bearing_name(deg: float) -> String:
	var a := fposmod(deg + 90.0, 360.0)
	if a < 22.5 or a >= 337.5:
		return "U"
	elif a < 67.5:
		return "TL"
	elif a < 112.5:
		return "T"
	elif a < 157.5:
		return "TG"
	elif a < 202.5:
		return "S"
	elif a < 247.5:
		return "BD"
	elif a < 292.5:
		return "B"
	else:
		return "BL"
