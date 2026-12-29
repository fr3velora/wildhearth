# ==========================================
# farm_plot.gd
# Petak lahan + sprite soil/crop
# Update: sprite wire, 2026-12-29
# ==========================================
extends Node2D
class_name FarmPlot

enum State { EMPTY, TILLED, PLANTED, GROWN }

var state: State = State.EMPTY
var seed_id: String = ""
var watered: bool = false
var grow_progress: float = 0.0
var planted_unix: float = 0.0
var soil_spr: Sprite2D
var crop_spr: Sprite2D

const TILE := 16

func _ready() -> void:
	soil_spr = Sprite2D.new()
	soil_spr.centered = false
	soil_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	soil_spr.visible = false
	add_child(soil_spr)

	crop_spr = Sprite2D.new()
	crop_spr.centered = false
	crop_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crop_spr.visible = false
	crop_spr.z_index = 1
	add_child(crop_spr)

	_update_visual()
	add_to_group("farm_plot")

func till() -> bool:
	if state != State.EMPTY:
		return false
	state = State.TILLED
	watered = false
	_update_visual()
	return true

func plant(sid: String) -> bool:
	if state != State.TILLED:
		return false
	var sd: SeedData = SeedRegistry.get_seed(sid)
	if not sd:
		return false
	if TimeSync and sd.seasons.size() > 0:
		var season: String = TimeSync.current_season
		if not sd.seasons.has(season):
			print("[Farm] Musim salah untuk ", sd.nama)
			return false
	seed_id = sid
	state = State.PLANTED
	grow_progress = 0.0
	planted_unix = Time.get_unix_time_from_system()
	watered = false
	_update_visual()
	return true

func water() -> bool:
	if state != State.PLANTED and state != State.TILLED:
		return false
	watered = true
	_update_visual()
	return true

func _process(delta: float) -> void:
	if state != State.PLANTED:
		return
	var sd: SeedData = SeedRegistry.get_seed(seed_id)
	if not sd:
		return
	var rate: float = 1.0 / maxf(sd.grow_days * 60.0, 1.0)
	if watered:
		rate *= 1.5
	else:
		rate *= 0.35
	var prev := grow_progress
	grow_progress = minf(1.0, grow_progress + rate * delta)
	if grow_progress >= 1.0:
		state = State.GROWN
		_update_visual()
	elif int(grow_progress * 4.0) != int(prev * 4.0):
		_update_visual()

func harvest() -> Array:
	var drops: Array = []
	if state != State.GROWN:
		return drops
	var sd: SeedData = SeedRegistry.get_seed(seed_id)
	if not sd:
		_reset()
		return drops
	var amount := randi_range(sd.hasil_min, sd.hasil_max)
	drops.append({"id": sd.hasil_id, "amount": amount})
	if sd.give_seed_back and randf() < 0.3:
		drops.append({"id": seed_id, "amount": 1})
	_reset()
	return drops

func _reset() -> void:
	state = State.EMPTY
	seed_id = ""
	watered = false
	grow_progress = 0.0
	_update_visual()

func _crop_tex_for() -> Texture2D:
	# map seed → grown sprite
	var grown_map := {
		"bibit_gandum": "crop_wheat",
		"bibit_kentang": "crop_potato",
		"bibit_wortel": "crop_carrot",
		"bibit_jagung": "crop_corn",
		"bibit_labu": "crop_pumpkin",
	}
	if state == State.GROWN:
		var key: String = grown_map.get(seed_id, "crop_grown")
		return SpriteAssets.tex("res://assets/sprites/world/farm/%s.png" % key)
	if grow_progress < 0.35:
		return SpriteAssets.tex("res://assets/sprites/world/farm/crop_sprout.png")
	return SpriteAssets.tex("res://assets/sprites/world/farm/crop_growing.png")

func _update_visual() -> void:
	if not soil_spr or not crop_spr:
		return
	match state:
		State.EMPTY:
			soil_spr.visible = false
			crop_spr.visible = false
		State.TILLED:
			soil_spr.visible = true
			crop_spr.visible = false
			var p := "soil_watered" if watered else "soil_tilled"
			soil_spr.texture = SpriteAssets.tex("res://assets/sprites/world/farm/%s.png" % p)
		State.PLANTED:
			soil_spr.visible = true
			crop_spr.visible = true
			var p2 := "soil_watered" if watered else "soil_tilled"
			soil_spr.texture = SpriteAssets.tex("res://assets/sprites/world/farm/%s.png" % p2)
			crop_spr.texture = _crop_tex_for()
		State.GROWN:
			soil_spr.visible = true
			crop_spr.visible = true
			soil_spr.texture = SpriteAssets.tex("res://assets/sprites/world/farm/soil_tilled.png")
			crop_spr.texture = _crop_tex_for()
