# ==========================================
# weather_system.gd
# Cuaca dinamis + efek lighting / farming hint
# Dibuat: Tahap 10, 2026-12-29
# ==========================================
extends Node
class_name WeatherSystem

signal weather_changed(weather: String)

enum Weather { CLEAR, CLOUDY, RAIN, STORM, SNOW, FOG, WINDY }

static var current: int = Weather.CLEAR
static var _timer: float = 0.0
static var _duration: float = 120.0
static var intensity: float = 0.0  # 0-1

static func get_weather_name() -> String:
	match current:
		Weather.CLEAR: return "Cerah"
		Weather.CLOUDY: return "Berawan"
		Weather.RAIN: return "Hujan"
		Weather.STORM: return "Badai"
		Weather.SNOW: return "Salju"
		Weather.FOG: return "Kabut"
		Weather.WINDY: return "Berangin"
		_: return "?"

static func is_raining() -> bool:
	return current == Weather.RAIN or current == Weather.STORM

static func process(delta: float) -> void:
	_timer += delta
	if _timer >= _duration:
		_timer = 0.0
		_roll_new()

static func _roll_new() -> void:
	var season := "Spring"
	if TimeSync:
		season = TimeSync.current_season
	var weights: Dictionary = {
		Weather.CLEAR: 30,
		Weather.CLOUDY: 25,
		Weather.RAIN: 15,
		Weather.STORM: 5,
		Weather.FOG: 8,
		Weather.WINDY: 12,
		Weather.SNOW: 2,
	}
	if season == "Winter":
		weights[Weather.SNOW] = 25
		weights[Weather.RAIN] = 5
	elif season == "Summer":
		weights[Weather.CLEAR] = 40
		weights[Weather.STORM] = 10
	elif season == "Fall":
		weights[Weather.WINDY] = 20
		weights[Weather.FOG] = 15

	var total := 0
	for k in weights:
		total += int(weights[k])
	var r := randi() % total
	var acc := 0
	for k in weights:
		acc += int(weights[k])
		if r < acc:
			current = int(k)
			break
	intensity = randf_range(0.3, 1.0)
	_duration = randf_range(90.0, 240.0)
	print("[Weather] ", get_weather_name(), " intensity=", snappedf(intensity, 0.01))
	if is_raining():
		AudioManager.on_event("rain")
	else:
		AudioManager.on_event("day")

static func get_light_mod() -> Color:
	match current:
		Weather.CLEAR:
			return Color(1, 1, 1)
		Weather.CLOUDY:
			return Color(0.85, 0.85, 0.9)
		Weather.RAIN:
			return Color(0.7, 0.75, 0.8)
		Weather.STORM:
			return Color(0.5, 0.55, 0.65)
		Weather.SNOW:
			return Color(0.9, 0.92, 0.98)
		Weather.FOG:
			return Color(0.75, 0.78, 0.8)
		Weather.WINDY:
			return Color(0.9, 0.9, 0.88)
		_:
			return Color.WHITE

## Auto-siram farming saat hujan (dipanggil world)
static func try_water_crops(tree: SceneTree) -> void:
	if not is_raining():
		return
	for n in tree.get_nodes_in_group("farm_plot"):
		if n.has_method("water"):
			n.water()
		elif n.get("is_watered") != null:
			n.set("is_watered", true)
