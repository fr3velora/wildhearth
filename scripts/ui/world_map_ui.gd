# ==========================================
# world_map_ui.gd
# Peta dunia penuh + fog of war + waypoint list
# Dibuat: Tahap 8, 2026-12-29
# ==========================================
extends CanvasLayer
class_name WorldMapUI

const TILE := 16.0
const CHUNK := 32
const CELL := 4  # px per tile on full map view scale base

var root_panel: Panel
var map_rect: TextureRect
var info_label: Label
var list_box: VBoxContainer
var _img: Image
var _tex: ImageTexture
var player: Node2D

func _ready() -> void:
	layer = 25
	visible = false
	add_to_group("game_ui_panel")
	add_to_group("world_map_ui")
	_build()
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as Node2D

func _build() -> void:
	root_panel = Panel.new()
	root_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_panel.offset_left = 40
	root_panel.offset_top = 30
	root_panel.offset_right = -40
	root_panel.offset_bottom = -30
	UITheme.style_panel(root_panel, "carved")
	add_child(root_panel)

	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 18
	h.offset_top = 16
	h.offset_right = -18
	h.offset_bottom = -16
	h.add_theme_constant_override("separation", 10)
	root_panel.add_child(h)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)

	left.add_child(UITheme.make_header_label("Peta Dunia — Wildhearth", 18))

	map_rect = TextureRect.new()
	map_rect.custom_minimum_size = Vector2(480, 360)
	map_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	map_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	left.add_child(map_rect)

	info_label = Label.new()
	info_label.add_theme_font_size_override("font_size", 12)
	info_label.add_theme_color_override("font_color", UITheme.COL_CREAM)
	info_label.text = "Ketuk 'Set Rumah di sini' atau pilih waypoint di daftar."
	left.add_child(info_label)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(200, 0)
	right.add_theme_constant_override("separation", 6)
	h.add_child(right)

	right.add_child(UITheme.make_header_label("Waypoint", 14))
	right.add_child(UITheme.make_divider())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list_box)

	var btn_home := Button.new()
	btn_home.text = "Set Rumah di sini"
	btn_home.icon = UITheme.icon("home")
	btn_home.expand_icon = true
	UITheme.style_button(btn_home)
	btn_home.pressed.connect(_set_home)
	right.add_child(btn_home)

	var btn_close := Button.new()
	btn_close.text = "Tutup"
	UITheme.style_button(btn_close)
	btn_close.pressed.connect(close)
	right.add_child(btn_close)

	var brand := Label.new()
	brand.text = "© fr3velora"
	brand.add_theme_color_override("font_color", UITheme.COL_MUTED)
	right.add_child(brand)

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func open() -> void:
	visible = true
	_refresh()

func close() -> void:
	visible = false

func _set_home() -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player") as Node2D
	if player:
		MapSystem.set_home(player.global_position)
		_refresh()

func _refresh() -> void:
	_refresh_map_image()
	_refresh_list()

func _refresh_list() -> void:
	for c in list_box.get_children():
		c.queue_free()
	if MapSystem.waypoints.is_empty():
		var empty := Label.new()
		empty.text = "(belum ada)"
		list_box.add_child(empty)
	for id in MapSystem.waypoints.keys():
		var wp: Dictionary = MapSystem.waypoints[id]
		var b := Button.new()
		b.text = str(wp.name)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var pos: Vector2 = wp.pos
		b.pressed.connect(func():
			info_label.text = "%s — (%.0f, %.0f)" % [wp.name, pos.x, pos.y]
		)
		list_box.add_child(b)
	# markers summary
	var mk := Label.new()
	mk.text = "Marker: %d | Chunk: %d" % [MapSystem.markers.size(), MapSystem.discovered.size()]
	mk.add_theme_font_size_override("font_size", 11)
	list_box.add_child(mk)

func _refresh_map_image() -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player") as Node2D
	# Bounding box dari discovered chunks
	if MapSystem.discovered.is_empty():
		_img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
		_img.fill(Color(0.1, 0.1, 0.12))
		_tex = ImageTexture.create_from_image(_img)
		map_rect.texture = _tex
		return

	var min_cx := 999999
	var max_cx := -999999
	var min_cy := 999999
	var max_cy := -999999
	for key in MapSystem.discovered.keys():
		var p: PackedStringArray = key.split(",")
		var cx := int(p[0])
		var cy := int(p[1])
		min_cx = mini(min_cx, cx)
		max_cx = maxi(max_cx, cx)
		min_cy = mini(min_cy, cy)
		max_cy = maxi(max_cy, cy)

	# padding
	min_cx -= 1
	max_cx += 1
	min_cy -= 1
	max_cy += 1

	var chunks_w := max_cx - min_cx + 1
	var chunks_h := max_cy - min_cy + 1
	var w := chunks_w * CHUNK
	var h := chunks_h * CHUNK
	# limit size
	w = mini(w, 512)
	h = mini(h, 512)
	_img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_img.fill(Color(0.05, 0.05, 0.07))  # fog

	for key in MapSystem.discovered.keys():
		var p2: PackedStringArray = key.split(",")
		var cx := int(p2[0])
		var cy := int(p2[1])
		var img: Image = MapSystem.get_chunk_image(cx, cy)
		if img == null:
			continue
		var ox := (cx - min_cx) * CHUNK
		var oy := (cy - min_cy) * CHUNK
		for ty in range(CHUNK):
			for tx in range(CHUNK):
				var dx := ox + tx
				var dy := oy + ty
				if dx < 0 or dy < 0 or dx >= w or dy >= h:
					continue
				_img.set_pixel(dx, dy, img.get_pixel(mini(tx, 31), mini(ty, 31)))

	# player
	if player:
		var pc := MapSystem.world_to_chunk(player.global_position)
		var lx := int((player.global_position.x / TILE) - min_cx * CHUNK)
		var ly := int((player.global_position.y / TILE) - min_cy * CHUNK)
		_draw_cross(lx, ly, Color(1, 1, 1), w, h)

	# waypoints
	for id in MapSystem.waypoints.keys():
		var wp: Dictionary = MapSystem.waypoints[id]
		var pos: Vector2 = wp.pos
		var lx2 := int((pos.x / TILE) - min_cx * CHUNK)
		var ly2 := int((pos.y / TILE) - min_cy * CHUNK)
		var col := Color(1.0, 0.35, 0.3) if id == "home" else Color(0.3, 0.8, 1.0)
		_draw_cross(lx2, ly2, col, w, h)

	# markers (ruins etc)
	for m in MapSystem.markers:
		var pos3: Vector2 = m.pos
		var lx3 := int((pos3.x / TILE) - min_cx * CHUNK)
		var ly3 := int((pos3.y / TILE) - min_cy * CHUNK)
		_draw_cross(lx3, ly3, Color(0.95, 0.8, 0.2), w, h)

	_tex = ImageTexture.create_from_image(_img)
	map_rect.texture = _tex

func _draw_cross(x: int, y: int, col: Color, w: int, h: int) -> void:
	for i in range(-2, 3):
		var x1 := x + i
		var y1 := y
		if x1 >= 0 and y1 >= 0 and x1 < w and y1 < h:
			_img.set_pixel(x1, y1, col)
		x1 = x
		y1 = y + i
		if x1 >= 0 and y1 >= 0 and x1 < w and y1 < h:
			_img.set_pixel(x1, y1, col)
