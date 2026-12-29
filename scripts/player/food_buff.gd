# ==========================================
# food_buff.gd
# Buff makanan sederhana
# Dibuat: Tahap 5, 2026-12-29
# ==========================================
extends Node
class_name FoodBuff

## active buffs: { id, time_left, stamina_rate, hp_rate, speed_mult }
var buffs: Array = []

func apply_food(item_id: String, stats: PlayerStats) -> bool:
	var restored := false
	match item_id:
		"roti":
			stats.restore_hunger(35.0)
			stats.restore_stamina(25.0)
			_add_buff("roti", 120.0, 2.0, 0.0, 1.0)
			restored = true
		"kentang", "wortel", "jagung", "buah":
			stats.restore_hunger(15.0)
			restored = true
		"labu":
			stats.restore_hunger(30.0)
			stats.heal(10.0)
			restored = true
		"sup_sayur":
			stats.restore_hunger(40.0)
			_add_buff("sup", 180.0, 0.0, 1.5, 1.0)
			restored = true
		"kue":
			stats.restore_hunger(25.0)
			_add_buff("kue", 90.0, 0.0, 0.0, 1.25)
			restored = true
		"keju":
			stats.restore_hunger(20.0)
			stats.restore_energy(15.0)
			restored = true
		"telur", "susu", "madu":
			stats.restore_hunger(10.0)
			restored = true
		_:
			return false
	print("[Food] Makan ", item_id)
	return restored

func _add_buff(id: String, duration: float, stam: float, hp: float, speed: float) -> void:
	buffs.append({"id": id, "time": duration, "stam": stam, "hp": hp, "speed": speed})

func _process(delta: float) -> void:
	var stats := get_parent().get_node_or_null("PlayerStats") as PlayerStats
	var i := 0
	while i < buffs.size():
		var b: Dictionary = buffs[i]
		b.time -= delta
		if stats:
			if b.stam > 0.0:
				stats.restore_stamina(b.stam * delta)
			if b.hp > 0.0:
				stats.heal(b.hp * delta)
		if b.time <= 0.0:
			buffs.remove_at(i)
		else:
			buffs[i] = b
			i += 1

func get_speed_multiplier() -> float:
	var m: float = 1.0
	for b in buffs:
		m = maxf(m, float(b.speed))
	return m
