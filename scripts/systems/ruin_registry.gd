# ==========================================
# ruin_registry.gd
# Katalog template reruntuhan abad pertengahan
# Dibuat: Tahap 6, 2026-12-29
# ==========================================
extends Node
class_name RuinRegistry

static var _templates: Dictionary = {}
static var _initialized: bool = false

static func _ensure() -> void:
	if _initialized:
		return
	_initialized = true
	_register_all()

static func get_template(id: String) -> RuinTemplate:
	_ensure()
	return _templates.get(id, null)

static func get_all() -> Array:
	_ensure()
	return _templates.values()

static func pick_for_density(density: float, rng: RandomNumberGenerator) -> RuinTemplate:
	_ensure()
	var candidates: Array = []
	var total_w := 0.0
	for t in _templates.values():
		if density >= t.min_density:
			candidates.append(t)
			total_w += t.weight
	if candidates.is_empty() or total_w <= 0.0:
		return null
	var r := rng.randf() * total_w
	var acc := 0.0
	for t in candidates:
		acc += t.weight
		if r <= acc:
			return t
	return candidates[candidates.size() - 1]

static func _add(t: RuinTemplate) -> void:
	_templates[t.id] = t

static func _make(id: String, nama: String, w: int, h: int, weight: float, min_d: float, wall_c: Color, floor_c: Color, cells: Array, bps: Array, loot: Array) -> RuinTemplate:
	var t := RuinTemplate.new()
	t.id = id
	t.nama = nama
	t.width = w
	t.height = h
	t.weight = weight
	t.min_density = min_d
	t.wall_color = wall_c
	t.floor_color = floor_c
	t.cells = cells
	t.blueprint_pool = PackedStringArray(bps)
	t.loot_pool = PackedStringArray(loot)
	return t

static func _register_all() -> void:
	var stone_w := Color(0.40, 0.38, 0.36)
	var stone_f := Color(0.45, 0.43, 0.40)
	var wood_w := Color(0.38, 0.26, 0.14)
	var wood_f := Color(0.48, 0.34, 0.20)
	var brick_w := Color(0.50, 0.28, 0.22)

	# --- Rumah terbengkalai 5x5 ---
	_add(_make("house_abandoned", "Rumah Terbengkalai", 5, 5, 3.0, 0.30, wood_w, wood_f, [
		[2, 2, 2, 2, 2],
		[2, 1, 1, 1, 2],
		[2, 1, 3, 1, 2],
		[2, 1, 1, 4, 2],
		[2, 2, 0, 2, 2],
	], ["bp_wall_stone_arch", "bp_obj_banner"], ["batu", "kayu", "stik"]))

	# --- Menara pengawas 3x3 ---
	_add(_make("watchtower", "Menara Pengawas", 3, 3, 2.0, 0.40, stone_w, stone_f, [
		[2, 2, 2],
		[2, 4, 2],
		[2, 1, 2],
	], ["bp_wall_battlement", "bp_obj_torch_iron"], ["batu", "ingot_besi"]))

	# --- Gereja kecil 7x6 ---
	_add(_make("small_church", "Gereja Kecil", 7, 6, 1.2, 0.45, stone_w, Color(0.55, 0.52, 0.48), [
		[0, 2, 2, 2, 2, 2, 0],
		[2, 2, 1, 1, 1, 2, 2],
		[2, 1, 1, 5, 1, 1, 2],
		[2, 1, 1, 1, 1, 1, 2],
		[2, 1, 3, 4, 3, 1, 2],
		[2, 2, 2, 0, 2, 2, 2],
	], ["bp_obj_stained_window", "bp_wall_stone_arch"], ["batu", "kristal"]))

	# --- Gudang 6x4 ---
	_add(_make("warehouse", "Gudang Tua", 6, 4, 2.0, 0.32, wood_w, wood_f, [
		[2, 2, 2, 2, 2, 2],
		[2, 1, 1, 1, 1, 2],
		[2, 1, 3, 4, 1, 2],
		[2, 2, 0, 0, 2, 2],
	], ["bp_obj_crate_large", "bp_floor_plank"], ["kayu", "stik", "batu_bara"]))

	# --- Kuil 6x6 ---
	_add(_make("temple", "Kuil Runtuh", 6, 6, 1.0, 0.50, stone_w, Color(0.50, 0.48, 0.42), [
		[5, 2, 2, 2, 2, 5],
		[2, 1, 1, 1, 1, 2],
		[2, 1, 5, 5, 1, 2],
		[2, 1, 5, 4, 1, 2],
		[2, 1, 1, 1, 1, 2],
		[5, 2, 0, 0, 2, 5],
	], ["bp_obj_altar", "bp_wall_carved"], ["batu", "kristal", "bijih_emas"]))

	# --- Benteng kecil 8x8 ---
	_add(_make("fort", "Benteng Kecil", 8, 8, 0.8, 0.55, stone_w, stone_f, [
		[2, 2, 2, 2, 2, 2, 2, 2],
		[2, 1, 1, 1, 1, 1, 1, 2],
		[2, 1, 2, 1, 1, 2, 1, 2],
		[2, 1, 1, 1, 1, 1, 1, 2],
		[2, 1, 1, 4, 3, 1, 1, 2],
		[2, 1, 2, 1, 1, 2, 1, 2],
		[2, 1, 1, 1, 1, 1, 1, 2],
		[2, 2, 2, 0, 0, 2, 2, 2],
	], ["bp_wall_battlement", "bp_obj_banner", "bp_floor_stone_mosaic"], ["batu", "ingot_besi", "ingot_tembaga"]))

	# --- Kastil gerbang 5x7 ---
	_add(_make("city_gate", "Gerbang Kota", 5, 7, 0.7, 0.58, brick_w, stone_f, [
		[2, 2, 0, 2, 2],
		[2, 1, 0, 1, 2],
		[2, 1, 0, 1, 2],
		[2, 1, 0, 1, 2],
		[2, 1, 4, 1, 2],
		[2, 1, 1, 1, 2],
		[2, 2, 2, 2, 2],
	], ["bp_wall_gate", "bp_obj_banner"], ["batu", "ingot_besi"]))

	# --- Kuburan 5x5 (sparce) ---
	_add(_make("graveyard", "Kuburan", 5, 5, 1.5, 0.28, stone_w, Color(0.30, 0.32, 0.28), [
		[0, 3, 0, 3, 0],
		[0, 0, 0, 0, 0],
		[3, 0, 4, 0, 3],
		[0, 0, 0, 0, 0],
		[0, 3, 0, 3, 0],
	], ["bp_obj_tombstone"], ["batu", "tulang"]))

	# --- Tambang terbengkalai (entrance) 4x4 ---
	_add(_make("abandoned_mine", "Tambang Terbengkalai", 4, 4, 1.5, 0.38, Color(0.28, 0.26, 0.24), Color(0.32, 0.30, 0.28), [
		[2, 2, 2, 2],
		[2, 1, 1, 2],
		[2, 1, 4, 2],
		[2, 0, 0, 2],
	], ["bp_obj_minecart"], ["bijih_tembaga", "bijih_besi", "batu_bara", "batu"]))

	# --- Jembatan batu 7x3 ---
	_add(_make("stone_bridge", "Jembatan Batu", 7, 3, 1.0, 0.35, stone_w, stone_f, [
		[2, 1, 1, 1, 1, 1, 2],
		[5, 1, 1, 1, 1, 1, 5],
		[2, 1, 1, 1, 1, 1, 2],
	], ["bp_floor_stone_mosaic"], ["batu"]))

	# --- Menara 4x4 ---
	_add(_make("tower", "Menara", 4, 4, 1.8, 0.42, stone_w, stone_f, [
		[2, 2, 2, 2],
		[2, 1, 1, 2],
		[2, 1, 4, 2],
		[2, 2, 0, 2],
	], ["bp_wall_battlement", "bp_obj_torch_iron"], ["batu", "stik"]))

	# --- Desa hancur (cluster small house) 9x7 ---
	_add(_make("ruined_village", "Desa Hancur", 9, 7, 0.6, 0.52, wood_w, wood_f, [
		[2, 2, 2, 0, 0, 0, 2, 2, 2],
		[2, 1, 2, 0, 3, 0, 2, 1, 2],
		[2, 0, 2, 0, 0, 0, 2, 4, 2],
		[0, 0, 0, 0, 0, 0, 0, 0, 0],
		[2, 2, 2, 0, 2, 2, 2, 0, 0],
		[2, 1, 4, 0, 2, 1, 2, 0, 0],
		[2, 2, 2, 0, 2, 0, 2, 0, 0],
	], ["bp_wall_half_timber", "bp_obj_crate_large", "bp_floor_plank"], ["kayu", "stik", "batu"]))
