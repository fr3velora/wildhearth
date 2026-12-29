# ==========================================
# player_inventory.gd
# Inventory grid + hotbar
# Dibuat: Tahap 2, 2026-12-29
# ==========================================
extends Node
class_name PlayerInventory

signal inventory_changed
signal hotbar_changed(slot: int)
signal item_picked(item_id: String, amount: int)

const GRID_SIZE := 28  # 24-36 range, pakai 28
const HOTBAR_SIZE := 8

## Slot: { "id": String, "amount": int } atau null
var slots: Array = []
var hotbar_selected: int = 0

func _ready() -> void:
	slots.resize(GRID_SIZE)
	for i in range(GRID_SIZE):
		slots[i] = null
	# Mulai permainan dengan inventory kosong (semua item dicari/dibuat dari awal)

## Tambah item, return sisa yang tidak muat
func add_item(item_id: String, amount: int) -> int:
	if amount <= 0:
		return 0
	var data := ItemRegistry.get_item(item_id)
	if not data:
		push_warning("Item tidak dikenal: " + item_id)
		return amount

	var remaining := amount

	# Stack ke slot yang sudah ada
	for i in range(GRID_SIZE):
		if remaining <= 0:
			break
		if slots[i] != null and slots[i].id == item_id:
			var space: int = data.stack_max - slots[i].amount
			if space > 0:
				var add := mini(space, remaining)
				slots[i].amount += add
				remaining -= add

	# Slot kosong
	for i in range(GRID_SIZE):
		if remaining <= 0:
			break
		if slots[i] == null:
			var add := mini(data.stack_max, remaining)
			slots[i] = {"id": item_id, "amount": add}
			remaining -= add

	if remaining < amount:
		emit_signal("inventory_changed")
		emit_signal("item_picked", item_id, amount - remaining)
		# Polish Tahap 6: blueprint membuka piece di katalog
		if data.tipe == ItemData.ItemType.BLUEPRINT:
			BuildCatalog.unlock_from_blueprint(item_id)
			AchievementSystem.add_progress("blueprint_1")

	return remaining

func remove_item(item_id: String, amount: int) -> int:
	var remaining := amount
	for i in range(GRID_SIZE):
		if remaining <= 0:
			break
		if slots[i] != null and slots[i].id == item_id:
			var take: int = mini(slots[i].amount, remaining)
			slots[i].amount -= take
			remaining -= take
			if slots[i].amount <= 0:
				slots[i] = null
	if remaining < amount:
		emit_signal("inventory_changed")
	return amount - remaining  # jumlah yang berhasil dihapus

func count_item(item_id: String) -> int:
	var total := 0
	for s in slots:
		if s != null and s.id == item_id:
			total += s.amount
	return total

func get_selected_item() -> Dictionary:
	# Hotbar = 8 slot pertama
	if hotbar_selected < 0 or hotbar_selected >= HOTBAR_SIZE:
		return {}
	var s = slots[hotbar_selected]
	if s == null:
		return {}
	return s

func get_selected_tool() -> ItemData:
	var s := get_selected_item()
	if s.is_empty():
		return null
	var data := ItemRegistry.get_item(s.id)
	if data and data.tipe == ItemData.ItemType.TOOL:
		return data
	return null

func select_hotbar(slot: int) -> void:
	hotbar_selected = clampi(slot, 0, HOTBAR_SIZE - 1)
	emit_signal("hotbar_changed", hotbar_selected)

func get_slot(index: int) -> Variant:
	if index < 0 or index >= GRID_SIZE:
		return null
	return slots[index]

## Swap dua slot
func swap_slots(a: int, b: int) -> void:
	if a < 0 or a >= GRID_SIZE or b < 0 or b >= GRID_SIZE:
		return
	var tmp = slots[a]
	slots[a] = slots[b]
	slots[b] = tmp
	emit_signal("inventory_changed")
