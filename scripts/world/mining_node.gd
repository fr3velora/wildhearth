# ==========================================
# mining_node.gd
# Node yang bisa ditambang: pohon, batu, bijih
# Dibuat: Tahap 2, 2026-12-29
# ==========================================
extends Area2D
class_name MiningNode

enum NodeType {
	TREE,
	ROCK,
	ORE_COPPER,
	ORE_IRON,
	ORE_GOLD,
	CRYSTAL,
	OBSIDIAN
}

signal mined(node: MiningNode, drops: Array)
signal depleted(node: MiningNode)

@export var node_type: NodeType = NodeType.TREE
@export var max_hp: float = 10.0
@export var required_tool: String = "axe"  # "axe" | "pickaxe"
@export var required_tier: int = 0
@export var respawn_seconds: float = 300.0  # 5 menit real-time default
## Varian pohon: oak, pine, birch, palm, willow, jungle, dead, snow, acacia, maple, spruce, mangrove
var tree_variant: String = "oak"

var current_hp: float = 10.0
var is_depleted: bool = false
var respawn_timer: float = 0.0

## Visual placeholder
var visual: Node2D
var label: Label

func _ready() -> void:
	current_hp = max_hp
	collision_layer = 8  # interactable
	collision_mask = 0
	monitoring = true
	monitorable = true

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 14)
	shape.shape = rect
	add_child(shape)

	_build_visual()
	_apply_type_defaults()

func _apply_type_defaults() -> void:
	match node_type:
		NodeType.TREE:
			required_tool = "axe"
			required_tier = 0
			max_hp = 8.0
			respawn_seconds = 180.0
		NodeType.ROCK:
			required_tool = "pickaxe"
			required_tier = 0
			max_hp = 12.0
			respawn_seconds = 240.0
		NodeType.ORE_COPPER:
			required_tool = "pickaxe"
			required_tier = 0
			max_hp = 15.0
			respawn_seconds = 360.0
		NodeType.ORE_IRON:
			required_tool = "pickaxe"
			required_tier = 1
			max_hp = 20.0
			respawn_seconds = 480.0
		NodeType.ORE_GOLD:
			required_tool = "pickaxe"
			required_tier = 2
			max_hp = 25.0
			respawn_seconds = 600.0
		NodeType.CRYSTAL:
			required_tool = "pickaxe"
			required_tier = 2
			max_hp = 30.0
			respawn_seconds = 900.0
		NodeType.OBSIDIAN:
			required_tool = "pickaxe"
			required_tier = 3
			max_hp = 40.0
			respawn_seconds = 1200.0
	current_hp = max_hp

func _build_visual() -> void:
	if visual and is_instance_valid(visual):
		visual.queue_free()
	visual = Node2D.new()
	add_child(visual)

	var key := ""
	match node_type:
		NodeType.TREE:
			key = "tree"
		NodeType.ROCK:
			key = "rock"
		NodeType.ORE_COPPER:
			key = "ore_copper"
		NodeType.ORE_IRON:
			key = "ore_iron"
		NodeType.ORE_GOLD:
			key = "ore_gold"
		NodeType.CRYSTAL:
			key = "crystal"
		NodeType.OBSIDIAN:
			key = "obsidian"
		_:
			key = "rock"

	var tex: Texture2D = null
	if node_type == NodeType.TREE:
		var v := tree_variant if tree_variant != "" else "oak"
		tex = SpriteAssets.tex("res://assets/sprites/world/trees/tree_%s.png" % v)
		if tex == null:
			tex = SpriteAssets.tex("res://assets/sprites/world/trees/tree_oak.png")
	else:
		tex = SpriteAssets.mining_tex(key)
	if tex:
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = true
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if node_type == NodeType.TREE:
			spr.offset = Vector2(0, -tex.get_height() * 0.38)
		visual.add_child(spr)
	else:
		var body := ColorRect.new()
		body.size = Vector2(12, 12)
		body.position = Vector2(-6, -6)
		body.color = Color(0.4, 0.35, 0.3)
		body.mouse_filter = Control.MOUSE_FILTER_IGNORE
		visual.add_child(body)


func _process(delta: float) -> void:
	if is_depleted:
		respawn_timer -= delta
		if respawn_timer <= 0:
			_respawn()

## Dipanggil player saat interact/attack dengan tool
func try_mine(tool: ItemData) -> Dictionary:
	if is_depleted:
		return {"ok": false, "reason": "depleted"}
	var damage: float = 0.0
	if not tool:
		if (node_type == NodeType.TREE or node_type == NodeType.ROCK) and required_tier == 0:
			damage = 2.0  # Tangan kosong untuk kayu/batu awal agar tidak softlock
		else:
			return {"ok": false, "reason": "no_tool"}
	else:
		if tool.tool_type != required_tool:
			return {"ok": false, "reason": "wrong_tool"}
		if tool.tool_tier < required_tier:
			return {"ok": false, "reason": "tier_low"}
		damage = tool.tool_power

	current_hp -= damage

	# Visual feedback
	if visual:
		var tw := create_tween()
		if node_type == NodeType.TREE:
			AudioManager.on_event("chop")
		else:
			AudioManager.on_event("mine")
		VFX.dust(get_tree(), global_position)
		tw.tween_property(visual, "modulate", Color(1.5, 1.5, 1.5), 0.05)
		tw.tween_property(visual, "modulate", Color.WHITE, 0.1)

	if current_hp <= 0:
		var drops := _get_drops()
		_deplete()
		emit_signal("mined", self, drops)
		return {"ok": true, "depleted": true, "drops": drops}

	emit_signal("mined", self, [])
	return {"ok": true, "depleted": false, "drops": []}

func _get_drops() -> Array:
	var drops: Array = []
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	match node_type:
		NodeType.TREE:
			drops.append({"id": "kayu", "amount": rng.randi_range(2, 4)})
			if rng.randf() < 0.4:
				drops.append({"id": "stik", "amount": rng.randi_range(1, 2)})
		NodeType.ROCK:
			drops.append({"id": "batu", "amount": rng.randi_range(2, 4)})
			if rng.randf() < 0.25:
				drops.append({"id": "batu_bara", "amount": 1})
		NodeType.ORE_COPPER:
			drops.append({"id": "bijih_tembaga", "amount": rng.randi_range(1, 3)})
			drops.append({"id": "batu", "amount": 1})
		NodeType.ORE_IRON:
			drops.append({"id": "bijih_besi", "amount": rng.randi_range(1, 2)})
			drops.append({"id": "batu", "amount": 1})
		NodeType.ORE_GOLD:
			drops.append({"id": "bijih_emas", "amount": rng.randi_range(1, 2)})
		NodeType.CRYSTAL:
			drops.append({"id": "kristal", "amount": 1})
		NodeType.OBSIDIAN:
			drops.append({"id": "obsidian", "amount": 1})

	return drops

func _deplete() -> void:
	is_depleted = true
	respawn_timer = respawn_seconds
	visible = false
	# Disable collision
	for c in get_children():
		if c is CollisionShape2D:
			c.set_deferred("disabled", true)
	emit_signal("depleted", self)

func _respawn() -> void:
	is_depleted = false
	current_hp = max_hp
	visible = true
	for c in get_children():
		if c is CollisionShape2D:
			c.set_deferred("disabled", false)
