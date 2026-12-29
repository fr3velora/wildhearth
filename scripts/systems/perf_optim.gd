# ==========================================
# perf_optim.gd
# Optimasi Android: tick entity, pool hint, quality
# Dibuat: Tahap 11, 2026-12-29
# ==========================================
extends Node
class_name PerfOptim

## Entity AI tick interval (detik) — jauh = jarang update
const TICK_NEAR := 0.05
const TICK_MID := 0.2
const TICK_FAR := 0.5
const DIST_NEAR := 200.0
const DIST_MID := 450.0

static func entity_tick_interval(entity_pos: Vector2, player_pos: Vector2) -> float:
	var d := entity_pos.distance_to(player_pos)
	if d < DIST_NEAR:
		return TICK_NEAR
	if d < DIST_MID:
		return TICK_MID
	return TICK_FAR

static func apply_quality() -> void:
	if not GameSettings:
		return
	match GameSettings.texture_quality:
		"low":
			Engine.max_fps = mini(GameSettings.fps_limit if GameSettings.fps_limit > 0 else 30, 30)
		"medium":
			pass
		"high":
			pass
	# Chunk radius sudah di GameSettings
	if GameSettings.fps_limit > 0:
		Engine.max_fps = GameSettings.fps_limit
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if GameSettings.vsync else DisplayServer.VSYNC_DISABLED
	)

## Hint: nonaktifkan animasi dunia jika low
static func world_anim_enabled() -> bool:
	if not GameSettings:
		return true
	return GameSettings.world_animation != "off"

static func particles_enabled() -> bool:
	if not GameSettings:
		return true
	return GameSettings.particles_enabled
