# ==========================================
# world_entity.gd
# Entity dasar di dunia: AI sederhana, HP, drop
# Dibuat: Tahap 7, 2026-12-29
# ==========================================
extends CharacterBody2D
class_name WorldEntity

signal died(entity: WorldEntity, drops: Array)

var data: EntityData
var hp: float = 10.0
var state: String = "idle"  # idle, wander, flee, chase, attack, talk
var target: Node2D = null
var wander_dir: Vector2 = Vector2.ZERO
var wander_timer: float = 0.0
var attack_cd: float = 0.0
var _tick_accum: float = 0.0
var _sound_cd: float = 0.0
var is_tamed: bool = false
var tame_progress: float = 0.0
var forage_timer: float = 0.0
var forage_target: Vector2 = Vector2.ZERO
var visual: CanvasItem
var label: Label

const WANDER_INTERVAL := 2.5

func setup(d: EntityData) -> void:
	data = d
	hp = d.max_hp
	name = "Ent_%s" % d.id
	collision_layer = 4
	collision_mask = 1  # world/static if any
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = d.size
	shape.shape = rect
	add_child(shape)

	var tex: Texture2D = SpriteAssets.entity_tex(d.id)
	if tex:
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = true
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		visual = spr
		add_child(visual)
	else:
		var crect := ColorRect.new()
		crect.size = d.size
		crect.position = -d.size * 0.5
		crect.color = d.color
		crect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		visual = crect
		add_child(visual)

	if d.kind == EntityData.Kind.NPC:
		label = Label.new()
		label.text = d.nama
		label.position = Vector2(-30, -d.size.y * 0.5 - 12)
		label.add_theme_font_size_override("font_size", 8)
		label.modulate = Color(1, 1, 1, 0.85)
		add_child(label)

	add_to_group("world_entity")
	match d.kind:
		EntityData.Kind.WILD, EntityData.Kind.LIVESTOCK:
			add_to_group("animal")
		EntityData.Kind.ENEMY:
			add_to_group("enemy")
		EntityData.Kind.NPC:
			add_to_group("npc")
			add_to_group("interactable")

func _physics_process(delta: float) -> void:
	if data == null or hp <= 0.0:
		return
	attack_cd = maxf(0.0, attack_cd - delta)
	# LOD tick (Tahap 11)
	var player := _get_player()
	var interval := 0.05
	if player:
		interval = PerfOptim.entity_tick_interval(global_position, player.global_position)
	_tick_accum += delta
	if _tick_accum < interval:
		move_and_slide()
		return
	_tick_accum = 0.0
	_ai(delta)
	move_and_slide()
	_update_entity_visual()

func _update_entity_visual() -> void:
	if not (visual is Sprite2D) or data == null:
		return
	var spr := visual as Sprite2D
	if absf(velocity.x) > 1.5:
		spr.flip_h = velocity.x < 0.0
	var moving := velocity.length() > 4.0
	var period := 180 if moving else 420
	var has_4 := ResourceLoader.exists("res://assets/sprites/entities/animals/frames/%s_2.png" % data.id)
	var max_f := 4 if has_4 else 2
	var f := int(Time.get_ticks_msec() / period) % max_f
	var ftex := SpriteAssets.entity_frame_tex(data.id, f)
	if ftex:
		spr.texture = ftex

func _ai(delta: float) -> void:
	_sound_cd = maxf(0.0, _sound_cd - delta)
	if data and _sound_cd <= 0.0 and randf() < 0.002:
		AudioManager.play_entity(data.id)
		_sound_cd = 4.0 + randf() * 6.0

	var player := _get_player()
	match data.kind:
		EntityData.Kind.NPC:
			_ai_npc(delta, player)
		EntityData.Kind.ENEMY:
			_ai_hostile(delta, player)
		_:
			# wild / livestock
			if data.is_hostile:
				_ai_hostile(delta, player)
			else:
				_ai_passive(delta, player)

func _ai_passive(delta: float, player: Node2D) -> void:
	# Jinak: ikuti player
	if is_tamed and player:
		state = "follow"
		var dist := global_position.distance_to(player.global_position)
		if dist > 36.0:
			var dir := (player.global_position - global_position).normalized()
			velocity = dir * data.speed * 0.9
		else:
			velocity = velocity.move_toward(Vector2.ZERO, 200.0 * delta)
			# kadang forage di dekat owner
			if data.personality == "forage" and randf() < 0.01:
				_start_forage()
		return

	# Kabur dari player jika skittish / low hp
	if player and data.flee_health_pct > 0.0:
		var dist2 := global_position.distance_to(player.global_position)
		var skittish := data.personality == "skittish"
		var low_hp := hp / data.max_hp <= data.flee_health_pct or data.flee_health_pct >= 0.85
		var fear_range := 80.0 if skittish else 60.0
		if dist2 < fear_range and (low_hp or skittish):
			state = "flee"
			var away := (global_position - player.global_position).normalized()
			velocity = away * data.speed * (1.4 if skittish else 1.2)
			return

	# Curious: dekati player sebentar
	if player and data.personality == "curious" and not is_tamed:
		var d3 := global_position.distance_to(player.global_position)
		if d3 < 100.0 and d3 > 28.0 and randf() < 0.02:
			state = "curious"
			velocity = (player.global_position - global_position).normalized() * data.speed * 0.5
			return

	# Forage / cari makan
	if data.personality in ["forage", "curious", "default"] or data.id.begins_with("burung"):
		forage_timer -= delta
		if state == "forage":
			var to := forage_target - global_position
			if to.length() < 6.0:
				state = "idle"
				velocity = Vector2.ZERO
				if randf() < 0.3:
					AudioManager.play_entity(data.id)
			else:
				velocity = to.normalized() * data.speed * 0.45
			return
		if forage_timer <= 0.0:
			forage_timer = 3.0 + randf() * 5.0
			if randf() < 0.4:
				_start_forage()
				return

	_wander(delta)

func _start_forage() -> void:
	state = "forage"
	forage_target = global_position + Vector2(randf_range(-48, 48), randf_range(-48, 48))
	forage_timer = 2.0 + randf() * 2.0

## Coba jinakkan dengan item di tangan player. Return true jika berhasil jinak.
func try_tame(player: Node2D) -> bool:
	if is_tamed or data == null or not data.tameable:
		return false
	if not player or not player.get("inventory"):
		return false
	var inv = player.inventory
	var item_id: String = data.tame_item
	if item_id.is_empty():
		item_id = "gandum"
	# cek selected atau ada di inv
	var sel = inv.get_selected_item()
	var use_id := ""
	if not sel.is_empty() and str(sel.id) == item_id:
		use_id = item_id
	elif inv.count_item(item_id) > 0:
		use_id = item_id
	else:
		# alternatif buah/gandum untuk burung
		for alt in [item_id, "gandum", "buah", "daging", "biji", "jagung"]:
			if inv.count_item(alt) > 0:
				use_id = alt
				break
	if use_id.is_empty():
		print("[Tame] Butuh makanan: ", item_id)
		return false
	inv.remove_item(use_id, 1)
	tame_progress += data.tame_chance + randf() * 0.15
	AudioManager.play_entity(data.id)
	VFX.sparkle(get_tree(), global_position)
	print("[Tame] ", data.nama, " progress ", snappedf(tame_progress, 0.01))
	if tame_progress >= 1.0:
		is_tamed = true
		state = "follow"
		AudioManager.on_event("ui")
		# play tame sfx if exists
		AudioManager.play_sfx("tame")
		if label == null:
			label = Label.new()
			label.position = Vector2(-20, -data.size.y * 0.5 - 12)
			label.add_theme_font_size_override("font_size", 8)
			add_child(label)
		label.text = "★ " + data.nama
		label.modulate = Color(1.0, 0.9, 0.4)
		print("[Tame] ", data.nama, " jinak!")
		AchievementSystem.add_progress("talk_npc")  # soft meta
		return true
	return false

func _ai_hostile(delta: float, player: Node2D) -> void:
	if not player:
		_wander(delta)
		return
	var dist := global_position.distance_to(player.global_position)
	if dist <= data.attack_range and attack_cd <= 0.0:
		state = "attack"
		velocity = Vector2.ZERO
		_do_attack(player)
		return
	if dist <= data.aggro_range:
		state = "chase"
		var dir := (player.global_position - global_position).normalized()
		velocity = dir * data.speed
		return
	_wander(delta)

func _ai_npc(delta: float, _player: Node2D) -> void:
	# Jadwal sederhana: siang lebih aktif wander, malam idle
	var hour := 12
	if TimeSync:
		hour = TimeSync.current_hour
	if hour >= 6 and hour < 20:
		_wander(delta, data.speed * 0.5)
	else:
		state = "idle"
		velocity = velocity.move_toward(Vector2.ZERO, 200.0 * delta)

func _wander(delta: float, spd: float = -1.0) -> void:
	var s := spd if spd > 0.0 else data.speed * 0.6
	wander_timer -= delta
	if wander_timer <= 0.0:
		wander_timer = WANDER_INTERVAL + randf() * 2.0
		if randf() < 0.3:
			wander_dir = Vector2.ZERO
			state = "idle"
		else:
			wander_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
			state = "wander"
	velocity = wander_dir * s

func _do_attack(player: Node2D) -> void:
	attack_cd = 1.0
	if player is Player and player.stats:
		player.stats.take_damage(data.damage)
		print("[Combat] ", data.nama, " menyerang! -", data.damage, " HP")

func take_hit(amount: float, from: Node2D = null) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	AudioManager.on_event("hit")
	VFX.slash(get_tree(), global_position)
	if data:
		AudioManager.play_entity(data.id)
	if visual:
		visual.modulate = Color(1.5, 0.6, 0.6)
		get_tree().create_timer(0.12).timeout.connect(func():
			if is_instance_valid(visual):
				visual.modulate = Color.WHITE
		)
	if from and data.kind != EntityData.Kind.NPC:
		target = from
		if not data.is_hostile and data.flee_health_pct > 0.0:
			state = "flee"
	if hp <= 0.0:
		_die()

func _die() -> void:
	var drops: Array = _roll_drops()
	# Bonus rarity table untuk musuh
	if data and data.kind == EntityData.Kind.ENEMY:
		for extra in LootTable.roll("enemy_default", 1):
			drops.append({"id": extra.id, "amount": extra.amount})
	emit_signal("died", self, drops)
	var player := _get_player()
	if player and player is Player and player.inventory:
		for d in drops:
			player.inventory.add_item(d.id, d.amount)
			print("[Loot] +%d %s dari %s" % [d.amount, d.id, data.nama if data else "?"])
	AudioManager.on_event("combat")
	if data and data.id == "serigala":
		DialogSystem.add_quest_progress("q_hunt_wolf")
	TutorialSystem.complete("combat")
	AchievementSystem.add_progress("kill_first")
	AchievementSystem.add_progress("kill_20")
	AudioManager.on_event("die")
	queue_free()

func _roll_drops() -> Array:
	var out: Array = []
	if not data:
		return out
	for entry in data.drops:
		if randf() <= float(entry.get("chance", 1.0)):
			var amin: int = int(entry.get("min", 1))
			var amax: int = int(entry.get("max", 1))
			out.append({"id": entry.id, "amount": randi_range(amin, amax)})
	return out

func _get_player() -> Node2D:
	var nodes := get_tree().get_nodes_in_group("player")
	if nodes.size() > 0:
		return nodes[0] as Node2D
	return null

func is_talkable() -> bool:
	return data != null and data.can_talk and hp > 0.0
