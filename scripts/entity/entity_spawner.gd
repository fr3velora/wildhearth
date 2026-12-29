# ==========================================
# entity_spawner.gd
# Spawn entity di chunk (hewan, musuh, NPC)
# Dibuat: Tahap 7, 2026-12-29
# ==========================================
extends RefCounted
class_name EntitySpawner

const CHUNK_SIZE := 32
const TILE := 16
const MAX_PER_CHUNK := 8

static func spawn_for_chunk(chunk_node: Node2D, data: Dictionary, generator: WorldGenerator, civ_density: float = 0.0) -> void:
	var biomes: Array = data.biomes
	var cx: int = data.chunk_x
	var cy: int = data.chunk_y
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d:ent" % [cx, cy])

	var count := 0
	# Hewan liar + musuh (acak urutan deterministik agar semua spesies punya peluang spawn)
	for pool in [EntityRegistry.get_wild(), EntityRegistry.get_enemies()]:
		var shuffled: Array = pool.duplicate()
		for idx in range(shuffled.size() - 1, 0, -1):
			var j := rng.randi() % (idx + 1)
			var tmp = shuffled[idx]
			shuffled[idx] = shuffled[j]
			shuffled[j] = tmp
		for ed in shuffled:
			if count >= MAX_PER_CHUNK:
				break
			if not _biome_ok(ed, biomes, rng):
				continue
			if rng.randf() > ed.spawn_chance:
				continue
			var pos := _rand_near_water_pos(biomes, generator, cx, cy, rng) if ed.near_water else _rand_land_pos(biomes, generator, cx, cy, rng)
			if pos.x < 0:
				pos = _rand_land_pos(biomes, generator, cx, cy, rng)
			if pos.x < 0:
				continue
			var ent := WorldEntity.new()
			ent.setup(ed)
			ent.position = pos
			chunk_node.add_child(ent)
			count += 1

	# Ternak: hanya jika civ density cukup
	if civ_density >= 0.35:
		for ed in EntityRegistry.get_wild():  # placeholder — use livestock via kind filter
			pass
		for ed in EntityRegistry._livestock if false else []:
			pass
		# akses livestock lewat get — tambah method
		for ed in _get_livestock():
			if count >= MAX_PER_CHUNK:
				break
			if rng.randf() > ed.spawn_chance * 1.5:
				continue
			if not _biome_ok(ed, biomes, rng):
				continue
			var pos2 := _rand_land_pos(biomes, generator, cx, cy, rng)
			if pos2.x < 0:
				continue
			var ent2 := WorldEntity.new()
			ent2.setup(ed)
			ent2.position = pos2
			chunk_node.add_child(ent2)
			count += 1

	# NPC jarang, prefer density tinggi
	if civ_density >= 0.4 or rng.randf() < 0.15:
		for ed in EntityRegistry.get_npcs():
			if count >= MAX_PER_CHUNK:
				break
			var chance: float = ed.spawn_chance * (1.0 + civ_density)
			if rng.randf() > chance:
				continue
			var pos3 := _rand_land_pos(biomes, generator, cx, cy, rng)
			if pos3.x < 0:
				continue
			var ent3 := WorldEntity.new()
			ent3.setup(ed)
			ent3.position = pos3
			chunk_node.add_child(ent3)
			count += 1
			break  # max 1 NPC per chunk

static func _get_livestock() -> Array:
	EntityRegistry._ensure()
	return EntityRegistry._livestock

static func _biome_ok(ed: EntityData, biomes: Array, rng: RandomNumberGenerator) -> bool:
	if ed.biomes.is_empty():
		return true
	# sample beberapa tile
	for _i in range(5):
		var x := rng.randi_range(0, CHUNK_SIZE - 1)
		var y := rng.randi_range(0, CHUNK_SIZE - 1)
		if y < biomes.size() and x < biomes[y].size():
			if int(biomes[y][x]) in ed.biomes:
				return true
	return false

static func _rand_land_pos(biomes: Array, gen: WorldGenerator, cx: int, cy: int, rng: RandomNumberGenerator) -> Vector2:
	for _try in range(12):
		var lx := rng.randi_range(1, CHUNK_SIZE - 2)
		var ly := rng.randi_range(1, CHUNK_SIZE - 2)
		var wx := cx * CHUNK_SIZE + lx
		var wy := cy * CHUNK_SIZE + ly
		if gen and gen.is_water(wx, wy):
			continue
		if ly < biomes.size() and lx < biomes[ly].size():
			var b: int = biomes[ly][lx]
			if b in [WorldGenerator.Biome.RIVER, WorldGenerator.Biome.LAKE]:
				continue
		return Vector2(lx * TILE + 8, ly * TILE + 8)
	return Vector2(-1, -1)

static func _rand_near_water_pos(biomes: Array, gen: WorldGenerator, cx: int, cy: int, rng: RandomNumberGenerator) -> Vector2:
	for _try in range(16):
		var lx := rng.randi_range(1, CHUNK_SIZE - 2)
		var ly := rng.randi_range(1, CHUNK_SIZE - 2)
		var wx := cx * CHUNK_SIZE + lx
		var wy := cy * CHUNK_SIZE + ly
		if gen and gen.is_water(wx, wy):
			continue
		var near_water := false
		if gen:
			for dx in range(-2, 3):
				for dy in range(-2, 3):
					if gen.is_water(wx + dx, wy + dy):
						near_water = true
						break
				if near_water:
					break
		elif ly < biomes.size() and lx < biomes[ly].size():
			var b: int = biomes[ly][lx]
			if b in [WorldGenerator.Biome.BEACH, WorldGenerator.Biome.SWAMP]:
				near_water = true
		if near_water:
			return Vector2(lx * TILE + 8, ly * TILE + 8)
	return Vector2(-1, -1)
