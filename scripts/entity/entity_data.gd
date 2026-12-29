# ==========================================
# entity_data.gd
# ==========================================
extends RefCounted
class_name EntityData

enum Kind { WILD, LIVESTOCK, ENEMY, NPC }

var id: String = ""
var nama: String = ""
var kind: Kind = Kind.WILD
var color: Color = Color.WHITE
var max_hp: float = 10.0
var speed: float = 40.0
var damage: float = 0.0
var aggro_range: float = 0.0
var attack_range: float = 16.0
var flee_health_pct: float = 0.0
var drops: Array = []
var biomes: Array = []
var spawn_chance: float = 0.02
var is_hostile: bool = false
var can_talk: bool = false
var shop_id: String = ""
var dialog_id: String = ""
var size: Vector2 = Vector2(10, 10)
var near_water: bool = false
## Jinakkan
var tameable: bool = false
var tame_item: String = ""  # item id untuk jinakkan (biji/buah)
var tame_chance: float = 0.35
## Kepribadian AI: "forage" | "skittish" | "curious" | "predator" | "default"
var personality: String = "default"
