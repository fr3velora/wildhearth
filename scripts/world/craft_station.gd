# ==========================================
# craft_station.gd
# Stasiun kerja di dunia (workbench, furnace, dll)
# Dibuat: Tahap 3, 2026-12-29
# ==========================================
extends Area2D
class_name CraftStation

@export var station_type: String = "workbench"

var station_spr: Sprite2D

func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(20, 16)
	shape.shape = rect
	add_child(shape)

	var path := "res://assets/sprites/building/object/obj_workbench.png"
	match station_type:
		"workbench":
			path = "res://assets/sprites/building/object/obj_workbench.png"
		"furnace":
			path = "res://assets/sprites/building/object/obj_furnace.png"
		"anvil":
			path = "res://assets/sprites/building/object/obj_anvil.png"
		"millstone":
			path = "res://assets/sprites/building/object/obj_millstone.png"
		"oven":
			path = "res://assets/sprites/building/object/obj_oven.png"
		"cooking_pot":
			path = "res://assets/sprites/building/object/obj_cooking_pot.png"
		"alchemy":
			path = "res://assets/sprites/building/object/obj_alchemy.png"
		"bonfire":
			path = "res://assets/sprites/building/object/obj_bonfire.png"
		"sawmill":
			path = "res://assets/sprites/building/object/obj_sawmill.png"
		_:
			path = "res://assets/sprites/building/object/obj_table.png"

	var tex := SpriteAssets.tex(path)
	if tex:
		station_spr = Sprite2D.new()
		station_spr.texture = tex
		station_spr.centered = true
		station_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(station_spr)
	add_to_group("craft_station")

func get_station_type() -> String:
	return station_type
