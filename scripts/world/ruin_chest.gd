# ==========================================
# ruin_chest.gd
# Peti reruntuhan: loot + blueprint eksklusif
# Dibuat: Tahap 6, 2026-12-29
# ==========================================
extends Area2D
class_name RuinChest

signal opened(chest: RuinChest, items: Array)

var loot_items: Array = []  # Array of {id, amount}
var is_opened: bool = false
var ruin_id: String = ""
var chest_spr: Sprite2D

func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	monitoring = true
	monitorable = true

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 12)
	shape.shape = rect
	add_child(shape)

	_build_visual()
	add_to_group("ruin_chest")
	add_to_group("interactable")

func setup(p_loot: Array, p_ruin_id: String = "") -> void:
	loot_items = p_loot.duplicate(true)
	ruin_id = p_ruin_id

func _build_visual() -> void:
	chest_spr = Sprite2D.new()
	var tex := SpriteAssets.tex("res://assets/sprites/building/object/obj_chest.png")
	if tex:
		chest_spr.texture = tex
	chest_spr.centered = true
	chest_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(chest_spr)

## Coba buka. Return Array of {id, amount} yang diberikan, atau [] jika sudah dibuka.
func try_open() -> Array:
	if is_opened:
		return []
	is_opened = true
	AudioManager.on_event("chest")
	if chest_spr:
		var open_tex := SpriteAssets.tex("res://assets/sprites/building/object/obj_chest_open.png")
		if open_tex:
			chest_spr.texture = open_tex
		else:
			chest_spr.modulate = Color(0.65, 0.58, 0.50)
	VFX.sparkle(get_tree(), global_position)
	var given: Array = loot_items.duplicate(true)
	loot_items.clear()
	emit_signal("opened", self, given)
	return given
