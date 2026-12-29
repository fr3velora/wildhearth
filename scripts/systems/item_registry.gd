# ==========================================
# item_registry.gd
# Registry semua item dasar (Tahap 2)
# Dibuat: Tahap 2, 2026-12-29
# ==========================================
extends Node
class_name ItemRegistry


static var _items: Dictionary = {}
static var _initialized: bool = false

static func _ensure_init() -> void:
	if _initialized:
		return
	_initialized = true
	_register_all()

static func get_item(id: String) -> ItemData:
	_ensure_init()
	return _items.get(id, null)

static func has_item(id: String) -> bool:
	_ensure_init()
	return _items.has(id)

static func get_all_ids() -> Array:
	_ensure_init()
	return _items.keys()

static func _reg(id: String, nama: String, tipe: ItemData.ItemType, rarity: ItemData.Rarity, stack: int, price: int, color: Color, extra: Dictionary = {}) -> void:
	var item := ItemData.new()
	item.id = id
	item.nama = nama
	item.tipe = tipe
	item.rarity = rarity
	item.stack_max = stack
	item.sell_price = price
	item.color = color
	if extra.has("tool_type"):
		item.tool_type = extra.tool_type
	if extra.has("tool_tier"):
		item.tool_tier = extra.tool_tier
	if extra.has("tool_power"):
		item.tool_power = extra.tool_power
	if extra.has("deskripsi"):
		item.deskripsi = extra.deskripsi
	_items[id] = item

static func _register_all() -> void:
	# === MATERIAL ===
	_reg("kayu", "Kayu", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 99, 2, Color(0.55, 0.35, 0.18))
	_reg("stik", "Stik", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 99, 1, Color(0.65, 0.45, 0.25))
	_reg("batu", "Batu", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 99, 2, Color(0.5, 0.5, 0.48))
	_reg("batu_bara", "Batu Bara", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 99, 3, Color(0.2, 0.2, 0.22))
	_reg("bijih_tembaga", "Bijih Tembaga", ItemData.ItemType.MATERIAL, ItemData.Rarity.UNCOMMON, 99, 5, Color(0.75, 0.45, 0.25))
	_reg("bijih_besi", "Bijih Besi", ItemData.ItemType.MATERIAL, ItemData.Rarity.UNCOMMON, 99, 8, Color(0.55, 0.5, 0.55))
	_reg("bijih_emas", "Bijih Emas", ItemData.ItemType.MATERIAL, ItemData.Rarity.RARE, 99, 15, Color(0.9, 0.75, 0.2))
	_reg("kristal", "Kristal", ItemData.ItemType.MATERIAL, ItemData.Rarity.RARE, 50, 20, Color(0.5, 0.85, 0.95))
	_reg("obsidian", "Obsidian", ItemData.ItemType.MATERIAL, ItemData.Rarity.EPIC, 30, 35, Color(0.15, 0.1, 0.2))
	_reg("ingot_tembaga", "Ingot Tembaga", ItemData.ItemType.MATERIAL, ItemData.Rarity.UNCOMMON, 99, 12, Color(0.85, 0.5, 0.3))
	_reg("ingot_besi", "Ingot Besi", ItemData.ItemType.MATERIAL, ItemData.Rarity.UNCOMMON, 99, 18, Color(0.7, 0.7, 0.75))
	_reg("ingot_emas", "Ingot Emas", ItemData.ItemType.MATERIAL, ItemData.Rarity.RARE, 99, 40, Color(1.0, 0.85, 0.25))

	# === TOOLS: AXE ===
	_reg("axe_kayu", "Kapak Kayu", ItemData.ItemType.TOOL, ItemData.Rarity.COMMON, 1, 10, Color(0.55, 0.35, 0.18), {
		"tool_type": "axe", "tool_tier": 0, "tool_power": 1.0, "deskripsi": "Tebang pohon dasar"
	})
	_reg("axe_batu", "Kapak Batu", ItemData.ItemType.TOOL, ItemData.Rarity.COMMON, 1, 25, Color(0.5, 0.5, 0.48), {
		"tool_type": "axe", "tool_tier": 1, "tool_power": 1.5
	})
	_reg("axe_besi", "Kapak Besi", ItemData.ItemType.TOOL, ItemData.Rarity.UNCOMMON, 1, 60, Color(0.65, 0.65, 0.7), {
		"tool_type": "axe", "tool_tier": 2, "tool_power": 2.5
	})
	_reg("axe_emas", "Kapak Emas", ItemData.ItemType.TOOL, ItemData.Rarity.RARE, 1, 120, Color(0.95, 0.8, 0.2), {
		"tool_type": "axe", "tool_tier": 3, "tool_power": 4.0
	})

	# === TOOLS: PICKAXE ===
	_reg("pickaxe_kayu", "Pickaxe Kayu", ItemData.ItemType.TOOL, ItemData.Rarity.COMMON, 1, 10, Color(0.55, 0.35, 0.18), {
		"tool_type": "pickaxe", "tool_tier": 0, "tool_power": 1.0, "deskripsi": "Tambang batu & bijih dasar"
	})
	_reg("pickaxe_batu", "Pickaxe Batu", ItemData.ItemType.TOOL, ItemData.Rarity.COMMON, 1, 25, Color(0.5, 0.5, 0.48), {
		"tool_type": "pickaxe", "tool_tier": 1, "tool_power": 1.5
	})
	_reg("pickaxe_besi", "Pickaxe Besi", ItemData.ItemType.TOOL, ItemData.Rarity.UNCOMMON, 1, 60, Color(0.65, 0.65, 0.7), {
		"tool_type": "pickaxe", "tool_tier": 2, "tool_power": 2.5
	})
	_reg("pickaxe_emas", "Pickaxe Emas", ItemData.ItemType.TOOL, ItemData.Rarity.RARE, 1, 120, Color(0.95, 0.8, 0.2), {
		"tool_type": "pickaxe", "tool_tier": 3, "tool_power": 4.0
	})

	# === PLACEABLE / STATION ===
	_reg("workbench", "Workbench", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 10, 30, Color(0.5, 0.35, 0.2), {"deskripsi": "Stasiun craft dasar"})
	_reg("furnace", "Furnace", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 5, 50, Color(0.4, 0.35, 0.35))
	_reg("anvil", "Anvil", ItemData.ItemType.PLACEABLE, ItemData.Rarity.UNCOMMON, 5, 80, Color(0.45, 0.45, 0.5))
	_reg("millstone", "Millstone", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 5, 40, Color(0.55, 0.55, 0.5))
	_reg("oven", "Oven", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 5, 45, Color(0.55, 0.4, 0.3))
	_reg("cooking_pot", "Cooking Pot", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 5, 55, Color(0.4, 0.4, 0.45))
	_reg("chest", "Chest", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 10, 20, Color(0.45, 0.3, 0.15))
	_reg("fence", "Fence", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 50, 5, Color(0.5, 0.35, 0.2))
	_reg("pintu_kayu", "Pintu Kayu", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 20, 12, Color(0.5, 0.32, 0.18))
	_reg("dinding_kayu", "Dinding Kayu", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 50, 8, Color(0.48, 0.33, 0.18))
	_reg("lantai_kayu", "Lantai Kayu", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 50, 4, Color(0.55, 0.4, 0.25))
	_reg("obor", "Obor", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 20, 5, Color(0.9, 0.6, 0.2))
	_reg("ladder", "Ladder", ItemData.ItemType.PLACEABLE, ItemData.Rarity.COMMON, 10, 10, Color(0.55, 0.4, 0.22))
	_reg("hoe", "Hoe", ItemData.ItemType.TOOL, ItemData.Rarity.COMMON, 1, 15, Color(0.5, 0.4, 0.25), {"tool_type": "hoe", "tool_tier": 0, "tool_power": 1.0})
	_reg("fishing_rod", "Fishing Rod", ItemData.ItemType.TOOL, ItemData.Rarity.COMMON, 1, 20, Color(0.4, 0.45, 0.55), {"tool_type": "fishing_rod", "tool_tier": 0})
	_reg("watering_can_tembaga", "Watering Can Tembaga", ItemData.ItemType.TOOL, ItemData.Rarity.UNCOMMON, 1, 40, Color(0.75, 0.45, 0.25), {"tool_type": "watering_can", "tool_tier": 1})
	_reg("bucket", "Bucket", ItemData.ItemType.TOOL, ItemData.Rarity.COMMON, 1, 25, Color(0.55, 0.55, 0.6))
	_reg("pedang_besi", "Pedang Besi", ItemData.ItemType.WEAPON, ItemData.Rarity.UNCOMMON, 1, 50, Color(0.7, 0.7, 0.75), {"tool_type": "sword", "tool_tier": 2, "tool_power": 3.0})
	_reg("pedang_emas", "Pedang Emas", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 1, 100, Color(0.95, 0.8, 0.2), {"tool_type": "sword", "tool_tier": 3, "tool_power": 5.0})
	_reg("club_wood", "Pentungan Kayu", ItemData.ItemType.WEAPON, ItemData.Rarity.COMMON, 1, 15, Color(0.55, 0.35, 0.18), {"tool_type": "sword", "tool_tier": 0, "tool_power": 1.5})
	_reg("sword_bone", "Pedang Tulang", ItemData.ItemType.WEAPON, ItemData.Rarity.UNCOMMON, 1, 35, Color(0.88, 0.85, 0.75), {"tool_type": "sword", "tool_tier": 1, "tool_power": 2.5})
	_reg("kaca", "Kaca", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 6, Color(0.7, 0.85, 0.9))
	_reg("tepung", "Tepung", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 4, Color(0.9, 0.88, 0.75))

	# === FARMING & FOOD (Tahap 5) ===
	_reg("bibit_gandum", "Bibit Gandum", ItemData.ItemType.SEED, ItemData.Rarity.COMMON, 50, 5, Color(0.7, 0.65, 0.3))
	_reg("bibit_kentang", "Bibit Kentang", ItemData.ItemType.SEED, ItemData.Rarity.COMMON, 50, 6, Color(0.7, 0.55, 0.3))
	_reg("bibit_wortel", "Bibit Wortel", ItemData.ItemType.SEED, ItemData.Rarity.COMMON, 50, 5, Color(0.95, 0.5, 0.15))
	_reg("bibit_jagung", "Bibit Jagung", ItemData.ItemType.SEED, ItemData.Rarity.COMMON, 50, 8, Color(0.95, 0.85, 0.2))
	_reg("bibit_labu", "Bibit Labu", ItemData.ItemType.SEED, ItemData.Rarity.UNCOMMON, 30, 12, Color(0.95, 0.55, 0.1))
	_reg("bibit_pohon_buah", "Bibit Pohon Buah", ItemData.ItemType.SEED, ItemData.Rarity.UNCOMMON, 20, 25, Color(0.8, 0.3, 0.3))
	_reg("bibit_kuno", "Bibit Kuno", ItemData.ItemType.SEED, ItemData.Rarity.RARE, 10, 50, Color(0.5, 0.7, 0.95))
	_reg("gandum", "Gandum", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 99, 3, Color(0.85, 0.75, 0.3))
	_reg("kentang", "Kentang", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 50, 4, Color(0.75, 0.6, 0.35))
	_reg("wortel", "Wortel", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 50, 3, Color(0.95, 0.5, 0.15))
	_reg("jagung", "Jagung", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 50, 4, Color(0.95, 0.85, 0.2))
	_reg("labu", "Labu", ItemData.ItemType.FOOD, ItemData.Rarity.UNCOMMON, 30, 10, Color(0.95, 0.55, 0.1))
	_reg("buah", "Buah", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 50, 5, Color(0.85, 0.25, 0.25))
	_reg("roti", "Roti", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 30, 12, Color(0.85, 0.65, 0.35))
	_reg("sup_sayur", "Sup Sayur", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 20, 15, Color(0.4, 0.65, 0.3))
	_reg("kue", "Kue", ItemData.ItemType.FOOD, ItemData.Rarity.UNCOMMON, 20, 25, Color(0.95, 0.75, 0.5))
	_reg("air", "Air", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 1, Color(0.4, 0.6, 0.9))
	_reg("garam", "Garam", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 2, Color(0.9, 0.9, 0.9))
	_reg("telur", "Telur", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 30, 5, Color(0.95, 0.9, 0.75))
	_reg("susu", "Susu", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 20, 6, Color(0.95, 0.95, 0.9))
	_reg("madu", "Madu", ItemData.ItemType.FOOD, ItemData.Rarity.UNCOMMON, 20, 10, Color(0.9, 0.7, 0.2))
	_reg("keju", "Keju", ItemData.ItemType.FOOD, ItemData.Rarity.UNCOMMON, 20, 18, Color(0.95, 0.85, 0.35))

	# === BLUEPRINT RERUNTUHAN (Tahap 6) — eksklusif dari peti ===
	_reg("bp_wall_stone_arch", "Blueprint: Lengkungan Batu", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.RARE, 1, 80, Color(0.55, 0.55, 0.6), {"deskripsi": "Bukaan lengkung batu abad pertengahan"})
	_reg("bp_wall_battlement", "Blueprint: Pagar Benteng", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.RARE, 1, 90, Color(0.5, 0.48, 0.45), {"deskripsi": "Dinding bergerigi menara/benteng"})
	_reg("bp_wall_gate", "Blueprint: Gerbang Kota", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.EPIC, 1, 150, Color(0.45, 0.3, 0.25), {"deskripsi": "Gerbang besar berbingkai batu"})
	_reg("bp_wall_half_timber", "Blueprint: Half-Timbered", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.UNCOMMON, 1, 60, Color(0.75, 0.7, 0.55), {"deskripsi": "Dinding kayu-plester khas desa"})
	_reg("bp_wall_carved", "Blueprint: Dinding Ukiran", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.EPIC, 1, 120, Color(0.6, 0.55, 0.5), {"deskripsi": "Batu berukir kuil"})
	_reg("bp_floor_plank", "Blueprint: Lantai Papan Lebar", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.UNCOMMON, 1, 40, Color(0.55, 0.4, 0.25), {"deskripsi": "Lantai kayu lebar gudang"})
	_reg("bp_floor_stone_mosaic", "Blueprint: Mosaik Batu", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.RARE, 1, 70, Color(0.5, 0.48, 0.45), {"deskripsi": "Lantai mosaik istana"})
	_reg("bp_obj_banner", "Blueprint: Bendera", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.UNCOMMON, 1, 45, Color(0.7, 0.2, 0.2), {"deskripsi": "Bendera dinding kerajaan"})
	_reg("bp_obj_torch_iron", "Blueprint: Obor Besi", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.UNCOMMON, 1, 50, Color(0.85, 0.55, 0.2), {"deskripsi": "Obor dinding rangka besi"})
	_reg("bp_obj_stained_window", "Blueprint: Kaca Patri", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.RARE, 1, 100, Color(0.4, 0.5, 0.85), {"deskripsi": "Jendela kaca patri gereja"})
	_reg("bp_obj_altar", "Blueprint: Altar", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.EPIC, 1, 140, Color(0.7, 0.65, 0.5), {"deskripsi": "Altar kuil kuno"})
	_reg("bp_obj_crate_large", "Blueprint: Peti Besar", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.COMMON, 1, 30, Color(0.45, 0.32, 0.18), {"deskripsi": "Peti kayu gudang besar"})
	_reg("bp_obj_tombstone", "Blueprint: Batu Nisan", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.UNCOMMON, 1, 35, Color(0.4, 0.4, 0.42), {"deskripsi": "Batu nisan kuburan"})
	_reg("bp_obj_minecart", "Blueprint: Kereta Tambang", ItemData.ItemType.BLUEPRINT, ItemData.Rarity.RARE, 1, 85, Color(0.45, 0.4, 0.35), {"deskripsi": "Kereta dorong tambang"})
	# material pendukung loot
	_reg("tulang", "Tulang", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 3, Color(0.9, 0.88, 0.8))
	# === ENTITY DROPS & FISHING (Tahap 7) ===
	_reg("daging", "Daging", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 50, 6, Color(0.75, 0.3, 0.3))
	_reg("kulit", "Kulit", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 5, Color(0.55, 0.4, 0.3))
	_reg("bulu", "Bulu", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 3, Color(0.85, 0.85, 0.9))
	_reg("wol", "Wol", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 6, Color(0.92, 0.92, 0.95))
	_reg("lendir", "Lendir", ItemData.ItemType.MATERIAL, ItemData.Rarity.UNCOMMON, 30, 8, Color(0.4, 0.8, 0.4))
	_reg("koin", "Koin", ItemData.ItemType.MISC, ItemData.Rarity.COMMON, 999, 1, Color(0.95, 0.8, 0.2))
	_reg("ikan_kecil", "Ikan Kecil", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 50, 4, Color(0.55, 0.7, 0.85))
	_reg("ikan", "Ikan", ItemData.ItemType.FOOD, ItemData.Rarity.COMMON, 30, 8, Color(0.4, 0.6, 0.8))
	_reg("ikan_besar", "Ikan Besar", ItemData.ItemType.FOOD, ItemData.Rarity.UNCOMMON, 20, 18, Color(0.3, 0.5, 0.75))
	_reg("rumput_laut", "Rumput Laut", ItemData.ItemType.MATERIAL, ItemData.Rarity.COMMON, 50, 2, Color(0.25, 0.55, 0.35))
