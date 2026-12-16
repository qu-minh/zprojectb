@tool
class_name POIRegistry
extends RefCounted
## Resolves handcrafted Points of Interest (both fixed-location and procedural-stamped) for chunks.

var _fixed_pois: Dictionary = {} # Vector2i -> POIData
var _procedural_pois: Array[POIData] = []


func configure(poi_list: Array[POIData]) -> void:
	_fixed_pois.clear()
	_procedural_pois.clear()

	for poi: POIData in poi_list:
		if poi == null:
			continue
		if poi.is_fixed_location:
			_fixed_pois[poi.fixed_chunk_coord] = poi
		else:
			_procedural_pois.append(poi)


## Returns the POIData assigned to chunk_coord (fixed takes precedence over procedural), or null.
func resolve_poi_for_chunk(
	chunk_coord: Vector2i,
	biome_type: GameEnums.BiomeType,
	world_seed: int
) -> POIData:
	if _fixed_pois.has(chunk_coord):
		return _fixed_pois[chunk_coord] as POIData

	if _procedural_pois.is_empty():
		return null

	var dist_chunks: int = maxi(absi(chunk_coord.x), absi(chunk_coord.y))
	var rng := RandomNumberGenerator.new()
	rng.seed = ChunkMath.hash_chunk_seed(world_seed ^ 0x1337BEEF, chunk_coord)

	for poi: POIData in _procedural_pois:
		if dist_chunks < poi.min_distance_from_origin_chunks:
			continue
		if not poi.allowed_biomes.is_empty() and not poi.allowed_biomes.has(biome_type):
			continue
		if rng.randf() <= poi.spawn_chance:
			return poi

	return null
