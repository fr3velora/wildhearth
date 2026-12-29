# ==========================================
# player.gd
# Controller pemain: gerakan, mining, inventory
# Dibuat: Tahap 1, update Tahap 2, 2026-12-29
# ==========================================
extends CharacterBody2D
class_name Player

const SPEED_WALK := 80.0
const SPEED_SPRINT := 140.0
const ACCELERATION := 800.0
const FRICTION := 900.0
const MINE_RANGE := 28.0
const MINE_COOLDOWN := 0.35

@onready var sprite: Sprite2D = $Sprite
var _foot_cd: float = 0.0
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D
@onready var stats: PlayerStats = $PlayerStats
@onready var inventory: PlayerInventory = $PlayerInventory
@onready var food_buff: FoodBuff = $FoodBuff

## Virtual joystick & touch action state
var touch_direction: Vector2 = Vector2.ZERO
var sprint_enabled: bool = false
var last_direction: Vector2 = Vector2.DOWN
var _mine_timer: float = 0.0
var _action_anim: String = ""
var _action_timer: float = 0.0

func _ready() -> void:
	if camera:
		camera.make_current()
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 8.0
		camera.zoom = Vector2(3.0, 3.0)

	if stats:
		stats.died.connect(_on_died)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var pui = get_tree().get_first_node_in_group("pause_menu")
		if pui and pui.has_method("toggle"):
			pui.toggle()

func _physics_process(delta: float) -> void:
	_mine_timer = maxf(0.0, _mine_timer - delta)
	if _action_timer > 0.0:
		_action_timer = maxf(0.0, _action_timer - delta)
		if _action_timer <= 0.0:
			_action_anim = ""

	var input_dir := _get_input_direction()

	if input_dir != Vector2.ZERO:
		last_direction = input_dir
		TutorialSystem.complete("move")
		if stats:
			stats.is_moving = true
			stats.is_sprinting = sprint_enabled and stats.can_sprint()
			var mult: float = food_buff.get_speed_multiplier() if food_buff else 1.0
			var target_speed := (SPEED_SPRINT if stats.is_sprinting else SPEED_WALK) * mult
			velocity = velocity.move_toward(input_dir * target_speed, ACCELERATION * delta)
	else:
		if stats:
			stats.is_moving = false
			stats.is_sprinting = false
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)

	# Air: gerak lebih lambat
	if _in_water():
		velocity *= 0.55
	move_and_slide()
	_foot_cd = maxf(0.0, _foot_cd - delta)
	if velocity.length() > 20.0 and _foot_cd <= 0.0:
		if _in_water():
			AudioManager.on_event("footstep_water")
			VFX.splash(get_tree(), global_position)
		else:
			AudioManager.on_event("footstep")
		_foot_cd = 0.28
	_update_visual()

func _unhandled_input(event: InputEvent) -> void:
	# Ketuk langsung di dunia (sentuh/klik kiri) untuk interaksi / serang / tambang
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _is_ui_open():
			return
		var bm_active = get_tree().get_first_node_in_group("building_manager")
		if bm_active and bm_active.get("build_mode_active"):
			return
		perform_primary_action()
		get_viewport().set_input_as_handled()

## Tombol Aksi utama (sentuh layar): bicara NPC, buka peti, jinakkan, serang, bertani, atau tambang
func perform_primary_action() -> void:
	if _is_ui_open():
		return
	var bm_active = get_tree().get_first_node_in_group("building_manager")
	if bm_active and bm_active.get("build_mode_active"):
		return
	if _try_talk_npc():
		return
	if _try_open_chest():
		return
	if _try_tame_entity():
		return
	if _try_attack_entity():
		return
	var fm = get_tree().get_first_node_in_group("farming_manager")
	if fm and fm.has_method("try_farm_at"):
		var target_pos := global_position + last_direction.normalized() * 18.0
		if fm.try_farm_at(target_pos):
			return
	_try_mine()

func perform_eat() -> void:
	if _is_ui_open():
		return
	_try_eat()

func perform_fish() -> void:
	if _is_ui_open():
		return
	_try_fish()

func perform_set_home() -> void:
	MapSystem.set_home(global_position)
	AchievementSystem.add_progress("build_home")
	print("[Map] Rumah diset di ", global_position)

func perform_save() -> void:
	_manual_save()

func perform_load() -> void:
	_manual_load()

func set_sprint_toggled(active: bool) -> void:
	sprint_enabled = active

func _is_ui_open() -> bool:
	for n in get_tree().get_nodes_in_group("game_ui_panel"):
		if n is Control and n.visible:
			return true
	for grp in ["dialog_ui", "pause_menu", "settings_ui", "world_map_ui", "achievement_ui"]:
		var ui = get_tree().get_first_node_in_group(grp)
		if ui is Control and ui.visible:
			return true
	return false

func _get_input_direction() -> Vector2:
	if touch_direction.length() > 0.1:
		return touch_direction.normalized() if touch_direction.length() > 1.0 else touch_direction
	return Vector2.ZERO

func set_touch_direction(dir: Vector2) -> void:
	touch_direction = dir

func _try_mine() -> void:
	if _mine_timer > 0.0:
		return
	if not inventory:
		return
	# Jangan mine saat inventory/crafting UI terbuka
	for n in get_tree().get_nodes_in_group("game_ui_panel"):
		if n is Control and n.visible:
			return
	# Jangan mine saat build mode
	var bm = get_tree().get_first_node_in_group("building_manager")
	if bm and bm.get("build_mode_active"):
		return

	var tool: ItemData = inventory.get_selected_tool()
	# Bisa juga mine tanpa tool untuk tree? Spec bilang tangan / axe kayu — untuk tree min axe
	var nearest: MiningNode = _find_nearest_mining_node()
	if not nearest:
		return

	_mine_timer = MINE_COOLDOWN
	_action_anim = "slice" if nearest.required_tool == "axe" else "crush"
	_action_timer = 0.32

	if stats:
		stats.stamina = maxf(0.0, stats.stamina - 3.0)

	var result: Dictionary = nearest.try_mine(tool)
	if not result.get("ok", false):
		var reason: String = result.get("reason", "")
		match reason:
			"wrong_tool":
				print("[Mine] Tool salah (butuh %s)" % nearest.required_tool)
			"tier_low":
				print("[Mine] Tier tool terlalu rendah")
			"no_tool":
				print("[Mine] Tidak ada tool di hotbar")
			"depleted":
				pass
		return

	if result.get("depleted", false):
		var drops: Array = result.get("drops", [])
		for d in drops:
			var leftover: int = inventory.add_item(d.id, d.amount)
			if leftover > 0:
				print("[Mine] Inventory penuh, sisa %d %s" % [leftover, d.id])
			else:
				print("[Mine] +%d %s" % [d.amount, d.id])
				TutorialSystem.complete("mine")
				AchievementSystem.add_progress("mine_first")
				AchievementSystem.add_progress("mine_10")
				AchievementSystem.add_progress("mine_50")
				AudioManager.on_event("mine")

func _find_nearest_mining_node() -> MiningNode:
	var best: MiningNode = null
	var best_dist := MINE_RANGE
	# Cari di tree (semua Area2D di group mining_node)
	var nodes := get_tree().get_nodes_in_group("mining_node")
	for n in nodes:
		if n is MiningNode and not n.is_depleted:
			var d: float = global_position.distance_to(n.global_position)
			if d < best_dist:
				best_dist = d
				best = n
	return best

## Bicara dengan NPC terdekat
func _try_talk_npc() -> bool:
	var npc := _find_nearest_npc()
	if not npc:
		return false
	var ui = get_tree().get_first_node_in_group("dialog_ui")
	if ui and ui.has_method("open_for"):
		ui.open_for(npc)
		return true
	print("[Dialog] ", npc.data.nama if npc.data else "NPC")
	return true

func _find_nearest_npc() -> WorldEntity:
	var best: WorldEntity = null
	var best_dist := MINE_RANGE + 8.0
	for n in get_tree().get_nodes_in_group("npc"):
		if n is WorldEntity and n.is_talkable():
			var d: float = global_position.distance_to(n.global_position)
			if d < best_dist:
				best_dist = d
				best = n
	return best

## Serang entity (hewan/musuh) dengan weapon atau tangan
func _try_tame_entity() -> bool:
	# Interact + makanan di hotbar → jinakkan burung/hewan tameable
	var space := get_world_2d().direct_space_state
	var best: WorldEntity = null
	var best_d := 36.0
	for n in get_tree().get_nodes_in_group("animal"):
		if n is WorldEntity and is_instance_valid(n):
			var d := global_position.distance_to(n.global_position)
			if d < best_d:
				best_d = d
				best = n
	if best and best.data and best.data.tameable and not best.is_tamed:
		return best.try_tame(self)
	return false

func _try_attack_entity() -> bool:

	if _mine_timer > 0.0:
		return false
	var ent := _find_nearest_hostile_or_animal()
	if not ent:
		return false
	_mine_timer = MINE_COOLDOWN
	_action_anim = "slice"
	_action_timer = 0.32
	var dmg := 4.0
	if inventory:
		var tool: ItemData = inventory.get_selected_tool()
		var sel = inventory.get_selected_item()
		if tool and tool.tipe == ItemData.ItemType.WEAPON:
			dmg = 8.0 + tool.tool_tier * 4.0
		elif sel and sel.has("id"):
			var it: ItemData = ItemRegistry.get_item(sel.id)
			if it and it.tipe == ItemData.ItemType.WEAPON:
				dmg = 8.0 + it.tool_tier * 4.0
		elif tool and tool.tool_type in ["axe", "pickaxe"]:
			dmg = 3.0 + tool.tool_power
	if stats:
		stats.stamina = maxf(0.0, stats.stamina - 4.0)
	ent.take_hit(dmg, self)
	# Quest progress
	if ent.hp <= 0.0 and ent.data and ent.data.id == "serigala":
		DialogSystem.add_quest_progress("q_hunt_wolf")
	return true

func _find_nearest_hostile_or_animal() -> WorldEntity:
	var best: WorldEntity = null
	var best_dist := MINE_RANGE
	for n in get_tree().get_nodes_in_group("world_entity"):
		if n is WorldEntity and n.is_tamed:
			continue
		if n is WorldEntity and n.hp > 0.0 and n.data and n.data.kind != EntityData.Kind.NPC:
			var d: float = global_position.distance_to(n.global_position)
			if d < best_dist:
				best_dist = d
				best = n
	return best

func _manual_save() -> void:
	var cm = get_tree().get_first_node_in_group("chunk_manager")
	var bm = get_tree().get_first_node_in_group("building_manager")
	if SaveSystem.save_game(self, cm, bm):
		AchievementSystem.add_progress("survive_day")
		print("[Save] Manual OK")

func _manual_load() -> void:
	if not SaveSystem.has_save():
		print("[Load] Tidak ada save")
		return
	var data := SaveSystem.load_raw()
	var cm = get_tree().get_first_node_in_group("chunk_manager")
	var bm = get_tree().get_first_node_in_group("building_manager")
	SaveSystem.apply_snapshot(data, self, cm, bm)

func _in_water() -> bool:
	var cm = get_tree().get_first_node_in_group("chunk_manager")
	if cm and cm.generator:
		var wx := int(global_position.x / 16.0)
		var wy := int(global_position.y / 16.0)
		return cm.generator.is_water(wx, wy)
	return false

func _toggle_map() -> void:
	var ui = get_tree().get_first_node_in_group("world_map_ui")
	if ui and ui.has_method("toggle"):
		ui.toggle()

func _try_fish() -> void:
	var cm = get_tree().get_first_node_in_group("chunk_manager")
	var gen: WorldGenerator = cm.generator if cm else null
	if FishingSystem.try_start(self, gen):
		AchievementSystem.add_progress("fish_first")
		AchievementSystem.add_progress("fish_15")

func _process(delta: float) -> void:
	FishingSystem.process(delta)

## Buka peti reruntuhan terdekat (Tahap 6). Return true jika ada peti.
func _try_open_chest() -> bool:
	var chest: RuinChest = _find_nearest_chest()
	if not chest:
		return false
	var items: Array = chest.try_open()
	if items.is_empty():
		print("[Chest] Peti sudah kosong")
		return true
	if not inventory:
		return true
	for d in items:
		var leftover: int = inventory.add_item(d.id, d.amount)
		if leftover > 0:
			print("[Chest] Inventory penuh, sisa %d %s" % [leftover, d.id])
		else:
			print("[Chest] +%d %s" % [d.amount, d.id])
	return true

func _find_nearest_chest() -> RuinChest:
	var best: RuinChest = null
	var best_dist := MINE_RANGE
	for n in get_tree().get_nodes_in_group("ruin_chest"):
		if n is RuinChest and not n.is_opened:
			var d: float = global_position.distance_to(n.global_position)
			if d < best_dist:
				best_dist = d
				best = n
	return best

func _update_visual() -> void:
	if not sprite:
		return
	var dir := "down"
	if absf(velocity.x) > absf(velocity.y):
		dir = "right" if velocity.x > 0 else "left"
	elif absf(velocity.y) > 0.1:
		dir = "down" if velocity.y > 0 else "up"
	else:
		dir = str(sprite.get_meta("facing", "down"))
	sprite.set_meta("facing", dir)

	var path := ""
	if _action_anim != "" and _action_timer > 0.0:
		var aframe := int(Time.get_ticks_msec() / 65) % 8
		path = "res://assets/sprites/player/body_a/%s_%s_%d.png" % [_action_anim, dir, aframe]
	elif velocity.length() > 8.0:
		var sprinting := stats != null and stats.is_sprinting
		var state := "run" if sprinting else "walk"
		var period := 90 if sprinting else 115
		var wframe := int(Time.get_ticks_msec() / period) % 6
		path = "res://assets/sprites/player/body_a/%s_%s_%d.png" % [state, dir, wframe]
		if not ResourceLoader.exists(path):
			path = "res://assets/sprites/player/player_%s_%d.png" % [dir, wframe % 4]
	else:
		var iframe := int(Time.get_ticks_msec() / 220) % 4
		path = "res://assets/sprites/player/body_a/idle_%s_%d.png" % [dir, iframe]
		if not ResourceLoader.exists(path):
			path = "res://assets/sprites/player/player_idle_%s.png" % dir

	var tex: Texture2D = SpriteAssets.tex(path)
	if tex:
		sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.flip_h = false


func _on_died() -> void:
	global_position = Vector2.ZERO
	if stats:
		stats.hp = PlayerStats.MAX_HP
		stats.stamina = PlayerStats.MAX_STAMINA
		stats.hunger = PlayerStats.MAX_HUNGER
		stats.energy = PlayerStats.MAX_ENERGY
	print("[Player] Mati dan respawn di (0,0)")

func _try_eat() -> void:
	if not inventory or not food_buff or not stats:
		return
	var s: Dictionary = inventory.get_selected_item()
	if s.is_empty():
		return
	var data: ItemData = ItemRegistry.get_item(s.id)
	if not data or data.tipe != ItemData.ItemType.FOOD:
		return
	if food_buff.apply_food(s.id, stats):
		inventory.remove_item(s.id, 1)
		AchievementSystem.add_progress("eat_food")
		AudioManager.on_event("eat")
		TutorialSystem.complete("farm")

