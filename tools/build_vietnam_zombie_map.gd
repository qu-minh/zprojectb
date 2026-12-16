extends SceneTree
## Builds the expanded 288x192 tile (4608x3072 px) 7-Zone Zombie Survival World Map matching the
## user's Vietnamese world map layout: Greenfield, Rung Phia Bac, Blackwood, Central City,
## Riverside, Phong Thi Nghiem (Lab), and Dead Zone.
## Run via: godot_console.exe --headless --path . --script res://tools/build_vietnam_zombie_map.gd

const MAP_W: int = 288
const MAP_H: int = 192
const SCALE: float = 1.5

# 1_TerrainLayer sources: 0=Green, 1=DarkGreen, 2=BleakYellow, 3=CustomBiomes
const T_SHALLOW := Vector2i(1, 0)
const T_PIER_H := Vector2i(5, 0)
const T_PIER_V := Vector2i(6, 0)
const T_QUAY := Vector2i(7, 0)
const T_DIRT := Vector2i(2, 2)
const T_BASALT := Vector2i(0, 3)
const T_IND_CONCRETE := Vector2i(4, 3)
const T_BRIDGE := Vector2i(9, 4)
const T_SIDEWALK := Vector2i(4, 5)
const T_LAWN := Vector2i(5, 5)
const T_CLIFF := Vector2i(6, 5)
const T_CROPS := Vector2i(8, 5)
const T_TRAIL := Vector2i(9, 5)
const T_RIVER := Vector2i(10, 5)

# 2_RoadsAndGroundDetailLayer source 0 = custom_biomes_tileset
const R_ASPHALT := Vector2i(0, 4)
const R_DASH_H := Vector2i(1, 4)
const R_DASH_V := Vector2i(2, 4)
const R_CROSS_H := Vector2i(3, 4)
const R_CROSS_V := Vector2i(4, 4)

var _rng := RandomNumberGenerator.new()
var _minimap := Image.create_empty(MAP_W, MAP_H, false, Image.FORMAT_RGBA8)


func _s(v: int) -> int:
	return int(round(float(v) * SCALE))


func _sv(v: Vector2i) -> Vector2i:
	return Vector2i(_s(v.x), _s(v.y))


func _init() -> void:
	_rng.seed = 20261217

	var root := Node2D.new()
	root.name = "ZombieWorldMap"
	root.y_sort_enabled = true

	var terrain := _make_layer(root, "1_TerrainLayer", -10, false, true, "res://assets/art/tiles/palettes/terrain_tileset.tres")
	var detail := _make_layer(root, "2_RoadsAndGroundDetailLayer", -5, false, false, "res://assets/art/tiles/palettes/ground_detail_tileset.tres")
	var walls := _make_layer(root, "3_WallsAndFencesLayer", -1, false, true, "res://assets/art/tiles/palettes/walls_fences_tileset.tres")
	var trees := _make_layer(root, "4_TreesLayer", 0, true, true, "res://assets/art/tiles/palettes/trees_tileset.tres")
	trees.set_script(load("res://src/world/tools/random_tree_scatter.gd"))
	var bushes := _make_layer(root, "5_BushesAndRocksLayer", 0, true, true, "res://assets/art/tiles/palettes/bushes_rocks_tileset.tres")
	var props := _make_layer(root, "6_StreetPropsLayer", 0, true, true, "res://assets/art/tiles/palettes/street_props_tileset.tres")
	var vehicles := _make_layer(root, "7_VehiclesLayer", 0, true, true, "res://assets/art/tiles/palettes/vehicles_tileset.tres")
	var landmarks := _make_layer(root, "8_LandmarksLayer", 0, true, true, "res://assets/art/tiles/palettes/landmarks_tileset.tres")

	var custom_props := Node2D.new()
	custom_props.name = "CustomProps"
	custom_props.y_sort_enabled = true
	root.add_child(custom_props)
	custom_props.owner = root

	# 1. Base Biomes
	var water_cells: Dictionary = {}
	_paint_biomes(terrain)

	# 2. Scenic River, Northern Waterfall Stream & Southern Lake + Wooden Piers
	_paint_waterways(terrain, water_cells)

	# 3. District Pads
	_paint_districts(terrain, water_cells)

	# 4. Connected Paved Highway Network + 3 Bridges
	var road_cells: Dictionary = {}
	_paint_highways_and_bridges(terrain, detail, water_cells, road_cells)

	# 5. Wire Fences around Blackwood Military Base & Bio Research Lab
	_paint_fences(walls)

	# 6. Place ALL Iconic Landmarks on 8_LandmarksLayer
	var lm_spots: Array[Vector2i] = []
	_place_all_landmarks(landmarks, lm_spots)

	# 7. Place Vehicles & Containers across Highways, Bases & Dead Zone
	_place_vehicles_and_props(vehicles, props)

	# 8. Populate Natural Forest, Bushes, Rocks & Wildflowers
	_populate_nature(terrain, detail, walls, trees, bushes, water_cells, road_cells, lm_spots)

	# 9. PlayerSpawn in Greenfield right in front of MART Supermarket
	var spawn := Marker2D.new()
	spawn.name = "PlayerSpawn"
	var spawn_tile := _sv(Vector2i(52, 32)) # (78, 48) -> (1256, 776)
	spawn.position = Vector2(float(spawn_tile.x) * 16.0 + 8.0, float(spawn_tile.y) * 16.0 + 8.0)
	root.add_child(spawn)
	spawn.owner = root

	# 10. Bake matching 288x192 Tactical Minimap PNG
	_bake_minimap(terrain, detail, walls, trees)
	_minimap.save_png("res://assets/art/ui/world_minimap.png")

	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, "res://src/world/maps/zombie_world_map.tscn")
	root.free()
	print("[VIETNAM ZOMBIE MAP] Built 288x192 7-zone world map + world_minimap.png.")
	quit(0)


func _make_layer(
	parent: Node, node_name: String, z_idx: int, y_sort: bool, col_on: bool, ts_path: String
) -> TileMapLayer:
	var l := TileMapLayer.new()
	l.name = node_name
	l.z_index = z_idx
	l.y_sort_enabled = y_sort
	l.collision_enabled = col_on
	l.tile_set = load(ts_path) as TileSet
	parent.add_child(l)
	l.owner = parent
	return l


func _paint_biomes(terrain: TileMapLayer) -> void:
	for y in range(MAP_H):
		for x in range(MAP_W):
			var wave := sin(float(x) * 0.055) * 4.5 + cos(float(y) * 0.06) * 4.5
			# Dead Zone (Southeast industrial wasteland: X > 162, Y > 96)
			if float(x) > 162.0 + wave and float(y) > 96.0 + wave * 0.8:
				var r := _rng.randf()
				if r < 0.25:
					terrain.set_cell(Vector2i(x, y), 3, T_DIRT)
				elif r < 0.35:
					terrain.set_cell(Vector2i(x, y), 3, T_BASALT)
				else:
					terrain.set_cell(Vector2i(x, y), 2, Vector2i(0, 0) if r < 0.85 else Vector2i(5, 1))
			# Northern Pine Forest (Top Center: X 96..189, Y < 48)
			elif float(x) >= 96.0 + wave and float(x) <= 189.0 + wave and float(y) < 48.0 + wave * 0.6:
				terrain.set_cell(Vector2i(x, y), 1, Vector2i(0, 0) if _rng.randf() < 0.8 else Vector2i(5, 1))
			else:
				var r := _rng.randf()
				var atl := Vector2i(0, 0)
				if r < 0.14: atl = Vector2i(5, 1)
				elif r < 0.20: atl = Vector2i(3, 0)
				terrain.set_cell(Vector2i(x, y), 0, atl)


func _paint_waterways(terrain: TileMapLayer, water_cells: Dictionary) -> void:
	# Main River entering West (0, 66) -> curving SE -> (102, 105) -> (141, 129)
	for x in range(0, _s(100)):
		var cy: float
		if x < _s(34):
			cy = 66.0 + sin(float(x) * 0.08) * 3.5
		else:
			var t: float = float(x - _s(34)) / float(_s(66))
			cy = 67.5 + t * 66.0 + sin(float(x) * 0.068) * 4.2
		for dy in range(-3, 4):
			var cell := Vector2i(x, int(round(cy)) + dy)
			if cell.y >= 0 and cell.y < MAP_H:
				terrain.set_cell(cell, 3, T_RIVER)
				water_cells[cell] = true

	# River curving down from (147, 132) into Southern Lake (93, 162)
	for x in range(_s(58), _s(102)):
		var t: float = float(x - _s(58)) / float(_s(44))
		var cy: float = 162.0 - t * 30.0 + sin(float(x) * 0.095) * 3.5
		for dy in range(-3, 4):
			var cell := Vector2i(x, int(round(cy)) + dy)
			if cell.y >= 0 and cell.y < MAP_H:
				terrain.set_cell(cell, 3, T_RIVER)
				water_cells[cell] = true

	# Northern Waterfall & Stream feeding from Rung Phia Bac (177, 42) -> curving SW into Central/Dead Zone river
	for y in range(_s(28), _s(86)):
		var t: float = float(y - _s(28)) / float(_s(58))
		var cx: float = 177.0 - t * 30.0 + sin(float(y) * 0.10) * 4.5
		for dx in range(-2, 3):
			var cell := Vector2i(int(round(cx)) + dx, y)
			terrain.set_cell(cell, 3, T_RIVER)
			water_cells[cell] = true

	# Southern Lake at Riverside (X: 54..114, Y: 144..185)
	for y in range(_s(96), _s(123)):
		for x in range(_s(36), _s(76)):
			var d := Vector2((float(x) - 84.0) / 27.0, (float(y) - 163.5) / 18.0).length()
			if d < 1.0:
				var cell := Vector2i(x, y)
				terrain.set_cell(cell, 3, T_SHALLOW if d > 0.72 else T_RIVER)
				water_cells[cell] = true

	# Two Wooden Fishing Piers extending into Southern Lake from Riverside
	for y in range(_s(98), _s(106)):
		for dx in range(2):
			var c := Vector2i(_s(46) + dx, y)
			terrain.set_cell(c, 3, T_PIER_V)
			water_cells.erase(c)
	for x in range(_s(58), _s(66)):
		for dy in range(2):
			var c := Vector2i(x, _s(108) + dy)
			terrain.set_cell(c, 3, T_PIER_H)
			water_cells.erase(c)


func _paint_districts(terrain: TileMapLayer, water_cells: Dictionary) -> void:
	# Greenfield neat suburban lawns
	_fill_safe(terrain, water_cells, _s(24), _s(10), _s(68), _s(34), 3, T_LAWN)
	# Central City concrete urban sidewalks
	_fill_safe(terrain, water_cells, _s(66), _s(34), _s(122), _s(66), 3, T_SIDEWALK)
	# Blackwood Military Base concrete compound
	_fill_safe(terrain, water_cells, _s(128), _s(10), _s(168), _s(34), 3, T_IND_CONCRETE)
	# Research Lab high-security concrete compound
	_fill_safe(terrain, water_cells, _s(162), _s(42), _s(184), _s(60), 3, T_QUAY)
	# Dead Zone Industrial concrete pads
	_fill_safe(terrain, water_cells, _s(124), _s(72), _s(182), _s(114), 3, T_IND_CONCRETE)
	# Riverside Tilled Crop Fields
	for y in range(_s(74), _s(93)):
		for x in range(_s(12), _s(35)):
			if x == _s(23) or x == _s(23) + 1:
				terrain.set_cell(Vector2i(x, y), 3, T_TRAIL)
			elif not water_cells.has(Vector2i(x, y)):
				terrain.set_cell(Vector2i(x, y), 3, T_CROPS)


func _paint_highways_and_bridges(
	terrain: TileMapLayer, detail: TileMapLayer, water_cells: Dictionary, road_cells: Dictionary
) -> void:
	# 1. Greenfield West-East Avenue + drop south to Central City
	_road_h(terrain, detail, water_cells, road_cells, _s(26), _s(66), _s(22))
	_road_v(terrain, detail, water_cells, road_cells, _s(22), _s(38), _s(64))
	_road_h(terrain, detail, water_cells, road_cells, _s(64), _s(86), _s(36))
	_road_v(terrain, detail, water_cells, road_cells, _s(36), _s(66), _s(84))

	# 2. Greenfield -> West Bridge #1 -> Riverside Farm Loop
	_road_v(terrain, detail, water_cells, road_cells, _s(22), _s(36), _s(32))
	_road_h(terrain, detail, water_cells, road_cells, _s(28), _s(34), _s(36))
	_road_v(terrain, detail, water_cells, road_cells, _s(36), _s(80), _s(30)) # Crosses River at Bridge #1!
	_road_h(terrain, detail, water_cells, road_cells, _s(30), _s(68), _s(76))

	# 3. Central City Avenue Grid
	_road_h(terrain, detail, water_cells, road_cells, _s(66), _s(122), _s(62))
	_road_v(terrain, detail, water_cells, road_cells, _s(36), _s(66), _s(98))
	_road_h(terrain, detail, water_cells, road_cells, _s(66), _s(122), _s(46))

	# 4. Central City -> Bridge #2 -> Riverside
	_road_v(terrain, detail, water_cells, road_cells, _s(62), _s(78), _s(68))

	# 5. Central City -> East-North Highway -> Blackwood Military Base
	_road_h(terrain, detail, water_cells, road_cells, _s(122), _s(148), _s(46))
	_road_v(terrain, detail, water_cells, road_cells, _s(32), _s(48), _s(146))

	# 6. Branch East to Bio Research Lab
	_road_h(terrain, detail, water_cells, road_cells, _s(146), _s(164), _s(50))

	# 7. Highway South from Blackwood/Lab Road into Dead Zone Industrial Complex
	_road_v(terrain, detail, water_cells, road_cells, _s(48), _s(108), _s(146))
	_road_h(terrain, detail, water_cells, road_cells, _s(120), _s(178), _s(86))
	_road_h(terrain, detail, water_cells, road_cells, _s(124), _s(174), _s(106))

	# 8. Bridge #3 connecting Central City/Riverside South to Dead Zone
	_road_h(terrain, detail, water_cells, road_cells, _s(90), _s(124), _s(86))
	_road_v(terrain, detail, water_cells, road_cells, _s(64), _s(88), _s(92))

	# Crosswalks at Central City main intersection
	for dy in range(3):
		detail.set_cell(Vector2i(_s(98) - 1, _s(62) + dy), 0, R_CROSS_H)
		detail.set_cell(Vector2i(_s(98) + 3, _s(62) + dy), 0, R_CROSS_H)


func _road_h(
	terrain: TileMapLayer, detail: TileMapLayer, water_cells: Dictionary, road_cells: Dictionary,
	x0: int, x1: int, y_top: int
) -> void:
	for x in range(x0, x1 + 1):
		for dy in range(3):
			var cell := Vector2i(x, y_top + dy)
			if water_cells.has(cell):
				terrain.set_cell(cell, 3, T_BRIDGE)
				water_cells.erase(cell)
			detail.set_cell(cell, 0, R_DASH_H if (dy == 1 and x % 2 == 0) else R_ASPHALT)
			road_cells[cell] = true


func _road_v(
	terrain: TileMapLayer, detail: TileMapLayer, water_cells: Dictionary, road_cells: Dictionary,
	y0: int, y1: int, x_left: int
) -> void:
	for y in range(y0, y1 + 1):
		for dx in range(3):
			var cell := Vector2i(x_left + dx, y)
			if water_cells.has(cell):
				terrain.set_cell(cell, 3, T_BRIDGE)
				water_cells.erase(cell)
			detail.set_cell(cell, 0, R_DASH_V if (dx == 1 and y % 2 == 0) else R_ASPHALT)
			road_cells[cell] = true


func _paint_fences(walls: TileMapLayer) -> void:
	# Blackwood Military Base Wire Fence (South gate aligned with _s(146))
	_wire_box(walls, _s(128), _s(10), _s(168), _s(34), "south", _s(146) - 1, _s(146) + 3)
	# Bio Research Lab Wire Fence (West gate aligned with _s(50))
	_wire_box(walls, _s(162), _s(42), _s(184), _s(60), "west", _s(50) - 1, _s(50) + 3)


func _wire_box(
	walls: TileMapLayer, x0: int, y0: int, x1: int, y1: int, gate_side: String, g0: int, g1: int
) -> void:
	for x in range(x0, x1 + 1):
		walls.set_cell(Vector2i(x, y0), 2, Vector2i(1, 0))
		if not (gate_side == "south" and x >= g0 and x <= g1):
			walls.set_cell(Vector2i(x, y1), 2, Vector2i(1, 0))
	for y in range(y0 + 1, y1):
		if not (gate_side == "west" and y >= g0 and y <= g1):
			walls.set_cell(Vector2i(x0, y), 2, Vector2i(0, 1))
		walls.set_cell(Vector2i(x1, y), 2, Vector2i(0, 1))


func _place_all_landmarks(lm: TileMapLayer, spots: Array[Vector2i]) -> void:
	# 1. GREENFIELD — Khu dan cu + Sieu thi MART (expanded neighborhood)
	_put_lm(lm, spots, _sv(Vector2i(30, 16)), 0, Vector2i(3, 1)) # House Red
	_put_lm(lm, spots, _sv(Vector2i(40, 16)), 0, Vector2i(2, 1)) # House Blue
	_put_lm(lm, spots, _sv(Vector2i(50, 16)), 0, Vector2i(3, 1)) # House Red
	_put_lm(lm, spots, _sv(Vector2i(60, 16)), 0, Vector2i(2, 1)) # House Blue
	_put_lm(lm, spots, _sv(Vector2i(39, 29)), 0, Vector2i(2, 1)) # House Blue
	_put_lm(lm, spots, _sv(Vector2i(53, 29)), 5, Vector2i(0, 1)) # MART Supermarket!
	_put_lm(lm, spots, _sv(Vector2i(26, 28)), 0, Vector2i(3, 1)) # Extra West House

	# 2. RUNG PHIA BAC — Hidden Survivor Camp
	_put_lm(lm, spots, _sv(Vector2i(104, 15)), 4, Vector2i(2, 1)) # Wooden Shed Cabin
	_put_lm(lm, spots, _sv(Vector2i(110, 17)), 1, Vector2i(3, 0)) # Tent
	_put_lm(lm, spots, _sv(Vector2i(107, 19)), 2, Vector2i(3, 1)) # Campfire

	# 3. BLACKWOOD — Can cu quan su
	_put_lm(lm, spots, _sv(Vector2i(144, 18)), 3, Vector2i(2, 0)) # Military HQ
	_put_lm(lm, spots, _sv(Vector2i(159, 18)), 2, Vector2i(0, 0)) # Military Hangar
	_put_lm(lm, spots, _sv(Vector2i(133, 18)), 3, Vector2i(4, 0)) # Fortress Watchtower
	_put_lm(lm, spots, _sv(Vector2i(164, 28)), 1, Vector2i(4, 0)) # Guard Watchtower
	_put_lm(lm, spots, _sv(Vector2i(136, 28)), 1, Vector2i(3, 0)) # Military Tent
	_put_lm(lm, spots, _sv(Vector2i(155, 29)), 1, Vector2i(3, 0)) # Military Tent

	# 4. CENTRAL CITY — Trung tam thanh pho (Benh vien + Don Canh Sat + Nha cao tang)
	_put_lm(lm, spots, _sv(Vector2i(89, 57)), 5, Vector2i(1, 0)) # CITY HOSPITAL (+)
	_put_lm(lm, spots, _sv(Vector2i(110, 57)), 5, Vector2i(1, 1)) # POLICE STATION
	_put_lm(lm, spots, _sv(Vector2i(75, 42)), 0, Vector2i(1, 1)) # Skyscraper
	_put_lm(lm, spots, _sv(Vector2i(91, 41)), 0, Vector2i(0, 0)) # Ruined Apartment
	_put_lm(lm, spots, _sv(Vector2i(105, 40)), 0, Vector2i(1, 1)) # Skyscraper
	_put_lm(lm, spots, _sv(Vector2i(116, 42)), 0, Vector2i(0, 0)) # Ruined Apartment
	_put_lm(lm, spots, _sv(Vector2i(75, 57)), 0, Vector2i(0, 0)) # Ruined Apartment
	_put_lm(lm, spots, _sv(Vector2i(105, 52)), 0, Vector2i(1, 1)) # Extra Downtown Tower

	# 5. RIVERSIDE — Nong trai ven song
	_put_lm(lm, spots, _sv(Vector2i(45, 90)), 5, Vector2i(2, 1)) # Red Farm Barn
	_put_lm(lm, spots, _sv(Vector2i(24, 98)), 5, Vector2i(2, 0)) # Glass Greenhouse
	_put_lm(lm, spots, _sv(Vector2i(56, 84)), 4, Vector2i(1, 0)) # Wooden Farmhouse
	_put_lm(lm, spots, _sv(Vector2i(20, 68)), 4, Vector2i(2, 1)) # Wooden Shed
	_put_lm(lm, spots, _sv(Vector2i(10, 74)), 4, Vector2i(0, 0)) # Windmill
	_put_lm(lm, spots, _sv(Vector2i(38, 66)), 4, Vector2i(2, 0)) # Grain Silo
	_put_lm(lm, spots, _sv(Vector2i(55, 68)), 1, Vector2i(4, 0)) # Farm Lookout Tower

	# 6. PHONG THI NGHIEM — Bio Research Lab
	_put_lm(lm, spots, _sv(Vector2i(173, 51)), 5, Vector2i(0, 0)) # BIO RESEARCH LAB!

	# 7. DEAD ZONE — Khu cong nghiep hoang tan
	_put_lm(lm, spots, _sv(Vector2i(154, 78)), 3, Vector2i(1, 0)) # Oil Refinery
	_put_lm(lm, spots, _sv(Vector2i(136, 80)), 1, Vector2i(2, 0)) # Industrial Factory 1
	_put_lm(lm, spots, _sv(Vector2i(170, 82)), 1, Vector2i(2, 0)) # Industrial Factory 2
	_put_lm(lm, spots, _sv(Vector2i(176, 74)), 0, Vector2i(0, 1)) # Industrial Port Crane
	_put_lm(lm, spots, _sv(Vector2i(132, 98)), 0, Vector2i(0, 0)) # Ruined Warehouse
	_put_lm(lm, spots, _sv(Vector2i(156, 98)), 1, Vector2i(1, 0)) # Fuel Silos
	_put_lm(lm, spots, _sv(Vector2i(172, 98)), 1, Vector2i(0, 1)) # Cracked Cooling Tower
	_put_lm(lm, spots, _sv(Vector2i(162, 110)), 1, Vector2i(2, 1)) # Radio Tower

	# Rocky mountain accents on northern corners
	_put_lm(lm, spots, _sv(Vector2i(12, 10)), 4, Vector2i(1, 1))
	_put_lm(lm, spots, _sv(Vector2i(178, 12)), 4, Vector2i(1, 1))


func _put_lm(lm: TileMapLayer, spots: Array[Vector2i], cell: Vector2i, src: int, atl: Vector2i) -> void:
	lm.set_cell(cell, src, atl)
	spots.append(cell)


func _place_vehicles_and_props(vehicles: TileMapLayer, props: TileMapLayer) -> void:
	vehicles.set_cell(_sv(Vector2i(48, 25)), 0, Vector2i(0, 0)) # Greenfield car
	vehicles.set_cell(_sv(Vector2i(80, 63)), 1, Vector2i(2, 0)) # Central City rusted car
	vehicles.set_cell(_sv(Vector2i(104, 63)), 0, Vector2i(4, 3)) # Central City van/bus
	vehicles.set_cell(_sv(Vector2i(148, 28)), 3, Vector2i(0, 0)) # Blackwood Military Humvee!
	vehicles.set_cell(_sv(Vector2i(147, 88)), 1, Vector2i(5, 2)) # Dead Zone rusted truck
	vehicles.set_cell(_sv(Vector2i(147, 68)), 0, Vector2i(2, 1)) # Highway abandoned car
	# Containers in Blackwood & Dead Zone
	props.set_cell(_sv(Vector2i(138, 30)), 1, Vector2i(0, 0))
	props.set_cell(_sv(Vector2i(164, 92)), 1, Vector2i(2, 0))
	props.set_cell(_sv(Vector2i(168, 92)), 1, Vector2i(4, 0))


func _populate_nature(
	terrain: TileMapLayer, detail: TileMapLayer, walls: TileMapLayer,
	trees: TileMapLayer, bushes: TileMapLayer,
	water_cells: Dictionary, road_cells: Dictionary, lm_spots: Array[Vector2i]
) -> void:
	var placed: Dictionary = {}
	var spawn_tile := _sv(Vector2i(52, 32))
	for y in range(2, MAP_H - 2):
		for x in range(2, MAP_W - 2):
			var cell := Vector2i(x, y)
			if water_cells.has(cell) or road_cells.has(cell):
				continue
			if walls.get_cell_source_id(cell) != -1:
				continue
			var t_src := terrain.get_cell_source_id(cell)
			var t_atl := terrain.get_cell_atlas_coords(cell)
			if t_src == 3 and t_atl != T_LAWN:
				continue

			# Keep PlayerSpawn clear
			if cell.distance_to(spawn_tile) < 6.0:
				continue

			# Keep clear margin around every landmark building
			var near_lm := false
			for s in lm_spots:
				if cell.distance_to(s) < 6.5:
					near_lm = true
					break
			if near_lm:
				continue

			# Spacing check
			var near_t := false
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					if placed.has(cell + Vector2i(dx, dy)):
						near_t = true
						break
				if near_t:
					break

			var roll := _rng.randf()
			var density := 0.22 if t_src == 1 else (0.04 if t_src == 2 else 0.13)
			if not near_t and roll < density:
				if t_src == 2:
					trees.set_cell(cell, 6, Vector2i(2, 0)) # Dead charred trees in Dead Zone!
				else:
					var tidx := _rng.randi_range(0, 9)
					var tree_src := 1 if t_src == 1 else (1 if _rng.randf() < 0.28 else 0)
					trees.set_cell(cell, tree_src, Vector2i(tidx % 6, int(tidx / 6)))
				placed[cell] = true
			elif roll < density + 0.035 and t_src != 2:
				if _rng.randf() < 0.6:
					var bidx := _rng.randi_range(0, 5)
					bushes.set_cell(cell, 0, Vector2i(bidx % 6, int(bidx / 6)))
				else:
					var ridx := _rng.randi_range(0, 9)
					bushes.set_cell(cell, 1, Vector2i(ridx % 8, int(ridx / 8)))
			elif roll < density + 0.065 and t_src != 2:
				var gidx := _rng.randi_range(0, 14)
				detail.set_cell(cell, 4, Vector2i(gidx % 8, int(gidx / 8)))


func _fill_safe(
	terrain: TileMapLayer, water_cells: Dictionary,
	x0: int, y0: int, x1: int, y1: int, src: int, atl: Vector2i
) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var cell := Vector2i(x, y)
			if not water_cells.has(cell):
				terrain.set_cell(cell, src, atl)


func _bake_minimap(
	terrain: TileMapLayer, detail: TileMapLayer, walls: TileMapLayer, trees: TileMapLayer
) -> void:
	for y in range(MAP_H):
		for x in range(MAP_W):
			var cell := Vector2i(x, y)
			var c := Color(0.32, 0.50, 0.28)
			var src := terrain.get_cell_source_id(cell)
			var atl := terrain.get_cell_atlas_coords(cell)
			if src == 1:
				c = Color(0.18, 0.34, 0.20)
			elif src == 2:
				c = Color(0.46, 0.38, 0.28)
			elif src == 3:
				if atl == T_RIVER: c = Color(0.20, 0.52, 0.66)
				elif atl == T_SHALLOW: c = Color(0.30, 0.64, 0.76)
				elif atl == T_PIER_H or atl == T_PIER_V or atl == T_BRIDGE: c = Color(0.62, 0.48, 0.32)
				elif atl == T_CROPS: c = Color(0.44, 0.56, 0.24)
				elif atl == T_SIDEWALK or atl == T_QUAY: c = Color(0.56, 0.56, 0.58)
				elif atl == T_IND_CONCRETE: c = Color(0.44, 0.42, 0.44)
				elif atl == T_DIRT or atl == T_BASALT: c = Color(0.38, 0.30, 0.24)
				elif atl == T_LAWN: c = Color(0.38, 0.58, 0.34)
			if detail.get_cell_source_id(cell) == 0:
				c = Color(0.30, 0.32, 0.36)
			if trees.get_cell_source_id(cell) != -1:
				c = c.darkened(0.28)
			if walls.get_cell_source_id(cell) != -1:
				c = Color(0.86, 0.86, 0.78)
			_minimap.set_pixel(x, y, c)
