@tool
class_name WorldChunkManager
extends Node2D
## Streams open-world chunks dynamically around a target Node2D (Player) with frame-budgeted
## generation, hysteresis unload radius, dirty-chunk persistence, and live Godot Editor preview.

@export_group("Streaming")
## Uncheck this if you want to play purely on your handcrafted WorldMap / Custom Map without procedural chunks.
@export var enable_procedural_chunks: bool = true:
	set(value):
		enable_procedural_chunks = value
		_schedule_editor_preview()
@export var load_radius: int = GameConstants.DEFAULT_LOAD_RADIUS
@export var unload_radius: int = GameConstants.DEFAULT_UNLOAD_RADIUS
@export var biomes: Array[BiomeData] = []:
	set(value):
		biomes = value
		_schedule_editor_preview()
@export var pois: Array[POIData] = []:
	set(value):
		pois = value
		_schedule_editor_preview()

@export_group("Editor Preview")
@export var preview_in_editor: bool = true:
	set(value):
		preview_in_editor = value
		_schedule_editor_preview()
@export_range(0, 2) var editor_preview_radius: int = 1:
	set(value):
		editor_preview_radius = value
		_schedule_editor_preview()
@export var editor_preview_seed: int = 20260420:
	set(value):
		editor_preview_seed = value
		_schedule_editor_preview()
@export var show_chunk_grid_in_editor: bool = true:
	set(value):
		show_chunk_grid_in_editor = value
		_schedule_editor_preview()

var _world_seed: int = 0
var _target: Node2D = null
var _current_center_chunk: Vector2i = Vector2i(999999, 999999)
var _loaded_chunks: Dictionary = {} # Vector2i -> WorldChunk
var _pending_queue: Array[Vector2i] = []
var _biome_sampler: BiomeSampler = BiomeSampler.new()
var _poi_registry: POIRegistry = POIRegistry.new()
var _generator: ChunkGenerator = ChunkGenerator.new()
var _debug_visible: bool = false
var _editor_rebuild_queued: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		_rebuild_editor_preview()
		return
	var event_bus: Node = _get_autoload("EventBus")
	if event_bus != null:
		event_bus.connect(&"debug_overlay_toggled", _on_debug_overlay_toggled)


func _on_debug_overlay_toggled(is_visible: bool) -> void:
	_debug_visible = is_visible


func _get_autoload(autoload_name: String) -> Node:
	if Engine.is_editor_hint():
		return null
	return get_node_or_null("/root/" + autoload_name)


func _get_active_slot() -> String:
	var game_mgr: Node = _get_autoload("GameManager")
	if game_mgr != null:
		return String(game_mgr.get("active_save_slot"))
	return "slot_1"


func initialize(world_seed: int, streaming_target: Node2D) -> void:
	_world_seed = world_seed
	_target = streaming_target
	_biome_sampler.configure(world_seed, biomes)
	_poi_registry.configure(pois)
	clear_all_chunks()

	if enable_procedural_chunks and _target != null:
		_current_center_chunk = ChunkMath.world_to_chunk(_target.global_position)
		_load_initial_chunks(_current_center_chunk)

	var event_bus: Node = _get_autoload("EventBus")
	if event_bus != null:
		event_bus.emit_signal(&"world_initialized", _world_seed)


func _process(_delta: float) -> void:
	if Engine.is_editor_hint() or not enable_procedural_chunks or _target == null:
		return

	var new_chunk: Vector2i = ChunkMath.world_to_chunk(_target.global_position)
	if new_chunk != _current_center_chunk:
		var prev_chunk: Vector2i = _current_center_chunk
		_current_center_chunk = new_chunk
		_queue_chunks_around(_current_center_chunk)
		_unload_distant_chunks(_current_center_chunk)
		var event_bus: Node = _get_autoload("EventBus")
		if event_bus != null:
			event_bus.emit_signal(&"player_chunk_changed", new_chunk, prev_chunk)

	_process_pending_queue()


func get_loaded_chunk_count() -> int:
	return _loaded_chunks.size()


func get_chunk(coord: Vector2i) -> WorldChunk:
	return _loaded_chunks.get(coord, null) as WorldChunk


func get_current_biome_name() -> String:
	var chunk: WorldChunk = get_chunk(_current_center_chunk)
	if chunk != null and chunk.biome_data != null:
		return chunk.biome_data.display_name
	return "Unknown"


func get_current_poi_id() -> StringName:
	var chunk: WorldChunk = get_chunk(_current_center_chunk)
	if chunk != null and chunk.chunk_data != null:
		return chunk.chunk_data.poi_id
	return &""


func save_all_dirty_chunks() -> void:
	if Engine.is_editor_hint():
		return
	var save_mgr: Node = _get_autoload("SaveManager")
	if save_mgr == null:
		return
	var slot_name: String = _get_active_slot()
	for coord: Vector2i in _loaded_chunks.keys():
		var chunk: WorldChunk = _loaded_chunks[coord] as WorldChunk
		if chunk != null and chunk.chunk_data != null and chunk.chunk_data.is_dirty:
			save_mgr.call(&"save_chunk_delta", slot_name, coord, chunk.chunk_data.to_dict())
			chunk.chunk_data.is_dirty = false


func clear_all_chunks() -> void:
	save_all_dirty_chunks()
	for chunk: WorldChunk in _loaded_chunks.values():
		if is_instance_valid(chunk):
			chunk.queue_free()
	_loaded_chunks.clear()
	_pending_queue.clear()


func _schedule_editor_preview() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree() or _editor_rebuild_queued:
		return
	_editor_rebuild_queued = true
	call_deferred(&"_rebuild_editor_preview")


func _rebuild_editor_preview() -> void:
	_editor_rebuild_queued = false
	if not Engine.is_editor_hint():
		return

	for child: Node in get_children():
		child.queue_free()
	_loaded_chunks.clear()

	if not preview_in_editor or not enable_procedural_chunks or biomes.is_empty():
		return

	_biome_sampler.configure(editor_preview_seed, biomes)
	_poi_registry.configure(pois)

	for dy: int in range(-editor_preview_radius, editor_preview_radius + 1):
		for dx: int in range(-editor_preview_radius, editor_preview_radius + 1):
			var coord := Vector2i(dx, dy)
			var chunk: WorldChunk = _generator.build_chunk(
				coord,
				editor_preview_seed,
				_biome_sampler,
				_poi_registry,
				{},
				show_chunk_grid_in_editor
			)
			add_child(chunk)
			_loaded_chunks[coord] = chunk


func _load_initial_chunks(center: Vector2i) -> void:
	for dy: int in range(-load_radius, load_radius + 1):
		for dx: int in range(-load_radius, load_radius + 1):
			_spawn_chunk(center + Vector2i(dx, dy))


func _queue_chunks_around(center: Vector2i) -> void:
	for dy: int in range(-load_radius, load_radius + 1):
		for dx: int in range(-load_radius, load_radius + 1):
			var coord: Vector2i = center + Vector2i(dx, dy)
			if not _loaded_chunks.has(coord) and not _pending_queue.has(coord):
				_pending_queue.append(coord)

	_pending_queue.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(center) < b.distance_squared_to(center)
	)


func _process_pending_queue() -> void:
	var generated_this_frame: int = 0
	while not _pending_queue.is_empty() and generated_this_frame < GameConstants.MAX_CHUNKS_GENERATED_PER_FRAME:
		var coord: Vector2i = _pending_queue.pop_front() as Vector2i
		if _loaded_chunks.has(coord):
			continue
		if _chebyshev_distance(coord, _current_center_chunk) > unload_radius:
			continue
		_spawn_chunk(coord)
		generated_this_frame += 1


func _spawn_chunk(coord: Vector2i) -> void:
	var saved_delta: Dictionary = {}
	var save_mgr: Node = _get_autoload("SaveManager")
	if save_mgr != null:
		var loaded: Variant = save_mgr.call(&"load_chunk_delta", _get_active_slot(), coord)
		if loaded is Dictionary:
			saved_delta = loaded as Dictionary

	var chunk: WorldChunk = _generator.build_chunk(
		coord,
		_world_seed,
		_biome_sampler,
		_poi_registry,
		saved_delta,
		_debug_visible
	)
	add_child(chunk)
	_loaded_chunks[coord] = chunk

	var biome_type: GameEnums.BiomeType = chunk.chunk_data.biome_type if chunk.chunk_data != null else GameEnums.BiomeType.GRASSLAND
	var event_bus: Node = _get_autoload("EventBus")
	if event_bus != null:
		event_bus.emit_signal(&"chunk_loaded", coord, biome_type)
		if chunk.chunk_data != null and chunk.chunk_data.poi_id != &"":
			event_bus.emit_signal(&"poi_discovered", chunk.chunk_data.poi_id, coord)


func _unload_distant_chunks(center: Vector2i) -> void:
	var to_unload: Array[Vector2i] = []
	for coord: Vector2i in _loaded_chunks.keys():
		if _chebyshev_distance(coord, center) > unload_radius:
			to_unload.append(coord)

	var save_mgr: Node = _get_autoload("SaveManager")
	var event_bus: Node = _get_autoload("EventBus")
	var slot_name: String = _get_active_slot()

	for coord: Vector2i in to_unload:
		var chunk: WorldChunk = _loaded_chunks[coord] as WorldChunk
		_loaded_chunks.erase(coord)
		if chunk != null:
			if chunk.chunk_data != null and chunk.chunk_data.is_dirty and save_mgr != null:
				save_mgr.call(&"save_chunk_delta", slot_name, coord, chunk.chunk_data.to_dict())
			chunk.queue_free()
		if event_bus != null:
			event_bus.emit_signal(&"chunk_unloaded", coord)


func _chebyshev_distance(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))
