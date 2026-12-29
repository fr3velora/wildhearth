# ==========================================
# loc.gd
# Localization Indonesia / English
# Dibuat: Tahap 11, 2026-12-29
# ==========================================
extends Node
class_name Loc

static var _lang: String = "id"
static var _t: Dictionary = {}

static func _ensure() -> void:
	if not _t.is_empty():
		return
	_t = {
		"menu_new": {"id": "Mulai Baru", "en": "New Game"},
		"menu_continue": {"id": "Lanjutkan", "en": "Continue"},
		"menu_settings": {"id": "Pengaturan", "en": "Settings"},
		"menu_quit": {"id": "Keluar", "en": "Quit"},
		"pause": {"id": "Pause", "en": "Pause"},
		"resume": {"id": "Lanjut", "en": "Resume"},
		"save": {"id": "Simpan", "en": "Save"},
		"to_menu": {"id": "Ke Main Menu", "en": "Main Menu"},
		"settings_title": {"id": "Pengaturan — Wildhearth", "en": "Settings — Wildhearth"},
		"weather": {"id": "Cuaca", "en": "Weather"},
		"tutorial_skip": {"id": "Skip", "en": "Skip"},
		"map_title": {"id": "Peta Dunia — Wildhearth", "en": "World Map — Wildhearth"},
		"set_home": {"id": "Set Rumah di sini", "en": "Set Home Here"},
		"close": {"id": "Tutup", "en": "Close"},
		"achievement": {"id": "Pencapaian", "en": "Achievement"},
		"unlocked": {"id": "Terbuka", "en": "Unlocked"},
		"hp": {"id": "HP", "en": "HP"},
		"stamina": {"id": "Stamina", "en": "Stamina"},
		"hunger": {"id": "Lapar", "en": "Hunger"},
		"energy": {"id": "Energi", "en": "Energy"},
		"building": {"id": "Bangunan", "en": "Building"},
		"craft": {"id": "Crafting", "en": "Crafting"},
		"inventory": {"id": "Inventori", "en": "Inventory"},
		"no_save": {"id": "Belum ada save", "en": "No save yet"},
		"saved": {"id": "Game disimpan", "en": "Game saved"},
		"loaded": {"id": "Game dimuat", "en": "Game loaded"},
	}
	if GameSettings:
		_lang = GameSettings.language

static func set_lang(lang: String) -> void:
	_lang = lang if lang in ["id", "en"] else "id"
	if GameSettings:
		GameSettings.language = _lang
		GameSettings.save_settings()

static func get_lang() -> String:
	_ensure()
	if GameSettings:
		_lang = GameSettings.language
	return _lang

static func t(key: String) -> String:
	_ensure()
	if GameSettings:
		_lang = GameSettings.language
	if not _t.has(key):
		return key
	var entry: Dictionary = _t[key]
	return str(entry.get(_lang, entry.get("id", key)))
