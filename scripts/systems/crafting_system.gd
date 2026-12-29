# ==========================================
# crafting_system.gd
# Logika craft: cek bahan, kurangi, progress, hasil
# Dibuat: Tahap 3, 2026-12-29
# ==========================================
extends Node
class_name CraftingSystem

signal craft_started(recipe_id: String)
signal craft_progress(recipe_id: String, ratio: float)
signal craft_finished(recipe_id: String, success: bool)
signal craft_cancelled(recipe_id: String)

var is_crafting: bool = false
var current_recipe: RecipeData = null
var _progress: float = 0.0
var _inventory: PlayerInventory = null
var _station: String = "hands"

func set_inventory(inv: PlayerInventory) -> void:
	_inventory = inv

func set_station(station: String) -> void:
	_station = station

func can_craft(recipe: RecipeData) -> bool:
	if not recipe or not _inventory:
		return false
	# Resep hands bisa di mana saja; selain itu harus cocok stasiun
	if recipe.station != "hands" and recipe.station != _station:
		return false
	for b in recipe.bahan:
		if _inventory.count_item(b.id) < b.jumlah:
			return false
	return true

func start_craft(recipe: RecipeData) -> bool:
	if is_crafting:
		return false
	if not can_craft(recipe):
		return false
	# Kurangi bahan di awal
	for b in recipe.bahan:
		_inventory.remove_item(b.id, b.jumlah)
	is_crafting = true
	current_recipe = recipe
	_progress = 0.0
	emit_signal("craft_started", recipe.id)
	return true

func cancel_craft() -> void:
	if not is_crafting or not current_recipe:
		return
	# Kembalikan bahan
	for b in current_recipe.bahan:
		_inventory.add_item(b.id, b.jumlah)
	var rid := current_recipe.id
	is_crafting = false
	current_recipe = null
	_progress = 0.0
	emit_signal("craft_cancelled", rid)

func _process(delta: float) -> void:
	if not is_crafting or not current_recipe:
		return
	_progress += delta
	var ratio := clampf(_progress / maxf(current_recipe.waktu_craft, 0.1), 0.0, 1.0)
	emit_signal("craft_progress", current_recipe.id, ratio)
	if _progress >= current_recipe.waktu_craft:
		_finish()

func _finish() -> void:
	var rid := current_recipe.id
	var leftover: int = _inventory.add_item(current_recipe.hasil_id, current_recipe.hasil_jumlah)
	if leftover > 0:
		print("[Craft] Inventory penuh, sisa hasil: ", leftover)
	is_crafting = false
	current_recipe = null
	_progress = 0.0
	emit_signal("craft_finished", rid, true)
	AchievementSystem.add_progress("craft_first")
	AchievementSystem.add_progress("craft_20")
	TutorialSystem.complete("craft")
	AudioManager.on_event("craft")
	print("[Craft] Selesai: ", rid)
