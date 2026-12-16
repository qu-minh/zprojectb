@tool
class_name POIData
extends Resource
## Metadata for a handcrafted Point of Interest (town block, survivor camp, gas station, checkpoint).
## Used by Hybrid Chunk Streaming to stamp handcrafted scenes onto deterministic chunk coordinates.

@export var id: StringName = &""
@export var display_name: String = ""
@export var scene: PackedScene = null
## If true, this POI always spawns at fixed_chunk_coord (e.g. starting safe zone at (0, 0)).
@export var is_fixed_location: bool = false
@export var fixed_chunk_coord: Vector2i = Vector2i.ZERO
## Minimum chunk distance from origin (0, 0) when spawned procedurally.
@export var min_distance_from_origin_chunks: int = 2
## Allowed biomes where this POI can spawn procedurally.
@export var allowed_biomes: Array[GameEnums.BiomeType] = [
	GameEnums.BiomeType.GRASSLAND,
	GameEnums.BiomeType.BLEAK_WASTELAND,
]
@export_range(0.0, 1.0) var spawn_chance: float = 0.15
@export var danger_tier: int = 1
