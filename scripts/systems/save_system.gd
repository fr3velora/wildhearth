# ==========================================
# save_system.gd
# Save/Load delta: player, building, map, quest, seed
# Dibuat: Tahap 9, 2026-12-29
# ==========================================
extends Node
class_name SaveSystem

const SAVE_DIR := "user://saves/"
const SAVE_PATH := "user://saves/world_01.sav"
const SAVE_VERSION := 1

static var auto_timer: float = 0.0
static var last_save_unix: float = 0.0

static func ensure_dir() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)

## Kumpulkan snapshot dunia
static func collect_snapshot(player: Player, chunk_manager: ChunkManager, building_manager: BuildingManager) -> Dictionary:
	var inv_slots: Array = []
	if player and player.inventory:
		for s in player.inventory.slots:
			if s == null:
				inv_slots.append(null)
			else:
				inv_slots.append({"id": s.id, "amount": s.amount})

	var stats_data := {}
	if player and player.stats:
		stats_data = {
			"hp": player.stats.hp,
			"stamina": player.stats.stamina,
			"hunger": player.stats.hunger,
			"energy": player.stats.energy,
		}

	var building_data: Array = []
	if building_manager:
		for key in building_manager.placed.keys():
			var d: Dictionary = building_manager.placed[key]
			building_data.append({
				"key": key,
				"id": d.id,
				"rot": d.get("rot", 0),
				"layer": d.get("layer", 0),
				"cell": {"x": d.cell.x, "y": d.cell.y} if d.get("cell") else {"x": 0, "y": 0},
			})

	var unlocked_pieces: Array = []
	for p in BuildCatalog.get_all():
		if p.unlocked and p.blueprint_id != "":
			unlocked_pieces.append(p.id)

	var quests: Dictionary = {}
	DialogSystem._ensure()
	for qid in DialogSystem._quests.keys():
		var q: Dictionary = DialogSystem._quests[qid]
		quests[qid] = {
			"status": q.get("status", "available"),
			"progress": q.get("progress", 0),
		}

	var map_discovered: Array = MapSystem.discovered.keys()
	var map_waypoints: Dictionary = {}
	for id in MapSystem.waypoints.keys():
		var wp: Dictionary = MapSystem.waypoints[id]
		map_waypoints[id] = {
			"name": wp.name,
			"pos": {"x": wp.pos.x, "y": wp.pos.y},
			"icon": wp.get("icon", "pin"),
		}
	var map_markers: Array = []
	for m in MapSystem.markers:
		map_markers.append({
			"pos": {"x": m.pos.x, "y": m.pos.y},
			"type": m.type,
			"name": m.name,
		})

	# Map chunk images as base64-ish raw — skip heavy; regenerate from biomes on revisit
	# Store only discovered keys; images rebuild when chunks load

	var seed_val := 0
	if chunk_manager:
		seed_val = chunk_manager.get_seed()

	var time_data := {
		"hour": TimeSync.current_hour if TimeSync else 12,
		"minute": TimeSync.current_minute if TimeSync else 0,
		"day": TimeSync.current_day if TimeSync else 1,
		"month": TimeSync.current_month if TimeSync else 1,
		"year": TimeSync.current_year if TimeSync else 2026,
		"season": TimeSync.current_season if TimeSync else "Spring",
	}

	var farm_data: Array = []
	if player and player.get_tree():
		for n in player.get_tree().get_nodes_in_group("farm_plot"):
			if n is FarmPlot:
				farm_data.append({
					"pos": {"x": n.position.x, "y": n.position.y},
					"gx": n.global_position.x,
					"gy": n.global_position.y,
					"state": int(n.state),
					"seed_id": n.seed_id,
					"watered": n.watered,
					"grow_progress": n.grow_progress,
				})

	return {
		"version": SAVE_VERSION,
		"unix": Time.get_unix_time_from_system(),
		"farm_plots": farm_data,
		"seed": seed_val,
		"player_pos": {"x": player.global_position.x, "y": player.global_position.y} if player else {"x": 0, "y": 0},
		"stats": stats_data,
		"inventory": inv_slots,
		"hotbar_selected": player.inventory.hotbar_selected if player and player.inventory else 0,
		"building": building_data,
		"unlocked_pieces": unlocked_pieces,
		"quests": quests,
		"map_discovered": map_discovered,
		"map_waypoints": map_waypoints,
		"map_markers": map_markers,
		"time": time_data,
		"achievements": AchievementSystem.export_save(),
	}

static func save_game(player: Player, chunk_manager: ChunkManager, building_manager: BuildingManager) -> bool:
	ensure_dir()
	var data := collect_snapshot(player, chunk_manager, building_manager)
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("[Save] Gagal buka file: " + str(FileAccess.get_open_error()))
		return false
	file.store_var(data)
	file.close()
	last_save_unix = data.unix
	print("[Save] Tersimpan: ", SAVE_PATH, " seed=", data.seed)
	return true

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

static func load_raw() -> Dictionary:
	if not has_save():
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var data = file.get_var()
	file.close()
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data

static func apply_snapshot(data: Dictionary, player: Player, chunk_manager: ChunkManager, building_manager: BuildingManager) -> bool:
	if data.is_empty():
		return false

	# Seed: set generator if possible
	if chunk_manager and chunk_manager.generator and data.has("seed"):
		var s: int = int(data.seed)
		chunk_manager.generator.world_seed = s
		chunk_manager.generator._setup_noise()
		if chunk_manager.ruin_generator:
			chunk_manager.ruin_generator = RuinGenerator.new(s)

	# Player position & stats
	if player and data.has("player_pos"):
		player.global_position = Vector2(data.player_pos.x, data.player_pos.y)
	if player and player.stats and data.has("stats"):
		var st: Dictionary = data.stats
		player.stats.hp = float(st.get("hp", 100))
		player.stats.stamina = float(st.get("stamina", 100))
		player.stats.hunger = float(st.get("hunger", 100))
		player.stats.energy = float(st.get("energy", 100))

	# Inventory
	if player and player.inventory and data.has("inventory"):
		var slots: Array = data.inventory
		player.inventory.slots.clear()
		player.inventory.slots.resize(PlayerInventory.GRID_SIZE)
		for i in range(mini(slots.size(), PlayerInventory.GRID_SIZE)):
			var s = slots[i]
			if s == null or (s is Dictionary and s.is_empty()):
				player.inventory.slots[i] = null
			else:
				player.inventory.slots[i] = {"id": s.id, "amount": int(s.amount)}
		player.inventory.hotbar_selected = int(data.get("hotbar_selected", 0))
		player.inventory.inventory_changed.emit()

	# Building
	if building_manager and data.has("building"):
		# Clear existing
		for key in building_manager.placed.keys():
			var d: Dictionary = building_manager.placed[key]
			if d.has("node") and is_instance_valid(d.node):
				d.node.queue_free()
		building_manager.placed.clear()
		for entry in data.building:
			var piece: BuildPiece = BuildCatalog.get_piece(entry.id)
			if not piece:
				continue
			# Temporarily unlock for restore
			var was := piece.unlocked
			piece.unlocked = true
			var cell := Vector2i(int(entry.cell.x), int(entry.cell.y))
			var key: String = entry.key
			var node = building_manager._create_visual(piece)
			node.position = building_manager.cell_to_world(cell)
			node.rotation_degrees = int(entry.get("rot", 0)) * 90.0 if piece.rotatable else 0.0
			building_manager._layer_node(piece.layer).add_child(node)
			building_manager.placed[key] = {
				"id": piece.id,
				"rot": int(entry.get("rot", 0)),
				"node": node,
				"layer": int(entry.get("layer", piece.layer)),
				"cell": cell,
			}
			building_manager.sync_station_for_piece(piece.id, node.global_position)
			piece.unlocked = was or piece.unlocked

	# Blueprint unlocks
	if data.has("unlocked_pieces"):
		for pid in data.unlocked_pieces:
			var p: BuildPiece = BuildCatalog.get_piece(pid)
			if p:
				p.unlocked = true

	# Quests
	if data.has("quests"):
		DialogSystem._ensure()
		for qid in data.quests.keys():
			if DialogSystem._quests.has(qid):
				DialogSystem._quests[qid].status = data.quests[qid].get("status", "available")
				DialogSystem._quests[qid].progress = int(data.quests[qid].get("progress", 0))

	# Map
	MapSystem.discovered.clear()
	MapSystem.chunk_images.clear()
	MapSystem.waypoints.clear()
	MapSystem.markers.clear()
	if data.has("map_discovered"):
		for key in data.map_discovered:
			MapSystem.discovered[key] = true
			MapSystem.chunk_images[key] = MapSystem._blank_image()
	if data.has("map_waypoints"):
		for id in data.map_waypoints.keys():
			var wp: Dictionary = data.map_waypoints[id]
			MapSystem.waypoints[id] = {
				"name": wp.name,
				"pos": Vector2(wp.pos.x, wp.pos.y),
				"icon": wp.get("icon", "pin"),
			}
	if data.has("map_markers"):
		for m in data.map_markers:
			MapSystem.markers.append({
				"pos": Vector2(m.pos.x, m.pos.y),
				"type": m.type,
				"name": m.name,
			})

	# Time
	if TimeSync and data.has("time"):
		var td: Dictionary = data.time
		TimeSync.set_manual_time(int(td.get("hour", 12)), int(td.get("minute", 0)))
		TimeSync.current_day = int(td.get("day", 1))
		TimeSync.current_month = int(td.get("month", 1))
		TimeSync.current_year = int(td.get("year", 2026))
		if td.has("season"):
			TimeSync.current_season = str(td.season)

	# Achievements
	if data.has("achievements"):
		AchievementSystem.import_save(data.achievements)

	# Farm plots
	if data.has("farm_plots") and player:
		var parent = player.get_parent()
		var fm = parent.get_node_or_null("FarmingManager") if parent else null
		for fp in data.farm_plots:
			var plot := FarmPlot.new()
			plot.position = Vector2(fp.pos.x, fp.pos.y)
			plot.state = int(fp.state) as FarmPlot.State
			plot.seed_id = str(fp.get("seed_id", ""))
			plot.watered = bool(fp.get("watered", false))
			plot.grow_progress = float(fp.get("grow_progress", 0.0))
			if fm:
				fm.add_child(plot)
				if fm.get("plots") != null:
					var cell := Vector2i(int(plot.position.x / 16.0), int(plot.position.y / 16.0))
					fm.plots["%d,%d" % [cell.x, cell.y]] = plot
			elif parent:
				parent.add_child(plot)

	# Force chunk refresh around player
	if chunk_manager and player:
		chunk_manager.last_player_chunk = Vector2i(9999, 9999)

	print("[Load] Snapshot diterapkan")
	return true

static func process_auto(delta: float, player: Player, cm: ChunkManager, bm: BuildingManager) -> void:
	if not GameSettings:
		return
	var interval_sec: float = float(GameSettings.auto_save_interval) * 60.0
	if interval_sec <= 0.0:
		return
	auto_timer += delta
	if auto_timer >= interval_sec:
		auto_timer = 0.0
		save_game(player, cm, bm)
		print("[Save] Auto-save")
