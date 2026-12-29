# ==========================================
# recipe_data.gd
# Data resep crafting
# Dibuat: Tahap 3, 2026-12-29
# ==========================================
extends Resource
class_name RecipeData

@export var id: String = ""
@export var station: String = "hands"  # hands|workbench|furnace|anvil|millstone|oven|cooking_pot|smoker|fermenter
@export var bahan: Array = []  # [{ "id": String, "jumlah": int }, ...]
@export var hasil_id: String = ""
@export var hasil_jumlah: int = 1
@export var waktu_craft: float = 1.0  # detik real-time
@export var butuh_blueprint: bool = false
@export var unlock_condition: String = ""  # opsional
