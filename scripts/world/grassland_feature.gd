# ==========================================
# grassland_feature.gd
# Hamparan ilalang / padang rumput bergoyang
# Dibuat: 2026-12-29
# ==========================================
extends Node2D
class_name GrasslandFeature

const TILE := 16

var grass_nodes: Array = []
var area_w: int = 4
var area_h: int = 3

func setup(w: int = 4, h: int = 3) -> void:
	area_w = clampi(w, 2, 6)
	area_h = clampi(h, 2, 5)
	_build()
	add_to_group("grassland_patch")

func _build() -> void:
	for dy in range(area_h):
		for dx in range(area_w):
			if randf() > 0.75:
				continue
			var g := Sprite2D.new()
			var v := randi() % 4
			g.texture = SpriteAssets.tex("res://assets/sprites/world/grass/ilalang_%d.png" % v)
			g.centered = false
			g.position = Vector2(dx * TILE + randi_range(-2, 2), dy * TILE + randi_range(-2, 2) - 4)
			g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			g.z_index = 2
			g.set_meta("is_grass", true)
			g.set_meta("sway_phase", randf() * TAU)
			g.set_meta("sway_amp", 3.0 + randf() * 4.0)
			add_child(g)
			grass_nodes.append(g)
