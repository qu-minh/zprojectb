@tool
class_name BiomeSampler
extends RefCounted
## Deterministic multi-noise biome resolver mapping world/chunk coordinates to BiomeData resources.

var _temperature_noise: FastNoiseLite = FastNoiseLite.new()
var _moisture_noise: FastNoiseLite = FastNoiseLite.new()
var _biomes_by_type: Dictionary = {}
var _fallback_biome: BiomeData = null


func configure(world_seed: int, biome_list: Array[BiomeData]) -> void:
	_temperature_noise.seed = world_seed
	_temperature_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_temperature_noise.frequency = 0.08

	_moisture_noise.seed = world_seed ^ 0x5F3759DF
	_moisture_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_moisture_noise.frequency = 0.09

	_biomes_by_type.clear()
	for biome: BiomeData in biome_list:
		if biome != null:
			_biomes_by_type[biome.biome_type] = biome
			if _fallback_biome == null:
				_fallback_biome = biome


## Samples the dominant biome for a given chunk coordinate.
func sample_chunk_biome(chunk_coord: Vector2i) -> BiomeData:
	# Keep starting spawn area (0, 0) consistently welcoming in Grassland.
	if chunk_coord == Vector2i.ZERO and _biomes_by_type.has(GameEnums.BiomeType.GRASSLAND):
		return _biomes_by_type[GameEnums.BiomeType.GRASSLAND] as BiomeData

	var temp: float = _temperature_noise.get_noise_2d(float(chunk_coord.x), float(chunk_coord.y))
	var moist: float = _moisture_noise.get_noise_2d(float(chunk_coord.x), float(chunk_coord.y))

	var target_type: GameEnums.BiomeType = GameEnums.BiomeType.GRASSLAND
	if temp > 0.22 and moist < 0.05:
		target_type = GameEnums.BiomeType.BLEAK_WASTELAND
	elif moist > 0.18:
		target_type = GameEnums.BiomeType.DARK_FOREST
	else:
		target_type = GameEnums.BiomeType.GRASSLAND

	if _biomes_by_type.has(target_type):
		return _biomes_by_type[target_type] as BiomeData
	return _fallback_biome
