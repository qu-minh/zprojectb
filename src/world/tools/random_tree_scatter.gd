@tool
class_name RandomTreeScatter
extends TileMapLayer
## Editor tool attached to 4_TreesLayer that scatters biome-matched random trees across
## painted terrain in 1_TerrainLayer while avoiding roads, walls, buildings, and existing trees.

@export_group("Random Tree Generator")
## Fraction of eligible grass/ground tiles to receive a tree (0.04 - 0.08 looks natural).
@export_range(0.01, 0.25, 0.005) var tree_density: float = 0.055
## Minimum Manhattan/Chebyshev tile gap between any two trees so players can walk smoothly.
@export_range(1, 8) var min_spacing_tiles: int = 3
## Safe clear radius (in tiles) around PlayerSpawn / (0, 0).
@export_range(0, 15) var clear_radius_around_spawn: int = 5
## 0 = generate a fresh random seed every time; non-zero = reproducible layout.
@export var random_seed: int = 0
## If true, preserves all trees you already placed and only fills empty ground.
@export var keep_existing_trees: bool = true

@export_tool_button("Scatter Random Trees") var btn_scatter: Callable = scatter_random_trees
@export_tool_button("Clear All Trees") var btn_clear: Callable = clear_all_trees


func clear_all_trees() -> void:
	clear()
	print("[RandomTreeScatter] Cleared all tiles on %s." % name)


func scatter_random_trees() -> int:
	var map_root: Node = get_parent()
	if map_root == null:
		push_warning("RandomTreeScatter: must be a child of WorldMap.")
		return 0

	var terrain: TileMapLayer = map_root.get_node_or_null("1_TerrainLayer") as TileMapLayer
	if terrain == null:
		push_warning("RandomTreeScatter: sibling '1_TerrainLayer' not found.")
		return 0

	var blockers: Array[TileMapLayer] = []
	for layer_name: String in [
		"2_RoadsAndGroundDetailLayer",
		"3_WallsAndFencesLayer",
		"5_BushesAndRocksLayer",
		"6_StreetPropsLayer",
		"7_VehiclesLayer",
		"8_LandmarksLayer",
	]:
		var bl: TileMapLayer = map_root.get_node_or_null(layer_name) as TileMapLayer
		if bl != null:
			blockers.append(bl)

	var walls_layer: TileMapLayer = map_root.get_node_or_null("3_WallsAndFencesLayer") as TileMapLayer
	var spawn_tile := Vector2i.ZERO
	var spawn_node: Node2D = map_root.get_node_or_null("PlayerSpawn") as Node2D
	if spawn_node != null:
		spawn_tile = local_to_map(spawn_node.position)

	if not keep_existing_trees:
		clear()

	# Track occupied tree coordinates (including any trees the user already painted)
	var occupied: Dictionary = {}
	for existing: Vector2i in get_used_cells():
		occupied[existing] = true

	var rng := RandomNumberGenerator.new()
	if random_seed != 0:
		rng.seed = random_seed
	else:
		rng.randomize()

	var cells: Array[Vector2i] = terrain.get_used_cells()
	# Shuffle deterministically using rng so placement isn't biased to top-left
	for i: int in range(cells.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Vector2i = cells[i]
		cells[i] = cells[j]
		cells[j] = tmp

	var placed: int = 0
	for cell: Vector2i in cells:
		if occupied.has(cell):
			continue
		if cell.distance_to(spawn_tile) < float(clear_radius_around_spawn):
			continue
		if _is_blocked(cell, blockers, walls_layer):
			continue
		if _has_nearby_tree(cell, occupied, min_spacing_tiles):
			continue

		var pick: Dictionary = _pick_tree_for_terrain_cell(terrain, cell, rng)
		if pick.is_empty():
			continue

		var eff_density: float = tree_density * float(pick.get("density_mult", 1.0))
		if rng.randf() > eff_density:
			continue

		set_cell(cell, int(pick["source_id"]), pick["atlas"] as Vector2i)
		occupied[cell] = true
		placed += 1

	print("[RandomTreeScatter] Added %d random trees (total trees: %d)." % [placed, get_used_cells().size()])
	return placed


func _is_blocked(cell: Vector2i, blockers: Array[TileMapLayer], walls_layer: TileMapLayer) -> bool:
	for bl: TileMapLayer in blockers:
		if bl.get_cell_source_id(cell) != -1:
			return true
	# Keep a 1-tile clearance around buildings/walls so tree canopies don't clip roofs
	if walls_layer != null:
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				if walls_layer.get_cell_source_id(cell + Vector2i(dx, dy)) != -1:
					return true
	return false


func _has_nearby_tree(cell: Vector2i, occupied: Dictionary, radius: int) -> bool:
	for dy: int in range(-radius, radius + 1):
		for dx: int in range(-radius, radius + 1):
			if occupied.has(cell + Vector2i(dx, dy)):
				return true
	return false


func _pick_tree_for_terrain_cell(terrain: TileMapLayer, cell: Vector2i, rng: RandomNumberGenerator) -> Dictionary:
	var src: int = terrain.get_cell_source_id(cell)
	var atl: Vector2i = terrain.get_cell_atlas_coords(cell)

	# Sources 0 (Green), 1 (Dark-Green), 2 (Bleak-Yellow) from Background_*_TileSet.png
	if src == 0 or src == 1 or src == 2:
		# Skip road/asphalt/cobble/wood tiles (rows >= 7 or cobble/dirt columns 7..23 on row 0..5)
		if not _is_natural_grass_tile(atl):
			return {}
		var tree_src: int = src # Matches 4_TreesLayer sources 0=Green, 1=DarkGreen, 2=BleakYellow
		var tree_idx: int = rng.randi_range(0, 9) # 10 tree variants in 6-col atlas
		return {
			"source_id": tree_src,
			"atlas": Vector2i(tree_idx % 6, int(tree_idx / 6)),
			"density_mult": 1.0,
		}

	# Source 3 = custom_biomes_tileset.png
	if src == 3:
		if atl == Vector2i(0, 1) or atl == Vector2i(1, 1): # Arctic Snow
			return { "source_id": 6, "atlas": Vector2i(0, 0), "density_mult": 0.9 }
		if atl == Vector2i(0, 2) or atl == Vector2i(1, 2): # Desert Sand
			return { "source_id": 6, "atlas": Vector2i(1, 0), "density_mult": 0.25 }
		if atl == Vector2i(0, 3): # Volcanic Basalt
			return { "source_id": 6, "atlas": Vector2i(2, 0), "density_mult": 0.35 }
		if atl == Vector2i(5, 5): # Suburban Lawn
			var tree_idx: int = rng.randi_range(0, 9)
			return {
				"source_id": 0,
				"atlas": Vector2i(tree_idx % 6, int(tree_idx / 6)),
				"density_mult": 0.65,
			}

	return {}


func _is_natural_grass_tile(atl: Vector2i) -> bool:
	# Pure grass & grass-tuft tiles in Background_*_TileSet.png (excludes asphalt roads & dark soil)
	if atl == Vector2i(0, 0) or atl == Vector2i(2, 0) or atl == Vector2i(3, 0) or atl == Vector2i(5, 0):
		return true
	if atl == Vector2i(0, 1) or atl == Vector2i(2, 1) or atl == Vector2i(5, 1):
		return true
	if atl == Vector2i(0, 2) or atl == Vector2i(2, 2):
		return true
	return false
