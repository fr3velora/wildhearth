# ==========================================
# seed_data.gd
# Data bibit tanaman
# Dibuat: Tahap 5, 2026-12-29
# ==========================================
extends Resource
class_name SeedData

@export var id: String = ""
@export var nama: String = ""
@export var hasil_id: String = ""
@export var hasil_min: int = 1
@export var hasil_max: int = 2
@export var grow_days: float = 4.0  # hari real-time (mengikuti offline juga)
@export var seasons: PackedStringArray = ["Spring", "Summer"]
@export var needs_water: bool = true
@export var give_seed_back: bool = false
@export var color_sprout: Color = Color(0.3, 0.6, 0.25)
@export var color_grown: Color = Color(0.85, 0.75, 0.3)
