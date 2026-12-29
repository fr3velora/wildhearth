# ==========================================
# fishing_system.gd
# Memancing di air
# Dibuat: Tahap 7, 2026-12-29
# ==========================================
extends Node
class_name FishingSystem

const CAST_TIME := 2.5
const RANGE := 36.0

## loot: id, weight, min, max
static var _loot: Array = [
	{"id": "ikan_kecil", "w": 40, "min": 1, "max": 1},
	{"id": "ikan", "w": 30, "min": 1, "max": 1},
	{"id": "ikan_besar", "w": 10, "min": 1, "max": 1},
	{"id": "rumput_laut", "w": 15, "min": 1, "max": 2},
	{"id": "kayu", "w": 5, "min": 1, "max": 1},  # sampah
]

static var is_fishing: bool = false
static var _timer: float = 0.0
static var _player: Player = null

static func try_start(player: Player, generator: WorldGenerator) -> bool:
	if is_fishing or not player or not player.inventory:
		return false
	var tool: ItemData = player.inventory.get_selected_tool()
	if not tool or tool.tool_type != "fishing_rod":
		print("[Fish] Butuh fishing rod di hotbar")
		return false
	# Cek air di depan / dekat player
	if not generator:
		print("[Fish] Tidak ada generator")
		return false
	var pos := player.global_position
	var wx := int(pos.x / 16.0)
	var wy := int(pos.y / 16.0)
	var near_water := false
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			if generator.is_water(wx + dx, wy + dy):
				near_water = true
				break
		if near_water:
			break
	if not near_water:
		print("[Fish] Harus dekat air")
		return false
	is_fishing = true
	_timer = CAST_TIME
	_player = player
	if player.stats:
		player.stats.stamina = maxf(0.0, player.stats.stamina - 5.0)
	print("[Fish] Melempar umpan...")
	return true

static func process(delta: float) -> void:
	if not is_fishing:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	is_fishing = false
	var drops: Array = LootTable.roll("fishing", 1)
	if _player and _player.inventory:
		for item in drops:
			_player.inventory.add_item(item.id, item.amount)
			var af := (" (%s)" % item.affix) if item.get("affix","") != "" else ""
			print("[Fish] Dapat %d %s%s" % [item.amount, item.id, af])
	TutorialSystem.complete("combat")
	AudioManager.on_event("fish")
	_player = null

static func _roll() -> Dictionary:
	var total := 0
	for e in _loot:
		total += int(e.w)
	var r := randi() % total
	var acc := 0
	for e in _loot:
		acc += int(e.w)
		if r < acc:
			return {"id": e.id, "amount": randi_range(int(e.min), int(e.max))}
	return {"id": "ikan_kecil", "amount": 1}
