# ==========================================
# dialog_system.gd
# Dialog + quest sederhana
# Dibuat: Tahap 7, 2026-12-29
# ==========================================
extends Node
class_name DialogSystem

signal dialog_started(npc_id: String)
signal dialog_ended
signal quest_updated(quest_id: String, status: String)

## dialogs: id -> { lines: [{text, choices?}], quest? }
static var _dialogs: Dictionary = {}
static var _quests: Dictionary = {}  # id -> { title, status, progress, target, reward }
static var _init: bool = false

static func _ensure() -> void:
	if _init:
		return
	_init = true
	_reg()

static func get_dialog(id: String) -> Dictionary:
	_ensure()
	return _dialogs.get(id, {"lines": [{"text": "..."}]})

static func get_quest(id: String) -> Dictionary:
	_ensure()
	return _quests.get(id, {})

static func get_active_quests() -> Array:
	_ensure()
	var out: Array = []
	for q in _quests.values():
		if q.get("status", "") == "active":
			out.append(q)
	return out

static func start_quest(id: String) -> void:
	_ensure()
	if _quests.has(id) and _quests[id].status == "available":
		_quests[id].status = "active"
		print("[Quest] Dimulai: ", _quests[id].title)

static func add_quest_progress(id: String, amount: int = 1) -> void:
	_ensure()
	if not _quests.has(id):
		return
	var q: Dictionary = _quests[id]
	if q.status != "active":
		return
	q.progress = mini(int(q.progress) + amount, int(q.target))
	if q.progress >= q.target:
		q.status = "complete"
		print("[Quest] Selesai: ", q.title)

static func claim_quest(id: String, inventory: PlayerInventory) -> bool:
	_ensure()
	if not _quests.has(id) or _quests[id].status != "complete":
		return false
	var q: Dictionary = _quests[id]
	q.status = "claimed"
	AchievementSystem.add_progress("quest_1")
	if inventory and q.has("reward"):
		for r in q.reward:
			inventory.add_item(r.id, r.amount)
	return true

static func _reg() -> void:
	_dialogs["pedagang"] = {
		"lines": [
			{"text": "Halo, petualang! Mau lihat barang dagangan?"},
			{"text": "Aku jual bibit, alat, dan bahan. Harga adil."},
		],
		"open_shop": true,
		"quest_offer": "q_trade_first",
	}
	_dialogs["npc_desa"] = {
		"lines": [
			{"text": "Selamat datang di daerah ini."},
			{"text": "Hati-hati di hutan. Serigala sering muncul."},
		],
		"quest_offer": "q_hunt_wolf",
	}
	_dialogs["npc_reruntuhan"] = {
		"lines": [
			{"text": "Reruntuhan ini menyimpan blueprint langka."},
			{"text": "Aku mencari 3 tulang dari mayat hidup... berani bantu?"},
		],
		"quest_offer": "q_bones",
	}

	_quests["q_trade_first"] = {
		"id": "q_trade_first", "title": "Dagang Pertama",
		"desc": "Beli atau jual 1 item ke pedagang.",
		"status": "available", "progress": 0, "target": 1,
		"reward": [{"id": "koin", "amount": 20}],
	}
	_quests["q_hunt_wolf"] = {
		"id": "q_hunt_wolf", "title": "Pemburu Serigala",
		"desc": "Kalahkan 2 serigala.",
		"status": "available", "progress": 0, "target": 2,
		"reward": [{"id": "daging", "amount": 5}, {"id": "koin", "amount": 30}],
	}
	_quests["q_bones"] = {
		"id": "q_bones", "title": "Tulang untuk Ritual",
		"desc": "Kumpulkan 3 tulang (bawa di inventory).",
		"status": "available", "progress": 0, "target": 3,
		"reward": [{"id": "bp_obj_tombstone", "amount": 1}, {"id": "koin", "amount": 40}],
	}
