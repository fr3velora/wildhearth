# ==========================================
# player_stats.gd
# Status pemain: HP, Stamina, Hunger, Energy
# Dibuat: Tahap 1, 2026-12-29
# ==========================================
extends Node
class_name PlayerStats

signal hp_changed(current: float, max_val: float)
signal stamina_changed(current: float, max_val: float)
signal hunger_changed(current: float, max_val: float)
signal energy_changed(current: float, max_val: float)
signal died

# Nilai maksimal
const MAX_HP := 100.0
const MAX_STAMINA := 100.0
const MAX_HUNGER := 100.0
const MAX_ENERGY := 100.0

# Nilai saat ini
var hp: float = MAX_HP
var stamina: float = MAX_STAMINA
var hunger: float = MAX_HUNGER
var energy: float = MAX_ENERGY

# Rate depletion (per detik real-time)
const HUNGER_DRAIN_RATE := 0.05   # ~33 menit full -> empty
const ENERGY_DRAIN_RATE := 0.03
const STAMINA_REGEN_RATE := 8.0   # regen per detik saat idle
const STAMINA_DRAIN_WALK := 2.0
const STAMINA_DRAIN_SPRINT := 12.0

var is_sprinting: bool = false
var is_moving: bool = false

func _process(delta: float) -> void:
	# Hunger drain
	if hunger > 0:
		hunger = maxf(0.0, hunger - HUNGER_DRAIN_RATE * delta)
		emit_signal("hunger_changed", hunger, MAX_HUNGER)

	# Energy drain
	if energy > 0:
		energy = maxf(0.0, energy - ENERGY_DRAIN_RATE * delta)
		emit_signal("energy_changed", energy, MAX_ENERGY)

	# Stamina
	if is_moving:
		var drain := STAMINA_DRAIN_SPRINT if is_sprinting else STAMINA_DRAIN_WALK
		stamina = maxf(0.0, stamina - drain * delta)
	else:
		stamina = minf(MAX_STAMINA, stamina + STAMINA_REGEN_RATE * delta)
	emit_signal("stamina_changed", stamina, MAX_STAMINA)

	# Jika hunger 0, kurangi HP pelan
	if hunger <= 0.0:
		take_damage(1.0 * delta)

func take_damage(amount: float) -> void:
	hp = maxf(0.0, hp - amount)
	emit_signal("hp_changed", hp, MAX_HP)
	if hp <= 0.0:
		emit_signal("died")

func heal(amount: float) -> void:
	hp = minf(MAX_HP, hp + amount)
	emit_signal("hp_changed", hp, MAX_HP)

func restore_stamina(amount: float) -> void:
	stamina = minf(MAX_STAMINA, stamina + amount)
	emit_signal("stamina_changed", stamina, MAX_STAMINA)

func restore_hunger(amount: float) -> void:
	hunger = minf(MAX_HUNGER, hunger + amount)
	emit_signal("hunger_changed", hunger, MAX_HUNGER)

func restore_energy(amount: float) -> void:
	energy = minf(MAX_ENERGY, energy + amount)
	emit_signal("energy_changed", energy, MAX_ENERGY)

func can_sprint() -> bool:
	return stamina > 5.0

func get_hp_percent() -> float:
	return hp / MAX_HP

func get_stamina_percent() -> float:
	return stamina / MAX_STAMINA

func get_hunger_percent() -> float:
	return hunger / MAX_HUNGER

func get_energy_percent() -> float:
	return energy / MAX_ENERGY
