# ==========================================
# audio_manager.gd
# Bus BGM/SFX/Ambient + map hewan/musuh/aksi
# Update: SFX hewan & dunia, 2026-12-29
# ==========================================
extends Node
class_name AudioManager

static var _bgm: AudioStreamPlayer
static var _sfx: AudioStreamPlayer
static var _sfx2: AudioStreamPlayer  # overlap short SFX
static var _ambient: AudioStreamPlayer
static var _ready: bool = false
static var current_bgm: String = ""
static var _foot_cd: float = 0.0

const ENTITY_SFX := {
	"kelinci": "animal_kelinci",
	"rusa": "animal_rusa",
	"babi_hutan": "animal_babi",
	"burung": "animal_burung",
	"burung_pipit": "animal_pipit",
	"burung_merpati": "animal_merpati",
	"burung_gagak": "animal_gagak",
	"burung_nuri": "animal_nuri",
	"burung_elang": "animal_elang",
	"burung_hantu": "animal_hantu",
	"katak_kecil": "animal_kodok",
	"tikus": "animal_kelinci",
	"siput": "animal_kodok",
	"capung": "animal_burung",
	"kupu": "animal_burung",
	"burung_air": "animal_burung",

	"kodok": "animal_kodok",
	"kelelawar": "animal_kelelawar",
	"ayam": "animal_ayam",
	"sapi": "animal_sapi",
	"sapi_coklat": "animal_sapi",
	"babi": "animal_babi",
	"kambing": "animal_domba",
	"alpaka": "animal_domba",
	"kucing": "animal_kelinci",
	"anjing": "enemy_serigala",
	"keledai": "animal_rusa",
	"kuda": "animal_rusa",
	"rubah": "enemy_serigala",
	"hamster": "animal_kelinci",
	"landak": "animal_kelinci",
	"tupai": "animal_kelinci",
	"monyet": "animal_burung",
	"panda": "animal_babi",
	"kapibara": "animal_kodok",
	"penguin": "animal_bebek",
	"anjing_laut": "animal_kodok",
	"kanguru": "animal_rusa",
	"badak": "animal_sapi",
	"buaya": "animal_kodok",
	"beruang": "boss_roar",
	"beruang_kutub": "boss_roar",
	"singa": "boss_roar",
	"harimau": "boss_roar",
	"banteng": "animal_sapi",
	"kerbau": "animal_sapi",
	"jerapah": "animal_rusa",
	"gajah": "animal_sapi",
	"zebra": "animal_rusa",
	"antelop": "animal_rusa",
	"hyena": "enemy_serigala",
	"domba": "animal_domba",
	"bebek": "animal_bebek",
	"serigala": "enemy_serigala",
	"babi_besar": "animal_babi",
	"slime": "enemy_slime",
	"golem": "enemy_golem",
	"mayat_hidup": "enemy_mayat",
	"skeleton_mage": "enemy_mayat",
	"skeleton_rogue": "enemy_mayat",
	"skeleton_warrior": "enemy_mayat",
	"orc": "enemy_penjaga",
	"orc_rogue": "enemy_penjaga",
	"orc_shaman": "enemy_penjaga",
	"orc_warrior": "boss_hit",
	"penjaga": "enemy_penjaga",
	"pedagang": "npc",
	"npc_desa": "npc",
	"npc_reruntuhan": "npc",
	"npc_kedai": "npc",
	"npc_pelayan": "npc",
	"golem_kuno": "boss_roar",
	"raja_mayat": "boss_roar",
}

static func ensure(tree: SceneTree) -> void:
	if _ready:
		return
	var root := tree.get_root()
	_bgm = AudioStreamPlayer.new()
	_bgm.name = "BGMPlayer"
	root.add_child(_bgm)
	_sfx = AudioStreamPlayer.new()
	_sfx.name = "SFXPlayer"
	root.add_child(_sfx)
	_sfx2 = AudioStreamPlayer.new()
	_sfx2.name = "SFXPlayer2"
	root.add_child(_sfx2)
	_ambient = AudioStreamPlayer.new()
	_ambient.name = "AmbientPlayer"
	root.add_child(_ambient)
	_ready = true
	_apply_volumes()

static func _apply_volumes() -> void:
	if not GameSettings:
		return
	AudioServer.set_bus_volume_db(0, linear_to_db(maxi(0.001, GameSettings.master_volume)))

static func _load_stream(prefix: String, id: String) -> AudioStream:
	for ext in [".wav", ".ogg", ".mp3"]:
		var path := "res://assets/audio/%s_%s%s" % [prefix, id, ext]
		if ResourceLoader.exists(path):
			return load(path)
	return null

static func play_sfx(id: String, layer: int = 0) -> void:
	var player := _sfx if layer == 0 else _sfx2
	if not player:
		return
	var stream := _load_stream("sfx", id)
	if stream:
		player.stream = stream
		player.volume_db = linear_to_db(GameSettings.sfx_volume if GameSettings else 0.8)
		player.play()

static func play_bgm(id: String) -> void:
	if current_bgm == id:
		return
	current_bgm = id
	if not _bgm:
		return
	var stream := _load_stream("bgm", id)
	if stream:
		_bgm.stream = stream
		_bgm.volume_db = linear_to_db(GameSettings.music_volume if GameSettings else 0.6)
		_bgm.play()

static func play_ambient(id: String) -> void:
	if not _ambient:
		return
	var stream := _load_stream("amb", id)
	if stream:
		_ambient.stream = stream
		_ambient.volume_db = linear_to_db(GameSettings.ambient_volume if GameSettings else 0.6)
		_ambient.play()

static func play_entity(entity_id: String) -> void:
	var sfx_id: String = ENTITY_SFX.get(entity_id, "")
	if sfx_id.is_empty():
		return
	play_sfx(sfx_id, 1)

static func on_event(event: String) -> void:
	match event:
		"mine":
			play_sfx("mine")
		"chop":
			play_sfx("chop")
		"combat", "hit":
			play_sfx("hit")
		"hurt":
			play_sfx("hurt")
		"die":
			play_sfx("die")
		"craft":
			play_sfx("craft")
		"ui":
			play_sfx("ui")
		"fish":
			play_sfx("fish")
		"build":
			play_sfx("build")
		"harvest":
			play_sfx("harvest")
		"till":
			play_sfx("till")
		"water_can":
			play_sfx("water")
		"chest":
			play_sfx("chest")
		"eat":
			play_sfx("eat")
		"npc":
			play_sfx("npc")
		"boss_roar":
			play_sfx("boss_roar")
		"boss_hit":
			play_sfx("boss_hit")
		"footstep":
			play_sfx("footstep_grass", 1)
		"footstep_water":
			play_sfx("footstep_water", 1)
		"day":
			play_bgm("day")
		"night":
			play_bgm("night")
		"menu":
			play_bgm("menu")
		"boss":
			play_bgm("boss")
		"rain":
			play_ambient("rain")
		_:
			play_sfx(event)
