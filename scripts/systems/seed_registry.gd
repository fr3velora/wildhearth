# ==========================================
# seed_registry.gd
# Registry bibit
# Dibuat: Tahap 5, 2026-12-29
# ==========================================
extends Node
class_name SeedRegistry

static var _seeds: Dictionary = {}
static var _init: bool = false

static func _ensure() -> void:
	if _init:
		return
	_init = true
	_reg("bibit_gandum", "Bibit Gandum", "gandum", 2, 3, 4.0, ["Spring", "Summer"], true, Color(0.35, 0.55, 0.25), Color(0.85, 0.75, 0.25))
	_reg("bibit_kentang", "Bibit Kentang", "kentang", 2, 4, 6.0, ["Spring", "Fall"], false, Color(0.3, 0.5, 0.2), Color(0.7, 0.55, 0.3))
	_reg("bibit_wortel", "Bibit Wortel", "wortel", 1, 2, 3.0, ["Spring"], false, Color(0.35, 0.55, 0.2), Color(0.95, 0.5, 0.15))
	_reg("bibit_jagung", "Bibit Jagung", "jagung", 2, 3, 10.0, ["Summer"], false, Color(0.3, 0.55, 0.2), Color(0.95, 0.85, 0.2))
	_reg("bibit_labu", "Bibit Labu", "labu", 1, 1, 12.0, ["Fall"], false, Color(0.3, 0.5, 0.2), Color(0.95, 0.55, 0.1))
	_reg("bibit_pohon_buah", "Bibit Pohon Buah", "buah", 1, 2, 20.0, ["Spring", "Summer", "Fall", "Winter"], false, Color(0.25, 0.45, 0.2), Color(0.8, 0.25, 0.25))
	_reg("bibit_kuno", "Bibit Kuno", "kristal", 1, 1, 15.0, ["Spring", "Summer", "Fall", "Winter"], false, Color(0.4, 0.3, 0.55), Color(0.5, 0.85, 0.95))

static func _reg(id: String, nama: String, hasil: String, hmin: int, hmax: int, days: float, seasons: Array, seed_back: bool, c1: Color, c2: Color) -> void:
	var s := SeedData.new()
	s.id = id
	s.nama = nama
	s.hasil_id = hasil
	s.hasil_min = hmin
	s.hasil_max = hmax
	s.grow_days = days
	s.seasons = PackedStringArray(seasons)
	s.give_seed_back = seed_back
	s.color_sprout = c1
	s.color_grown = c2
	_seeds[id] = s

static func get_seed(id: String) -> SeedData:
	_ensure()
	return _seeds.get(id, null)

static func get_all() -> Array:
	_ensure()
	return _seeds.values()
