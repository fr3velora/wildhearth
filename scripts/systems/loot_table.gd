# ==========================================
# loot_table.gd
# Rarity, weighted loot, pity, affix untuk rare+
# Dibuat: Tahap 10, 2026-12-29
# ==========================================
extends Node
class_name LootTable

## pity counters per table id
static var _pity: Dictionary = {}
const PITY_THRESHOLD := 15  # setelah N common, force uncommon+

static var _tables: Dictionary = {}
static var _init: bool = false

static func _ensure() -> void:
	if _init:
		return
	_init = true
	_reg()

static func _reg() -> void:
	# chest / general
	_tables["chest_basic"] = [
		{"id": "kayu", "w": 30, "r": ItemData.Rarity.COMMON, "min": 2, "max": 6},
		{"id": "batu", "w": 25, "r": ItemData.Rarity.COMMON, "min": 2, "max": 5},
		{"id": "koin", "w": 20, "r": ItemData.Rarity.COMMON, "min": 3, "max": 12},
		{"id": "ingot_tembaga", "w": 10, "r": ItemData.Rarity.UNCOMMON, "min": 1, "max": 2},
		{"id": "kristal", "w": 5, "r": ItemData.Rarity.RARE, "min": 1, "max": 1},
		{"id": "bp_obj_banner", "w": 3, "r": ItemData.Rarity.UNCOMMON, "min": 1, "max": 1},
	]
	_tables["enemy_default"] = [
		{"id": "daging", "w": 40, "r": ItemData.Rarity.COMMON, "min": 1, "max": 2},
		{"id": "koin", "w": 25, "r": ItemData.Rarity.COMMON, "min": 1, "max": 5},
		{"id": "kulit", "w": 15, "r": ItemData.Rarity.COMMON, "min": 1, "max": 1},
		{"id": "ingot_besi", "w": 5, "r": ItemData.Rarity.UNCOMMON, "min": 1, "max": 1},
	]
	_tables["boss_golem"] = [
		{"id": "kristal", "w": 30, "r": ItemData.Rarity.RARE, "min": 2, "max": 4},
		{"id": "obsidian", "w": 15, "r": ItemData.Rarity.EPIC, "min": 1, "max": 2},
		{"id": "ingot_besi", "w": 25, "r": ItemData.Rarity.UNCOMMON, "min": 3, "max": 6},
		{"id": "bp_wall_carved", "w": 10, "r": ItemData.Rarity.EPIC, "min": 1, "max": 1},
		{"id": "koin", "w": 20, "r": ItemData.Rarity.COMMON, "min": 20, "max": 50},
	]
	_tables["boss_lich"] = [
		{"id": "tulang", "w": 25, "r": ItemData.Rarity.COMMON, "min": 5, "max": 10},
		{"id": "kristal", "w": 20, "r": ItemData.Rarity.RARE, "min": 2, "max": 3},
		{"id": "bp_obj_altar", "w": 12, "r": ItemData.Rarity.EPIC, "min": 1, "max": 1},
		{"id": "pedang_emas", "w": 8, "r": ItemData.Rarity.RARE, "min": 1, "max": 1},
		{"id": "koin", "w": 20, "r": ItemData.Rarity.COMMON, "min": 30, "max": 80},
	]
	_tables["fishing"] = [
		{"id": "ikan_kecil", "w": 45, "r": ItemData.Rarity.COMMON, "min": 1, "max": 1},
		{"id": "ikan", "w": 30, "r": ItemData.Rarity.COMMON, "min": 1, "max": 1},
		{"id": "ikan_besar", "w": 12, "r": ItemData.Rarity.UNCOMMON, "min": 1, "max": 1},
		{"id": "rumput_laut", "w": 10, "r": ItemData.Rarity.COMMON, "min": 1, "max": 2},
		{"id": "kristal", "w": 3, "r": ItemData.Rarity.RARE, "min": 1, "max": 1},
	]

## Roll 1-n items. Return Array of {id, amount, rarity, affix}
static func roll(table_id: String, count: int = 1) -> Array:
	_ensure()
	var table: Array = _tables.get(table_id, _tables["chest_basic"])
	var out: Array = []
	for _i in range(count):
		var entry := _pick(table_id, table)
		if entry.is_empty():
			continue
		var amt := randi_range(int(entry.min), int(entry.max))
		var affix := ""
		var r: int = int(entry.r)
		if r >= ItemData.Rarity.RARE:
			affix = _roll_affix(r)
		out.append({"id": entry.id, "amount": amt, "rarity": r, "affix": affix})
	return out

static func _pick(table_id: String, table: Array) -> Dictionary:
	var pity: int = int(_pity.get(table_id, 0))
	var force_uncommon := pity >= PITY_THRESHOLD
	var total := 0
	for e in table:
		if force_uncommon and int(e.r) < ItemData.Rarity.UNCOMMON:
			continue
		total += int(e.w)
	if total <= 0:
		total = 0
		for e in table:
			total += int(e.w)
		force_uncommon = false
	var r := randi() % total
	var acc := 0
	for e in table:
		if force_uncommon and int(e.r) < ItemData.Rarity.UNCOMMON:
			continue
		acc += int(e.w)
		if r < acc:
			if int(e.r) <= ItemData.Rarity.COMMON:
				_pity[table_id] = pity + 1
			else:
				_pity[table_id] = 0
			return e
	return table[0] if table.size() > 0 else {}

static func _roll_affix(rarity: int) -> String:
	var common_affix := ["Kokoh", "Tajam", "Ringan", "Mengkilap"]
	var rare_affix := ["Kuno", "Berlian", "Terkutuk", "Suci", "Nenek Moyang"]
	var epic_affix := ["Legenda", "Raja", "Bayangan", "Bintang"]
	if rarity >= ItemData.Rarity.EPIC:
		return epic_affix[randi() % epic_affix.size()]
	if rarity >= ItemData.Rarity.RARE:
		return rare_affix[randi() % rare_affix.size()]
	return common_affix[randi() % common_affix.size()]

static func rarity_name(r: int) -> String:
	match r:
		ItemData.Rarity.COMMON: return "Common"
		ItemData.Rarity.UNCOMMON: return "Uncommon"
		ItemData.Rarity.RARE: return "Rare"
		ItemData.Rarity.EPIC: return "Epic"
		ItemData.Rarity.LEGENDARY: return "Legendary"
		_: return "?"
