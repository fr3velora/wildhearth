# ==========================================
# vfx.gd
# One-shot efek visual: slash, dust, splash, sparkle
# Dibuat: polish farm+fx, 2026-12-29
# ==========================================
extends Node
class_name VFX

const PATHS := {
	"slash": "res://assets/sprites/effects/slash.png",
	"dust": "res://assets/sprites/effects/dust.png",
	"splash": "res://assets/sprites/effects/splash.png",
	"sparkle": "res://assets/sprites/effects/sparkle.png",
}

static func spawn(tree: SceneTree, kind: String, pos: Vector2, lifetime: float = 0.25, scale: float = 1.0) -> void:
	if not tree or not PerfOptim.particles_enabled():
		return
	var path: String = PATHS.get(kind, "")
	if path.is_empty():
		return
	var tex: Texture2D = SpriteAssets.tex(path)
	if not tex:
		return
	var parent := tree.current_scene
	if parent == null:
		parent = tree.get_root()
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = true
	spr.global_position = pos
	spr.scale = Vector2(scale, scale)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.z_index = 50
	parent.add_child(spr)
	var tw := tree.create_tween()
	tw.set_parallel(true)
	tw.tween_property(spr, "modulate:a", 0.0, lifetime)
	tw.tween_property(spr, "position", pos + Vector2(0, -6), lifetime)
	tw.chain().tween_callback(spr.queue_free)

static func slash(tree: SceneTree, pos: Vector2) -> void:
	spawn(tree, "slash", pos, 0.2, 1.0)

static func dust(tree: SceneTree, pos: Vector2) -> void:
	spawn(tree, "dust", pos, 0.3, 1.2)

static func splash(tree: SceneTree, pos: Vector2) -> void:
	spawn(tree, "splash", pos, 0.28, 1.0)

static func sparkle(tree: SceneTree, pos: Vector2) -> void:
	spawn(tree, "sparkle", pos, 0.35, 1.0)
