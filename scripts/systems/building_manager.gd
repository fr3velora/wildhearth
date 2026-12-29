# ==========================================
# building_manager.gd
# Sistem building: 3 layer, place/erase, undo/redo, room cutaway
# Dibuat: Tahap 4, 2026-12-29
# ==========================================
extends Node2D
class_name BuildingManager

signal build_mode_changed(active: bool)
signal piece_placed(piece_id: String, cell: Vector2i)
signal piece_erased(cell: Vector2i, layer: int)

const TILE := 16

enum Mode { BUILD, ERASE, PAINT, EYEDROPPER }

var build_mode_active: bool = false
var free_build: bool = false
var current_mode: Mode = Mode.BUILD
var selected_piece_id: String = "floor_wood"
var rotation_steps: int = 0  # 0-3 * 90°
var half_offset: bool = false

## Data: key "layer,x,y" -> { id, rot, node }
var placed: Dictionary = {}

## Undo/redo stacks: Array of { action, key, data }
var undo_stack: Array = []
var redo_stack: Array = []
const MAX_UNDO := 50

## Layer nodes
var layer_floor: Node2D
var layer_wall: Node2D
var layer_object: Node2D
var ghost: ColorRect
var player_ref: Node2D

## Room cutaway: walls alpha when player inside
var cutaway_active: bool = false

func _ready() -> void:
	layer_floor = Node2D.new()
	layer_floor.name = "LayerFloor"
	layer_floor.z_index = 0
	add_child(layer_floor)

	layer_wall = Node2D.new()
	layer_wall.name = "LayerWall"
	layer_wall.z_index = 1
	add_child(layer_wall)

	layer_object = Node2D.new()
	layer_object.name = "LayerObject"
	layer_object.z_index = 2
	add_child(layer_object)

	ghost = ColorRect.new()
	ghost.size = Vector2(TILE, TILE)
	ghost.color = Color(1, 1, 1, 0.35)
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.visible = false
	ghost.z_index = 10
	add_child(ghost)

	add_to_group("building_manager")

func set_player(p: Node2D) -> void:
	player_ref = p

func toggle_build_mode() -> void:
	build_mode_active = not build_mode_active
	ghost.visible = build_mode_active and current_mode == Mode.BUILD
	emit_signal("build_mode_changed", build_mode_active)
	if build_mode_active:
		TutorialSystem.complete("build")
		AudioManager.on_event("build")
	print("[Build] Mode: ", "ON" if build_mode_active else "OFF")

func set_mode(m: Mode) -> void:
	current_mode = m
	ghost.visible = build_mode_active and m == Mode.BUILD

func select_piece(id: String) -> void:
	var piece: BuildPiece = BuildCatalog.get_piece(id)
	if piece and not piece.unlocked:
		print("[Build] Piece terkunci. Butuh blueprint: ", piece.blueprint_id)
		return
	selected_piece_id = id
	if piece and ghost:
		var ptex := SpriteAssets.build_tex(piece.id)
		var gspr := ghost.get_node_or_null("GhostSpr") as Sprite2D
		if ptex:
			ghost.color = Color(1, 1, 1, 0.12)
			if not gspr:
				gspr = Sprite2D.new()
				gspr.name = "GhostSpr"
				gspr.centered = false
				gspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				gspr.modulate = Color(1, 1, 1, 0.65)
				ghost.add_child(gspr)
			gspr.texture = ptex
			gspr.visible = true
		else:
			if gspr:
				gspr.visible = false
			ghost.color = Color(piece.color.r, piece.color.g, piece.color.b, 0.4)

func rotate_piece() -> void:
	rotation_steps = (rotation_steps + 1) % 4

func world_to_cell(pos: Vector2) -> Vector2i:
	var ox: float = TILE * 0.5 if half_offset else 0.0
	var oy: float = TILE * 0.5 if half_offset else 0.0
	return Vector2i(int(floor((pos.x - ox) / TILE)), int(floor((pos.y - oy) / TILE)))

func cell_to_world(cell: Vector2i) -> Vector2:
	var ox: float = TILE * 0.5 if half_offset else 0.0
	var oy: float = TILE * 0.5 if half_offset else 0.0
	return Vector2(cell.x * TILE + ox, cell.y * TILE + oy)

func _process(_delta: float) -> void:
	_update_cutaway()
	if not build_mode_active:
		return
	var mouse := get_global_mouse_position()
	var cell := world_to_cell(mouse)
	if ghost and ghost.visible:
		ghost.position = cell_to_world(cell)
		ghost.rotation_degrees = rotation_steps * 90.0

func _unhandled_input(event: InputEvent) -> void:
	if not build_mode_active:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click(get_global_mouse_position())
		get_viewport().set_input_as_handled()

func _handle_click(pos: Vector2) -> void:
	match current_mode:
		Mode.BUILD:
			_place_at(pos)
		Mode.ERASE:
			_erase_at(pos)
		Mode.EYEDROPPER:
			_eyedrop(pos)
		Mode.PAINT:
			_place_at(pos)

func _place_at(pos: Vector2) -> void:
	var piece: BuildPiece = BuildCatalog.get_piece(selected_piece_id)
	if not piece:
		return
	if not piece.unlocked and not free_build:
		print("[Build] Piece terkunci. Butuh blueprint: ", piece.blueprint_id)
		return
	var cell := world_to_cell(pos)
	var key := _key(int(piece.layer), cell.x, cell.y)

	# Consume cost if any (from player inventory, skipped in free_build)
	if not free_build and piece.cost_amount > 0 and piece.cost_item != "":
		var inv := _get_inventory()
		if inv and inv.count_item(piece.cost_item) < piece.cost_amount:
			print("[Build] Bahan kurang: ", piece.cost_item)
			return
		if inv:
			inv.remove_item(piece.cost_item, piece.cost_amount)

	# Replace existing on same layer
	if placed.has(key):
		_remove_key(key, false)

	var node := _create_visual(piece)
	node.position = cell_to_world(cell)
	node.rotation_degrees = rotation_steps * 90.0 if piece.rotatable else 0.0
	_layer_node(piece.layer).add_child(node)

	var data := {"id": piece.id, "rot": rotation_steps, "node": node, "layer": int(piece.layer), "cell": cell}
	placed[key] = data
	_push_undo({"action": "place", "key": key, "data": data.duplicate()})
	redo_stack.clear()
	emit_signal("piece_placed", piece.id, cell)
	AchievementSystem.add_progress("build_first")
	AchievementSystem.add_progress("build_50")

	# Spawn craft station if station object
	sync_station_for_piece(piece.id, node.global_position)

func _erase_at(pos: Vector2) -> void:
	var cell := world_to_cell(pos)
	# Coba hapus object dulu, lalu wall, lalu floor
	for layer in [2, 1, 0]:
		var key := _key(layer, cell.x, cell.y)
		if placed.has(key):
			var data: Dictionary = placed[key].duplicate()
			_remove_key(key, false)
			_push_undo({"action": "erase", "key": key, "data": data})
			redo_stack.clear()
			emit_signal("piece_erased", cell, layer)
			return

func _eyedrop(pos: Vector2) -> void:
	var cell := world_to_cell(pos)
	for layer in [2, 1, 0]:
		var key := _key(layer, cell.x, cell.y)
		if placed.has(key):
			select_piece(placed[key].id)
			set_mode(Mode.BUILD)
			return

func _remove_key(key: String, free_only: bool) -> void:
	if not placed.has(key):
		return
	var data: Dictionary = placed[key]
	var node: Node = data.get("node", null)
	if node and is_instance_valid(node):
		if node is Node2D:
			_remove_station_near((node as Node2D).global_position + Vector2(TILE * 0.5, TILE * 0.5))
		node.queue_free()
	if not free_only:
		placed.erase(key)

func _create_visual(piece: BuildPiece) -> Node2D:
	var root := Node2D.new()
	root.set_meta("piece_id", piece.id)
	root.set_meta("layer", int(piece.layer))
	var tex: Texture2D = SpriteAssets.build_tex(piece.id)
	if tex:
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = false
		spr.position = Vector2(0, 0)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(spr)
	else:
		var rect := ColorRect.new()
		rect.size = Vector2(TILE - 1, TILE - 1)
		rect.position = Vector2(0.5, 0.5)
		rect.color = piece.color
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(rect)
		if piece.id == "wall_half_timber":
			var beam := ColorRect.new()
			beam.size = Vector2(2, TILE - 1)
			beam.position = Vector2(7, 0.5)
			beam.color = Color(0.35, 0.22, 0.1)
			beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
			root.add_child(beam)
	return root


func _layer_node(layer: int) -> Node2D:
	match layer:
		0: return layer_floor
		1: return layer_wall
		_: return layer_object

func _key(layer: int, x: int, y: int) -> String:
	return "%d,%d,%d" % [layer, x, y]

func _push_undo(entry: Dictionary) -> void:
	undo_stack.append(entry)
	if undo_stack.size() > MAX_UNDO:
		undo_stack.pop_front()

func undo() -> void:
	if undo_stack.is_empty():
		return
	var entry: Dictionary = undo_stack.pop_back()
	if entry.action == "place":
		_remove_key(entry.key, false)
		redo_stack.append(entry)
	elif entry.action == "erase":
		# Restore
		var data: Dictionary = entry.data
		var piece: BuildPiece = BuildCatalog.get_piece(data.id)
		if piece:
			var node := _create_visual(piece)
			node.position = cell_to_world(data.cell)
			node.rotation_degrees = data.rot * 90.0
			_layer_node(data.layer).add_child(node)
			data.node = node
			placed[entry.key] = data
			sync_station_for_piece(piece.id, node.global_position)
		redo_stack.append(entry)

func redo() -> void:
	if redo_stack.is_empty():
		return
	var entry: Dictionary = redo_stack.pop_back()
	if entry.action == "place":
		var data: Dictionary = entry.data
		var piece: BuildPiece = BuildCatalog.get_piece(data.id)
		if piece:
			var node := _create_visual(piece)
			node.position = cell_to_world(data.cell)
			node.rotation_degrees = data.rot * 90.0
			_layer_node(data.layer).add_child(node)
			data.node = node
			placed[entry.key] = data
			sync_station_for_piece(piece.id, node.global_position)
		undo_stack.append(entry)
	elif entry.action == "erase":
		_remove_key(entry.key, false)
		undo_stack.append(entry)

func _get_inventory() -> PlayerInventory:
	if player_ref and player_ref.get("inventory"):
		return player_ref.inventory
	var p := get_tree().get_first_node_in_group("player")
	if p and p.get("inventory"):
		return p.inventory
	return null

const STATION_PIECES := {
	"obj_workbench": "workbench",
	"obj_furnace": "furnace",
	"obj_anvil": "anvil",
	"obj_millstone": "millstone",
	"obj_oven": "oven",
	"obj_cooking_pot": "cooking_pot",
	"obj_alchemy": "alchemy",
	"obj_bonfire": "bonfire",
	"obj_sawmill": "sawmill",
}

func sync_station_for_piece(piece_id: String, pos: Vector2) -> void:
	if STATION_PIECES.has(piece_id):
		_spawn_station(STATION_PIECES[piece_id], pos)

func _remove_station_near(center: Vector2) -> void:
	if not get_tree():
		return
	for n in get_tree().get_nodes_in_group("craft_station"):
		if n is CraftStation and n.global_position.distance_to(center) < 6.0:
			n.queue_free()

func _spawn_station(stype: String, pos: Vector2) -> void:
	var st := CraftStation.new()
	st.station_type = stype
	st.global_position = pos + Vector2(TILE * 0.5, TILE * 0.5)
	get_parent().add_child(st)

## Cutaway: jika player di area berlantai dikelilingi dinding kasar → wall transparan
func _update_cutaway() -> void:
	if not player_ref:
		return
	var pcell := world_to_cell(player_ref.global_position)
	var on_floor := placed.has(_key(0, pcell.x, pcell.y))
	# Sederhana: jika di atas lantai, redupkan dinding di radius 3
	var target_alpha: float = 0.35 if on_floor else 1.0
	for key in placed.keys():
		var data: Dictionary = placed[key]
		if data.layer != 1 and not str(data.id).begins_with("roof_"):
			continue
		var node: Node2D = data.get("node", null)
		if node and is_instance_valid(node):
			var cell: Vector2i = data.cell
			var dist: int = abs(cell.x - pcell.x) + abs(cell.y - pcell.y)
			if on_floor and dist <= 4:
				node.modulate.a = 0.35
			else:
				node.modulate.a = 1.0
