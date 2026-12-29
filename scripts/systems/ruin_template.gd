# ==========================================
# ruin_template.gd
# Definisi template struktur reruntuhan (grid cell)
# Dibuat: Tahap 6, 2026-12-29
# ==========================================
extends RefCounted
class_name RuinTemplate

## Cell codes:
## 0 = empty / air
## 1 = floor
## 2 = wall
## 3 = object (furniture remnant)
## 4 = chest spawn
## 5 = pillar / column
## 6 = rubble (damaged wall visual)

var id: String = ""
var nama: String = ""
var width: int = 5
var height: int = 5
## rows of PackedInt32Array or Array of rows [y][x]
var cells: Array = []
## Rarity weight for placement (higher = more common among candidates)
var weight: float = 1.0
## Min civilization density (0..1) to appear
var min_density: float = 0.35
## Blueprint item ids that can drop from chests in this ruin
var blueprint_pool: PackedStringArray = []
## Material loot ids
var loot_pool: PackedStringArray = []
## Color tint for walls/floor (medieval palette)
var wall_color: Color = Color(0.38, 0.36, 0.34)
var floor_color: Color = Color(0.42, 0.40, 0.36)

func get_cell(x: int, y: int) -> int:
	if y < 0 or y >= cells.size():
		return 0
	var row = cells[y]
	if x < 0 or x >= row.size():
		return 0
	return int(row[x])
