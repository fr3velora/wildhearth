# ==========================================
# time_sync.gd
# Autoload: Sistem waktu real-time mengikuti zona waktu perangkat
# Dibuat: Tahap 1, 2026-12-29
# ==========================================
extends Node

signal time_updated(hour: int, minute: int, second: int)
signal day_changed(day: int, month: int, year: int)
signal season_changed(season: String)

## Mode waktu: "realtime" | "scaled" | "manual"
var time_mode: String = "realtime"
var time_scale: float = 1.0  # Hanya dipakai jika scaled

## Data waktu saat ini
var current_hour: int = 0
var current_minute: int = 0
var current_second: int = 0
var current_day: int = 1
var current_month: int = 1
var current_year: int = 2026
var current_weekday: int = 0  # 0 = Minggu ... 6 = Sabtu
var current_season: String = "Winter"

## Manual override (jika mode manual)
var manual_hour: int = 12
var manual_minute: int = 0

## Timestamp Unix terakhir (untuk offline progression)
var last_unix_timestamp: float = 0.0

## Nama hari & musim (Indonesia)
const WEEKDAY_NAMES_ID := ["Minggu", "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"]
const WEEKDAY_NAMES_EN := ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
const SEASON_NAMES_ID := {"Spring": "Musim Semi", "Summer": "Musim Panas", "Fall": "Musim Gugur", "Winter": "Musim Dingin"}

var _update_timer: float = 0.0
const UPDATE_INTERVAL := 1.0  # Update setiap 1 detik real

func _ready() -> void:
	last_unix_timestamp = Time.get_unix_time_from_system()
	_sync_from_system()

func _process(delta: float) -> void:
	_update_timer += delta
	if _update_timer >= UPDATE_INTERVAL:
		_update_timer = 0.0
		_update_time()

func _update_time() -> void:
	match time_mode:
		"realtime":
			_sync_from_system()
		"scaled":
			# TODO: implementasi scaled di tahap selanjutnya
			_sync_from_system()
		"manual":
			current_hour = manual_hour
			current_minute = manual_minute
			current_second = 0
			emit_signal("time_updated", current_hour, current_minute, current_second)

func _sync_from_system() -> void:
	var time_dict := Time.get_time_dict_from_system()
	var date_dict := Time.get_date_dict_from_system()

	var prev_day := current_day
	var prev_season := current_season

	current_hour = time_dict.hour
	current_minute = time_dict.minute
	current_second = time_dict.second
	current_day = date_dict.day
	current_month = date_dict.month
	current_year = date_dict.year
	current_weekday = date_dict.weekday

	current_season = _get_season_from_month(current_month)

	emit_signal("time_updated", current_hour, current_minute, current_second)

	if current_day != prev_day:
		emit_signal("day_changed", current_day, current_month, current_year)

	if current_season != prev_season:
		emit_signal("season_changed", current_season)

	last_unix_timestamp = Time.get_unix_time_from_system()

func _get_season_from_month(month: int) -> String:
	# Maret-Mei = Spring, Juni-Agustus = Summer, Sept-Nov = Fall, Des-Feb = Winter
	match month:
		3, 4, 5:
			return "Spring"
		6, 7, 8:
			return "Summer"
		9, 10, 11:
			return "Fall"
		_:
			return "Winter"

## Apakah siang (06:00 - 18:00)
func is_daytime() -> bool:
	return current_hour >= 6 and current_hour < 18

## Apakah malam
func is_nighttime() -> bool:
	return not is_daytime()

## Apakah fajar (05:00 - 07:00)
func is_dawn() -> bool:
	return current_hour >= 5 and current_hour < 7

## Apakah senja (17:00 - 19:00)
func is_dusk() -> bool:
	return current_hour >= 17 and current_hour < 19

## Format jam untuk HUD: "20:30"
func get_time_string() -> String:
	return "%02d:%02d" % [current_hour, current_minute]

## Format tanggal: "Senin, 29 Des 2026"
func get_date_string(lang: String = "id") -> String:
	var weekday_name: String
	if lang == "id":
		weekday_name = WEEKDAY_NAMES_ID[current_weekday]
	else:
		weekday_name = WEEKDAY_NAMES_EN[current_weekday]

	var month_names_id := ["", "Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]
	var month_names_en := ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

	var month_name: String
	if lang == "id":
		month_name = month_names_id[current_month]
	else:
		month_name = month_names_en[current_month]

	return "%s, %d %s %d" % [weekday_name, current_day, month_name, current_year]

## Nama musim terlokalisasi
func get_season_name(lang: String = "id") -> String:
	if lang == "id":
		return SEASON_NAMES_ID.get(current_season, current_season)
	return current_season

## Faktor lighting (0.0 malam gelap - 1.0 siang terang)
func get_light_factor() -> float:
	# Transisi fajar 5-7, senja 17-19
	if current_hour >= 7 and current_hour < 17:
		return 1.0
	elif current_hour >= 5 and current_hour < 7:
		# Fajar: 5:00 = 0.3, 7:00 = 1.0
		var t := (current_hour - 5) + (current_minute / 60.0)
		return lerpf(0.3, 1.0, t / 2.0)
	elif current_hour >= 17 and current_hour < 19:
		# Senja: 17:00 = 1.0, 19:00 = 0.3
		var t := (current_hour - 17) + (current_minute / 60.0)
		return lerpf(1.0, 0.3, t / 2.0)
	else:
		return 0.25  # Malam

## Set mode waktu (dari Settings)
func set_time_mode(mode: String) -> void:
	time_mode = mode

func set_manual_time(hour: int, minute: int) -> void:
	manual_hour = clampi(hour, 0, 23)
	manual_minute = clampi(minute, 0, 59)
