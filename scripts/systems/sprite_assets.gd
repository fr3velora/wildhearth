# ==========================================
# sprite_assets.gd
# Path + helper load sprite pixel art
# Dibuat: wire sprites, 2026-12-29
# ==========================================
extends Node
class_name SpriteAssets

const TILE := {
	0: "res://assets/sprites/tiles/biomes/tile_grass.png",   # GRASSLAND
	1: "res://assets/sprites/tiles/biomes/tile_forest.png",  # FOREST
	2: "res://assets/sprites/tiles/biomes/tile_desert.png",  # DESERT
	3: "res://assets/sprites/tiles/biomes/tile_snow.png",    # SNOW
	4: "res://assets/sprites/tiles/biomes/tile_swamp.png",   # SWAMP
	5: "res://assets/sprites/tiles/biomes/tile_beach.png",   # BEACH
	6: "res://assets/sprites/tiles/water/tile_water.png",    # RIVER
	7: "res://assets/sprites/tiles/water/tile_water_deep.png", # LAKE
	8: "res://assets/sprites/tiles/biomes/tile_desert.png",  # CAVE_SHALLOW fallback
	9: "res://assets/sprites/tiles/biomes/tile_swamp.png",   # CAVE_DEEP fallback
}

const ENTITY := {
	"kelinci": "res://assets/sprites/entities/animals/kelinci.png",
	"rusa": "res://assets/sprites/entities/animals/rusa.png",
	"babi_hutan": "res://assets/sprites/entities/animals/babi_hutan.png",
	"burung": "res://assets/sprites/entities/animals/burung.png",
	"burung_hantu": "res://assets/sprites/entities/animals/burung_hantu.png",
	"burung_elang": "res://assets/sprites/entities/animals/burung_elang.png",
	"burung_nuri": "res://assets/sprites/entities/animals/burung_nuri.png",
	"burung_gagak": "res://assets/sprites/entities/animals/burung_gagak.png",
	"burung_merpati": "res://assets/sprites/entities/animals/burung_merpati.png",
	"burung_pipit": "res://assets/sprites/entities/animals/burung_pipit.png",
	"hyena": "res://assets/sprites/entities/animals/hyena.png",
	"antelop": "res://assets/sprites/entities/animals/antelop.png",
	"zebra": "res://assets/sprites/entities/animals/zebra.png",
	"gajah": "res://assets/sprites/entities/animals/gajah.png",
	"jerapah": "res://assets/sprites/entities/animals/jerapah.png",
	"kerbau": "res://assets/sprites/entities/animals/kerbau.png",
	"banteng": "res://assets/sprites/entities/animals/banteng.png",
	"burung_air": "res://assets/sprites/entities/animals/burung_air.png",
	"katak_kecil": "res://assets/sprites/entities/animals/katak_kecil.png",
	"kupu": "res://assets/sprites/entities/animals/kupu.png",
	"capung": "res://assets/sprites/entities/animals/capung.png",
	"siput": "res://assets/sprites/entities/animals/siput.png",
	"tikus": "res://assets/sprites/entities/animals/tikus.png",
	"kodok": "res://assets/sprites/entities/animals/kodok.png",
	"kelelawar": "res://assets/sprites/entities/animals/kelelawar.png",
	"ayam": "res://assets/sprites/entities/animals/ayam.png",
	"sapi": "res://assets/sprites/entities/animals/sapi.png",
	"sapi_coklat": "res://assets/sprites/entities/animals/sapi_coklat.png",
	"domba": "res://assets/sprites/entities/animals/domba.png",
	"bebek": "res://assets/sprites/entities/animals/bebek.png",
	"buaya": "res://assets/sprites/entities/animals/buaya.png",
	"alpaka": "res://assets/sprites/entities/animals/alpaka.png",
	"beruang": "res://assets/sprites/entities/animals/beruang.png",
	"kapibara": "res://assets/sprites/entities/animals/kapibara.png",
	"kucing": "res://assets/sprites/entities/animals/kucing.png",
	"anjing": "res://assets/sprites/entities/animals/anjing.png",
	"keledai": "res://assets/sprites/entities/animals/keledai.png",
	"rubah": "res://assets/sprites/entities/animals/rubah.png",
	"kambing": "res://assets/sprites/entities/animals/kambing.png",
	"hamster": "res://assets/sprites/entities/animals/hamster.png",
	"landak": "res://assets/sprites/entities/animals/landak.png",
	"kuda": "res://assets/sprites/entities/animals/kuda.png",
	"kanguru": "res://assets/sprites/entities/animals/kanguru.png",
	"singa": "res://assets/sprites/entities/animals/singa.png",
	"monyet": "res://assets/sprites/entities/animals/monyet.png",
	"panda": "res://assets/sprites/entities/animals/panda.png",
	"penguin": "res://assets/sprites/entities/animals/penguin.png",
	"babi": "res://assets/sprites/entities/animals/babi.png",
	"beruang_kutub": "res://assets/sprites/entities/animals/beruang_kutub.png",
	"badak": "res://assets/sprites/entities/animals/badak.png",
	"anjing_laut": "res://assets/sprites/entities/animals/anjing_laut.png",
	"tupai": "res://assets/sprites/entities/animals/tupai.png",
	"harimau": "res://assets/sprites/entities/animals/harimau.png",
	"serigala": "res://assets/sprites/entities/enemies/serigala.png",
	"babi_besar": "res://assets/sprites/entities/enemies/babi_besar.png",
	"slime": "res://assets/sprites/entities/enemies/slime.png",
	"golem": "res://assets/sprites/entities/enemies/golem.png",
	"mayat_hidup": "res://assets/sprites/entities/enemies/mayat_hidup.png",
	"skeleton_mage": "res://assets/sprites/entities/enemies/skeleton_mage.png",
	"skeleton_rogue": "res://assets/sprites/entities/enemies/skeleton_rogue.png",
	"skeleton_warrior": "res://assets/sprites/entities/enemies/skeleton_warrior.png",
	"orc": "res://assets/sprites/entities/enemies/orc.png",
	"orc_rogue": "res://assets/sprites/entities/enemies/orc_rogue.png",
	"orc_shaman": "res://assets/sprites/entities/enemies/orc_shaman.png",
	"orc_warrior": "res://assets/sprites/entities/enemies/orc_warrior.png",
	"penjaga": "res://assets/sprites/entities/enemies/penjaga.png",
	"pedagang": "res://assets/sprites/entities/npc/pedagang.png",
	"npc_desa": "res://assets/sprites/entities/npc/npc_desa.png",
	"npc_reruntuhan": "res://assets/sprites/entities/npc/npc_reruntuhan.png",
	"npc_kedai": "res://assets/sprites/entities/npc/npc_kedai.png",
	"npc_pelayan": "res://assets/sprites/entities/npc/npc_pelayan.png",
	"golem_kuno": "res://assets/sprites/entities/boss/golem_kuno.png",
	"raja_mayat": "res://assets/sprites/entities/boss/raja_mayat.png",
}

const MINING := {
	"tree": "res://assets/sprites/world/trees/tree_oak.png",
	"rock": "res://assets/sprites/world/rocks/rock.png",
	"ore_copper": "res://assets/sprites/world/ores/ore_copper.png",
	"ore_iron": "res://assets/sprites/world/ores/ore_iron.png",
	"ore_gold": "res://assets/sprites/world/ores/ore_gold.png",
	"crystal": "res://assets/sprites/world/ores/crystal.png",
	"obsidian": "res://assets/sprites/world/ores/obsidian.png",
}

const BUILD := {
	"floor_wood": "res://assets/sprites/building/floor/floor_wood.png",
	"floor_stone": "res://assets/sprites/building/floor/floor_stone.png",
	"floor_plaster": "res://assets/sprites/building/floor/floor_plaster.png",
	"floor_plank_wide": "res://assets/sprites/building/floor/floor_plank_wide.png",
	"floor_stone_mosaic": "res://assets/sprites/building/floor/floor_stone_mosaic.png",
	"floor_cobble": "res://assets/sprites/building/floor/floor_cobble.png",
	"floor_tile_fancy": "res://assets/sprites/building/floor/floor_tile_fancy.png",
	"wall_wood": "res://assets/sprites/building/wall/wall_wood.png",
	"wall_stone": "res://assets/sprites/building/wall/wall_stone.png",
	"wall_half_timber": "res://assets/sprites/building/wall/wall_half_timber.png",
	"wall_brick": "res://assets/sprites/building/wall/wall_brick.png",
	"wall_stone_arch": "res://assets/sprites/building/wall/wall_stone_arch.png",
	"wall_battlement": "res://assets/sprites/building/wall/wall_battlement.png",
	"wall_gate": "res://assets/sprites/building/wall/wall_gate.png",
	"wall_carved": "res://assets/sprites/building/wall/wall_carved.png",
	"wall_half_timber_fine": "res://assets/sprites/building/wall/wall_half_timber_fine.png",
	"wall_plaster_clean": "res://assets/sprites/building/wall/wall_plaster_clean.png",
	"wall_timber_frame": "res://assets/sprites/building/wall/wall_timber_frame.png",
	"obj_door": "res://assets/sprites/building/object/obj_door.png",
	"obj_chest": "res://assets/sprites/building/object/obj_chest.png",
	"obj_chest_open": "res://assets/sprites/building/object/obj_chest_open.png",
	"obj_table": "res://assets/sprites/building/object/obj_table.png",
	"obj_chair": "res://assets/sprites/building/object/obj_chair.png",
	"obj_bed": "res://assets/sprites/building/object/obj_bed.png",
	"obj_torch": "res://assets/sprites/building/object/obj_torch.png",
	"obj_bookshelf": "res://assets/sprites/building/object/obj_bookshelf.png",
	"obj_carpet": "res://assets/sprites/building/object/obj_carpet.png",
	"obj_barrel": "res://assets/sprites/building/object/obj_barrel.png",
	"obj_wardrobe": "res://assets/sprites/building/object/obj_wardrobe.png",
	"obj_sofa": "res://assets/sprites/building/object/obj_sofa.png",
	"obj_lamp": "res://assets/sprites/building/object/obj_lamp.png",
	"obj_plant_pot": "res://assets/sprites/building/object/obj_plant_pot.png",
	"obj_fireplace": "res://assets/sprites/building/object/obj_fireplace.png",
	"roof_wood": "res://assets/sprites/building/object/roof_wood.png",
	"roof_red": "res://assets/sprites/building/object/roof_red.png",
	"roof_stone": "res://assets/sprites/building/object/roof_stone.png",
	"obj_workbench": "res://assets/sprites/building/object/obj_workbench.png",
	"obj_furnace": "res://assets/sprites/building/object/obj_furnace.png",
	"obj_anvil": "res://assets/sprites/building/object/obj_anvil.png",
	"obj_millstone": "res://assets/sprites/building/object/obj_millstone.png",
	"obj_oven": "res://assets/sprites/building/object/obj_oven.png",
	"obj_cooking_pot": "res://assets/sprites/building/object/obj_cooking_pot.png",
	"obj_alchemy": "res://assets/sprites/building/object/obj_alchemy.png",
	"obj_bonfire": "res://assets/sprites/building/object/obj_bonfire.png",
	"obj_sawmill": "res://assets/sprites/building/object/obj_sawmill.png",
	"obj_banner": "res://assets/sprites/building/object/obj_banner.png",
	"obj_torch_iron": "res://assets/sprites/building/object/obj_torch_iron.png",
	"obj_stained_window": "res://assets/sprites/building/object/obj_stained_window.png",
	"obj_altar": "res://assets/sprites/building/object/obj_altar.png",
	"obj_crate_large": "res://assets/sprites/building/object/obj_crate_large.png",
	"obj_tombstone": "res://assets/sprites/building/object/obj_tombstone.png",
	"obj_minecart": "res://assets/sprites/building/object/obj_minecart.png",
}

static var _cache: Dictionary = {}

static func tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _cache.has(path):
		return _cache[path]
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		_cache[path] = t
		return t
	return null

static func biome_tex(biome: int) -> Texture2D:
	return tex(TILE.get(biome, TILE[0]))

static func entity_tex(id: String) -> Texture2D:
	return tex(ENTITY.get(id, ""))

static func entity_frame_tex(id: String, frame: int) -> Texture2D:
	var p := "res://assets/sprites/entities/animals/frames/%s_%d.png" % [id, frame]
	var t := tex(p)
	if t:
		return t
	if frame >= 2:
		var p0 := "res://assets/sprites/entities/animals/frames/%s_%d.png" % [id, frame % 2]
		var t0 := tex(p0)
		if t0:
			return t0
	return entity_tex(id)

static func mining_tex(key: String) -> Texture2D:
	return tex(MINING.get(key, ""))

static func build_tex(id: String) -> Texture2D:
	return tex(BUILD.get(id, ""))

static func item_path(id: String) -> String:
	# Coba folder items by kategori
	var candidates := [
		"res://assets/sprites/items/tools/%s.png" % id,
		"res://assets/sprites/items/materials/%s.png" % id,
		"res://assets/sprites/items/food/%s.png" % id,
		"res://assets/sprites/items/seeds/%s.png" % id,
	]
	for p in candidates:
		if ResourceLoader.exists(p):
			return p
	return ""

static func item_tex(id: String) -> Texture2D:
	return tex(item_path(id))

static func make_sprite(texture: Texture2D, centered: bool = true) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.centered = centered
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return s
