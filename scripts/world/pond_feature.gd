# ==========================================
# pond_feature.gd
# Kolam kecil + rumput tepi bergoyang + lilypad
# Dibuat: 2026-12-29
# ==========================================
extends Node2D
class_name PondFeature

const TILE := 16

var radius: int = 2  # tile radius
var grass_nodes: Array = []
var water_nodes: Array = []
var _phase: float = 0.0

func setup(p_radius: int = 2) -> void:
	radius = clampi(p_radius, 1, 3)
	_phase = randf() * TAU
	_build()
	add_to_group("pond")
	add_to_group("ambient_sway")

func _build() -> void:
	# water circle-ish
	for dy in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			if dx * dx + dy * dy > radius * radius + 0.5:
				continue
			var spr := Sprite2D.new()
			var tex: Texture2D = SpriteAssets.tex("res://assets/sprites/tiles/water/tile_pond.png")
			if tex == null:
				tex = SpriteAssets.tex("res://assets/sprites/tiles/water/tile_water.png")
			spr.texture = tex
			spr.centered = false
			spr.position = Vector2(dx * TILE, dy * TILE)
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr.modulate = Color(0.85, 0.95, 1.0, 0.95)
			spr.set_meta("water", true)
			add_child(spr)
			water_nodes.append(spr)
			# lily chance near center
			if dx * dx + dy * dy <= 1 and randf() < 0.35:
				var lily := Sprite2D.new()
				lily.texture = SpriteAssets.tex("res://assets/sprites/world/water/lily.png")
				lily.centered = true
				lily.position = Vector2(dx * TILE + 8, dy * TILE + 8)
				lily.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				lily.z_index = 1
				add_child(lily)

	# grass / reed ring at edge
	for dy in range(-radius - 1, radius + 2):
		for dx in range(-radius - 1, radius + 2):
			var d2 := dx * dx + dy * dy
			var r2 := radius * radius
			# only edge band
			if d2 < r2 or d2 > (radius + 1.4) * (radius + 1.4):
				continue
			if randf() > 0.72:
				continue
			var g := Sprite2D.new()
			if randf() < 0.25:
				g.texture = SpriteAssets.tex("res://assets/sprites/world/grass/reed.png")
				g.centered = false
				g.position = Vector2(dx * TILE + 2, dy * TILE - 4)
			else:
				var v := randi() % 3
				g.texture = SpriteAssets.tex("res://assets/sprites/world/grass/grass_tuft_%d.png" % v)
				g.centered = false
				g.position = Vector2(dx * TILE, dy * TILE)
			g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			g.z_index = 2
			g.set_meta("sway_phase", randf() * TAU)
			g.set_meta("is_grass", true)
			add_child(g)
			grass_nodes.append(g)

func is_water_local(local_pos: Vector2) -> bool:
	var t := Vector2i(int(floor(local_pos.x / TILE)), int(floor(local_pos.y / TILE)))
	return t.x * t.x + t.y * t.y <= radius * radius + 1
