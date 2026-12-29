# ==========================================
# chunk_manager.gd
# Manajemen chunk: load/unload, object pooling, radius
# Dibuat: Tahap 1, 2026-12-29
# ==========================================
extends Node2D
class_name ChunkManager

signal chunk_loaded(chunk_x: int, chunk_y: int)
signal chunk_unloaded(chunk_x: int, chunk_y: int)

const CHUNK_SIZE := 32
const TILE_SIZE := 16

## Radius chunk aktif (dari settings)
var load_radius: int = 3

## Generator
var generator: WorldGenerator

## Generator reruntuhan (Tahap 6)
var ruin_generator: RuinGenerator

## Chunk aktif: key = "x,y" -> ChunkNode
var active_chunks: Dictionary = {}

## Pool chunk yang di-unload (reuse)
var chunk_pool: Array[Node2D] = []

## Referensi player untuk tracking posisi
var player: Node2D

## Last chunk player berada
var last_player_chunk: Vector2i = Vector2i(9999, 9999)

func _ready() -> void:
	# Seed dari settings / random
	var seed_val := hash(Time.get_unix_time_from_system())
	generator = WorldGenerator.new(seed_val)
	ruin_generator = RuinGenerator.new(generator.world_seed)
	print("[ChunkManager] World seed: ", generator.world_seed)

func set_player(p: Node2D) -> void:
	player = p

func set_radius(radius: int) -> void:
	load_radius = clampi(radius, 2, 5)

func _process(_delta: float) -> void:
	if not player:
		return

	var player_chunk := world_to_chunk(player.global_position)
	if player_chunk != last_player_chunk:
		last_player_chunk = player_chunk
		_update_chunks(player_chunk)

func world_to_chunk(pos: Vector2) -> Vector2i:
	var cx := int(floor(pos.x / (CHUNK_SIZE * TILE_SIZE)))
	var cy := int(floor(pos.y / (CHUNK_SIZE * TILE_SIZE)))
	return Vector2i(cx, cy)

func chunk_key(cx: int, cy: int) -> String:
	return "%d,%d" % [cx, cy]

func _update_chunks(center: Vector2i) -> void:
	var needed: Dictionary = {}

	# Tandai chunk yang dibutuhkan
	for dx in range(-load_radius, load_radius + 1):
		for dy in range(-load_radius, load_radius + 1):
			var cx := center.x + dx
			var cy := center.y + dy
			needed[chunk_key(cx, cy)] = Vector2i(cx, cy)

	# Unload yang tidak dibutuhkan
	var to_unload: Array = []
	for key in active_chunks.keys():
		if not needed.has(key):
			to_unload.append(key)

	for key in to_unload:
		_unload_chunk(key)

	# Load yang dibutuhkan
	for key in needed.keys():
		if not active_chunks.has(key):
			var pos: Vector2i = needed[key]
			_load_chunk(pos.x, pos.y)

func _load_chunk(cx: int, cy: int) -> void:
	var key := chunk_key(cx, cy)

	# Ambil dari pool atau buat baru
	var chunk_node: Node2D
	if chunk_pool.size() > 0:
		chunk_node = chunk_pool.pop_back()
	else:
		chunk_node = _create_chunk_node()

	# Generate data
	var data := generator.generate_chunk(cx, cy)

	# Posisikan
	chunk_node.position = Vector2(cx * CHUNK_SIZE * TILE_SIZE, cy * CHUNK_SIZE * TILE_SIZE)
	chunk_node.name = "Chunk_%d_%d" % [cx, cy]
	chunk_node.visible = true

	# Render tiles (placeholder ColorRect per tile untuk saat ini)
	_render_chunk(chunk_node, data)

	add_child(chunk_node)
	active_chunks[key] = chunk_node
	# Tahap 8: discovery + cache peta
	MapSystem.discover_chunk(cx, cy, data.get("biomes", []))
	emit_signal("chunk_loaded", cx, cy)

func _unload_chunk(key: String) -> void:
	if not active_chunks.has(key):
		return

	var chunk_node: Node2D = active_chunks[key]
	active_chunks.erase(key)

	# Bersihkan children (tile visuals)
	for child in chunk_node.get_children():
		child.queue_free()

	remove_child(chunk_node)
	chunk_node.visible = false
	chunk_pool.append(chunk_node)

	var parts := key.split(",")
	emit_signal("chunk_unloaded", int(parts[0]), int(parts[1]))

func _create_chunk_node() -> Node2D:
	var node := Node2D.new()
	return node

func _render_chunk(chunk_node: Node2D, data: Dictionary) -> void:
	var biomes: Array = data.biomes

	# Sprite tile 16x16 — group 2x2 untuk jaga node count di Android
	var group_size := 2
	for gy in range(0, CHUNK_SIZE, group_size):
		for gx in range(0, CHUNK_SIZE, group_size):
			var biome: int = biomes[gy][gx]
			var tex: Texture2D = SpriteAssets.biome_tex(biome)
			if tex:
				var spr := Sprite2D.new()
				spr.texture = tex
				spr.centered = false
				spr.position = Vector2(gx * TILE_SIZE, gy * TILE_SIZE)
				spr.scale = Vector2(float(group_size), float(group_size))
				spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				chunk_node.add_child(spr)
			else:
				var rect := ColorRect.new()
				rect.size = Vector2(group_size * TILE_SIZE, group_size * TILE_SIZE)
				rect.position = Vector2(gx * TILE_SIZE, gy * TILE_SIZE)
				rect.color = generator.get_biome_color(biome)
				rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
				chunk_node.add_child(rect)

	_add_ambient_objects(chunk_node, data)
	_add_ponds(chunk_node, data)
	_add_grasslands(chunk_node, data)
	_add_ruins(chunk_node, data)
	_add_entities(chunk_node, data)

func _add_ambient_objects(chunk_node: Node2D, data: Dictionary) -> void:
	var biomes: Array = data.biomes
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d,%d" % [data.chunk_x, data.chunk_y])

	for y in range(CHUNK_SIZE):
		for x in range(CHUNK_SIZE):
			var biome: int = biomes[y][x]
			var pos := Vector2(x * TILE_SIZE + 8, y * TILE_SIZE + 8)

			# Pohon — hutan lebat + variasi bioma
			var tree_chance := 0.0
			var variants: Array = ["oak"]
			match biome:
				WorldGenerator.Biome.FOREST:
					tree_chance = 0.22  # hutan lebat
					variants = ["oak", "oak", "pine", "birch", "maple", "spruce", "willow", "fruit"]
				WorldGenerator.Biome.GRASSLAND:
					tree_chance = 0.035
					variants = ["oak", "acacia", "birch", "fruit"]
				WorldGenerator.Biome.SWAMP:
					tree_chance = 0.08
					variants = ["willow", "mangrove", "mangrove", "dead"]
				WorldGenerator.Biome.SNOW:
					tree_chance = 0.10
					variants = ["pine", "spruce", "snow", "snow"]
				WorldGenerator.Biome.DESERT:
					tree_chance = 0.012
					variants = ["acacia", "dead", "palm"]
				WorldGenerator.Biome.BEACH:
					tree_chance = 0.04
					variants = ["palm", "palm", "acacia"]
				_:
					pass
			# cluster: peluang ekstra jika tetangga hutan
			if biome == WorldGenerator.Biome.FOREST and rng.randf() < 0.08:
				tree_chance += 0.12
			if tree_chance > 0.0 and rng.randf() < tree_chance:
				var node := MiningNode.new()
				node.node_type = MiningNode.NodeType.TREE
				node.tree_variant = str(variants[rng.randi_range(0, variants.size() - 1)])
				node.position = pos
				node.set_meta("is_tree", true)
				node.set_meta("sway_phase", randf() * TAU)
				chunk_node.add_child(node)
			# Batu di grassland / forest
			elif biome in [WorldGenerator.Biome.GRASSLAND, WorldGenerator.Biome.FOREST] and rng.randf() < 0.025:
				var node := _spawn_mining_node(MiningNode.NodeType.ROCK, pos)
				chunk_node.add_child(node)
			# Bijih di area "berbatu" (tinggi noise) — gunakan posisi deterministik
			elif biome == WorldGenerator.Biome.GRASSLAND and rng.randf() < 0.012:
				var node := _spawn_mining_node(MiningNode.NodeType.ORE_COPPER, pos)
				chunk_node.add_child(node)
			elif biome == WorldGenerator.Biome.FOREST and rng.randf() < 0.008:
				var node := _spawn_mining_node(MiningNode.NodeType.ORE_IRON, pos)
				chunk_node.add_child(node)
			elif biome == WorldGenerator.Biome.SNOW and rng.randf() < 0.01:
				var node := _spawn_mining_node(MiningNode.NodeType.ORE_GOLD, pos)
				chunk_node.add_child(node)
			elif biome == WorldGenerator.Biome.SWAMP and rng.randf() < 0.006:
				var node := _spawn_mining_node(MiningNode.NodeType.CRYSTAL, pos)
				chunk_node.add_child(node)
			elif biome == WorldGenerator.Biome.DESERT and rng.randf() < 0.004:
				var node := _spawn_mining_node(MiningNode.NodeType.OBSIDIAN, pos)
				chunk_node.add_child(node)



func _add_grasslands(chunk_node: Node2D, data: Dictionary) -> void:
	var biomes: Array = data.biomes
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d,%d,grass" % [data.chunk_x, data.chunk_y])
	# Padang ilalang di grassland (kadang desert tepi)
	var patches := 0
	if rng.randf() < 0.55:
		patches = rng.randi_range(1, 3)
	for _i in range(patches):
		var lx := rng.randi_range(2, CHUNK_SIZE - 8)
		var ly := rng.randi_range(2, CHUNK_SIZE - 7)
		if ly >= biomes.size() or lx >= biomes[ly].size():
			continue
		var b: int = biomes[ly][lx]
		if b not in [WorldGenerator.Biome.GRASSLAND, WorldGenerator.Biome.DESERT]:
			continue
		if generator and generator.is_water(data.chunk_x * CHUNK_SIZE + lx, data.chunk_y * CHUNK_SIZE + ly):
			continue
		var patch := GrasslandFeature.new()
		patch.position = Vector2(lx * TILE_SIZE, ly * TILE_SIZE)
		patch.setup(rng.randi_range(3, 6), rng.randi_range(2, 4))
		chunk_node.add_child(patch)
		# Hewan savana di sekitar padang
		var savanna_ids := ["antelop", "zebra", "banteng", "kerbau", "jerapah", "gajah", "kelinci"]
		# gajah/jerapah lebih jarang
		var animal_n := rng.randi_range(1, 3)
		for _j in range(animal_n):
			var weights := [30, 25, 15, 12, 8, 5, 20]
			var total := 0
			for w in weights:
				total += w
			var roll := rng.randi_range(0, total - 1)
			var acc := 0
			var aid := "antelop"
			for k in range(savanna_ids.size()):
				acc += weights[k]
				if roll < acc:
					aid = savanna_ids[k]
					break
			var ed: EntityData = EntityRegistry.get_data(aid)
			if not ed:
				continue
			var ox := rng.randf_range(-8, patch.area_w * TILE_SIZE + 8)
			var oy := rng.randf_range(-8, patch.area_h * TILE_SIZE + 8)
			var ent := WorldEntity.new()
			ent.setup(ed)
			ent.position = patch.position + Vector2(ox, oy)
			chunk_node.add_child(ent)
		# hyena jarang di tepi padang
		if rng.randf() < 0.15:
			var hed: EntityData = EntityRegistry.get_data("hyena")
			if hed:
				var hen := WorldEntity.new()
				hen.setup(hed)
				hen.position = patch.position + Vector2(rng.randf_range(0, 40), rng.randf_range(0, 30))
				chunk_node.add_child(hen)

func _add_ponds(chunk_node: Node2D, data: Dictionary) -> void:
	var biomes: Array = data.biomes
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d,%d,pond" % [data.chunk_x, data.chunk_y])
	# 0–2 kolam kecil di grassland / forest / swamp
	var n := 0
	if rng.randf() < 0.45:
		n = 1
	if rng.randf() < 0.12:
		n = 2
	for _i in range(n):
		var lx := rng.randi_range(3, CHUNK_SIZE - 4)
		var ly := rng.randi_range(3, CHUNK_SIZE - 4)
		if ly >= biomes.size() or lx >= biomes[ly].size():
			continue
		var b: int = biomes[ly][lx]
		if b not in [WorldGenerator.Biome.GRASSLAND, WorldGenerator.Biome.FOREST, WorldGenerator.Biome.SWAMP, WorldGenerator.Biome.BEACH]:
			continue
		if generator and generator.is_water(data.chunk_x * CHUNK_SIZE + lx, data.chunk_y * CHUNK_SIZE + ly):
			continue
		var pond := PondFeature.new()
		pond.position = Vector2(lx * TILE_SIZE, ly * TILE_SIZE)
		pond.setup(rng.randi_range(1, 2))
		chunk_node.add_child(pond)
		# Spawn 2–4 hewan kecil di tepi kolam
		var wetland_ids := ["kodok", "katak_kecil", "capung", "siput", "burung_air", "tikus", "bebek"]
		var animal_n := rng.randi_range(2, 4)
		for _j in range(animal_n):
			var aid: String = wetland_ids[rng.randi_range(0, wetland_ids.size() - 1)]
			var ed: EntityData = EntityRegistry.get_data(aid)
			if not ed:
				continue
			var ang := rng.randf() * TAU
			var rad := (pond.radius + 1) * TILE_SIZE + rng.randf() * 10.0
			var ent := WorldEntity.new()
			ent.setup(ed)
			ent.position = pond.position + Vector2(rad * cos(ang), rad * sin(ang)) + Vector2(8, 8)
			chunk_node.add_child(ent)

func _spawn_mining_node(ntype: int, pos: Vector2) -> MiningNode:
	var node := MiningNode.new()
	node.node_type = ntype
	node.position = pos
	node.add_to_group("mining_node")
	# Visual pohon tetap bisa dianimasikan
	if ntype == MiningNode.NodeType.TREE:
		node.set_meta("is_tree", true)
		node.set_meta("sway_phase", randf() * TAU)
	return node

## Tempatkan 0–1 struktur reruntuhan di chunk (Tahap 6)
func _add_ruins(chunk_node: Node2D, data: Dictionary) -> void:
	if not ruin_generator:
		return
	var structure: RuinStructure = ruin_generator.try_generate_for_chunk(
		data.chunk_x, data.chunk_y, data.biomes, generator
	)
	if not structure:
		return
	chunk_node.add_child(structure)
	# Marker peta untuk reruntuhan
	var global_pos := chunk_node.position + structure.position + Vector2(
		(structure.template.width if structure.template else 3) * 8,
		(structure.template.height if structure.template else 3) * 8
	)
	MapSystem.add_marker(global_pos, "ruin", structure.template.nama if structure.template else "Reruntuhan")
	# Hapus mining node yang menabrak footprint reruntuhan
	var rect := Rect2(structure.position, Vector2(
		(structure.template.width if structure.template else 5) * TILE_SIZE,
		(structure.template.height if structure.template else 5) * TILE_SIZE
	))
	for child in chunk_node.get_children():
		if child is MiningNode and rect.has_point(child.position):
			child.queue_free()

## Spawn entity di chunk (Tahap 7)
func _add_entities(chunk_node: Node2D, data: Dictionary) -> void:
	var density := 0.0
	if ruin_generator:
		var cx: int = data.chunk_x
		var cy: int = data.chunk_y
		density = ruin_generator.get_density(cx * CHUNK_SIZE + 16, cy * CHUNK_SIZE + 16)
	EntitySpawner.spawn_for_chunk(chunk_node, data, generator, density)

## Ambil jumlah chunk aktif (debug)
func get_active_count() -> int:
	return active_chunks.size()

## Ambil seed
func get_seed() -> int:
	return generator.world_seed if generator else 0
