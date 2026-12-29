# ==========================================
# boss_entity.gd
# Boss: Golem Kuno & Raja Mayat
# Dibuat: Tahap 10, 2026-12-29
# ==========================================
extends WorldEntity
class_name BossEntity

var boss_id: String = "golem_kuno"
var phase: int = 1
var special_cd: float = 0.0

func setup_boss(id: String) -> void:
	boss_id = id
	var d := EntityData.new()
	d.id = id
	d.kind = EntityData.Kind.ENEMY
	d.is_hostile = true
	d.aggro_range = 120.0
	d.attack_range = 28.0
	match id:
		"golem_kuno":
			d.nama = "Golem Kuno"
			d.color = Color(0.45, 0.42, 0.38)
			d.max_hp = 200.0
			d.speed = 22.0
			d.damage = 18.0
			d.size = Vector2(28, 28)
			d.drops = []
		"raja_mayat":
			d.nama = "Raja Mayat"
			d.color = Color(0.35, 0.5, 0.35)
			d.max_hp = 160.0
			d.speed = 32.0
			d.damage = 16.0
			d.size = Vector2(20, 24)
			d.drops = []
		_:
			d.nama = "Boss"
			d.max_hp = 100.0
			d.speed = 30.0
			d.damage = 12.0
			d.size = Vector2(20, 20)
	setup(d)
	add_to_group("boss")
	AudioManager.on_event("boss_roar")
	AudioManager.on_event("boss")

func _ai(delta: float) -> void:
	special_cd = maxf(0.0, special_cd - delta)
	var player := _get_player()
	if not player:
		_wander(delta)
		return
	var dist := global_position.distance_to(player.global_position)
	# Phase 2 at half HP
	if hp <= data.max_hp * 0.5:
		phase = 2
	if dist <= data.attack_range and attack_cd <= 0.0:
		state = "attack"
		velocity = Vector2.ZERO
		_do_attack(player)
		if phase >= 2 and special_cd <= 0.0:
			_special(player)
		return
	if dist <= data.aggro_range:
		state = "chase"
		var dir := (player.global_position - global_position).normalized()
		var spd := data.speed * (1.25 if phase >= 2 else 1.0)
		velocity = dir * spd
		return
	_wander(delta)

func _special(player: Node2D) -> void:
	special_cd = 5.0
	if boss_id == "golem_kuno":
		# Slam: extra damage
		if player is Player and player.stats:
			player.stats.take_damage(data.damage * 0.8)
			print("[Boss] Golem slam!")
		AudioManager.on_event("combat")
	elif boss_id == "raja_mayat":
		# Life drain
		if player is Player and player.stats:
			player.stats.take_damage(8.0)
			hp = minf(data.max_hp, hp + 10.0)
			print("[Boss] Raja Mayat drain!")
		AudioManager.on_event("combat")

func _die() -> void:
	var table := "boss_golem" if boss_id == "golem_kuno" else "boss_lich"
	var loot: Array = LootTable.roll(table, 4)
	var player := _get_player()
	if player and player is Player and player.inventory:
		for d in loot:
			player.inventory.add_item(d.id, d.amount)
			var extra := (" [%s]" % d.affix) if d.get("affix", "") != "" else ""
			print("[Boss Loot] +%d %s%s" % [d.amount, d.id, extra])
	AudioManager.on_event("day")
	TutorialSystem.complete("combat")
	AudioManager.on_event("die")
	queue_free()
