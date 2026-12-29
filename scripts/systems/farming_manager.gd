# ==========================================
# farming_manager.gd
# Hoe, tanam, siram, panen
# Dibuat: Tahap 5, 2026-12-29
# ==========================================
extends Node2D
class_name FarmingManager

const TILE := 16

## cell key "x,y" -> FarmPlot
var plots: Dictionary = {}

func _ready() -> void:
	add_to_group("farming_manager")

func _unhandled_input(event: InputEvent) -> void:
	# Farm actions on left click when holding farm tools / seed
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	# Skip if UI / build mode
	for n in get_tree().get_nodes_in_group("game_ui_panel"):
		if n is Control and n.visible:
			return
	var bm = get_tree().get_first_node_in_group("building_manager")
	if bm and bm.get("build_mode_active"):
		return

	var mouse := get_global_mouse_position()
	if try_farm_at(mouse):
		get_viewport().set_input_as_handled()

func try_farm_at(world_pos: Vector2) -> bool:
	var player := get_tree().get_first_node_in_group("player") as Player
	if not player or not player.inventory:
		return false
	# Harus dekat player
	if player.global_position.distance_to(world_pos) > 48.0:
		return false

	var tool: ItemData = player.inventory.get_selected_tool()
	var selected: Dictionary = player.inventory.get_selected_item()

	if tool and tool.tool_type == "hoe":
		_till_at(world_pos)
		return true
	if tool and tool.tool_type == "watering_can":
		_water_at(world_pos)
		return true

	# Seed di hotbar (item id starts with bibit_)
	if not selected.is_empty() and str(selected.id).begins_with("bibit_"):
		_plant_at(world_pos, selected.id, player.inventory)
		return true

	# Hands harvest grown crop if one exists here
	var k := _key(_cell(world_pos))
	if plots.has(k):
		_harvest_at(world_pos, player.inventory)
		return true
	return false

func _cell(pos: Vector2) -> Vector2i:
	return Vector2i(int(floor(pos.x / TILE)), int(floor(pos.y / TILE)))

func _key(c: Vector2i) -> String:
	return "%d,%d" % [c.x, c.y]

func _get_or_create_plot(cell: Vector2i) -> FarmPlot:
	var k := _key(cell)
	if plots.has(k):
		return plots[k]
	var plot := FarmPlot.new()
	plot.position = Vector2(cell.x * TILE, cell.y * TILE)
	add_child(plot)
	plots[k] = plot
	return plot

func _till_at(pos: Vector2) -> void:
	TutorialSystem.complete("farm")

	var plot := _get_or_create_plot(_cell(pos))
	if plot.till():
		AchievementSystem.add_progress("farm_first")
		AchievementSystem.add_progress("farm_10")
		AchievementSystem.add_progress("farm_25")
		AudioManager.on_event("till")
		VFX.dust(get_tree(), plot.global_position)
		print("[Farm] Tanah dicangkul")

func _plant_at(pos: Vector2, seed_id: String, inv: PlayerInventory) -> void:
	var k := _key(_cell(pos))
	if not plots.has(k):
		AchievementSystem.add_progress("farm_first")
		AchievementSystem.add_progress("farm_10")
		AchievementSystem.add_progress("farm_25")
		print("[Farm] Cangkul dulu")
		return
	var plot: FarmPlot = plots[k]
	if inv.count_item(seed_id) < 1:
		return
	if plot.plant(seed_id):
		inv.remove_item(seed_id, 1)
		AchievementSystem.add_progress("farm_first")
		AchievementSystem.add_progress("farm_10")
		AchievementSystem.add_progress("farm_25")
		print("[Farm] Ditanam: ", seed_id)

func _water_at(pos: Vector2) -> void:
	var k := _key(_cell(pos))
	if not plots.has(k):
		return
	if plots[k].water():
		AchievementSystem.add_progress("farm_first")
		AchievementSystem.add_progress("farm_10")
		AchievementSystem.add_progress("farm_25")
		AudioManager.on_event("water_can")
		VFX.splash(get_tree(), plots[k].global_position if plots.has(k) else pos)
		print("[Farm] Disiram")

func _harvest_at(pos: Vector2, inv: PlayerInventory) -> void:
	# achievement on successful harvest below
	var k := _key(_cell(pos))
	if not plots.has(k):
		return
	var drops: Array = plots[k].harvest()
	for d in drops:
		inv.add_item(d.id, d.amount)
		AchievementSystem.add_progress("farm_first")
		AchievementSystem.add_progress("farm_10")
		AchievementSystem.add_progress("farm_25")
		AudioManager.on_event("harvest")
		VFX.sparkle(get_tree(), plots[k].global_position)
		print("[Farm] Panen +", d.amount, " ", d.id)
