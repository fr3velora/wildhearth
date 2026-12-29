# ==========================================
# recipe_registry.gd
# Semua resep crafting Tahap 3
# Dibuat: Tahap 3, 2026-12-29
# ==========================================
extends Node
class_name RecipeRegistry

static var _recipes: Array = []
static var _by_id: Dictionary = {}
static var _initialized: bool = false

static func _ensure() -> void:
	if _initialized:
		return
	_initialized = true
	_register_all()

static func get_all() -> Array:
	_ensure()
	return _recipes

static func get_by_station(station: String) -> Array:
	_ensure()
	var out: Array = []
	for r in _recipes:
		if r.station == station:
			out.append(r)
	return out

static func get_recipe(id: String) -> RecipeData:
	_ensure()
	return _by_id.get(id, null)

static func _add(id: String, station: String, bahan: Array, hasil_id: String, hasil_jumlah: int = 1, waktu: float = 1.0, blueprint: bool = false) -> void:
	var r := RecipeData.new()
	r.id = id
	r.station = station
	r.bahan = bahan
	r.hasil_id = hasil_id
	r.hasil_jumlah = hasil_jumlah
	r.waktu_craft = waktu
	r.butuh_blueprint = blueprint
	_recipes.append(r)
	_by_id[id] = r

static func _b(item_id: String, jumlah: int) -> Dictionary:
	return {"id": item_id, "jumlah": jumlah}

static func _register_all() -> void:
	# === HANDS ===
	_add("stik", "hands", [_b("kayu", 1)], "stik", 2, 0.5)
	_add("obor", "hands", [_b("stik", 1), _b("batu_bara", 1)], "obor", 1, 0.8)

	# === WORKBENCH ===
	_add("workbench", "hands", [_b("kayu", 10), _b("stik", 4)], "workbench", 1, 2.0)
	_add("pickaxe_kayu", "workbench", [_b("kayu", 3), _b("stik", 2)], "pickaxe_kayu", 1, 1.5)
	_add("axe_kayu", "workbench", [_b("kayu", 3), _b("stik", 2)], "axe_kayu", 1, 1.5)
	_add("hoe", "workbench", [_b("kayu", 2), _b("batu", 1), _b("stik", 1)], "hoe", 1, 1.5)
	_add("chest", "workbench", [_b("kayu", 8)], "chest", 1, 2.0)
	_add("fence", "workbench", [_b("kayu", 4)], "fence", 1, 1.0)
	_add("pintu_kayu", "workbench", [_b("kayu", 6)], "pintu_kayu", 1, 1.5)
	_add("dinding_kayu", "workbench", [_b("kayu", 4)], "dinding_kayu", 1, 1.0)
	_add("lantai_kayu", "workbench", [_b("kayu", 2)], "lantai_kayu", 1, 0.8)
	_add("fishing_rod", "workbench", [_b("stik", 3)], "fishing_rod", 1, 2.0)
	_add("ladder", "workbench", [_b("stik", 7)], "ladder", 1, 1.5)
	_add("pickaxe_batu", "workbench", [_b("batu", 3), _b("stik", 2)], "pickaxe_batu", 1, 2.0)
	_add("axe_batu", "workbench", [_b("batu", 3), _b("stik", 2)], "axe_batu", 1, 2.0)

	# === FURNACE ===
	_add("furnace", "workbench", [_b("batu", 20), _b("kayu", 4), _b("batu_bara", 5)], "furnace", 1, 3.0)
	_add("ingot_tembaga", "furnace", [_b("bijih_tembaga", 1), _b("batu_bara", 1)], "ingot_tembaga", 1, 3.0)
	_add("ingot_besi", "furnace", [_b("bijih_besi", 1), _b("batu_bara", 1)], "ingot_besi", 1, 4.0)
	_add("ingot_emas", "furnace", [_b("bijih_emas", 1), _b("batu_bara", 1)], "ingot_emas", 1, 5.0)
	_add("kaca", "furnace", [_b("batu", 1), _b("batu_bara", 1)], "kaca", 1, 2.0)  # pasir belum ada → pakai batu sementara

	# === ANVIL ===
	_add("anvil", "workbench", [_b("ingot_besi", 5)], "anvil", 1, 4.0)
	_add("pickaxe_besi", "anvil", [_b("ingot_besi", 3), _b("stik", 2)], "pickaxe_besi", 1, 3.0)
	_add("pickaxe_emas", "anvil", [_b("ingot_emas", 3), _b("stik", 2)], "pickaxe_emas", 1, 4.0)
	_add("axe_besi", "anvil", [_b("ingot_besi", 3), _b("stik", 2)], "axe_besi", 1, 3.0)
	_add("axe_emas", "anvil", [_b("ingot_emas", 3), _b("stik", 2)], "axe_emas", 1, 4.0)
	_add("pedang_besi", "anvil", [_b("ingot_besi", 2), _b("stik", 1)], "pedang_besi", 1, 3.0)
	_add("pedang_emas", "anvil", [_b("ingot_emas", 3), _b("stik", 1)], "pedang_emas", 1, 4.0)
	_add("bucket", "anvil", [_b("ingot_besi", 3)], "bucket", 1, 2.0)

	# === MILLSTONE ===
	_add("millstone", "workbench", [_b("batu", 15), _b("kayu", 4)], "millstone", 1, 3.0)
	_add("tepung", "millstone", [_b("gandum", 3)], "tepung", 1, 2.0)

	# === OVEN / COOKING (bahan makanan lengkap di tahap 5) ===
	_add("oven", "workbench", [_b("batu", 12), _b("kayu", 6)], "oven", 1, 3.0)
	_add("cooking_pot", "workbench", [_b("ingot_besi", 3), _b("kayu", 2)], "cooking_pot", 1, 2.5)

	# Placeable tools extra
	_add("watering_can_tembaga", "workbench", [_b("ingot_tembaga", 4), _b("stik", 1)], "watering_can_tembaga", 1, 2.0)
	_add("roti", "oven", [_b("tepung", 3), _b("air", 1)], "roti", 1, 4.0)
	_add("kue", "oven", [_b("tepung", 2), _b("telur", 1), _b("susu", 1), _b("madu", 1)], "kue", 1, 5.0)
	_add("sup_sayur", "cooking_pot", [_b("wortel", 1), _b("kentang", 1), _b("garam", 1), _b("air", 1)], "sup_sayur", 1, 4.0)
	_add("keju", "hands", [_b("susu", 1)], "keju", 1, 2.0)  # fermenter full later

	# === ALCHEMY / BONFIRE / SAWMILL ===
	_add("potion", "alchemy", [_b("lendir", 2), _b("buah", 1)], "potion", 1, 3.0)
	_add("roti_unggun", "bonfire", [_b("tepung", 2), _b("kayu", 1)], "roti", 1, 3.0)
	_add("stik_gergaji", "sawmill", [_b("kayu", 1)], "stik", 4, 0.5)
	_add("lantai_gergaji", "sawmill", [_b("kayu", 2)], "lantai_kayu", 2, 0.8)
	_add("club_wood", "workbench", [_b("kayu", 3), _b("stik", 1)], "club_wood", 1, 1.5)
	_add("sword_bone", "workbench", [_b("tulang", 3), _b("stik", 1)], "sword_bone", 1, 2.0)
