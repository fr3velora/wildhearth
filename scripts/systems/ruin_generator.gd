# ==========================================
# ruin_generator.gd
# 3-lapis generasi reruntuhan: makro, struktur, kerusakan
# Dibuat: Tahap 6, 2026-12-29
# ==========================================
extends RefCounted
class_name RuinGenerator

## Noise kepadatan peradaban (makro)
var noise_civ: FastNoiseLite
var world_seed: int = 0

const TILE := 16
const CHUNK_SIZE := 32

func _init(p_seed: int = 0) -> void:
	world_seed = p_seed
	noise_civ = FastNoiseLite.new()
	noise_civ.seed = world_seed + 5000
	noise_civ.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_civ.frequency = 0.0035  # low frequency = large regions
	noise_civ.fractal_octaves = 3

## Kepadatan peradaban 0..1 di world tile coords
func get_density(world_x: int, world_y: int) -> float:
	var n := noise_civ.get_noise_2d(float(world_x), float(world_y))
	# remap -1..1 → 0..1, bias sedikit ke rendah agar tidak terlalu padat
	return clampf((n + 1.0) * 0.5 * 0.85, 0.0, 1.0)

## Coba generate 0 atau 1 struktur untuk chunk.
## Return RuinStructure node siap di-add, atau null.
## Hanya di land, jauh dari air, 1 per chunk max.
func try_generate_for_chunk(chunk_x: int, chunk_y: int, biomes: Array, generator: WorldGenerator) -> RuinStructure:
	# Titik sample di tengah chunk (world tile)
	var cx := chunk_x * CHUNK_SIZE + CHUNK_SIZE / 2
	var cy := chunk_y * CHUNK_SIZE + CHUNK_SIZE / 2
	var density := get_density(cx, cy)

	# Threshold: hanya daerah "bekas peradaban"
	if density < 0.28:
		return null

	# Deterministik RNG per chunk
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d:%d:ruin" % [world_seed, chunk_x, chunk_y])

	# Chance berdasarkan density (max ~55% di density tinggi)
	var chance := density * 0.55
	if rng.randf() > chance:
		return null

	# Cek bioma land di sekitar center (hindari air)
	var local_x := CHUNK_SIZE / 2
	var local_y := CHUNK_SIZE / 2
	if biomes.size() <= local_y or biomes[local_y].size() <= local_x:
		return null
	var biome: int = biomes[local_y][local_x]
	if biome in [WorldGenerator.Biome.RIVER, WorldGenerator.Biome.LAKE, WorldGenerator.Biome.BEACH]:
		# jembatan boleh dekat air — cek khusus
		if biome != WorldGenerator.Biome.RIVER and biome != WorldGenerator.Biome.BEACH:
			return null

	var template: RuinTemplate = RuinRegistry.pick_for_density(density, rng)
	if template == null:
		return null

	# Stone bridge: prefer near water
	if template.id == "stone_bridge":
		if not _chunk_has_water(biomes):
			# fallback to house if no water
			template = RuinRegistry.get_template("house_abandoned")
			if template == null:
				return null
	elif _chunk_has_mostly_water(biomes):
		return null

	# Offset dalam chunk agar tidak selalu di tengah (tapi muat)
	var max_ox := maxi(0, CHUNK_SIZE - template.width)
	var max_oy := maxi(0, CHUNK_SIZE - template.height)
	var ox := rng.randi_range(0, max_ox)
	var oy := rng.randi_range(0, max_oy)

	# Validasi: floor area tidak di air
	if generator and _footprint_on_water(generator, chunk_x, chunk_y, ox, oy, template.width, template.height):
		return null

	var structure := RuinStructure.new()
	var dmg_seed := hash("%d:%d:%d:dmg" % [world_seed, chunk_x, chunk_y])
	structure.setup(template, dmg_seed)
	structure.position = Vector2(ox * TILE, oy * TILE)
	return structure

func _chunk_has_water(biomes: Array) -> bool:
	for y in range(mini(biomes.size(), CHUNK_SIZE)):
		var row = biomes[y]
		for x in range(mini(row.size(), CHUNK_SIZE)):
			var b: int = row[x]
			if b == WorldGenerator.Biome.RIVER or b == WorldGenerator.Biome.LAKE or b == WorldGenerator.Biome.BEACH:
				return true
	return false

func _chunk_has_mostly_water(biomes: Array) -> bool:
	var water := 0
	var total := 0
	for y in range(mini(biomes.size(), CHUNK_SIZE)):
		var row = biomes[y]
		for x in range(mini(row.size(), CHUNK_SIZE)):
			total += 1
			var b: int = row[x]
			if b == WorldGenerator.Biome.RIVER or b == WorldGenerator.Biome.LAKE:
				water += 1
	if total == 0:
		return true
	return float(water) / float(total) > 0.45

func _footprint_on_water(gen: WorldGenerator, chunk_x: int, chunk_y: int, ox: int, oy: int, w: int, h: int) -> bool:
	# sample corners + center
	var points := [
		Vector2i(ox, oy),
		Vector2i(ox + w - 1, oy),
		Vector2i(ox, oy + h - 1),
		Vector2i(ox + w - 1, oy + h - 1),
		Vector2i(ox + w / 2, oy + h / 2),
	]
	var water_hits := 0
	for p: Vector2i in points:
		var wx: int = chunk_x * CHUNK_SIZE + p.x
		var wy: int = chunk_y * CHUNK_SIZE + p.y
		if gen.is_water(wx, wy):
			water_hits += 1
	return water_hits >= 3
