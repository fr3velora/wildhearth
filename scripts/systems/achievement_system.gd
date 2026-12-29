# ==========================================
# achievement_system.gd
# 25+ achievement: mining, farm, craft, build, explore, combat, fish, quest
# Dibuat: Tahap 11, 2026-12-29
# ==========================================
extends Node
class_name AchievementSystem

signal unlocked(id: String, title: String)

static var _defs: Dictionary = {}
static var _progress: Dictionary = {}  # id -> int
static var _done: Dictionary = {}  # id -> true
static var _init: bool = false

static func _ensure() -> void:
	if _init:
		return
	_init = true
	_reg()

static func _add(id: String, title_id: String, title_en: String, desc_id: String, desc_en: String, target: int, category: String) -> void:
	_defs[id] = {
		"title_id": title_id, "title_en": title_en,
		"desc_id": desc_id, "desc_en": desc_en,
		"target": target, "category": category,
	}
	if not _progress.has(id):
		_progress[id] = 0

static func _reg() -> void:
	# Mining
	_add("mine_first", "Tambang Pertama", "First Ore", "Tambang 1 node", "Mine 1 node", 1, "mining")
	_add("mine_10", "Penambang", "Miner", "Tambang 10 node", "Mine 10 nodes", 10, "mining")
	_add("mine_50", "Ahli Tambang", "Master Miner", "Tambang 50 node", "Mine 50 nodes", 50, "mining")
	# Farming
	_add("farm_first", "Petani Pemula", "First Crop", "Panen 1 tanaman", "Harvest 1 crop", 1, "farming")
	_add("farm_10", "Petani", "Farmer", "Panen 10 tanaman", "Harvest 10 crops", 10, "farming")
	_add("farm_25", "Tuan Tanah", "Landowner", "Panen 25 tanaman", "Harvest 25 crops", 25, "farming")
	# Crafting
	_add("craft_first", "Pengrajin", "Crafter", "Craft 1 item", "Craft 1 item", 1, "crafting")
	_add("craft_20", "Tukang Andal", "Artisan", "Craft 20 item", "Craft 20 items", 20, "crafting")
	# Building
	_add("build_first", "Pembangun", "Builder", "Pasang 1 bangunan", "Place 1 piece", 1, "building")
	_add("build_50", "Arsitek", "Architect", "Pasang 50 piece", "Place 50 pieces", 50, "building")
	_add("build_home", "Rumah Sendiri", "Homeowner", "Set waypoint rumah", "Set home waypoint", 1, "building")
	# Exploration
	_add("explore_5", "Penjelajah", "Explorer", "Temukan 5 chunk", "Discover 5 chunks", 5, "exploration")
	_add("explore_25", "Petualang", "Adventurer", "Temukan 25 chunk", "Discover 25 chunks", 25, "exploration")
	_add("ruin_find", "Pemburu Reruntuhan", "Ruin Hunter", "Temukan 1 reruntuhan", "Find 1 ruin", 1, "exploration")
	_add("ruin_5", "Arkeolog", "Archaeologist", "Temukan 5 marker reruntuhan", "Find 5 ruin markers", 5, "exploration")
	# Combat
	_add("kill_first", "Pemburu", "Hunter", "Kalahkan 1 entity", "Defeat 1 entity", 1, "combat")
	_add("kill_20", "Prajurit", "Warrior", "Kalahkan 20 entity", "Defeat 20 entities", 20, "combat")
	_add("boss_golem", "Pembunuh Golem", "Golem Slayer", "Kalahkan Golem Kuno", "Defeat Ancient Golem", 1, "combat")
	_add("boss_lich", "Pembasmi Mayat", "Lich Bane", "Kalahkan Raja Mayat", "Defeat Undead King", 1, "combat")
	# Fishing
	_add("fish_first", "Pemancing", "Angler", "Pancing 1 ikan", "Catch 1 fish", 1, "fishing")
	_add("fish_15", "Nelayan", "Fisherman", "Pancing 15 kali", "Fish 15 times", 15, "fishing")
	# Quest / social
	_add("talk_npc", "Ramah", "Friendly", "Bicara dengan NPC", "Talk to an NPC", 1, "quest")
	_add("quest_1", "Pemberi Tugas", "Quest Starter", "Selesaikan 1 quest", "Complete 1 quest", 1, "quest")
	_add("trade_1", "Pedagang", "Trader", "Lakukan 1 transaksi toko", "Make 1 shop trade", 1, "quest")
	# Misc
	_add("eat_food", "Kenyang", "Well Fed", "Makan 5 kali", "Eat 5 times", 5, "misc")
	_add("blueprint_1", "Cetak Biru", "Blueprint", "Dapat 1 blueprint", "Get 1 blueprint", 1, "misc")
	_add("survive_day", "Selamat Hari", "Survived a Day", "Main 1 sesi (save)", "Save once", 1, "misc")

static func add_progress(id: String, amount: int = 1) -> void:
	_ensure()
	if _done.get(id, false):
		return
	if not _defs.has(id):
		return
	_progress[id] = int(_progress.get(id, 0)) + amount
	var target: int = int(_defs[id].target)
	if _progress[id] >= target:
		_done[id] = true
		var title := get_title(id)
		print("[Achievement] ", title)
		# Toast via group if any
		var tree := Engine.get_main_loop()
		if tree is SceneTree:
			for n in tree.get_nodes_in_group("achievement_ui"):
				if n.has_method("show_unlock"):
					n.show_unlock(id, title)

static func is_unlocked(id: String) -> bool:
	_ensure()
	return bool(_done.get(id, false))

static func get_title(id: String) -> String:
	_ensure()
	if not _defs.has(id):
		return id
	var d: Dictionary = _defs[id]
	return d.title_en if Loc.get_lang() == "en" else d.title_id

static func get_desc(id: String) -> String:
	_ensure()
	if not _defs.has(id):
		return ""
	var d: Dictionary = _defs[id]
	return d.desc_en if Loc.get_lang() == "en" else d.desc_id

static func get_all_ids() -> Array:
	_ensure()
	return _defs.keys()

static func get_unlocked_count() -> int:
	_ensure()
	return _done.size()

static func export_save() -> Dictionary:
	_ensure()
	return {"progress": _progress.duplicate(), "done": _done.duplicate()}

static func import_save(data: Dictionary) -> void:
	_ensure()
	if data.has("progress"):
		_progress = data.progress.duplicate()
	if data.has("done"):
		_done = data.done.duplicate()
