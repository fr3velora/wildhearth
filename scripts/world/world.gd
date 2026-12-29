# ==========================================
# world.gd
# Bootstrap scene dunia: hubungkan player, chunk, animasi
# Dibuat: Tahap 1, 2026-12-29
# ==========================================
extends Node2D

@onready var chunk_manager: ChunkManager = $ChunkManager
@onready var ambient: AmbientAnimation = $AmbientAnimation
@onready var player: Player = $Player
@onready var building_manager: BuildingManager = $BuildingManager
@onready var farming_manager: FarmingManager = $FarmingManager

func _ready() -> void:
	# Paksa landscape
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	if GameSettings:
		Engine.max_fps = GameSettings.fps_limit
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED if GameSettings.vsync else DisplayServer.VSYNC_DISABLED
		)

	# Hubungkan sistem
	if chunk_manager and player:
		chunk_manager.set_player(player)
		if GameSettings:
			chunk_manager.set_radius(GameSettings.chunk_radius)
		# Tambah ke group untuk HUD
		chunk_manager.add_to_group("chunk_manager")
		player.add_to_group("player")

	if ambient and chunk_manager:
		ambient.set_chunk_manager(chunk_manager)

	if building_manager and player:
		building_manager.set_player(player)

	# Lighting dasar berdasarkan waktu
	_update_lighting()
	if TimeSync:
		TimeSync.time_updated.connect(func(_h, _m, _s): _update_lighting())

	# Starter workbench dekat spawn
	var wb := CraftStation.new()
	wb.station_type = "workbench"
	wb.position = Vector2(48, 0)
	add_child(wb)

	var fur := CraftStation.new()
	fur.station_type = "furnace"
	fur.position = Vector2(80, 0)
	add_child(fur)

	# Dialog UI (Tahap 7)
	var dui := DialogUI.new()
	dui.name = "DialogUI"
	add_child(dui)

	# Map UI (Tahap 8) — parent ke HUD jika ada, else ke world
	var map_layer := CanvasLayer.new()
	map_layer.name = "MapLayer"
	map_layer.layer = 15
	add_child(map_layer)
	var mm := MinimapUI.new()
	mm.name = "MinimapUI"
	map_layer.add_child(mm)
	var wmap := WorldMapUI.new()
	wmap.name = "WorldMapUI"
	add_child(wmap)

	var sui := SettingsUI.new()
	sui.name = "SettingsUI"
	add_child(sui)

	var tut := TutorialUI.new()
	tut.name = "TutorialUI"
	add_child(tut)

	var pause := PauseMenu.new()
	pause.name = "PauseMenu"
	add_child(pause)

	var ach := AchievementUI.new()
	ach.name = "AchievementUI"
	add_child(ach)

	PerfOptim.apply_quality()

	AudioManager.ensure(get_tree())
	AudioManager.on_event("day")

	# Load save jika ada (setelah player siap)
	await get_tree().process_frame
	if SaveSystem.has_save():
		var data := SaveSystem.load_raw()
		if not data.is_empty():
			SaveSystem.apply_snapshot(data, player, chunk_manager, building_manager)
			print("[World] Save dimuat")

	print("[World] Siap. Seed: ", chunk_manager.get_seed() if chunk_manager else "?")

	# Boss world anchors (jauh dari spawn)
	_spawn_boss("golem_kuno", Vector2(640, -480))
	_spawn_boss("raja_mayat", Vector2(-720, 520))

func _update_lighting() -> void:
	if not TimeSync:
		return
	var factor := TimeSync.get_light_factor()
	# CanvasModulate sederhana
	var modulate_node := get_node_or_null("CanvasModulate") as CanvasModulate
	if not modulate_node:
		modulate_node = CanvasModulate.new()
		modulate_node.name = "CanvasModulate"
		add_child(modulate_node)

	# Siang/malam * cuaca
	var c := Color(factor, factor * 0.95, factor * 0.9)
	c *= WeatherSystem.get_light_mod()
	modulate_node.color = c


func _process(delta: float) -> void:
	SaveSystem.process_auto(delta, player, chunk_manager, building_manager)
	WeatherSystem.process(delta)
	# Auto-siram tiap ~10 dtk saat hujan
	if WeatherSystem.is_raining() and Engine.get_process_frames() % 600 == 0:
		WeatherSystem.try_water_crops(get_tree())


func _spawn_boss(id: String, pos: Vector2) -> void:
	var b := BossEntity.new()
	b.setup_boss(id)
	b.position = pos
	add_child(b)
	MapSystem.add_marker(pos, "boss", b.data.nama if b.data else id)
