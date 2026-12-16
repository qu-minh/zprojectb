@tool
class_name ChunkMath
extends RefCounted
## Pure coordinate conversion and deterministic hashing helpers for open-world chunks.


## Converts a world pixel position into global tile coordinates.
static func world_to_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(
		floori(world_pos.x / float(GameConstants.TILE_SIZE)),
		floori(world_pos.y / float(GameConstants.TILE_SIZE))
	)


## Converts global tile coordinates into the center pixel position of that tile.
static func tile_to_world_center(tile_coord: Vector2i) -> Vector2:
	var half: float = float(GameConstants.TILE_SIZE) * 0.5
	return Vector2(
		float(tile_coord.x * GameConstants.TILE_SIZE) + half,
		float(tile_coord.y * GameConstants.TILE_SIZE) + half
	)


## Converts a world pixel position into chunk grid coordinates.
static func world_to_chunk(world_pos: Vector2) -> Vector2i:
	return Vector2i(
		floori(world_pos.x / float(GameConstants.CHUNK_SIZE_PX)),
		floori(world_pos.y / float(GameConstants.CHUNK_SIZE_PX))
	)


## Converts chunk coordinates into the top-left pixel origin of that chunk.
static func chunk_to_world_origin(chunk_coord: Vector2i) -> Vector2:
	return Vector2(
		float(chunk_coord.x * GameConstants.CHUNK_SIZE_PX),
		float(chunk_coord.y * GameConstants.CHUNK_SIZE_PX)
	)


## Converts global tile coordinates into local [0..CHUNK_SIZE_TILES-1] coordinates inside its chunk.
static func global_tile_to_local(global_tile: Vector2i) -> Vector2i:
	return Vector2i(
		posmod(global_tile.x, GameConstants.CHUNK_SIZE_TILES),
		posmod(global_tile.y, GameConstants.CHUNK_SIZE_TILES)
	)


## Returns a stable filesystem-safe key string for a chunk coordinate.
static func chunk_key(chunk_coord: Vector2i) -> String:
	return "%d_%d" % [chunk_coord.x, chunk_coord.y]


## Computes a deterministic per-chunk RNG seed from the world seed and chunk coordinates.
static func hash_chunk_seed(world_seed: int, chunk_coord: Vector2i) -> int:
	var h: int = world_seed
	h = (h * 73856093) ^ (chunk_coord.x * 19349663) ^ (chunk_coord.y * 83492791)
	return h
