# ==========================================
# entity_registry.gd
# Katalog entity: hewan liar, ternak, musuh, NPC
# Dibuat: Tahap 7, 2026-12-29
# ==========================================
extends Node
class_name EntityRegistry

static var _all: Dictionary = {}
static var _wild: Array = []
static var _enemy: Array = []
static var _npc: Array = []
static var _livestock: Array = []
static var _init: bool = false

static func _ensure() -> void:
	if _init:
		return
	_init = true
	_reg_all()

static func get_data(id: String) -> EntityData:
	_ensure()
	return _all.get(id, null)

static func get_wild() -> Array:
	_ensure()
	return _wild

static func get_enemies() -> Array:
	_ensure()
	return _enemy

static func get_npcs() -> Array:
	_ensure()
	return _npc

static func _add(d: EntityData) -> void:
	_all[d.id] = d
	match d.kind:
		EntityData.Kind.WILD:
			_wild.append(d)
		EntityData.Kind.LIVESTOCK:
			_livestock.append(d)
		EntityData.Kind.ENEMY:
			_enemy.append(d)
		EntityData.Kind.NPC:
			_npc.append(d)

static func _make(id: String, nama: String, kind: EntityData.Kind, color: Color, hp: float, speed: float, dmg: float, chance: float, biomes: Array, drops: Array, extra: Dictionary = {}) -> EntityData:
	var d := EntityData.new()
	d.id = id
	d.nama = nama
	d.kind = kind
	d.color = color
	d.max_hp = hp
	d.speed = speed
	d.damage = dmg
	d.spawn_chance = chance
	d.biomes = biomes
	d.drops = drops
	d.is_hostile = extra.get("hostile", kind == EntityData.Kind.ENEMY)
	d.aggro_range = extra.get("aggro", 80.0 if d.is_hostile else 0.0)
	d.attack_range = extra.get("atk_range", 18.0)
	d.flee_health_pct = extra.get("flee", 0.35 if kind == EntityData.Kind.WILD else 0.0)
	d.can_talk = extra.get("talk", kind == EntityData.Kind.NPC)
	d.shop_id = extra.get("shop", "")
	d.dialog_id = extra.get("dialog", id)
	d.size = extra.get("size", Vector2(10, 10))
	d.near_water = extra.get("near_water", false)
	d.tameable = extra.get("tameable", false)
	d.tame_item = extra.get("tame_item", "")
	d.tame_chance = extra.get("tame_chance", 0.35)
	d.personality = extra.get("personality", "default")
	return d

static func _reg_all() -> void:
	var B = WorldGenerator.Biome
	var land := [B.GRASSLAND, B.FOREST]
	var forest := [B.FOREST]
	var swamp := [B.SWAMP]
	var snow := [B.SNOW]
	var any_land := [B.GRASSLAND, B.FOREST, B.DESERT, B.SNOW, B.SWAMP]

	# --- HEWAN LIAR ---
	_add(_make("kelinci", "Kelinci", EntityData.Kind.WILD, Color(0.85, 0.8, 0.75), 8.0, 70.0, 0.0, 0.04, land,
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.9}, {"id": "kulit", "min": 1, "max": 1, "chance": 0.5}],
		{"flee": 0.9, "size": Vector2(8, 8)}))
	_add(_make("rusa", "Rusa", EntityData.Kind.WILD, Color(0.55, 0.4, 0.25), 25.0, 55.0, 0.0, 0.015, forest,
		[{"id": "daging", "min": 2, "max": 4, "chance": 1.0}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.8}],
		{"flee": 0.5, "size": Vector2(14, 14)}))
	_add(_make("babi_hutan", "Babi Hutan", EntityData.Kind.WILD, Color(0.4, 0.3, 0.25), 30.0, 45.0, 5.0, 0.012, forest,
		[{"id": "daging", "min": 2, "max": 3, "chance": 1.0}],
		{"hostile": true, "aggro": 50.0, "flee": 0.2, "size": Vector2(12, 12)}))
	_add(_make("kodok", "Kodok", EntityData.Kind.WILD, Color(0.3, 0.55, 0.3), 6.0, 35.0, 0.0, 0.05, swamp + land + [B.RIVER, B.LAKE, B.BEACH],
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.4}],
		{"flee": 0.85, "size": Vector2(7, 7), "near_water": true}))
	_add(_make("katak_kecil", "Katak Kecil", EntityData.Kind.WILD, Color(0.35, 0.6, 0.35), 4.0, 40.0, 0.0, 0.04, swamp + land + [B.RIVER, B.LAKE],
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.3}],
		{"flee": 0.9, "size": Vector2(6, 6), "near_water": true}))
	_add(_make("tikus", "Tikus", EntityData.Kind.WILD, Color(0.5, 0.42, 0.35), 5.0, 55.0, 0.0, 0.035, land + swamp,
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.5}],
		{"flee": 0.95, "size": Vector2(6, 6), "near_water": true}))
	_add(_make("siput", "Siput", EntityData.Kind.WILD, Color(0.55, 0.65, 0.4), 4.0, 12.0, 0.0, 0.03, swamp + land + [B.RIVER],
		[{"id": "lendir", "min": 1, "max": 1, "chance": 0.5}],
		{"flee": 0.3, "size": Vector2(6, 5), "near_water": true}))
	_add(_make("capung", "Capung", EntityData.Kind.WILD, Color(0.3, 0.7, 0.6), 3.0, 80.0, 0.0, 0.045, swamp + land + [B.RIVER, B.LAKE],
		[{"id": "bulu", "min": 1, "max": 1, "chance": 0.2}],
		{"flee": 1.0, "size": Vector2(6, 6), "near_water": true}))
	_add(_make("kupu", "Kupu-kupu", EntityData.Kind.WILD, Color(0.8, 0.45, 0.7), 3.0, 70.0, 0.0, 0.04, land + [B.FOREST],
		[],
		{"flee": 1.0, "size": Vector2(6, 6)}))
	_add(_make("burung_air", "Burung Air", EntityData.Kind.WILD, Color(0.3, 0.45, 0.6), 8.0, 75.0, 0.0, 0.04, [B.RIVER, B.LAKE, B.BEACH, B.SWAMP] + land,
		[{"id": "bulu", "min": 1, "max": 2, "chance": 0.6}, {"id": "daging", "min": 1, "max": 1, "chance": 0.4}],
		{"flee": 0.95, "size": Vector2(8, 7), "near_water": true}))
	_add(_make("burung", "Burung", EntityData.Kind.WILD, Color(0.5, 0.55, 0.7), 5.0, 90.0, 0.0, 0.04, any_land,
		[{"id": "bulu", "min": 1, "max": 2, "chance": 0.7}],
		{"flee": 1.0, "size": Vector2(6, 6), "tameable": true, "tame_item": "gandum", "personality": "forage"}))
	_add(_make("kelelawar", "Kelelawar", EntityData.Kind.WILD, Color(0.25, 0.22, 0.28), 8.0, 75.0, 2.0, 0.02, [B.SWAMP, B.FOREST],
		[{"id": "bulu", "min": 1, "max": 1, "chance": 0.4}],
		{"hostile": true, "aggro": 40.0, "size": Vector2(7, 7)}))

	# --- TERNAK (spawn jarang di grassland dekat "desa" — density civ) ---
	_add(_make("ayam", "Ayam", EntityData.Kind.LIVESTOCK, Color(0.95, 0.9, 0.7), 10.0, 30.0, 0.0, 0.01, land,
		[{"id": "telur", "min": 1, "max": 1, "chance": 0.3}, {"id": "daging", "min": 1, "max": 1, "chance": 0.5}],
		{"size": Vector2(8, 8)}))
	_add(_make("sapi", "Sapi", EntityData.Kind.LIVESTOCK, Color(0.7, 0.55, 0.4), 40.0, 25.0, 0.0, 0.006, land,
		[{"id": "susu", "min": 1, "max": 1, "chance": 0.25}, {"id": "daging", "min": 3, "max": 5, "chance": 0.9}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.7}],
		{"size": Vector2(16, 14)}))
	_add(_make("domba", "Domba", EntityData.Kind.LIVESTOCK, Color(0.9, 0.9, 0.88), 20.0, 28.0, 0.0, 0.008, land + snow,
		[{"id": "wol", "min": 1, "max": 2, "chance": 0.5}, {"id": "daging", "min": 1, "max": 2, "chance": 0.8}],
		{"size": Vector2(12, 10)}))
	_add(_make("bebek", "Bebek", EntityData.Kind.LIVESTOCK, Color(0.4, 0.55, 0.35), 12.0, 32.0, 0.0, 0.01, swamp + land,
		[{"id": "telur", "min": 1, "max": 1, "chance": 0.3}, {"id": "daging", "min": 1, "max": 1, "chance": 0.6}],
		{"size": Vector2(9, 8)}))

	
	
	# --- BURUNG VARIASI ---
	_add(_make("burung_pipit", "Pipit", EntityData.Kind.WILD, Color(0.55, 0.4, 0.3), 4.0, 85.0, 0.0, 0.05, any_land,
		[{"id": "bulu", "min": 1, "max": 1, "chance": 0.5}],
		{"flee": 1.0, "size": Vector2(6, 6), "tameable": true, "tame_item": "gandum", "tame_chance": 0.45, "personality": "forage"}))
	_add(_make("burung_merpati", "Merpati", EntityData.Kind.WILD, Color(0.7, 0.7, 0.75), 6.0, 70.0, 0.0, 0.04, any_land + [B.BEACH],
		[{"id": "bulu", "min": 1, "max": 2, "chance": 0.6}],
		{"flee": 0.9, "size": Vector2(7, 7), "tameable": true, "tame_item": "gandum", "tame_chance": 0.4, "personality": "curious"}))
	_add(_make("burung_gagak", "Gagak", EntityData.Kind.WILD, Color(0.15, 0.15, 0.18), 8.0, 75.0, 0.0, 0.03, [B.FOREST, B.GRASSLAND, B.SNOW],
		[{"id": "bulu", "min": 1, "max": 2, "chance": 0.7}],
		{"flee": 0.7, "size": Vector2(8, 8), "tameable": true, "tame_item": "daging", "tame_chance": 0.25, "personality": "skittish"}))
	_add(_make("burung_nuri", "Nuri", EntityData.Kind.WILD, Color(0.85, 0.2, 0.2), 7.0, 80.0, 0.0, 0.025, [B.FOREST, B.SWAMP],
		[{"id": "bulu", "min": 1, "max": 2, "chance": 0.8}],
		{"flee": 0.85, "size": Vector2(7, 7), "tameable": true, "tame_item": "buah", "tame_chance": 0.4, "personality": "curious"}))
	_add(_make("burung_elang", "Elang", EntityData.Kind.WILD, Color(0.5, 0.4, 0.3), 18.0, 95.0, 4.0, 0.012, [B.GRASSLAND, B.DESERT, B.SNOW, B.FOREST],
		[{"id": "bulu", "min": 2, "max": 3, "chance": 0.9}, {"id": "daging", "min": 1, "max": 2, "chance": 0.5}],
		{"flee": 0.4, "size": Vector2(10, 10), "tameable": true, "tame_item": "daging", "tame_chance": 0.15, "personality": "predator", "hostile": false, "aggro": 50.0}))
	_add(_make("burung_hantu", "Burung Hantu", EntityData.Kind.WILD, Color(0.75, 0.7, 0.55), 12.0, 60.0, 0.0, 0.015, [B.FOREST, B.SNOW],
		[{"id": "bulu", "min": 1, "max": 3, "chance": 0.8}],
		{"flee": 0.6, "size": Vector2(9, 9), "tameable": true, "tame_item": "daging", "tame_chance": 0.2, "personality": "skittish"}))
	# generic burung also tameable forage
	# --- SAVANA / PADANG RUMPUT ---
	var savanna := [B.GRASSLAND, B.DESERT]
	_add(_make("banteng", "Banteng", EntityData.Kind.WILD, Color(0.4, 0.25, 0.18), 50.0, 40.0, 6.0, 0.018, savanna,
		[{"id": "daging", "min": 3, "max": 5, "chance": 1.0}, {"id": "kulit", "min": 2, "max": 3, "chance": 0.8}],
		{"flee": 0.25, "size": Vector2(20, 16), "hostile": false, "aggro": 40.0}))
	_add(_make("kerbau", "Kerbau", EntityData.Kind.WILD, Color(0.3, 0.28, 0.25), 55.0, 35.0, 8.0, 0.015, savanna + [B.SWAMP],
		[{"id": "daging", "min": 3, "max": 6, "chance": 1.0}, {"id": "kulit", "min": 2, "max": 3, "chance": 0.7}],
		{"flee": 0.2, "size": Vector2(20, 16)}))
	_add(_make("jerapah", "Jerapah", EntityData.Kind.WILD, Color(0.75, 0.55, 0.3), 45.0, 42.0, 0.0, 0.012, savanna,
		[{"id": "daging", "min": 2, "max": 4, "chance": 0.9}, {"id": "kulit", "min": 2, "max": 3, "chance": 0.6}],
		{"flee": 0.5, "size": Vector2(14, 28)}))
	_add(_make("gajah", "Gajah", EntityData.Kind.WILD, Color(0.5, 0.5, 0.52), 90.0, 28.0, 12.0, 0.008, savanna,
		[{"id": "daging", "min": 4, "max": 8, "chance": 1.0}, {"id": "kulit", "min": 3, "max": 5, "chance": 0.9}],
		{"flee": 0.15, "size": Vector2(26, 20), "hostile": false, "aggro": 50.0}))
	_add(_make("zebra", "Zebra", EntityData.Kind.WILD, Color(0.9, 0.9, 0.9), 30.0, 65.0, 0.0, 0.02, savanna,
		[{"id": "daging", "min": 2, "max": 3, "chance": 0.9}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.7}],
		{"flee": 0.7, "size": Vector2(16, 14)}))
	_add(_make("antelop", "Antelop", EntityData.Kind.WILD, Color(0.7, 0.5, 0.3), 22.0, 75.0, 0.0, 0.025, savanna,
		[{"id": "daging", "min": 1, "max": 3, "chance": 0.9}, {"id": "kulit", "min": 1, "max": 1, "chance": 0.6}],
		{"flee": 0.85, "size": Vector2(12, 12)}))
	_add(_make("hyena", "Hyena", EntityData.Kind.ENEMY, Color(0.6, 0.5, 0.35), 28.0, 55.0, 9.0, 0.01, savanna,
		[{"id": "daging", "min": 1, "max": 2, "chance": 0.8}, {"id": "kulit", "min": 1, "max": 1, "chance": 0.5}],
		{"aggro": 85.0, "size": Vector2(14, 12)}))

	# --- HEWAN BARU (animals.zip) ---
	_add(_make("sapi_coklat", "Sapi Coklat", EntityData.Kind.LIVESTOCK, Color(0.55, 0.35, 0.22), 42.0, 25.0, 0.0, 0.006, land,
		[{"id": "susu", "min": 1, "max": 1, "chance": 0.25}, {"id": "daging", "min": 3, "max": 5, "chance": 0.9}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.7}],
		{"size": Vector2(16, 14)}))
	_add(_make("babi", "Babi", EntityData.Kind.LIVESTOCK, Color(0.85, 0.6, 0.6), 22.0, 30.0, 0.0, 0.008, land,
		[{"id": "daging", "min": 2, "max": 4, "chance": 0.95}],
		{"size": Vector2(12, 10)}))
	_add(_make("kambing", "Kambing", EntityData.Kind.LIVESTOCK, Color(0.82, 0.8, 0.75), 24.0, 34.0, 0.0, 0.008, land + snow,
		[{"id": "susu", "min": 1, "max": 1, "chance": 0.3}, {"id": "daging", "min": 1, "max": 3, "chance": 0.8}],
		{"size": Vector2(12, 11)}))
	_add(_make("alpaka", "Alpaka", EntityData.Kind.LIVESTOCK, Color(0.92, 0.88, 0.8), 26.0, 34.0, 0.0, 0.007, land + snow,
		[{"id": "wol", "min": 1, "max": 3, "chance": 0.8}, {"id": "daging", "min": 1, "max": 2, "chance": 0.7}],
		{"size": Vector2(12, 14), "tameable": true, "tame_item": "gandum", "tame_chance": 0.4, "personality": "curious"}))
	_add(_make("kucing", "Kucing", EntityData.Kind.WILD, Color(0.85, 0.65, 0.4), 12.0, 60.0, 0.0, 0.015, land,
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.3}],
		{"flee": 0.4, "size": Vector2(9, 9), "tameable": true, "tame_item": "ikan", "tame_chance": 0.5, "personality": "curious"}))
	_add(_make("anjing", "Anjing", EntityData.Kind.WILD, Color(0.65, 0.5, 0.35), 18.0, 65.0, 4.0, 0.014, land,
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.3}],
		{"flee": 0.2, "size": Vector2(10, 10), "tameable": true, "tame_item": "daging", "tame_chance": 0.45, "personality": "curious"}))
	_add(_make("keledai", "Keledai", EntityData.Kind.WILD, Color(0.55, 0.52, 0.5), 34.0, 45.0, 0.0, 0.01, savanna + land,
		[{"id": "daging", "min": 2, "max": 3, "chance": 0.8}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.7}],
		{"flee": 0.5, "size": Vector2(14, 13), "tameable": true, "tame_item": "wortel", "tame_chance": 0.35}))
	_add(_make("kuda", "Kuda", EntityData.Kind.WILD, Color(0.5, 0.32, 0.2), 40.0, 78.0, 0.0, 0.012, savanna + land,
		[{"id": "daging", "min": 2, "max": 4, "chance": 0.8}, {"id": "kulit", "min": 2, "max": 3, "chance": 0.8}],
		{"flee": 0.6, "size": Vector2(16, 15), "tameable": true, "tame_item": "wortel", "tame_chance": 0.3}))
	_add(_make("rubah", "Rubah", EntityData.Kind.WILD, Color(0.85, 0.42, 0.15), 16.0, 68.0, 3.0, 0.016, forest + snow,
		[{"id": "daging", "min": 1, "max": 2, "chance": 0.7}, {"id": "kulit", "min": 1, "max": 1, "chance": 0.6}],
		{"flee": 0.65, "size": Vector2(10, 10), "tameable": true, "tame_item": "buah", "tame_chance": 0.3, "personality": "curious"}))
	_add(_make("hamster", "Hamster", EntityData.Kind.WILD, Color(0.82, 0.68, 0.45), 5.0, 48.0, 0.0, 0.02, land,
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.3}],
		{"flee": 0.9, "size": Vector2(7, 7), "tameable": true, "tame_item": "gandum", "tame_chance": 0.6, "personality": "forage"}))
	_add(_make("landak", "Landak", EntityData.Kind.WILD, Color(0.45, 0.38, 0.32), 10.0, 38.0, 2.0, 0.018, forest + land,
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.5}],
		{"flee": 0.5, "size": Vector2(8, 8)}))
	_add(_make("tupai", "Tupai", EntityData.Kind.WILD, Color(0.68, 0.4, 0.22), 6.0, 75.0, 0.0, 0.025, forest,
		[{"id": "daging", "min": 1, "max": 1, "chance": 0.4}],
		{"flee": 0.95, "size": Vector2(8, 8), "personality": "forage"}))
	_add(_make("monyet", "Monyet", EntityData.Kind.WILD, Color(0.55, 0.38, 0.24), 18.0, 62.0, 3.0, 0.015, forest + swamp,
		[{"id": "daging", "min": 1, "max": 2, "chance": 0.6}],
		{"flee": 0.6, "size": Vector2(10, 11), "tameable": true, "tame_item": "buah", "tame_chance": 0.4, "personality": "curious"}))
	_add(_make("panda", "Panda", EntityData.Kind.WILD, Color(0.9, 0.9, 0.92), 45.0, 30.0, 6.0, 0.008, forest,
		[{"id": "daging", "min": 2, "max": 4, "chance": 0.8}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.7}],
		{"flee": 0.3, "size": Vector2(16, 15), "tameable": true, "tame_item": "buah", "tame_chance": 0.25}))
	_add(_make("kapibara", "Kapibara", EntityData.Kind.WILD, Color(0.55, 0.4, 0.28), 20.0, 36.0, 0.0, 0.02, swamp + [B.RIVER, B.LAKE],
		[{"id": "daging", "min": 1, "max": 2, "chance": 0.8}],
		{"flee": 0.3, "size": Vector2(12, 10), "near_water": true, "tameable": true, "tame_item": "buah", "tame_chance": 0.5, "personality": "curious"}))
	_add(_make("penguin", "Penguin", EntityData.Kind.WILD, Color(0.25, 0.28, 0.35), 14.0, 38.0, 0.0, 0.022, snow + [B.BEACH],
		[{"id": "daging", "min": 1, "max": 2, "chance": 0.7}, {"id": "bulu", "min": 1, "max": 2, "chance": 0.7}],
		{"flee": 0.5, "size": Vector2(9, 11), "near_water": true, "tameable": true, "tame_item": "ikan", "tame_chance": 0.45}))
	_add(_make("anjing_laut", "Anjing Laut", EntityData.Kind.WILD, Color(0.55, 0.58, 0.62), 26.0, 42.0, 0.0, 0.016, snow + [B.BEACH, B.RIVER],
		[{"id": "daging", "min": 2, "max": 3, "chance": 0.8}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.7}],
		{"flee": 0.45, "size": Vector2(13, 10), "near_water": true}))
	_add(_make("kanguru", "Kanguru", EntityData.Kind.WILD, Color(0.7, 0.48, 0.28), 32.0, 68.0, 5.0, 0.014, savanna + [B.DESERT],
		[{"id": "daging", "min": 2, "max": 3, "chance": 0.9}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.6}],
		{"flee": 0.55, "size": Vector2(13, 15)}))
	_add(_make("badak", "Badak", EntityData.Kind.WILD, Color(0.48, 0.48, 0.52), 75.0, 32.0, 11.0, 0.008, savanna,
		[{"id": "daging", "min": 3, "max": 5, "chance": 1.0}, {"id": "kulit", "min": 2, "max": 4, "chance": 0.9}],
		{"flee": 0.15, "size": Vector2(18, 15), "aggro": 45.0}))
	_add(_make("buaya", "Buaya", EntityData.Kind.ENEMY, Color(0.25, 0.45, 0.25), 42.0, 42.0, 10.0, 0.012, swamp + [B.RIVER, B.LAKE],
		[{"id": "daging", "min": 2, "max": 3, "chance": 0.9}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.8}],
		{"aggro": 65.0, "size": Vector2(16, 11), "near_water": true}))
	_add(_make("beruang", "Beruang", EntityData.Kind.ENEMY, Color(0.38, 0.26, 0.18), 65.0, 44.0, 13.0, 0.009, forest,
		[{"id": "daging", "min": 3, "max": 5, "chance": 1.0}, {"id": "kulit", "min": 2, "max": 3, "chance": 0.9}],
		{"aggro": 75.0, "size": Vector2(16, 16)}))
	_add(_make("beruang_kutub", "Beruang Kutub", EntityData.Kind.ENEMY, Color(0.92, 0.95, 0.98), 75.0, 46.0, 14.0, 0.009, snow,
		[{"id": "daging", "min": 3, "max": 6, "chance": 1.0}, {"id": "kulit", "min": 2, "max": 3, "chance": 0.9}],
		{"aggro": 80.0, "size": Vector2(17, 17)}))
	_add(_make("singa", "Singa", EntityData.Kind.ENEMY, Color(0.78, 0.58, 0.28), 55.0, 62.0, 13.0, 0.01, savanna,
		[{"id": "daging", "min": 2, "max": 4, "chance": 0.95}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.8}],
		{"aggro": 85.0, "size": Vector2(15, 14)}))
	_add(_make("harimau", "Harimau", EntityData.Kind.ENEMY, Color(0.85, 0.45, 0.15), 58.0, 65.0, 14.0, 0.009, forest + swamp,
		[{"id": "daging", "min": 2, "max": 4, "chance": 0.95}, {"id": "kulit", "min": 1, "max": 2, "chance": 0.85}],
		{"aggro": 85.0, "size": Vector2(15, 14)}))

	# --- MUSUH ---
	_add(_make("serigala", "Serigala", EntityData.Kind.ENEMY, Color(0.45, 0.45, 0.5), 35.0, 60.0, 8.0, 0.012, forest + snow,
		[{"id": "daging", "min": 1, "max": 2, "chance": 0.8}, {"id": "kulit", "min": 1, "max": 1, "chance": 0.6}],
		{"aggro": 90.0, "size": Vector2(12, 10)}))
	_add(_make("babi_besar", "Babi Hutan Besar", EntityData.Kind.ENEMY, Color(0.35, 0.25, 0.2), 55.0, 40.0, 12.0, 0.006, forest,
		[{"id": "daging", "min": 3, "max": 5, "chance": 1.0}, {"id": "kulit", "min": 2, "max": 3, "chance": 0.8}],
		{"aggro": 70.0, "size": Vector2(16, 14)}))
	_add(_make("slime", "Slime", EntityData.Kind.ENEMY, Color(0.35, 0.75, 0.4), 20.0, 25.0, 5.0, 0.02, swamp,
		[{"id": "lendir", "min": 1, "max": 2, "chance": 0.9}],
		{"aggro": 50.0, "size": Vector2(11, 9)}))
	_add(_make("golem", "Golem", EntityData.Kind.ENEMY, Color(0.45, 0.42, 0.4), 80.0, 20.0, 15.0, 0.003, [B.DESERT, B.SNOW],
		[{"id": "batu", "min": 3, "max": 6, "chance": 1.0}, {"id": "kristal", "min": 1, "max": 1, "chance": 0.3}],
		{"aggro": 60.0, "size": Vector2(18, 18)}))
	_add(_make("mayat_hidup", "Mayat Hidup", EntityData.Kind.ENEMY, Color(0.4, 0.45, 0.35), 40.0, 30.0, 10.0, 0.008, any_land,
		[{"id": "tulang", "min": 1, "max": 3, "chance": 0.9}],
		{"aggro": 75.0, "size": Vector2(11, 14)}))
	_add(_make("skeleton_mage", "Penyihir Tengkorak", EntityData.Kind.ENEMY, Color(0.45, 0.35, 0.65), 45.0, 28.0, 13.0, 0.005, any_land,
		[{"id": "tulang", "min": 1, "max": 3, "chance": 0.9}, {"id": "potion", "min": 1, "max": 1, "chance": 0.25}],
		{"aggro": 85.0, "size": Vector2(12, 15)}))
	_add(_make("skeleton_rogue", "Pencuri Tengkorak", EntityData.Kind.ENEMY, Color(0.4, 0.42, 0.45), 38.0, 48.0, 11.0, 0.006, any_land,
		[{"id": "tulang", "min": 1, "max": 2, "chance": 0.85}, {"id": "koin", "min": 1, "max": 3, "chance": 0.4}],
		{"aggro": 85.0, "size": Vector2(11, 14)}))
	_add(_make("skeleton_warrior", "Ksatria Tengkorak", EntityData.Kind.ENEMY, Color(0.5, 0.48, 0.45), 60.0, 32.0, 14.0, 0.005, any_land,
		[{"id": "tulang", "min": 2, "max": 4, "chance": 0.9}, {"id": "ingot_besi", "min": 1, "max": 1, "chance": 0.35}],
		{"aggro": 80.0, "size": Vector2(13, 15)}))
	_add(_make("orc", "Orc", EntityData.Kind.ENEMY, Color(0.35, 0.55, 0.25), 50.0, 38.0, 11.0, 0.008, forest + land,
		[{"id": "daging", "min": 1, "max": 2, "chance": 0.7}, {"id": "koin", "min": 1, "max": 2, "chance": 0.4}],
		{"aggro": 80.0, "size": Vector2(13, 15)}))
	_add(_make("orc_rogue", "Orc Pengintai", EntityData.Kind.ENEMY, Color(0.3, 0.5, 0.25), 42.0, 52.0, 12.0, 0.006, forest + swamp,
		[{"id": "kulit", "min": 1, "max": 2, "chance": 0.6}, {"id": "koin", "min": 1, "max": 3, "chance": 0.5}],
		{"aggro": 90.0, "size": Vector2(12, 14)}))
	_add(_make("orc_shaman", "Orc Dukun", EntityData.Kind.ENEMY, Color(0.4, 0.45, 0.6), 48.0, 32.0, 14.0, 0.005, forest + swamp,
		[{"id": "potion", "min": 1, "max": 1, "chance": 0.35}, {"id": "kristal", "min": 1, "max": 1, "chance": 0.2}],
		{"aggro": 85.0, "size": Vector2(13, 15)}))
	_add(_make("orc_warrior", "Orc Prajurit", EntityData.Kind.ENEMY, Color(0.3, 0.48, 0.22), 75.0, 34.0, 16.0, 0.004, forest + land,
		[{"id": "ingot_besi", "min": 1, "max": 2, "chance": 0.45}, {"id": "daging", "min": 2, "max": 3, "chance": 0.8}],
		{"aggro": 80.0, "size": Vector2(15, 16)}))
	_add(_make("penjaga", "Penjaga Kerajaan", EntityData.Kind.ENEMY, Color(0.35, 0.35, 0.45), 60.0, 35.0, 14.0, 0.004, any_land,
		[{"id": "ingot_besi", "min": 1, "max": 2, "chance": 0.5}, {"id": "batu", "min": 2, "max": 4, "chance": 0.7}],
		{"aggro": 85.0, "size": Vector2(12, 16)}))

	# --- NPC ---
	_add(_make("pedagang", "Pedagang Keliling", EntityData.Kind.NPC, Color(0.55, 0.4, 0.7), 50.0, 20.0, 0.0, 0.004, any_land,
		[], {"talk": true, "shop": "merchant_basic", "dialog": "pedagang", "size": Vector2(12, 16)}))
	_add(_make("npc_desa", "Penduduk Desa", EntityData.Kind.NPC, Color(0.5, 0.55, 0.4), 40.0, 22.0, 0.0, 0.005, land,
		[], {"talk": true, "dialog": "npc_desa", "size": Vector2(11, 15)}))
	_add(_make("npc_reruntuhan", "Penjelajah Reruntuhan", EntityData.Kind.NPC, Color(0.45, 0.4, 0.35), 45.0, 25.0, 0.0, 0.003, any_land,
		[], {"talk": true, "dialog": "npc_reruntuhan", "size": Vector2(11, 15)}))
	_add(_make("npc_kedai", "Pemilik Kedai", EntityData.Kind.NPC, Color(0.7, 0.5, 0.4), 45.0, 22.0, 0.0, 0.004, land,
		[], {"talk": true, "shop": "merchant_basic", "dialog": "pedagang", "size": Vector2(11, 15)}))
	_add(_make("npc_pelayan", "Pelayan Desa", EntityData.Kind.NPC, Color(0.65, 0.55, 0.45), 40.0, 24.0, 0.0, 0.004, land,
		[], {"talk": true, "dialog": "npc_desa", "size": Vector2(11, 15)}))
