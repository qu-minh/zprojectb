class_name BuildingSystem
extends Node2D
## Handles 16x16 grid snapping, placement validation, and recording built structures into ChunkData.

signal build_mode_changed(is_active: bool)

@export var chunk_manager: WorldChunkManager = null

var is_build_mode_active: bool = false
var selected_buildable: BuildableData = null


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"build_mode_toggle"):
		toggle_build_mode()


func toggle_build_mode() -> void:
	is_build_mode_active = not is_build_mode_active
	build_mode_changed.emit(is_build_mode_active)
	EventBus.build_mode_toggled.emit(is_build_mode_active)


func snap_world_to_grid(world_pos: Vector2) -> Vector2:
	var tile: Vector2i = ChunkMath.world_to_tile(world_pos)
	return ChunkMath.tile_to_world_center(tile)


## Places a buildable into the owning WorldChunk and marks that chunk dirty for SaveManager.
func try_place_buildable(buildable: BuildableData, world_pos: Vector2) -> bool:
	if buildable == null or chunk_manager == null:
		return false

	var global_tile: Vector2i = ChunkMath.world_to_tile(world_pos)
	var chunk_coord: Vector2i = ChunkMath.world_to_chunk(world_pos)
	var chunk: WorldChunk = chunk_manager.get_chunk(chunk_coord)
	if chunk == null or chunk.chunk_data == null:
		return false

	var local_tile: Vector2i = ChunkMath.global_tile_to_local(global_tile)
	var tile_key: String = "%d_%d" % [local_tile.x, local_tile.y]
	if chunk.chunk_data.placed_buildables.has(tile_key):
		return false

	chunk.chunk_data.placed_buildables[tile_key] = {
		"buildable_id": String(buildable.id),
		"hp": buildable.max_health,
	}
	chunk.chunk_data.mark_dirty()

	if buildable.buildable_scene != null:
		var instance: Node = buildable.buildable_scene.instantiate()
		if instance is Node2D:
			var obj := instance as Node2D
			obj.global_position = ChunkMath.tile_to_world_center(global_tile)
			chunk.add_world_object(obj)

	EventBus.buildable_placed.emit(buildable.id, global_tile)
	return true
