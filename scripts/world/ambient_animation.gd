# ==========================================
# ambient_animation.gd
# Pohon, rumput tepi kolam, air bergoyang
# Update: grass + pond, 2026-12-29
# ==========================================
extends Node
class_name AmbientAnimation

var chunk_manager: ChunkManager
var _anim_timer: float = 0.0
const ANIM_INTERVAL := 0.12

func set_chunk_manager(cm: ChunkManager) -> void:
	chunk_manager = cm

func _process(delta: float) -> void:
	if GameSettings and GameSettings.world_animation == "off":
		return
	if not PerfOptim.world_anim_enabled():
		return
	_anim_timer += delta
	if _anim_timer < ANIM_INTERVAL:
		return
	_anim_timer = 0.0
	_animate_world()

func _animate_world() -> void:
	if not chunk_manager:
		return
	var time := Time.get_ticks_msec() / 1000.0
	for key in chunk_manager.active_chunks.keys():
		var chunk: Node2D = chunk_manager.active_chunks[key]
		_anim_node_tree(chunk, time)

func _anim_node_tree(node: Node, time: float) -> void:
	for child in node.get_children():
		if child.has_meta("is_tree") and child.get_meta("is_tree"):
			var phase: float = child.get_meta("sway_phase", 0.0)
			child.rotation_degrees = sin(time * 1.2 + phase) * 1.5
		elif child.has_meta("is_grass") and child.get_meta("is_grass"):
			var phase2: float = child.get_meta("sway_phase", 0.0)
			child.rotation_degrees = sin(time * 2.4 + phase2) * 4.0
			child.position.x = child.position.x  # keep
			# slight scale pulse
			var s := 1.0 + sin(time * 3.0 + phase2) * 0.04
			child.scale = Vector2(s, 1.0)
		elif child is GrasslandFeature:
			for g in child.grass_nodes:
				if is_instance_valid(g) and g.has_meta("sway_phase"):
					var phase_g: float = g.get_meta("sway_phase")
					var amp: float = g.get_meta("sway_amp") if g.has_meta("sway_amp") else 4.0
					g.rotation_degrees = sin(time * 2.2 + phase_g) * amp
					var sg := 1.0 + sin(time * 2.8 + phase_g) * 0.05
					g.scale = Vector2(sg, 1.0)
		elif child is PondFeature:
			# water shimmer
			for w in child.water_nodes:
				if is_instance_valid(w):
					var ph: float = child._phase
					w.modulate = Color(0.85, 0.95, 1.0, 0.9 + sin(time * 2.0 + ph) * 0.08)
			for g in child.grass_nodes:
				if is_instance_valid(g) and g.has_meta("sway_phase"):
					var phase3: float = g.get_meta("sway_phase")
					g.rotation_degrees = sin(time * 2.6 + phase3) * 5.0
		# recurse one level for pond children already handled
		if child.get_child_count() > 0 and not (child is PondFeature):
			if child.has_meta("is_tree") or child is MiningNode:
				continue
