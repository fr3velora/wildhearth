# ==========================================
# build_catalog.gd
# Katalog bangunan abad pertengahan (placeholder visual)
# Dibuat: Tahap 4, update polish blueprint unlock, 2026-12-29
# ==========================================
extends Node
class_name BuildCatalog

signal piece_unlocked(piece_id: String)

static var _pieces: Dictionary = {}
static var _bp_to_piece: Dictionary = {}  # blueprint item id -> piece id
static var _init: bool = false

static func _ensure() -> void:
	if _init:
		return
	_init = true
	_reg_all()

static func get_piece(id: String) -> BuildPiece:
	_ensure()
	return _pieces.get(id, null)

static func get_all() -> Array:
	_ensure()
	return _pieces.values()

static func get_by_layer(layer: BuildPiece.Layer) -> Array:
	_ensure()
	var out: Array = []
	for p in _pieces.values():
		if p.layer == layer:
			out.append(p)
	return out

## Hanya piece yang sudah terbuka (untuk UI)
static func get_unlocked_by_layer(layer: BuildPiece.Layer) -> Array:
	_ensure()
	var out: Array = []
	for p in _pieces.values():
		if p.layer == layer and p.unlocked:
			out.append(p)
	return out

static func is_unlocked(piece_id: String) -> bool:
	_ensure()
	var p: BuildPiece = _pieces.get(piece_id, null)
	return p != null and p.unlocked

## Buka piece dari item blueprint. Return true jika baru dibuka.
static func unlock_from_blueprint(blueprint_item_id: String) -> bool:
	_ensure()
	var piece_id: String = _bp_to_piece.get(blueprint_item_id, "")
	if piece_id == "":
		return false
	var p: BuildPiece = _pieces.get(piece_id, null)
	if p == null or p.unlocked:
		return false
	p.unlocked = true
	print("[BuildCatalog] Unlock: ", p.nama, " (", piece_id, ")")
	return true

static func _add(id: String, nama: String, layer: BuildPiece.Layer, color: Color, cost_item: String = "", cost_amount: int = 0, rotatable: bool = true, unlocked: bool = true, blueprint_id: String = "") -> void:
	var p := BuildPiece.new()
	p.id = id
	p.nama = nama
	p.layer = layer
	p.color = color
	p.cost_item = cost_item
	p.cost_amount = cost_amount
	p.rotatable = rotatable
	p.unlocked = unlocked
	p.blueprint_id = blueprint_id
	_pieces[id] = p
	if blueprint_id != "":
		_bp_to_piece[blueprint_id] = id

static func _reg_all() -> void:
	# FLOOR — palet abad pertengahan (dasar, selalu terbuka)
	_add("floor_wood", "Lantai Kayu", BuildPiece.Layer.FLOOR, Color(0.45, 0.32, 0.18), "kayu", 2)
	_add("floor_stone", "Lantai Batu", BuildPiece.Layer.FLOOR, Color(0.48, 0.48, 0.45), "batu", 2)
	_add("floor_plaster", "Lantai Plester", BuildPiece.Layer.FLOOR, Color(0.85, 0.8, 0.7), "batu", 1)
	_add("floor_cobble", "Lantai Kerikil", BuildPiece.Layer.FLOOR, Color(0.45, 0.44, 0.42), "batu", 2)
	_add("floor_tile_fancy", "Lantai Ubin Hias", BuildPiece.Layer.FLOOR, Color(0.65, 0.62, 0.56), "batu", 2)

	# WALL dasar
	_add("wall_wood", "Dinding Kayu", BuildPiece.Layer.WALL, Color(0.4, 0.28, 0.15), "kayu", 4)
	_add("wall_stone", "Dinding Batu", BuildPiece.Layer.WALL, Color(0.42, 0.42, 0.4), "batu", 4)
	_add("wall_half_timber", "Half-Timbered", BuildPiece.Layer.WALL, Color(0.82, 0.78, 0.68), "kayu", 3)
	_add("wall_brick", "Dinding Bata", BuildPiece.Layer.WALL, Color(0.55, 0.28, 0.22), "batu", 4)
	_add("wall_plaster_clean", "Dinding Plester", BuildPiece.Layer.WALL, Color(0.86, 0.82, 0.74), "batu", 3)
	_add("wall_timber_frame", "Dinding Kayu Ukir", BuildPiece.Layer.WALL, Color(0.5, 0.35, 0.2), "kayu", 4)

	# OBJECT / furnitur & atap dasar
	_add("obj_door", "Pintu Kayu", BuildPiece.Layer.OBJECT, Color(0.35, 0.22, 0.12), "kayu", 6)
	_add("obj_chest", "Peti", BuildPiece.Layer.OBJECT, Color(0.4, 0.28, 0.15), "kayu", 8)
	_add("obj_table", "Meja Ukir", BuildPiece.Layer.OBJECT, Color(0.38, 0.25, 0.14), "kayu", 6)
	_add("obj_chair", "Kursi", BuildPiece.Layer.OBJECT, Color(0.4, 0.27, 0.15), "kayu", 3)
	_add("obj_bed", "Tempat Tidur", BuildPiece.Layer.OBJECT, Color(0.55, 0.5, 0.35), "kayu", 8)
	_add("obj_torch", "Obor Dinding", BuildPiece.Layer.OBJECT, Color(0.9, 0.55, 0.2), "stik", 1, false)
	_add("obj_bookshelf", "Rak Buku", BuildPiece.Layer.OBJECT, Color(0.35, 0.22, 0.12), "kayu", 10)
	_add("obj_carpet", "Karpet", BuildPiece.Layer.OBJECT, Color(0.55, 0.2, 0.2), "kayu", 4, false)
	_add("obj_barrel", "Tong Kayu", BuildPiece.Layer.OBJECT, Color(0.45, 0.3, 0.18), "kayu", 4)
	_add("obj_wardrobe", "Lemari Pakaian", BuildPiece.Layer.OBJECT, Color(0.42, 0.28, 0.16), "kayu", 10)
	_add("obj_sofa", "Sofa", BuildPiece.Layer.OBJECT, Color(0.65, 0.25, 0.25), "kayu", 8)
	_add("obj_lamp", "Lampu Meja", BuildPiece.Layer.OBJECT, Color(0.9, 0.75, 0.3), "stik", 2, false)
	_add("obj_plant_pot", "Pot Tanaman", BuildPiece.Layer.OBJECT, Color(0.3, 0.6, 0.3), "kayu", 2, false)
	_add("obj_fireplace", "Perapian", BuildPiece.Layer.OBJECT, Color(0.55, 0.35, 0.28), "batu", 12, false)
	_add("roof_wood", "Atap Kayu", BuildPiece.Layer.OBJECT, Color(0.45, 0.3, 0.18), "kayu", 2)
	_add("roof_red", "Atap Genteng", BuildPiece.Layer.OBJECT, Color(0.7, 0.28, 0.22), "kayu", 2)
	_add("roof_stone", "Atap Batu", BuildPiece.Layer.OBJECT, Color(0.42, 0.44, 0.48), "batu", 2)
	_add("obj_workbench", "Workbench", BuildPiece.Layer.OBJECT, Color(0.5, 0.35, 0.2), "kayu", 10)
	_add("obj_furnace", "Furnace", BuildPiece.Layer.OBJECT, Color(0.45, 0.3, 0.25), "batu", 20)
	_add("obj_anvil", "Anvil", BuildPiece.Layer.OBJECT, Color(0.35, 0.35, 0.4), "ingot_besi", 5)
	_add("obj_millstone", "Millstone", BuildPiece.Layer.OBJECT, Color(0.52, 0.5, 0.46), "batu", 12)
	_add("obj_oven", "Oven", BuildPiece.Layer.OBJECT, Color(0.55, 0.35, 0.25), "batu", 12)
	_add("obj_cooking_pot", "Panci Masak", BuildPiece.Layer.OBJECT, Color(0.38, 0.38, 0.42), "ingot_besi", 3)
	_add("obj_alchemy", "Meja Alkimia", BuildPiece.Layer.OBJECT, Color(0.45, 0.3, 0.55), "kayu", 8)
	_add("obj_bonfire", "Api Unggun", BuildPiece.Layer.OBJECT, Color(0.85, 0.45, 0.18), "kayu", 4, false)
	_add("obj_sawmill", "Penggergajian", BuildPiece.Layer.OBJECT, Color(0.55, 0.38, 0.22), "kayu", 12)

	# === EKSKLUSIF RERUNTUHAN (terkunci sampai blueprint) ===
	_add("wall_stone_arch", "Lengkungan Batu", BuildPiece.Layer.WALL, Color(0.44, 0.42, 0.40), "batu", 6, true, false, "bp_wall_stone_arch")
	_add("wall_battlement", "Pagar Benteng", BuildPiece.Layer.WALL, Color(0.40, 0.38, 0.36), "batu", 5, true, false, "bp_wall_battlement")
	_add("wall_gate", "Gerbang Kota", BuildPiece.Layer.WALL, Color(0.48, 0.30, 0.24), "batu", 12, true, false, "bp_wall_gate")
	_add("wall_carved", "Dinding Ukiran", BuildPiece.Layer.WALL, Color(0.52, 0.48, 0.42), "batu", 8, true, false, "bp_wall_carved")
	# half-timber sudah dasar; blueprint membuka varian premium
	_add("wall_half_timber_fine", "Half-Timbered Halus", BuildPiece.Layer.WALL, Color(0.88, 0.84, 0.72), "kayu", 4, true, false, "bp_wall_half_timber")

	_add("floor_plank_wide", "Lantai Papan Lebar", BuildPiece.Layer.FLOOR, Color(0.50, 0.36, 0.20), "kayu", 3, true, false, "bp_floor_plank")
	_add("floor_stone_mosaic", "Mosaik Batu", BuildPiece.Layer.FLOOR, Color(0.50, 0.48, 0.44), "batu", 4, true, false, "bp_floor_stone_mosaic")

	_add("obj_banner", "Bendera", BuildPiece.Layer.OBJECT, Color(0.70, 0.18, 0.18), "kayu", 4, false, false, "bp_obj_banner")
	_add("obj_torch_iron", "Obor Besi", BuildPiece.Layer.OBJECT, Color(0.85, 0.50, 0.18), "ingot_besi", 1, false, false, "bp_obj_torch_iron")
	_add("obj_stained_window", "Kaca Patri", BuildPiece.Layer.OBJECT, Color(0.35, 0.45, 0.80), "kaca", 2, false, false, "bp_obj_stained_window")
	_add("obj_altar", "Altar", BuildPiece.Layer.OBJECT, Color(0.68, 0.62, 0.48), "batu", 15, false, false, "bp_obj_altar")
	_add("obj_crate_large", "Peti Besar", BuildPiece.Layer.OBJECT, Color(0.42, 0.30, 0.16), "kayu", 10, true, false, "bp_obj_crate_large")
	_add("obj_tombstone", "Batu Nisan", BuildPiece.Layer.OBJECT, Color(0.38, 0.38, 0.40), "batu", 5, false, false, "bp_obj_tombstone")
	_add("obj_minecart", "Kereta Tambang", BuildPiece.Layer.OBJECT, Color(0.42, 0.38, 0.32), "ingot_besi", 8, true, false, "bp_obj_minecart")
