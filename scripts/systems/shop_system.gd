# ==========================================
# shop_system.gd
# Trading dasar dengan pedagang
# Dibuat: Tahap 7, 2026-12-29
# ==========================================
extends Node
class_name ShopSystem

## shop_id -> { buy: [{id, price}], sell_mult }
static var _shops: Dictionary = {}
static var _init: bool = false

static func _ensure() -> void:
	if _init:
		return
	_init = true
	_shops["merchant_basic"] = {
		"buy": [
			{"id": "bibit_gandum", "price": 8},
			{"id": "bibit_wortel", "price": 8},
			{"id": "bibit_kentang", "price": 10},
			{"id": "bibit_jagung", "price": 12},
			{"id": "hoe", "price": 25},
			{"id": "watering_can_tembaga", "price": 55},
			{"id": "axe_batu", "price": 30},
			{"id": "pickaxe_batu", "price": 30},
			{"id": "roti", "price": 15},
			{"id": "garam", "price": 4},
		],
		"sell_mult": 0.5,  # jual = sell_price item * mult
	}

static func get_shop(shop_id: String) -> Dictionary:
	_ensure()
	return _shops.get(shop_id, {})

## Beli item. Return true jika sukses.
static func buy(shop_id: String, item_id: String, inv: PlayerInventory) -> bool:
	_ensure()
	var shop: Dictionary = _shops.get(shop_id, {})
	if shop.is_empty() or not inv:
		return false
	var price := -1
	for e in shop.get("buy", []):
		if e.id == item_id:
			price = int(e.price)
			break
	if price < 0:
		return false
	if inv.count_item("koin") < price:
		print("[Shop] Koin kurang")
		return false
	inv.remove_item("koin", price)
	inv.add_item(item_id, 1)
	DialogSystem.add_quest_progress("q_trade_first")
	AchievementSystem.add_progress("trade_1")
	print("[Shop] Beli ", item_id, " seharga ", price)
	return true

## Jual 1 item dari inventory.
static func sell(shop_id: String, item_id: String, inv: PlayerInventory) -> bool:
	_ensure()
	var shop: Dictionary = _shops.get(shop_id, {})
	if shop.is_empty() or not inv:
		return false
	if inv.count_item(item_id) < 1:
		return false
	var data := ItemRegistry.get_item(item_id)
	if not data:
		return false
	var mult: float = float(shop.get("sell_mult", 0.5))
	var price: int = maxi(1, int(data.sell_price * mult))
	inv.remove_item(item_id, 1)
	inv.add_item("koin", price)
	DialogSystem.add_quest_progress("q_trade_first")
	AchievementSystem.add_progress("trade_1")
	print("[Shop] Jual ", item_id, " +", price, " koin")
	return true
