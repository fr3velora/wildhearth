# ==========================================
# tutorial_system.gd
# Onboarding 8 langkah pertama
# Dibuat: Tahap 10, 2026-12-29
# ==========================================
extends Node
class_name TutorialSystem

signal step_changed(index: int, text: String)
signal tutorial_finished

static var active: bool = true
static var step: int = 0
static var _done: Dictionary = {}

static var STEPS: Array = [
	{"id": "move", "text": "Gerakkan karakter dengan joystick di pojok kiri bawah."},
	{"id": "mine", "text": "Dekati pohon/batu, ketuk tombol Aksi untuk menambang."},
	{"id": "inventory", "text": "Ketuk slot hotbar untuk memilih item. Buka Tas untuk semua item."},
	{"id": "craft", "text": "Dekati workbench di spawn lalu ketuk tombol Craft."},
	{"id": "build", "text": "Ketuk ikon Rumah untuk masuk mode bangun & ketuk tanah untuk pasang."},
	{"id": "farm", "text": "Pakai hoe + bibit + siram untuk bertani. Ketuk tombol Makan."},
	{"id": "map", "text": "Ketuk ikon Peta untuk membuka peta dunia & atur titik rumah."},
	{"id": "combat", "text": "Serang musuh dengan tombol Aksi. Ketuk ikon Ikan di dekat air."},
]

static func is_enabled() -> bool:
	if GameSettings and not GameSettings.tutorial_enabled:
		return false
	return active and step < STEPS.size()

static func current_text() -> String:
	if not is_enabled():
		return ""
	return str(STEPS[step].text)

static func complete(step_id: String) -> void:
	if not is_enabled():
		return
	if step >= STEPS.size():
		return
	if STEPS[step].id != step_id and not _done.has(step_id):
		_done[step_id] = true
		return
	if STEPS[step].id == step_id:
		step += 1
		_done[step_id] = true
		if step >= STEPS.size():
			active = false
			print("[Tutorial] Selesai")
		else:
			print("[Tutorial] ", current_text())

static func skip() -> void:
	active = false
	step = STEPS.size()
	print("[Tutorial] Dilewati")

static func force_step(i: int) -> void:
	step = clampi(i, 0, STEPS.size())
	active = step < STEPS.size()
