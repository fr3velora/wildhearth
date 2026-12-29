# ==========================================
# ruin_structure.gd
# Node visual satu struktur reruntuhan di dunia
# Dibuat: Tahap 6, 2026-12-29
# ==========================================
extends Node2D
class_name RuinStructure

const TILE := 16

var template_id: String = ""
var template: RuinTemplate
var damage_seed: int = 0

func setup(t: RuinTemplate, p_damage_seed: int) -> void:
	template = t
	template_id = t.id if t else ""
	damage_seed = p_damage_seed
	name = "Ruin_%s" % template_id
	add_to_group("ruin_structure")
	_build_from_template()

func _build_from_template() -> void:
	if not template:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = damage_seed

	# Layer damage: erosion noise — skip some wall/object cells
	for y in range(template.height):
		for x in range(template.width):
			var cell := template.get_cell(x, y)
			if cell == 0:
				continue
			# Kerusakan: ~25-40% chance hilang tergantung density noise lokal
			var erode := rng.randf()
			if cell == 2 and erode < 0.28:
				# wall hilang → rubble kadang
				if rng.randf() < 0.4:
					_add_cell_visual(x, y, 6, template.wall_color.darkened(0.25))
				continue
			if cell == 3 and erode < 0.35:
				continue
			if cell == 5 and erode < 0.20:
				continue

			match cell:
				1: # floor
					_add_cell_visual(x, y, 1, template.floor_color)
				2: # wall
					_add_cell_visual(x, y, 2, template.wall_color)
				3: # object remnant
					_add_cell_visual(x, y, 3, Color(0.40, 0.28, 0.16))
				4: # chest
					_add_cell_visual(x, y, 1, template.floor_color)
					_spawn_chest(x, y, rng)
				5: # pillar
					_add_cell_visual(x, y, 5, template.wall_color.lightened(0.1))
				6: # rubble
					_add_cell_visual(x, y, 6, template.wall_color.darkened(0.2))

func _add_cell_visual(cx: int, cy: int, kind: int, color: Color) -> void:
	var path_tex := ""
	match kind:
		1: # floor
			path_tex = "res://assets/sprites/building/floor/floor_stone.png"
		2: # wall
			path_tex = "res://assets/sprites/building/wall/wall_stone.png"
		3: # door
			path_tex = "res://assets/sprites/building/object/obj_door.png"
		5: # pillar / light wall
			path_tex = "res://assets/sprites/building/wall/wall_carved.png"
		6: # debris
			path_tex = "res://assets/sprites/world/ruins/rubble.png"
		_:
			path_tex = "res://assets/sprites/building/wall/wall_stone.png"
	var tex: Texture2D = SpriteAssets.tex(path_tex)
	if tex:
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = false
		spr.position = Vector2(cx * TILE, cy * TILE)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 1 if kind in [2, 5, 6] else 0
		add_child(spr)
	else:
		var rect := ColorRect.new()
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.size = Vector2(TILE, TILE)
		rect.position = Vector2(cx * TILE, cy * TILE)
		rect.color = color
		rect.z_index = 1 if kind in [2, 5, 6] else 0
		add_child(rect)


func _spawn_chest(cx: int, cy: int, rng: RandomNumberGenerator) -> void:
	var chest := RuinChest.new()
	chest.position = Vector2(cx * TILE + TILE * 0.5, cy * TILE + TILE * 0.5)
	var loot: Array = _roll_loot(rng)
	chest.setup(loot, template_id)
	add_child(chest)

func _roll_loot(rng: RandomNumberGenerator) -> Array:
	var result: Array = []
	if not template:
		return result

	# 1 blueprint eksklusif (jika pool ada)
	if template.blueprint_pool.size() > 0 and rng.randf() < 0.85:
		var bp: String = template.blueprint_pool[rng.randi() % template.blueprint_pool.size()]
		result.append({"id": bp, "amount": 1})

	# 1-3 material loot
	var n := rng.randi_range(1, 3)
	for i in range(n):
		if template.loot_pool.is_empty():
			break
		var mid: String = template.loot_pool[rng.randi() % template.loot_pool.size()]
		var amt := rng.randi_range(1, 4)
		result.append({"id": mid, "amount": amt})

	return result
