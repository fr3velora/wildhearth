# ==========================================
# game_settings.gd
# Autoload: Pengaturan game & flag first launch
# Dibuat: Tahap 1, 2026-12-29
# ==========================================
extends Node

const SETTINGS_PATH := "user://settings.cfg"

## First launch flag
var first_launch_done: bool = false

## Bahasa: "id" | "en"
var language: String = "id"

## Opacity kontrol sentuh di layar (0.35 - 1.0)
var controls_opacity: float = 0.85

## Graphics
var texture_quality: String = "medium"  # low | medium | high
var view_distance: int = 2  # 1-3 layar
var chunk_radius: int = 3  # 2-4
var particles_enabled: bool = true
var world_animation: String = "on"  # on | off | low
var fps_limit: int = 60  # 30 | 60 | 0 (unlimited)
var vsync: bool = true

## Audio (default)
var master_volume: float = 0.8
var music_volume: float = 0.6
var sfx_volume: float = 0.8
var ambient_volume: float = 0.6

## Gameplay
var time_mode: String = "realtime"
var offline_protection: bool = true
var auto_save_interval: int = 10  # menit
var difficulty: String = "normal"
var quest_hud: bool = true
var tutorial_enabled: bool = true

func _ready() -> void:
	load_settings()

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK:
		# Pertama kali, pakai default
		save_settings()
		return

	first_launch_done = cfg.get_value("general", "first_launch_done", false)
	language = cfg.get_value("general", "language", "id")
	controls_opacity = clampf(float(cfg.get_value("controls", "opacity", 0.85)), 0.35, 1.0)

	texture_quality = cfg.get_value("graphics", "texture_quality", "medium")
	view_distance = cfg.get_value("graphics", "view_distance", 2)
	chunk_radius = cfg.get_value("graphics", "chunk_radius", 3)
	particles_enabled = cfg.get_value("graphics", "particles", true)
	world_animation = cfg.get_value("graphics", "world_animation", "on")
	fps_limit = cfg.get_value("graphics", "fps_limit", 60)
	vsync = cfg.get_value("graphics", "vsync", true)

	master_volume = cfg.get_value("audio", "master", 0.8)
	music_volume = cfg.get_value("audio", "music", 0.6)
	sfx_volume = cfg.get_value("audio", "sfx", 0.8)
	ambient_volume = cfg.get_value("audio", "ambient", 0.6)

	time_mode = cfg.get_value("gameplay", "time_mode", "realtime")
	offline_protection = cfg.get_value("gameplay", "offline_protection", true)
	auto_save_interval = cfg.get_value("gameplay", "auto_save_interval", 10)
	difficulty = cfg.get_value("gameplay", "difficulty", "normal")
	quest_hud = cfg.get_value("gameplay", "quest_hud", true)
	tutorial_enabled = cfg.get_value("gameplay", "tutorial", true)

	# Terapkan time mode
	if TimeSync:
		TimeSync.set_time_mode(time_mode)

func save_settings() -> void:
	var cfg := ConfigFile.new()

	cfg.set_value("general", "first_launch_done", first_launch_done)
	cfg.set_value("general", "language", language)
	cfg.set_value("controls", "opacity", controls_opacity)

	cfg.set_value("graphics", "texture_quality", texture_quality)
	cfg.set_value("graphics", "view_distance", view_distance)
	cfg.set_value("graphics", "chunk_radius", chunk_radius)
	cfg.set_value("graphics", "particles", particles_enabled)
	cfg.set_value("graphics", "world_animation", world_animation)
	cfg.set_value("graphics", "fps_limit", fps_limit)
	cfg.set_value("graphics", "vsync", vsync)

	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "ambient", ambient_volume)

	cfg.set_value("gameplay", "time_mode", time_mode)
	cfg.set_value("gameplay", "offline_protection", offline_protection)
	cfg.set_value("gameplay", "auto_save_interval", auto_save_interval)
	cfg.set_value("gameplay", "difficulty", difficulty)
	cfg.set_value("gameplay", "quest_hud", quest_hud)
	cfg.set_value("gameplay", "tutorial", tutorial_enabled)

	cfg.save(SETTINGS_PATH)

func mark_first_launch_done() -> void:
	first_launch_done = true
	save_settings()

func reset_first_launch() -> void:
	first_launch_done = false
	save_settings()
