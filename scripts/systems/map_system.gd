# ==========================================
# map_system.gd
# Discovery, cache peta per chunk, waypoint
# Dibuat: Tahap 8, 2026-12-29
# ==========================================
extends Node
class_name MapSystem

signal waypoint_added(id: String, pos: Vector2)
signal waypoint_removed(id: String)
signal chunk_discovered(cx: int, cy: int)

const TILE := 16
const CHUNK := 32
const CACHE_PX := 32  # 1 px per tile di cache chunk

## discovered chunk keys "cx,cy"
static var discovered: Dictionary = {}
## chunk cache: key -> Image (bioma color simplified)
static var chunk_images: Dictionary = {}
## waypoints: id -> { name, pos: Vector2, icon: String }
static var waypoints: Dictionary = {}
## discovered ruins/buildings markers: Array of { pos, type, name }
static var markers: Array = []

static var _home_set: bool = false

static func chunk_key(cx: int, cy: int) -> String:
	return "%d,%d" % [cx, cy]

static func discover_chunk(cx: int, cy: int, biomes: Array = []) -> void:
	var key := chunk_key(cx, cy)
	if discovered.has(key):
		# tetap refresh cache jika ada data baru
		if biomes.size() > 0:
			chunk_images[key] = _build_chunk_image(biomes)
		return
	discovered[key] = true
	AchievementSystem.add_progress("explore_5")
	AchievementSystem.add_progress("explore_25")
	if biomes.size() > 0:
		chunk_images[key] = _build_chunk_image(biomes)
	else:
		chunk_images[key] = _blank_image()
	# signal via tree if possible — static can't emit easily; caller handles

static func is_discovered(cx: int, cy: int) -> bool:
	return discovered.has(chunk_key(cx, cy))

static func get_chunk_image(cx: int, cy: int) -> Image:
	return chunk_images.get(chunk_key(cx, cy), null)

static func _blank_image() -> Image:
	var img := Image.create(CACHE_PX, CACHE_PX, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.08, 0.08, 0.1, 1))
	return img

static func _build_chunk_image(biomes: Array) -> Image:
	var img := Image.create(CACHE_PX, CACHE_PX, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.1, 0.12, 0.1, 1))
	var h: int = mini(biomes.size(), CACHE_PX)
	for y in range(h):
		var row = biomes[y]
		var w: int = mini(row.size(), CACHE_PX)
		for x in range(w):
			img.set_pixel(x, y, _biome_color(int(row[x])))
	return img

static func _biome_color(b: int) -> Color:
	match b:
		0: return Color(0.35, 0.55, 0.25)  # grassland
		1: return Color(0.18, 0.40, 0.18)  # forest
		2: return Color(0.75, 0.68, 0.40)  # desert
		3: return Color(0.85, 0.88, 0.92)  # snow
		4: return Color(0.25, 0.38, 0.28)  # swamp
		5: return Color(0.82, 0.75, 0.55)  # beach
		6: return Color(0.25, 0.45, 0.70)  # river
		7: return Color(0.20, 0.40, 0.65)  # lake
		_: return Color(0.3, 0.3, 0.3)

static func add_waypoint(id: String, pos: Vector2, wp_name: String = "", icon: String = "pin") -> void:
	if wp_name == "":
		wp_name = id
	waypoints[id] = {"name": wp_name, "pos": pos, "icon": icon}
	print("[Map] Waypoint: ", wp_name, " @ ", pos)

static func remove_waypoint(id: String) -> void:
	waypoints.erase(id)

static func set_home(pos: Vector2) -> void:
	add_waypoint("home", pos, "Rumah", "home")
	_home_set = true

static func get_home() -> Vector2:
	if waypoints.has("home"):
		return waypoints["home"].pos
	return Vector2.ZERO

static func has_home() -> bool:
	return waypoints.has("home")

static func add_marker(pos: Vector2, mtype: String, mname: String) -> void:
	# Hindari duplikat dekat
	for m in markers:
		if m.pos.distance_to(pos) < 48.0 and m.type == mtype:
			return
	markers.append({"pos": pos, "type": mtype, "name": mname})
	if mtype == "ruin":
		AchievementSystem.add_progress("ruin_find")
		AchievementSystem.add_progress("ruin_5")

static func world_to_chunk(pos: Vector2) -> Vector2i:
	return Vector2i(int(floor(pos.x / (CHUNK * TILE))), int(floor(pos.y / (CHUNK * TILE))))

## Arah ke waypoint dalam derajat (-180..180), 0 = kanan, -90 = atas (Godot y down → atas negatif)
static func bearing_to(from: Vector2, to: Vector2) -> float:
	var d := to - from
	return rad_to_deg(atan2(d.y, d.x))

static func clear_all() -> void:
	discovered.clear()
	chunk_images.clear()
	waypoints.clear()
	markers.clear()
	_home_set = false
