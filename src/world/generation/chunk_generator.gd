@tool
class_name ChunkGenerator
extends RefCounted
## Hybrid chunk builder combining deterministic biome terrain/props with handcrafted POI scenes
## and player delta modifications from SaveManager.

const WORLD_CHUNK_SCENE: PackedScene = preload("res://src/world/chunks/world_chunk.tscn")
const PROP_BUSH_1: Texture2D = preload("res://assets/art/objects/Nature/Green/Bush_1_Green.png")
const PROP_BUSH_2: Texture2D = preload("res://assets/art/objects/Nature/Green/Bush_2_Green.png")
const PROP_GRASS_1: Texture2D = preload("res://assets/art/objects/Nature/Green/Grass_1_Green.png")


func build_chunk(
	chunk_coord: Vector2i,
	world_seed: int,
	biome_sampler: BiomeSampler,
	poi_registry: POIRegistry,
	saved_delta: Dictionary,
	show_debug: bool = false
) -> WorldChunk:
	var chunk: WorldChunk = WORLD_CHUNK_SCENE.instantiate() as WorldChunk
	var biome: BiomeData = biome_sampler.sample_chunk_biome(chunk_coord)
	var data: ChunkData = ChunkData.from_dict(chunk_coord, saved_delta)
	if biome != null:
		data.biome_type = biome.biome_type

	var rng := RandomNumberGenerator.new()
	rng.seed = ChunkMath.hash_chunk_seed(world_seed, chunk_coord)

	# Generate deterministic tile variation mask (32x32).
	var tile_count: int = GameConstants.CHUNK_SIZE_TILES * GameConstants.CHUNK_SIZE_TILES
	var variations := PackedByteArray()
	variations.resize(tile_count)
	for i: int in range(tile_count):
		var roll: float = rng.randf()
		if roll < 0.14:
			variations[i] = 1
		elif roll < 0.20:
			variations[i] = 2
		else:
			variations[i] = 0

	chunk.setup(chunk_coord, biome, data, variations, show_debug)

	# Check if a handcrafted POI belongs to this chunk (Hybrid Architecture).
	var poi: POIData = poi_registry.resolve_poi_for_chunk(chunk_coord, data.biome_type, world_seed)
	var has_poi: bool = false
	if poi != null and poi.scene != null:
		var poi_node: Node = poi.scene.instantiate()
		if poi_node is Node2D:
			chunk.attach_poi_instance(poi_node as Node2D, poi.id)
			has_poi = true

	# Scatter deterministic nature props outside central starter WorldMap and POI footprint.
	if chunk_coord != Vector2i.ZERO:
		_scatter_nature_props(chunk, biome, data, rng, has_poi)
	return chunk


func _scatter_nature_props(
	chunk: WorldChunk,
	biome: BiomeData,
	data: ChunkData,
	rng: RandomNumberGenerator,
	has_poi: bool
) -> void:
	var density: float = biome.prop_density if biome != null else 0.06
	var prop_count: int = int(round(density * 140.0))
	var prop_textures: Array[Texture2D] = [PROP_BUSH_1, PROP_BUSH_2, PROP_GRASS_1]
	var center_px: float = float(GameConstants.CHUNK_SIZE_PX) * 0.5

	for i: int in range(prop_count):
		var prop_id: String = "prop_%d" % i
		if data.removed_prop_ids.has(prop_id):
			continue

		var local_pos := Vector2(
			rng.randf_range(24.0, float(GameConstants.CHUNK_SIZE_PX) - 24.0),
			rng.randf_range(24.0, float(GameConstants.CHUNK_SIZE_PX) - 24.0)
		)
		if has_poi and local_pos.distance_to(Vector2(center_px, center_px)) < 140.0:
			continue

		var sprite := Sprite2D.new()
		sprite.name = prop_id
		sprite.texture = prop_textures[rng.randi() % prop_textures.size()]
		sprite.position = local_pos.round()
		if biome != null and biome.biome_type == GameEnums.BiomeType.BLEAK_WASTELAND:
			sprite.modulate = Color(0.85, 0.78, 0.48, 1.0)
		elif biome != null and biome.biome_type == GameEnums.BiomeType.DARK_FOREST:
			sprite.modulate = Color(0.62, 0.78, 0.65, 1.0)
		chunk.add_world_object(sprite)
