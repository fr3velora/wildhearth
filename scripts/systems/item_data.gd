# ==========================================
# item_data.gd
# Resource data untuk item (material, tool, dll)
# Dibuat: Tahap 2, 2026-12-29
# ==========================================
extends Resource
class_name ItemData

enum ItemType {
	MATERIAL,
	TOOL,
	WEAPON,
	ARMOR,
	FOOD,
	SEED,
	BLUEPRINT,
	PLACEABLE,
	MISC
}

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}

@export var id: String = ""
@export var nama: String = ""
@export var deskripsi: String = ""
@export var tipe: ItemType = ItemType.MATERIAL
@export var rarity: Rarity = Rarity.COMMON
@export var stack_max: int = 99
@export var sell_price: int = 1
@export var tags: PackedStringArray = []

# Tool stats
@export var tool_tier: int = 0  # 0=kayu, 1=batu, 2=besi, 3=emas
@export var tool_power: float = 1.0
@export var tool_type: String = ""  # "axe" | "pickaxe" | "hoe" | "watering_can" | etc

# Placeholder warna (nanti diganti sprite)
@export var color: Color = Color.WHITE

func get_rarity_color() -> Color:
	match rarity:
		Rarity.COMMON: return Color(0.7, 0.7, 0.7)
		Rarity.UNCOMMON: return Color(0.3, 0.8, 0.3)
		Rarity.RARE: return Color(0.3, 0.5, 0.95)
		Rarity.EPIC: return Color(0.7, 0.3, 0.9)
		Rarity.LEGENDARY: return Color(1.0, 0.75, 0.2)
		_: return Color.WHITE
