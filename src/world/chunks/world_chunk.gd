@tool
class_name WorldChunk
extends Node2D
## Runtime & Editor-preview container representing one 32x32 tile (512x512 px) open-world chunk.

@onready var ground_tile_map: TileMapLayer = $GroundTileMapLayer
@onready var objects_root: Node2D = $ObjectsRoot
@onready var poi_root: Node2D = $POIRoot
@onready var debug_label: Label = $DebugLabel

var chunk_coord: Vector2i = Vector2i.ZERO
var biome_data: BiomeData = null
var chunk_data: ChunkData = null
var _tile_variations: PackedByteArray = PackedByteArray()
var _show_debug: bool = false


func _ready() -> void:
	if not Engine.is_editor_hint():
		var event_bus: Node = get_node_or_null("/root/EventBus")
		if event_bus != null:
			event_bus.connect(&"debug_overlay_toggled", _on_debug_overlay_toggled)
	_refresh_debug_visuals()


func setup(
	coord: Vector2i,
	biome: BiomeData,
	data: ChunkData,
	tile_variations: PackedByteArray,
	show_debug: bool = false
) -> void:
	chunk_coord = coord
	biome_data = biome
	chunk_data = data
	_tile_variations = tile_variations
	_show_debug = show_debug
	name = "Chunk_%s" % ChunkMath.chunk_key(coord)
	position = ChunkMath.chunk_to_world_origin(coord)

	_paint_ground_tiles()
	if is_node_ready():
		_refresh_debug_visuals()
	queue_redraw()


func attach_poi_instance(poi_instance: Node2D, poi_id: StringName) -> void:
	if poi_instance == null:
		return
	var target_poi_root: Node2D = poi_root if poi_root != null else (get_node("POIRoot") as Node2D)
	target_poi_root.add_child(poi_instance)
	if chunk_data != null:
		chunk_data.poi_id = poi_id
	if is_node_ready():
		_refresh_debug_visuals()


func add_world_object(obj: Node2D) -> void:
	if obj == null:
		return
	var target_objects_root: Node2D = objects_root if objects_root != null else (get_node("ObjectsRoot") as Node2D)
	target_objects_root.add_child(obj)


func _paint_ground_tiles() -> void:
	var layer: TileMapLayer = ground_tile_map if ground_tile_map != null else (get_node_or_null("GroundTileMapLayer") as TileMapLayer)
	if layer == null or layer.tile_set == null:
		return

	layer.clear()
	var source_id: int = _resolve_biome_source_id()
	var tiles: int = GameConstants.CHUNK_SIZE_TILES
	for ty: int in range(tiles):
		for tx: int in range(tiles):
			var idx: int = ty * tiles + tx
			var v: int = _tile_variations[idx] if idx < _tile_variations.size() else 0
			var atlas_coord := Vector2i(0, 0)
			if v == 1:
				atlas_coord = Vector2i(5, 1)
			elif v == 2:
				atlas_coord = Vector2i(3, 0)
			layer.set_cell(Vector2i(tx, ty), source_id, atlas_coord)


func _resolve_biome_source_id() -> int:
	if biome_data == null:
		return 0
	match biome_data.biome_type:
		GameEnums.BiomeType.DARK_FOREST:
			return 1
		GameEnums.BiomeType.BLEAK_WASTELAND:
			return 2
		_:
			return 0


func _on_debug_overlay_toggled(is_visible: bool) -> void:
	_show_debug = is_visible
	_refresh_debug_visuals()
	queue_redraw()


func _refresh_debug_visuals() -> void:
	var lbl: Label = debug_label if debug_label != null else (get_node_or_null("DebugLabel") as Label)
	if lbl == null:
		return
	lbl.visible = _show_debug
	var biome_name: String = biome_data.display_name if biome_data != null else "Unknown"
	var poi_suffix: String = ""
	if chunk_data != null and chunk_data.poi_id != &"":
		poi_suffix = "\nPOI: %s" % String(chunk_data.poi_id)
	lbl.text = "Chunk (%d, %d)\n%s%s" % [chunk_coord.x, chunk_coord.y, biome_name, poi_suffix]


func _draw() -> void:
	var size_px: float = float(GameConstants.CHUNK_SIZE_PX)
	if _show_debug:
		draw_rect(Rect2(Vector2.ZERO, Vector2(size_px, size_px)), Color(1.0, 0.9, 0.2, 0.55), false, 1.0)
