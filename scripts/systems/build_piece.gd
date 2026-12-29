# ==========================================
# build_piece.gd
# Data potongan bangunan (lantai, dinding, objek)
# Dibuat: Tahap 4, update Tahap 6 polish, 2026-12-29
# ==========================================
extends Resource
class_name BuildPiece

enum Layer { FLOOR = 0, WALL = 1, OBJECT = 2 }

@export var id: String = ""
@export var nama: String = ""
@export var layer: Layer = Layer.FLOOR
@export var size: Vector2i = Vector2i(1, 1)
@export var rotatable: bool = true
@export var color: Color = Color(0.5, 0.45, 0.4)
@export var cost_item: String = ""  # item id untuk konsumsi (opsional)
@export var cost_amount: int = 0
@export var tags: PackedStringArray = []  # medieval, furniture, etc.
## Piece eksklusif reruntuhan: mulai terkunci sampai blueprint didapat
@export var unlocked: bool = true
@export var blueprint_id: String = ""  # item id bp_* yang membuka piece ini
