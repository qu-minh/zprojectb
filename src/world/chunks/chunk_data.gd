@tool
class_name ChunkData
extends RefCounted
## Serializable runtime & delta persistence state for a single 32x32 world chunk.
## Only modified (dirty) chunks need to be persisted by SaveManager; unmodified chunks
## regenerate deterministically from world_seed + chunk_coord.

var chunk_coord: Vector2i = Vector2i.ZERO
var biome_type: GameEnums.BiomeType = GameEnums.BiomeType.GRASSLAND
var poi_id: StringName = &""
var is_dirty: bool = false

## Map of "local_x_local_y" -> { "buildable_id": String, "hp": float }
var placed_buildables: Dictionary = {}

## List of deterministic prop IDs removed by the player (chopped trees, mined rocks).
var removed_prop_ids: Array[String] = []

## Map of container_id -> serialized inventory slots array.
var container_states: Dictionary = {}


func mark_dirty() -> void:
	is_dirty = true
	if Engine.is_editor_hint():
		return
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		var event_bus: Node = tree.root.get_node_or_null("EventBus")
		if event_bus != null:
			event_bus.emit_signal(&"chunk_modified", chunk_coord)


func to_dict() -> Dictionary:
	return {
		"chunk_x": chunk_coord.x,
		"chunk_y": chunk_coord.y,
		"biome_type": int(biome_type),
		"poi_id": String(poi_id),
		"placed_buildables": placed_buildables.duplicate(true),
		"removed_prop_ids": removed_prop_ids.duplicate(),
		"container_states": container_states.duplicate(true),
	}


static func from_dict(coord: Vector2i, raw: Dictionary) -> ChunkData:
	var data := ChunkData.new()
	data.chunk_coord = coord
	if raw.is_empty():
		return data

	data.biome_type = int(raw.get("biome_type", 0)) as GameEnums.BiomeType
	data.poi_id = StringName(String(raw.get("poi_id", "")))
	var buildables_raw: Variant = raw.get("placed_buildables", {})
	if buildables_raw is Dictionary:
		data.placed_buildables = (buildables_raw as Dictionary).duplicate(true)

	var removed_raw: Variant = raw.get("removed_prop_ids", [])
	if removed_raw is Array:
		for item: Variant in (removed_raw as Array):
			data.removed_prop_ids.append(String(item))

	var containers_raw: Variant = raw.get("container_states", {})
	if containers_raw is Dictionary:
		data.container_states = (containers_raw as Dictionary).duplicate(true)

	data.is_dirty = true
	return data
