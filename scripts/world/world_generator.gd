# ==========================================
# world_generator.gd
# Generator dunia procedural: seed deterministik, noise, bioma
# Dibuat: Tahap 1, 2026-12-29
# ==========================================
extends Node
class_name WorldGenerator

## Seed dunia (deterministik)
var world_seed: int = 0

## Noise generators
var noise_height: FastNoiseLite
var noise_moisture: FastNoiseLite
var noise_temperature: FastNoiseLite

## Konstanta bioma
enum Biome {
	GRASSLAND,
	FOREST,
	DESERT,
	SNOW,
	SWAMP,
	BEACH,
	RIVER,
	LAKE,
	CAVE_SHALLOW,
	CAVE_DEEP
}

const BIOME_COLORS := {
	Biome.GRASSLAND: Color(0.35, 0.55, 0.25),
	Biome.FOREST: Color(0.18, 0.40, 0.18),
	Biome.DESERT: Color(0.75, 0.68, 0.40),
	Biome.SNOW: Color(0.85, 0.88, 0.92),
	Biome.SWAMP: Color(0.25, 0.38, 0.28),
	Biome.BEACH: Color(0.82, 0.75, 0.55),
	Biome.RIVER: Color(0.25, 0.45, 0.70),
	Biome.LAKE: Color(0.20, 0.40, 0.65),
	Biome.CAVE_SHALLOW: Color(0.30, 0.28, 0.25),
	Biome.CAVE_DEEP: Color(0.18, 0.16, 0.15),
}

func _init(p_seed: int = 0) -> void:
	world_seed = p_seed if p_seed != 0 else randi()
	_setup_noise()

func _setup_noise() -> void:
	noise_height = FastNoiseLite.new()
	noise_height.seed = world_seed
	noise_height.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_height.frequency = 0.008
	noise_height.fractal_octaves = 4

	noise_moisture = FastNoiseLite.new()
	noise_moisture.seed = world_seed + 1000
	noise_moisture.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_moisture.frequency = 0.012
	noise_moisture.fractal_octaves = 3

	noise_temperature = FastNoiseLite.new()
	noise_temperature.seed = world_seed + 2000
	noise_temperature.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_temperature.frequency = 0.006
	noise_temperature.fractal_octaves = 3

## Generate data tile untuk satu chunk (32x32)
## Return: Dictionary { tiles: Array[Array], biomes: Array[Array] }
func generate_chunk(chunk_x: int, chunk_y: int) -> Dictionary:
	var tiles: Array = []
	var biomes: Array = []

	for y in range(32):
		var row_tiles: Array = []
		var row_biomes: Array = []
		for x in range(32):
			var world_x := chunk_x * 32 + x
			var world_y := chunk_y * 32 + y

			var height := noise_height.get_noise_2d(world_x, world_y)
			var moisture := noise_moisture.get_noise_2d(world_x, world_y)
			var temperature := noise_temperature.get_noise_2d(world_x, world_y)

			var biome := _determine_biome(height, moisture, temperature)
			var tile_id := _biome_to_tile(biome)

			row_tiles.append(tile_id)
			row_biomes.append(biome)

		tiles.append(row_tiles)
		biomes.append(row_biomes)

	return {
		"tiles": tiles,
		"biomes": biomes,
		"chunk_x": chunk_x,
		"chunk_y": chunk_y
	}

func _determine_biome(height: float, moisture: float, temperature: float) -> Biome:
	# Air / danau / sungai
	if height < -0.35:
		if moisture > 0.2:
			return Biome.LAKE
		return Biome.RIVER

	# Beach dekat air
	if height < -0.20:
		return Biome.BEACH

	# Temperature & moisture driven
	if temperature < -0.3:
		return Biome.SNOW
	if temperature > 0.35 and moisture < -0.2:
		return Biome.DESERT
	if moisture > 0.35 and height < 0.15:
		return Biome.SWAMP
	if moisture > 0.15:
		return Biome.FOREST

	return Biome.GRASSLAND

func _biome_to_tile(biome: Biome) -> int:
	# Placeholder tile IDs (nanti diganti dengan TileSet atlas)
	match biome:
		Biome.GRASSLAND: return 0
		Biome.FOREST: return 1
		Biome.DESERT: return 2
		Biome.SNOW: return 3
		Biome.SWAMP: return 4
		Biome.BEACH: return 5
		Biome.RIVER: return 6
		Biome.LAKE: return 7
		Biome.CAVE_SHALLOW: return 8
		Biome.CAVE_DEEP: return 9
		_: return 0

func get_biome_color(biome: Biome) -> Color:
	return BIOME_COLORS.get(biome, Color.GRAY)

## Cek apakah posisi world adalah air
func is_water(world_x: int, world_y: int) -> bool:
	var height := noise_height.get_noise_2d(world_x, world_y)
	return height < -0.20
