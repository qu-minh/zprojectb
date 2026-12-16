extends SceneTree
## Builds the 240x180 tile (3840x2880 px) Multi-Region Zombie Survival World Map
## inspired by Coastal Metropolis, Quarantine Suburbs, Broken Bridge Bay/Port/Airport,
## Volcanic Basin & Nuclear Industrial Complex, Frozen Arctic Frontier, and Desert Prison Wasteland.
## Also generates assets/art/ui/world_minimap.png for the in-game [M] World Map overlay.
## Run via: godot_console.exe --headless --path . --script res://tools/build_mega_city_map.gd

const MAP_W: int = 240
const MAP_H: int = 180
const SRC_GREEN: int = 0
const SRC_DARK_GREEN: int = 1
const SRC_WASTELAND: int = 2
const SRC_BRICK: int = 3
const SRC_IRON_FENCE: int = 4
const SRC_WIRE_FENCE: int = 8
const SRC_CUSTOM: int = 9

# Custom tileset coordinates (source 9)
const T_DEEP_SEA := Vector2i(0, 0)
const T_SHALLOW_SEA := Vector2i(1, 0)
const T_ARCTIC_SEA := Vector2i(2, 0)
const T_BEACH := Vector2i(3, 0)
const T_BEACH_VAR := Vector2i(4, 0)
const T_PIER_H := Vector2i(5, 0)
const T_PIER_V := Vector2i(6, 0)
const T_QUAY := Vector2i(7, 0)

const T_SNOW := Vector2i(0, 1)
const T_SNOW_VAR := Vector2i(1, 1)
const T_SNOW_ROAD := Vector2i(2, 1)
const T_ICE := Vector2i(3, 1)
const T_SNOW_CLIFF := Vector2i(4, 1)
const T_SNOW_PEAK := Vector2i(5, 1)

const T_DESERT := Vector2i(0, 2)
const T_DESERT_VAR := Vector2i(1, 2)
const T_DIRT_ROAD := Vector2i(2, 2)
const T_DESERT_CLIFF := Vector2i(3, 2)
const T_OASIS := Vector2i(4, 2)

const T_BASALT := Vector2i(0, 3)
const T_MAGMA_CRACK := Vector2i(1, 3)
const T_LAVA := Vector2i(2, 3)
const T_QUARRY := Vector2i(3, 3)
const T_INDUSTRIAL := Vector2i(4, 3)
const T_HAZARD := Vector2i(5, 3)

const T_ASPHALT := Vector2i(0, 4)
const T_ROAD_H := Vector2i(1, 4)
const T_ROAD_V := Vector2i(2, 4)
const T_CROSS_H := Vector2i(3, 4)
const T_CROSS_V := Vector2i(4, 4)
const T_RUNWAY := Vector2i(5, 4)
const T_RUNWAY_END := Vector2i(6, 4)
const T_RAIL_H := Vector2i(7, 4)
const T_RAIL_V := Vector2i(8, 4)
const T_BRIDGE := Vector2i(9, 4)
const T_BRIDGE_BROKEN := Vector2i(10, 4)
const T_TURF_A := Vector2i(11, 4)
const T_TURF_B := Vector2i(12, 4)
const T_TURF_LINE_H := Vector2i(13, 4)
const T_TURF_LINE_V := Vector2i(14, 4)
const T_STANDS := Vector2i(15, 4)

const T_QWALL_H := Vector2i(0, 5)
const T_QWALL_V := Vector2i(1, 5)
const T_QWALL_CORNER := Vector2i(2, 5)
const T_GATE_FLOOR := Vector2i(3, 5)
const T_SIDEWALK := Vector2i(4, 5)
const T_LAWN := Vector2i(5, 5)

var _rng := RandomNumberGenerator.new()
var _minimap := Image.create_empty(MAP_W, MAP_H, false, Image.FORMAT_RGBA8)
var _tex_cache: Dictionary = {}


func _init() -> void:
	_rng.seed = 20261216
	var tileset: TileSet = load("res://assets/art/tiles/world_tileset.tres") as TileSet
	if tileset == null:
		push_error("Missing world_tileset.tres")
		quit(1)
		return

	var map_root := Node2D.new()
	map_root.name = "ZombieWorldMap"

	var terrain := TileMapLayer.new()
	terrain.name = "TerrainLayer"
	terrain.tile_set = tileset
	terrain.z_index = -10
	map_root.add_child(terrain)
	terrain.owner = map_root

	var roads := TileMapLayer.new()
	roads.name = "RoadAndRailLayer"
	roads.tile_set = tileset
	roads.z_index = -5
	roads.collision_enabled = false
	map_root.add_child(roads)
	roads.owner = map_root

	var walls := TileMapLayer.new()
	walls.name = "WallsAndFencesLayer"
	walls.tile_set = tileset
	walls.z_index = -1
	map_root.add_child(walls)
	walls.owner = map_root

	var regions := Node2D.new()
	regions.name = "Regions"
	regions.y_sort_enabled = true
	map_root.add_child(regions)
	regions.owner = map_root

	var r_arctic := _make_region_folder(regions, map_root, "ArcticFrontier")
	var r_volcanic := _make_region_folder(regions, map_root, "VolcanicIndustrial")
	var r_bay := _make_region_folder(regions, map_root, "BayPortAirport")
	var r_downtown := _make_region_folder(regions, map_root, "DowntownMetropolis")
	var r_suburbs := _make_region_folder(regions, map_root, "QuarantineSuburbs")
	var r_desert := _make_region_folder(regions, map_root, "DesertWasteland")

	# 1. Paint base continent & 6 biome territories
	_paint_base_biomes(terrain)

	# 2. Carve Stadium, Industrial Floors, Harbor Quays, Airport Tarmac, Suburbs, Quarry & Lava
	_paint_district_grounds(terrain)

	# 3. Paint Highway Network, Broken Bridge, Runways, and Railroads
	_paint_roads_and_rails(terrain, roads)

	# 4. Paint Quarantine Walls, Prison Fortress Walls, Industrial Wire Fences, and Ruin Brick Walls
	_paint_fortifications(walls)

	# 5. Populate all 6 regions with landmarks, buildings, vehicles, containers, trees & props
	_populate_arctic(r_arctic, map_root)
	_populate_volcanic_and_industrial(r_volcanic, map_root)
	_populate_bay_port_airport(r_bay, map_root)
	_populate_downtown(r_downtown, map_root)
	_populate_quarantine_suburbs(r_suburbs, map_root)
	_populate_desert_and_prison(r_desert, map_root)

	# 6. Place PlayerSpawn safely inside Quarantine Suburbs Military Safe Zone Courtyard
	var spawn := Marker2D.new()
	spawn.name = "PlayerSpawn"
	spawn.position = Vector2(180 * 16 + 8, 90 * 16 + 8) # (2888, 1448)
	map_root.add_child(spawn)
	spawn.owner = map_root

	# 7. Save tactical minimap image directly matching the painted map
	_bake_minimap_from_layers(terrain, roads, walls)
	_minimap.save_png("res://assets/art/ui/world_minimap.png")

	# 8. Save standalone editable map scene
	var packed := PackedScene.new()
	var pack_err: Error = packed.pack(map_root)
	if pack_err != OK:
		push_error("Failed to pack zombie_world_map.tscn (err=%d)" % pack_err)
		quit(1)
		return

	var save_path: String = "res://src/world/maps/zombie_world_map.tscn"
	var save_err: Error = ResourceSaver.save(packed, save_path)
	map_root.free()
	if save_err != OK:
		push_error("Failed to save zombie_world_map.tscn (err=%d)" % save_err)
		quit(1)
		return

	print("[MEGA CITY MAP] Built 240x180 multi-city map at %s + world_minimap.png." % save_path)
	quit(0)


func _make_region_folder(parent: Node, scene_owner: Node, folder_name: String) -> Node2D:
	var n := Node2D.new()
	n.name = folder_name
	n.y_sort_enabled = true
	parent.add_child(n)
	n.owner = scene_owner
	return n


# ==============================================================================
# STEP 1: BASE CONTINENT, COASTLINES & 6 BIOMES
# ==============================================================================

func _paint_base_biomes(terrain: TileMapLayer) -> void:
	for y: int in range(MAP_H):
		for x: int in range(MAP_W):
			# Organic coastline along West edge (x < ~14) and North edge (y < ~10)
			var west_coast: float = 12.0 + sin(float(y) * 0.08) * 3.5 + cos(float(y) * 0.19) * 1.8
			var north_coast: float = 8.0 + sin(float(x) * 0.07) * 2.8
			var south_bay_coast: float = 173.0 + sin(float(x) * 0.09) * 2.5

			# Broken Bridge Bay carving inland around (X: 24..74, Y: 60..84)
			var bay_dx: float = (float(x) - 46.0) / 28.0
			var bay_dy: float = (float(y) - 72.0) / 13.0
			var in_bay: bool = (bay_dx * bay_dx + bay_dy * bay_dy) < 1.0

			# Channel opening bay to western sea
			var in_bay_channel: bool = (y >= 67 and y <= 78 and x <= 46)

			# Harbor cove around Seaport (X: 0..16, Y: 90..124)
			var in_harbor_water: bool = (x < 14 and y >= 88 and y <= 128)

			# Airport coastal peninsula south-west ocean
			var in_sw_ocean: bool = (y > south_bay_coast and x < 105)

			var is_arctic_zone: bool = (x < 76 and y < 56)
			var is_water: bool = (float(x) < west_coast) or (float(y) < north_coast and x < 138) or in_bay or in_bay_channel or in_harbor_water or in_sw_ocean
			var is_shallow: bool = (float(x) < west_coast + 2.5) or (float(y) < north_coast + 2.0 and x < 138) or ((bay_dx * bay_dx + bay_dy * bay_dy) < 1.18) or (y > south_bay_coast - 2.0 and x < 105)

			if is_water:
				if is_arctic_zone:
					terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_ARCTIC_SEA if _rng.randf() < 0.22 else T_DEEP_SEA)
				else:
					var deep: bool = (float(x) < west_coast - 3.5) or (float(y) < north_coast - 3.0 and x < 135) or ((bay_dx * bay_dx + bay_dy * bay_dy) < 0.65)
					terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_DEEP_SEA if deep else T_SHALLOW_SEA)
				continue

			# Sandy shoreline ring (except Arctic which is snowy coast)
			if is_shallow and not is_arctic_zone:
				terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_BEACH if _rng.randf() < 0.7 else T_BEACH_VAR)
				continue

			# Determine regional biome
			var wave: float = sin(float(x) * 0.09) * 3.0 + cos(float(y) * 0.08) * 3.0
			if float(x) < 76.0 + wave and float(y) < 55.0 + wave * 0.7:
				# REGION 4: Arctic Frontier
				terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_SNOW if _rng.randf() < 0.75 else T_SNOW_VAR)
			elif float(y) < 57.0 + wave * 0.6 and float(x) >= 76.0 + wave:
				if float(x) < 146.0 + wave:
					# REGION 2A: Volcanic Basin
					var vc_dist: float = Vector2(x - 112, y - 33).length()
					if vc_dist < 22.0:
						terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_MAGMA_CRACK if _rng.randf() < 0.35 else T_BASALT)
					else:
						terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_BASALT if _rng.randf() < 0.8 else T_MAGMA_CRACK)
				else:
					# REGION 2B: Industrial Nuclear Valley (Dark Forest / Bleak edges)
					var g_tile := Vector2i(0, 0) if _rng.randf() < 0.82 else Vector2i(5, 1)
					terrain.set_cell(Vector2i(x, y), SRC_DARK_GREEN, g_tile)
			elif float(y) >= 122.0 + wave * 0.6 and float(x) >= 118.0 + wave:
				# REGION 5: Scorched Desert Wasteland
				terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_DESERT if _rng.randf() < 0.75 else T_DESERT_VAR)
			elif float(x) >= 161.0 and float(y) >= 57.0 and float(y) < 122.0:
				# REGION 1B: Quarantine Suburbs (neat lawn grass)
				terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_LAWN)
			else:
				# REGION 1A & 3: Overgrown Coastal Metropolis & Bay Peninsula
				var r: float = _rng.randf()
				var tile := Vector2i(0, 0)
				if r < 0.14:
					tile = Vector2i(5, 1)
				elif r < 0.20:
					tile = Vector2i(3, 0)
				terrain.set_cell(Vector2i(x, y), SRC_GREEN, tile)


# ==============================================================================
# STEP 2: SPECIALIZED DISTRICT GROUNDS (PORT, AIRPORT, STADIUM, QUARRY, ETC.)
# ==============================================================================

func _paint_district_grounds(terrain: TileMapLayer) -> void:
	# Arctic snow mountain ridge separating North Airfield from South Bay Road
	for x: int in range(20, 62):
		for y: int in range(36, 42):
			if x >= 44 and x <= 50:
				continue # Mountain road pass!
			if (x + y) % 3 != 0:
				terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_SNOW_PEAK if y <= 38 else T_SNOW_CLIFF)

	# Arctic Airfield tarmac (X: 26..58, Y: 16..30)
	_fill_rect(terrain, 26, 16, 58, 30, SRC_CUSTOM, T_INDUSTRIAL)

	# Volcanic Lava Fissure River flowing from Volcano (112, 33) south & west
	for y: int in range(34, 52):
		var lx: int = 112 + int(sin(float(y) * 0.35) * 3.0)
		_fill_rect(terrain, lx - 1, y, lx + 1, y, SRC_CUSTOM, T_LAVA)
	# Open-Pit Quarry terraced rim (X: 84..96, Y: 36..46)
	_draw_rect_border(terrain, 84, 36, 96, 46, SRC_CUSTOM, T_QUARRY)
	_fill_rect(terrain, 85, 37, 95, 45, SRC_CUSTOM, T_DIRT_ROAD)
	_draw_rect_border(terrain, 87, 39, 93, 43, SRC_CUSTOM, T_QUARRY)

	# Nuclear Power Plant & Industrial Factory Concrete Compounds (NE)
	_fill_rect(terrain, 152, 12, 186, 40, SRC_CUSTOM, T_INDUSTRIAL)
	_fill_rect(terrain, 194, 14, 230, 44, SRC_CUSTOM, T_INDUSTRIAL)
	_fill_rect(terrain, 152, 40, 186, 40, SRC_CUSTOM, T_HAZARD)
	_fill_rect(terrain, 194, 44, 230, 44, SRC_CUSTOM, T_HAZARD)

	# Seaport Concrete Dockyard & Wooden Piers (X: 14..35, Y: 90..124)
	_fill_rect(terrain, 14, 90, 35, 124, SRC_CUSTOM, T_QUAY)
	_fill_rect(terrain, 6, 96, 14, 98, SRC_CUSTOM, T_PIER_H)
	_fill_rect(terrain, 6, 114, 14, 116, SRC_CUSTOM, T_PIER_H)

	# Coastal Airport Concrete Apron & Terminal Pad (X: 14..68, Y: 132..166)
	_fill_rect(terrain, 14, 132, 68, 166, SRC_CUSTOM, T_QUAY)

	# Downtown Metropolis Concrete Sidewalks (blocks between avenues)
	_fill_rect(terrain, 84, 62, 156, 104, SRC_CUSTOM, T_SIDEWALK)

	# City Football Stadium (X: 90..118, Y: 108..124)
	_fill_rect(terrain, 90, 108, 118, 124, SRC_CUSTOM, T_STANDS)
	for y: int in range(110, 123):
		for x: int in range(92, 117):
			var turf: Vector2i = T_TURF_A if ((x / 2) % 2 == 0) else T_TURF_B
			if x == 104:
				turf = T_TURF_LINE_V
			elif y == 110 or y == 122:
				turf = T_TURF_LINE_H
			terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, turf)

	# Quarantine Suburbs Military Courtyard & Residential Sidewalks
	_fill_rect(terrain, 164, 82, 192, 98, SRC_CUSTOM, T_QUAY)
	_fill_rect(terrain, 196, 66, 230, 114, SRC_CUSTOM, T_LAWN)

	# Desert Oases (2 lush blue water oases!)
	for oy: int in range(138, 145):
		for ox: int in range(132, 141):
			if Vector2(ox - 136, oy - 141).length() <= 3.6:
				terrain.set_cell(Vector2i(ox, oy), SRC_CUSTOM, T_OASIS)
	for oy: int in range(158, 165):
		for ox: int in range(130, 139):
			if Vector2(ox - 134, oy - 161).length() <= 3.5:
				terrain.set_cell(Vector2i(ox, oy), SRC_CUSTOM, T_OASIS)

	# Desert Sandstone Cliffs along Northern Desert Rim
	for x: int in range(160, 192):
		terrain.set_cell(Vector2i(x, 123), SRC_CUSTOM, T_DESERT_CLIFF)
		terrain.set_cell(Vector2i(x, 124), SRC_CUSTOM, T_DESERT_CLIFF)

	# Desert Prison Fortress Courtyard (X: 186..226, Y: 136..168)
	_fill_rect(terrain, 186, 136, 226, 168, SRC_CUSTOM, T_INDUSTRIAL)

	# Desert Oil Refinery Pad (X: 152..180, Y: 126..140)
	_fill_rect(terrain, 152, 126, 180, 140, SRC_CUSTOM, T_DIRT_ROAD)


# ==============================================================================
# STEP 3: HIGHWAYS, BROKEN BRIDGE, AIRPORT RUNWAYS & RAILROADS
# ==============================================================================

func _paint_roads_and_rails(terrain: TileMapLayer, roads: TileMapLayer) -> void:
	# 1. Grand East-West Highway (Y: 88..91) from X=36 to X=234 (passes through Quarantine Gate!)
	_paint_highway_h(roads, 36, 234, 88)

	# 2. Broken Bridge spanning Broken Bridge Bay (Y: 71..74, X: 22..82)
	for x: int in range(22, 82):
		if x >= 47 and x <= 53:
			# Shattered gap over water (impassable water stays on terrain!)
			if x == 47 or x == 53:
				for y: int in range(71, 75):
					terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_BRIDGE_BROKEN)
			continue
		for y: int in range(71, 75):
			terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_BRIDGE)
			roads.set_cell(Vector2i(x, y), SRC_CUSTOM, T_ROAD_H if y == 72 else T_ASPHALT)

	# 3. Main North-South Spine Highway (X: 122..125) from Industrial North (Y=18) -> Downtown -> Desert (Y=174)
	_paint_highway_v(roads, 18, 174, 122)

	# 4. Secondary Downtown Grid Streets (stop X=98 avenue at Y=104 so Stadium turf stays intact!)
	_paint_highway_h(roads, 80, 158, 66)
	_paint_highway_h(roads, 80, 158, 102)
	_paint_highway_v(roads, 60, 105, 98)
	_paint_highway_v(roads, 60, 126, 144)

	# 5. West Coastal Boulevard (X: 20..23) linking Arctic -> Lighthouse -> Bridge over Bay Mouth -> Seaport -> Airport
	_paint_highway_v(roads, 44, 144, 20)
	for y: int in range(65, 81):
		for x: int in range(20, 24):
			terrain.set_cell(Vector2i(x, y), SRC_CUSTOM, T_BRIDGE)
			roads.set_cell(Vector2i(x, y), SRC_CUSTOM, T_ROAD_V if x == 21 else T_ASPHALT)
	# Connect Seaport/Coastal Boulevard to East-West Highway at Y=88..91
	_paint_highway_h(roads, 20, 38, 88)
	# Arctic Snow Road connecting Airfield through Mountain Pass (X: 46..48, Y: 28..56)
	for y: int in range(28, 58):
		for x: int in range(46, 49):
			roads.set_cell(Vector2i(x, y), SRC_CUSTOM, T_SNOW_ROAD)
	_paint_highway_h(roads, 20, 122, 54) # Northern Bay Bypass around the Broken Bridge!

	# 6. Northern Industrial Highway (Y: 46..49, X: 122..234)
	_paint_highway_h(roads, 122, 234, 46)
	_paint_highway_v(roads, 14, 52, 188)

	# 7. Southern Desert Highway & Cloverleaf Crossroads (Y: 144..147, X: 64..186)
	_paint_highway_h(roads, 64, 186, 144)
	# Suburban residential grid roads (East)
	_paint_highway_v(roads, 64, 118, 198)
	_paint_highway_v(roads, 64, 118, 218)
	_paint_highway_h(roads, 196, 234, 72)
	_paint_highway_h(roads, 196, 234, 108)

	# 8. Airport Crossing Runways (X: 16..64 at Y=148..151, and Y: 134..164 at X=40..43)
	for x: int in range(16, 65):
		for y: int in range(148, 152):
			var t: Vector2i = T_RUNWAY_END if (x <= 18 or x >= 62) else (T_RUNWAY if y == 149 else T_ASPHALT)
			roads.set_cell(Vector2i(x, y), SRC_CUSTOM, t)
	for y: int in range(134, 165):
		for x: int in range(40, 44):
			roads.set_cell(Vector2i(x, y), SRC_CUSTOM, T_ASPHALT)

	# 9. Railroads: Southern Desert Freight Line (Y=132, X=126..238) + Arctic Rail Spur (Y=50, X=16..44)
	for x: int in range(126, 239):
		roads.set_cell(Vector2i(x, 132), SRC_CUSTOM, T_RAIL_H)
	for x: int in range(16, 46):
		roads.set_cell(Vector2i(x, 50), SRC_CUSTOM, T_RAIL_H)

	# Crosswalks at Downtown main intersection (122, 88)
	for y: int in range(88, 92):
		roads.set_cell(Vector2i(121, y), SRC_CUSTOM, T_CROSS_H)
		roads.set_cell(Vector2i(126, y), SRC_CUSTOM, T_CROSS_H)
	for x: int in range(122, 126):
		roads.set_cell(Vector2i(x, 87), SRC_CUSTOM, T_CROSS_V)
		roads.set_cell(Vector2i(x, 92), SRC_CUSTOM, T_CROSS_V)


func _paint_highway_h(roads: TileMapLayer, x0: int, x1: int, y_top: int) -> void:
	for x: int in range(x0, x1 + 1):
		for dy: int in range(4):
			var t: Vector2i = T_ROAD_H if (dy == 1 and (x % 2 == 0)) else T_ASPHALT
			roads.set_cell(Vector2i(x, y_top + dy), SRC_CUSTOM, t)


func _paint_highway_v(roads: TileMapLayer, y0: int, y1: int, x_left: int) -> void:
	for y: int in range(y0, y1 + 1):
		for dx: int in range(4):
			var t: Vector2i = T_ROAD_V if (dx == 1 and (y % 2 == 0)) else T_ASPHALT
			roads.set_cell(Vector2i(x_left + dx, y), SRC_CUSTOM, t)


# ==============================================================================
# STEP 4: FORTIFICATION WALLS, PRISON WALLS & INDUSTRIAL FENCES
# ==============================================================================

func _paint_fortifications(walls: TileMapLayer) -> void:
	# 1. Quarantine Fortress Concrete Wall protecting Suburbs (X=160, Y=60..120, gate open at Y=88..91)
	for y: int in range(60, 121):
		if y >= 88 and y <= 91:
			continue # Main Military Checkpoint Gate!
		walls.set_cell(Vector2i(160, y), SRC_CUSTOM, T_QWALL_CORNER if (y == 60 or y == 120 or y == 87 or y == 92) else T_QWALL_V)
	for x: int in range(160, 234):
		if x >= 198 and x <= 201:
			continue # North exit road
		walls.set_cell(Vector2i(x, 60), SRC_CUSTOM, T_QWALL_H)
		if x >= 198 and x <= 201:
			continue
		walls.set_cell(Vector2i(x, 120), SRC_CUSTOM, T_QWALL_H)

	# 2. Desert Prison Concrete Fortress (X: 186..226, Y: 136..168, west gate open at Y=144..147)
	_draw_rect_border_with_gate(walls, 186, 136, 226, 168, SRC_CUSTOM, T_QWALL_H, T_QWALL_V, T_QWALL_CORNER, "west", 144, 147)

	# 3. Wire Fence Perimeters around Nuclear Plant, Factory, and Arctic Airfield
	_draw_wire_fence_box(walls, 152, 12, 186, 40, 168, 171) # South gate open
	_draw_wire_fence_box(walls, 194, 14, 230, 44, 210, 213)
	_draw_wire_fence_box(walls, 26, 16, 58, 30, 46, 48)

	# 4. Crumbling Brick Walls along Downtown blocks (source 3: Brick-Wall_TileSet)
	for x: int in range(86, 95):
		walls.set_cell(Vector2i(x, 76), SRC_BRICK, Vector2i(1, 0))
	for x: int in range(132, 141):
		walls.set_cell(Vector2i(x, 78), SRC_BRICK, Vector2i(1, 0))


func _draw_rect_border_with_gate(
	layer: TileMapLayer,
	x0: int, y0: int, x1: int, y1: int,
	src: int, th: Vector2i, tv: Vector2i, tc: Vector2i,
	gate_side: String, g0: int, g1: int
) -> void:
	for x: int in range(x0, x1 + 1):
		layer.set_cell(Vector2i(x, y0), src, tc if (x == x0 or x == x1) else th)
		layer.set_cell(Vector2i(x, y1), src, tc if (x == x0 or x == x1) else th)
	for y: int in range(y0 + 1, y1):
		if not (gate_side == "west" and y >= g0 and y <= g1):
			layer.set_cell(Vector2i(x0, y), src, tv)
		if not (gate_side == "east" and y >= g0 and y <= g1):
			layer.set_cell(Vector2i(x1, y), src, tv)


func _draw_wire_fence_box(layer: TileMapLayer, x0: int, y0: int, x1: int, y1: int, gate_x0: int, gate_x1: int) -> void:
	for x: int in range(x0, x1 + 1):
		layer.set_cell(Vector2i(x, y0), SRC_WIRE_FENCE, Vector2i(1, 0))
		if x < gate_x0 or x > gate_x1:
			layer.set_cell(Vector2i(x, y1), SRC_WIRE_FENCE, Vector2i(1, 0))
	for y: int in range(y0 + 1, y1):
		layer.set_cell(Vector2i(x0, y), SRC_WIRE_FENCE, Vector2i(0, 1))
		layer.set_cell(Vector2i(x1, y), SRC_WIRE_FENCE, Vector2i(0, 1))


# ==============================================================================
# STEP 5: POPULATE ALL 6 REGIONS WITH LANDMARKS, BUILDINGS, VEHICLES & NATURE
# ==============================================================================

func _populate_arctic(parent: Node2D, own: Node) -> void:
	_solid(parent, own, "OffshoreOilRig", "res://assets/art/objects/PixelCityPack/arctic/arctic_oil_rig.png", _t(8, 12), Vector2(72, 48), 1)
	_solid(parent, own, "ArcticHangar1", "res://assets/art/objects/PixelCityPack/arctic/arctic_hangar.png", _t(33, 21), Vector2(68, 36), 1)
	_solid(parent, own, "ArcticHangar2", "res://assets/art/objects/PixelCityPack/arctic/arctic_hangar.png", _t(33, 27), Vector2(68, 36), 1)
	_solid(parent, own, "ArcticRadarDome", "res://assets/art/objects/PixelCityPack/arctic/arctic_radar_dome.png", _t(53, 22), Vector2(46, 34), 1)
	_solid(parent, own, "ArcticCargoPlane", "res://assets/art/objects/PixelCityPack/city_port/passenger_airplane.png", _t(45, 23), Vector2(76, 36), 1)
	_solid(parent, own, "ArcticWatchtower", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_watchtower.png", _t(57, 17), Vector2(28, 22), 1)
	_solid(parent, own, "SnowCabin1", "res://assets/art/objects/PixelCityPack/arctic/snow_log_cabin.png", _t(65, 22), Vector2(54, 34), 1)
	_solid(parent, own, "SnowCabin2", "res://assets/art/objects/PixelCityPack/arctic/snow_log_cabin.png", _t(70, 26), Vector2(54, 34), 1)
	_solid(parent, own, "SnowCabin3", "res://assets/art/objects/PixelCityPack/arctic/snow_log_cabin.png", _t(22, 46), Vector2(54, 34), 1)
	_solid(parent, own, "ArcticCampTent", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_tent.png", _t(18, 47), Vector2(48, 28), 1)
	_prop(parent, own, "ArcticCampfire", "res://assets/art/objects/PixelCityPack/arctic/survivor_campfire.png", _t(20, 48))
	_solid(parent, own, "ArcticHumvee", "res://assets/art/objects/PixelCityPack/arctic/arctic_humvee.png", _t(47, 36), Vector2(48, 24), 16)
	_solid(parent, own, "SnowMountainPeak1", "res://assets/art/objects/PixelCityPack/arctic/snow_mountain_peak.png", _t(28, 38), Vector2(74, 42), 1)
	_solid(parent, own, "SnowMountainPeak2", "res://assets/art/objects/PixelCityPack/arctic/snow_mountain_peak.png", _t(39, 38), Vector2(74, 42), 1)
	_solid(parent, own, "SnowMountainPeak3", "res://assets/art/objects/PixelCityPack/arctic/snow_mountain_peak.png", _t(56, 38), Vector2(74, 42), 1)
	_prop(parent, own, "IceFloe1", "res://assets/art/objects/PixelCityPack/arctic/sea_ice_floe.png", _t(6, 28))
	_prop(parent, own, "IceFloe2", "res://assets/art/objects/PixelCityPack/arctic/sea_ice_floe.png", _t(9, 44))

	var pines: Array[Vector2i] = [
		Vector2i(18, 20), Vector2i(21, 25), Vector2i(17, 31), Vector2i(62, 16), Vector2i(69, 17),
		Vector2i(63, 33), Vector2i(71, 35), Vector2i(66, 44), Vector2i(58, 47), Vector2i(28, 45),
		Vector2i(33, 47), Vector2i(53, 45), Vector2i(19, 39), Vector2i(73, 48),
	]
	for i: int in range(pines.size()):
		_solid(parent, own, "SnowPine_%d" % i, "res://assets/art/objects/PixelCityPack/arctic/snow_pine_tree.png", _t(pines[i].x, pines[i].y), Vector2(20, 14), 1)


func _populate_volcanic_and_industrial(parent: Node2D, own: Node) -> void:
	# Volcano Caldera, Pylons, Radio Tower & Charred Trees
	_solid(parent, own, "VolcanoCrater", "res://assets/art/objects/PixelCityPack/industrial_volcano/volcano_active.png", _t(112, 31), Vector2(96, 56), 1)
	_solid(parent, own, "QuarryFactory", "res://assets/art/objects/PixelCityPack/industrial_volcano/industrial_factory.png", _t(101, 41), Vector2(88, 46), 1)
	_solid(parent, own, "VolcanoRadioTower", "res://assets/art/objects/PixelCityPack/industrial_volcano/radio_tower.png", _t(104, 34), Vector2(26, 20), 1)
	_solid(parent, own, "PowerPylon1", "res://assets/art/objects/PixelCityPack/industrial_volcano/power_pylon.png", _t(142, 22), Vector2(26, 20), 1)
	_solid(parent, own, "PowerPylon2", "res://assets/art/objects/PixelCityPack/industrial_volcano/power_pylon.png", _t(146, 36), Vector2(26, 20), 1)
	_solid(parent, own, "VolcanoWatchtower", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_watchtower.png", _t(81, 48), Vector2(28, 22), 1)
	_solid(parent, own, "VolcanoOutpostTent", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_tent.png", _t(136, 44), Vector2(48, 28), 1)

	var dead_trees: Array[Vector2i] = [
		Vector2i(84, 24), Vector2i(91, 20), Vector2i(98, 28), Vector2i(126, 22),
		Vector2i(132, 30), Vector2i(129, 41), Vector2i(99, 50), Vector2i(142, 28),
	]
	for i: int in range(dead_trees.size()):
		_solid(parent, own, "DeadTree_%d" % i, "res://assets/art/objects/PixelCityPack/industrial_volcano/charred_dead_tree.png", _t(dead_trees[i].x, dead_trees[i].y), Vector2(18, 12), 1)

	# Nuclear Power Plant (NE Left)
	_solid(parent, own, "CoolingTower1", "res://assets/art/objects/PixelCityPack/industrial_volcano/nuclear_cooling_tower.png", _t(161, 20), Vector2(68, 48), 1)
	_solid(parent, own, "CoolingTower2", "res://assets/art/objects/PixelCityPack/industrial_volcano/nuclear_cooling_tower.png", _t(175, 20), Vector2(68, 48), 1)
	_solid(parent, own, "ReactorHall", "res://assets/art/objects/PixelCityPack/industrial_volcano/industrial_factory.png", _t(169, 32), Vector2(88, 46), 1)
	_solid(parent, own, "PlantSilos", "res://assets/art/objects/PixelCityPack/industrial_volcano/fuel_silo_tanks.png", _t(158, 34), Vector2(64, 40), 1)

	# Heavy Industrial Factory Yard (NE Right)
	_solid(parent, own, "FactoryHallNorth", "res://assets/art/objects/PixelCityPack/industrial_volcano/industrial_factory.png", _t(207, 22), Vector2(88, 46), 1)
	_solid(parent, own, "FactoryHallEast", "res://assets/art/objects/PixelCityPack/industrial_volcano/industrial_factory.png", _t(221, 34), Vector2(88, 46), 1)
	_solid(parent, own, "FactoryContainer1", "res://assets/art/objects/Container/Container_7_Red_Horizontal.png", _t(201, 34), Vector2(44, 16), 1)
	_solid(parent, own, "FactoryContainer2", "res://assets/art/objects/Container/Container_11_Green_Horizontal.png", _t(201, 37), Vector2(44, 16), 1)
	_solid(parent, own, "IndustrialTruck1", "res://assets/art/objects/Vehicles/Normal/Car_7_Truck/Car_7_Gray_Truck.png", _t(170, 47), Vector2(52, 20), 16)
	_solid(parent, own, "IndustrialTruck2", "res://assets/art/objects/Vehicles/Normal/Car_7_Truck/Car_7_Blue_Truck.png", _t(214, 48), Vector2(52, 20), 16)


func _populate_bay_port_airport(parent: Node2D, own: Node) -> void:
	# Coastal Cape Lighthouse
	_solid(parent, own, "BayLighthouse", "res://assets/art/objects/PixelCityPack/city_port/coastal_lighthouse.png", _t(18, 63), Vector2(30, 26), 1)

	# Docked Cargo Ship & Red Gantry Cranes at Seaport
	_solid(parent, own, "CargoShip1", "res://assets/art/objects/PixelCityPack/city_port/cargo_ship.png", _t(9, 105), Vector2(104, 46), 1)
	_solid(parent, own, "PortCrane1", "res://assets/art/objects/PixelCityPack/city_port/port_gantry_crane.png", _t(17, 96), Vector2(56, 48), 1)
	_solid(parent, own, "PortCrane2", "res://assets/art/objects/PixelCityPack/city_port/port_gantry_crane.png", _t(17, 114), Vector2(56, 48), 1)

	# Shipping Container Yard
	var c_paths: Array[String] = [
		"res://assets/art/objects/Container/Container_7_Red_Horizontal.png",
		"res://assets/art/objects/Container/Container_11_Green_Horizontal.png",
		"res://assets/art/objects/Container/Container_3_Gray_Horizontal.png",
	]
	for row: int in range(4):
		for col: int in range(2):
			_solid(
				parent, own, "PortContainer_%d_%d" % [row, col],
				c_paths[(row + col) % c_paths.size()],
				_t(26 + col * 5, 95 + row * 6), Vector2(44, 16), 1
			)

	# Coastal Airport Landmarks
	_solid(parent, own, "AirportTerminal", "res://assets/art/objects/PixelCityPack/industrial_volcano/industrial_factory.png", _t(26, 138), Vector2(88, 46), 1)
	_solid(parent, own, "AirportHangar", "res://assets/art/objects/PixelCityPack/arctic/arctic_hangar.png", _t(56, 138), Vector2(68, 36), 1)
	_solid(parent, own, "AirportPlane1", "res://assets/art/objects/PixelCityPack/city_port/passenger_airplane.png", _t(27, 157), Vector2(76, 36), 1)
	_solid(parent, own, "AirportPlane2", "res://assets/art/objects/PixelCityPack/city_port/passenger_airplane.png", _t(53, 158), Vector2(76, 36), 1)
	_solid(parent, own, "AirportBus", "res://assets/art/objects/Vehicles/Normal/Car_8_Bus/Car_8_Blue_Bus.png", _t(38, 128), Vector2(54, 20), 16)


func _populate_downtown(parent: Node2D, own: Node) -> void:
	# High-Rise Skyscrapers & Ruined Brick Apartments around Downtown Avenues
	var towers: Array[Vector2i] = [
		Vector2i(90, 74), Vector2i(108, 74), Vector2i(115, 74), Vector2i(134, 74),
		Vector2i(151, 74), Vector2i(108, 96), Vector2i(134, 96), Vector2i(151, 96),
	]
	for i: int in range(towers.size()):
		var is_sky: bool = (i % 2 == 0)
		var path: String = "res://assets/art/objects/PixelCityPack/city_port/skyscraper_overgrown.png" if is_sky else "res://assets/art/objects/PixelCityPack/city_port/apartment_ruined.png"
		_solid(parent, own, "CityBuilding_%d" % i, path, _t(towers[i].x, towers[i].y), Vector2(64, 52), 1)

	# Iconic Oval City Stadium landmark!
	_solid(parent, own, "CityStadiumHero", "res://assets/art/objects/PixelCityPack/city_port/city_stadium.png", _t(104, 116), Vector2(118, 74), 1)

	# Additional northern & southern ruined city buildings
	_solid(parent, own, "CityRuinNorth1", "res://assets/art/objects/PixelCityPack/city_port/apartment_ruined.png", _t(90, 62), Vector2(60, 48), 1)
	_solid(parent, own, "CityRuinNorth2", "res://assets/art/objects/PixelCityPack/city_port/skyscraper_overgrown.png", _t(134, 61), Vector2(64, 52), 1)
	_solid(parent, own, "CityRuinSouth1", "res://assets/art/objects/PixelCityPack/city_port/apartment_ruined.png", _t(134, 114), Vector2(60, 48), 1)
	_solid(parent, own, "CityRuinSouth2", "res://assets/art/objects/PixelCityPack/city_port/apartment_ruined.png", _t(151, 114), Vector2(60, 48), 1)

	# Highway Traffic Pileup (Buses, Rusted Cars, Vans, Motorcycles!)
	_solid(parent, own, "DowntownBus1", "res://assets/art/objects/Vehicles/Normal/Car_8_Bus/Car_8_Orange_Bus.png", _t(114, 89), Vector2(54, 20), 16)
	_solid(parent, own, "DowntownCar1", "res://assets/art/objects/Vehicles/Rust/Car_1_Rust/Car_1_Rust_Red.png", _t(103, 90), Vector2(36, 18), 16)
	_solid(parent, own, "DowntownCar2", "res://assets/art/objects/Vehicles/Rust/Car_2_Rust_Upsidedown/Car_2_Rust_Blue_Upsidedown.png", _t(138, 89), Vector2(36, 18), 16)
	_solid(parent, own, "DowntownVan", "res://assets/art/objects/Vehicles/Normal/Car_3_Van/Car_3_Blue_Van.png", _t(123, 79), Vector2(40, 20), 16)
	_solid(parent, own, "DowntownCar3", "res://assets/art/objects/Vehicles/Rust/Car_1_Rust/Car_1_Rust_Yellow.png", _t(124, 108), Vector2(36, 18), 16)
	_prop(parent, own, "DowntownMoto", "res://assets/art/objects/Vehicles/Normal/Car_9_Motorcycle/Car_9_Blue_Motorcycle_Side.png", _t(148, 88))


func _populate_quarantine_suburbs(parent: Node2D, own: Node) -> void:
	# Military Watchtowers & Sandbag Checkpoints along Quarantine Wall
	_solid(parent, own, "QWatchtowerN", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_watchtower.png", _t(162, 64), Vector2(28, 22), 1)
	_solid(parent, own, "QWatchtowerGateN", "res://assets/art/objects/PixelCityPack/desert_prison/fortress_watchtower.png", _t(162, 85), Vector2(56, 44), 1)
	_solid(parent, own, "QWatchtowerGateS", "res://assets/art/objects/PixelCityPack/desert_prison/fortress_watchtower.png", _t(162, 94), Vector2(56, 44), 1)
	_solid(parent, own, "QWatchtowerS", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_watchtower.png", _t(162, 116), Vector2(28, 22), 1)
	_solid(parent, own, "SandbagN", "res://assets/art/objects/CustomLandmarks/sandbag_h.png", _t(165, 87), Vector2(28, 12), 1)
	_solid(parent, own, "SandbagS", "res://assets/art/objects/CustomLandmarks/sandbag_h.png", _t(165, 93), Vector2(28, 12), 1)

	# Military Safe Zone Base Camp (around PlayerSpawn at 180, 90)
	_solid(parent, own, "SafeTent1", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_tent.png", _t(174, 84), Vector2(48, 28), 1)
	_solid(parent, own, "SafeTent2", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_tent.png", _t(185, 84), Vector2(48, 28), 1)
	_solid(parent, own, "SafeContainer1", "res://assets/art/objects/Container/Container_11_Green_Horizontal.png", _t(174, 95), Vector2(44, 16), 1)
	_solid(parent, own, "SafeContainer2", "res://assets/art/objects/Container/Container_1_Gray_Vertical.png", _t(188, 95), Vector2(20, 42), 1)
	_prop(parent, own, "SafeCampfire", "res://assets/art/objects/PixelCityPack/arctic/survivor_campfire.png", _t(180, 86))
	_solid(parent, own, "SafeTruck", "res://assets/art/objects/Vehicles/Normal/Car_7_Truck/Car_7_Green_Truck.png", _t(171, 90), Vector2(52, 20), 16)

	# Neat Suburban Residential Neighborhood (Houses along avenues!)
	var houses: Array[Vector2i] = [
		Vector2i(205, 67), Vector2i(212, 67), Vector2i(225, 67),
		Vector2i(205, 80), Vector2i(212, 80), Vector2i(225, 80),
		Vector2i(205, 98), Vector2i(212, 98), Vector2i(225, 98),
		Vector2i(205, 114), Vector2i(225, 114),
	]
	for i: int in range(houses.size()):
		var h_path: String = "res://assets/art/objects/PixelCityPack/city_port/suburban_house_red.png" if (i % 2 == 0) else "res://assets/art/objects/PixelCityPack/city_port/suburban_house_blue.png"
		_solid(parent, own, "SuburbHouse_%d" % i, h_path, _t(houses[i].x, houses[i].y), Vector2(58, 42), 1)

	# Suburban parked cars & lush trees
	_solid(parent, own, "SuburbCar1", "res://assets/art/objects/Vehicles/Normal/Car_1/Car_1_Blue.png", _t(200, 79), Vector2(36, 18), 16)
	_solid(parent, own, "SuburbCar2", "res://assets/art/objects/Vehicles/Normal/Car_1/Car_1_Red.png", _t(220, 96), Vector2(36, 18), 16)

	var trees: Array[Vector2i] = [
		Vector2i(168, 67), Vector2i(175, 69), Vector2i(184, 68), Vector2i(192, 74),
		Vector2i(169, 107), Vector2i(178, 111), Vector2i(189, 108), Vector2i(232, 76), Vector2i(232, 100),
	]
	for i: int in range(trees.size()):
		var tp: String = "res://assets/art/objects/Nature/Green/Tree_5_Big_Green.png" if (i % 2 == 0) else "res://assets/art/objects/Nature/Green/Tree_3_Normal_Green.png"
		_solid(parent, own, "SuburbTree_%d" % i, tp, _t(trees[i].x, trees[i].y), Vector2(14, 10), 1)


func _populate_desert_and_prison(parent: Node2D, own: Node) -> void:
	# Oasis Palm Tree Clusters & Ancient Desert Ruins
	_solid(parent, own, "OasisPalmCluster1", "res://assets/art/objects/PixelCityPack/desert_prison/oasis_palm_cluster.png", _t(131, 138), Vector2(32, 22), 1)
	_solid(parent, own, "OasisPalmCluster2", "res://assets/art/objects/PixelCityPack/desert_prison/oasis_palm_cluster.png", _t(141, 141), Vector2(32, 22), 1)
	_solid(parent, own, "OasisPalmCluster3", "res://assets/art/objects/PixelCityPack/desert_prison/oasis_palm_cluster.png", _t(129, 160), Vector2(32, 22), 1)
	_solid(parent, own, "DesertRuins1", "res://assets/art/objects/PixelCityPack/desert_prison/desert_sandstone_ruins.png", _t(136, 171), Vector2(54, 34), 1)
	_solid(parent, own, "DesertRuins2", "res://assets/art/objects/PixelCityPack/desert_prison/desert_sandstone_ruins.png", _t(226, 127), Vector2(54, 34), 1)

	# Freight Locomotive on the Southern Desert Railroad!
	_solid(parent, own, "DesertFreightTrain", "res://assets/art/objects/PixelCityPack/desert_prison/freight_locomotive.png", _t(196, 131), Vector2(82, 30), 1)

	# Airplane Boneyard (SW Desert)
	_solid(parent, own, "WreckPlane1", "res://assets/art/objects/PixelCityPack/desert_prison/crashed_airplane_wreck.png", _t(148, 155), Vector2(76, 36), 1)
	_solid(parent, own, "WreckPlane2", "res://assets/art/objects/PixelCityPack/desert_prison/crashed_airplane_wreck.png", _t(162, 162), Vector2(76, 36), 1)
	_solid(parent, own, "WreckPlane3", "res://assets/art/objects/PixelCityPack/desert_prison/crashed_airplane_wreck.png", _t(152, 169), Vector2(76, 36), 1)

	# Desert Oil Refinery, Pumpjacks & Solar Farm
	_solid(parent, own, "DesertRefinery", "res://assets/art/objects/PixelCityPack/desert_prison/desert_oil_refinery.png", _t(160, 136), Vector2(84, 54), 1)
	_solid(parent, own, "OilPumpjack1", "res://assets/art/objects/PixelCityPack/desert_prison/oil_pumpjack.png", _t(148, 137), Vector2(46, 30), 1)
	_solid(parent, own, "OilPumpjack2", "res://assets/art/objects/PixelCityPack/desert_prison/oil_pumpjack.png", _t(172, 138), Vector2(46, 30), 1)
	_solid(parent, own, "DesertFuelSilos", "res://assets/art/objects/PixelCityPack/industrial_volcano/fuel_silo_tanks.png", _t(179, 137), Vector2(64, 40), 1)
	_solid(parent, own, "SolarArray1", "res://assets/art/objects/PixelCityPack/desert_prison/solar_panel_array.png", _t(231, 139), Vector2(56, 34), 1)
	_solid(parent, own, "SolarArray2", "res://assets/art/objects/PixelCityPack/desert_prison/solar_panel_array.png", _t(231, 146), Vector2(56, 34), 1)

	# Fortified Desert Prison / Military Compound (X: 186..226, Y: 136..168)
	_solid(parent, own, "PrisonMainBlock", "res://assets/art/objects/PixelCityPack/desert_prison/desert_prison_hq.png", _t(206, 146), Vector2(96, 56), 1)
	_solid(parent, own, "PrisonBarracks", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_tent.png", _t(216, 158), Vector2(48, 28), 1)
	_solid(parent, own, "PrisonSupplyTent", "res://assets/art/objects/PixelCityPack/industrial_volcano/military_tent.png", _t(204, 161), Vector2(48, 28), 1)
	_solid(parent, own, "PrisonTowerNW", "res://assets/art/objects/PixelCityPack/desert_prison/fortress_watchtower.png", _t(188, 138), Vector2(56, 44), 1)
	_solid(parent, own, "PrisonTowerNE", "res://assets/art/objects/PixelCityPack/desert_prison/fortress_watchtower.png", _t(224, 138), Vector2(56, 44), 1)
	_solid(parent, own, "PrisonTowerSW", "res://assets/art/objects/PixelCityPack/desert_prison/fortress_watchtower.png", _t(188, 166), Vector2(56, 44), 1)
	_solid(parent, own, "PrisonTowerSE", "res://assets/art/objects/PixelCityPack/desert_prison/fortress_watchtower.png", _t(224, 166), Vector2(56, 44), 1)
	_solid(parent, own, "PrisonTruck", "res://assets/art/objects/PixelCityPack/arctic/arctic_humvee.png", _t(196, 152), Vector2(48, 24), 16)
	_solid(parent, own, "PrisonSandbag1", "res://assets/art/objects/CustomLandmarks/sandbag_h.png", _t(183, 142), Vector2(28, 12), 1)
	_solid(parent, own, "PrisonSandbag2", "res://assets/art/objects/CustomLandmarks/sandbag_h.png", _t(183, 149), Vector2(28, 12), 1)


# ==============================================================================
# HELPERS & TACTICAL MINIMAP BAKER
# ==============================================================================

func _t(tx: int, ty: int) -> Vector2:
	return Vector2(float(tx * 16 + 8), float(ty * 16 + 8))


func _fill_rect(layer: TileMapLayer, x0: int, y0: int, x1: int, y1: int, src: int, atlas: Vector2i) -> void:
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			layer.set_cell(Vector2i(x, y), src, atlas)


func _draw_rect_border(layer: TileMapLayer, x0: int, y0: int, x1: int, y1: int, src: int, atlas: Vector2i) -> void:
	for x: int in range(x0, x1 + 1):
		layer.set_cell(Vector2i(x, y0), src, atlas)
		layer.set_cell(Vector2i(x, y1), src, atlas)
	for y: int in range(y0, y1 + 1):
		layer.set_cell(Vector2i(x0, y), src, atlas)
		layer.set_cell(Vector2i(x1, y), src, atlas)


func _load_tex(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) as Texture2D
	return _tex_cache[path] as Texture2D


func _prop(parent: Node, scene_owner: Node, node_name: String, tex_path: String, pos: Vector2) -> void:
	var spr := Sprite2D.new()
	spr.name = node_name
	spr.texture = _load_tex(tex_path)
	spr.position = pos
	parent.add_child(spr)
	spr.owner = scene_owner


func _solid(
	parent: Node, scene_owner: Node, node_name: String,
	tex_path: String, pos: Vector2, col_size: Vector2, layer_bits: int
) -> void:
	var body := StaticBody2D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = layer_bits
	body.collision_mask = 0
	parent.add_child(body)
	body.owner = scene_owner

	var spr := Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = _load_tex(tex_path)
	body.add_child(spr)
	spr.owner = scene_owner

	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = col_size
	col.shape = rect
	col.position = Vector2(0, 6)
	body.add_child(col)
	col.owner = scene_owner


func _bake_minimap_from_layers(terrain: TileMapLayer, roads: TileMapLayer, walls: TileMapLayer) -> void:
	for y: int in range(MAP_H):
		for x: int in range(MAP_W):
			var c := Color(0.28, 0.44, 0.28)
			var cell := Vector2i(x, y)
			var t_src: int = terrain.get_cell_source_id(cell)
			var t_atl: Vector2i = terrain.get_cell_atlas_coords(cell)
			if t_src == SRC_DARK_GREEN:
				c = Color(0.20, 0.32, 0.22)
			elif t_src == SRC_CUSTOM:
				if t_atl == T_DEEP_SEA:
					c = Color(0.12, 0.32, 0.50)
				elif t_atl == T_SHALLOW_SEA or t_atl == T_OASIS:
					c = Color(0.24, 0.54, 0.68)
				elif t_atl == T_ARCTIC_SEA:
					c = Color(0.32, 0.56, 0.72)
				elif t_atl == T_BEACH or t_atl == T_BEACH_VAR:
					c = Color(0.84, 0.76, 0.52)
				elif t_atl == T_SNOW or t_atl == T_SNOW_VAR:
					c = Color(0.88, 0.92, 0.96)
				elif t_atl == T_SNOW_CLIFF or t_atl == T_SNOW_PEAK:
					c = Color(0.62, 0.70, 0.78)
				elif t_atl == T_DESERT or t_atl == T_DESERT_VAR:
					c = Color(0.84, 0.70, 0.44)
				elif t_atl == T_DIRT_ROAD:
					c = Color(0.68, 0.52, 0.34)
				elif t_atl == T_PIER_H or t_atl == T_PIER_V:
					c = Color(0.54, 0.38, 0.24)
				elif t_atl == T_DESERT_CLIFF or t_atl == T_QUARRY:
					c = Color(0.62, 0.42, 0.26)
				elif t_atl == T_BASALT or t_atl == T_MAGMA_CRACK:
					c = Color(0.26, 0.22, 0.24)
				elif t_atl == T_LAVA:
					c = Color(0.96, 0.42, 0.12)
				elif t_atl == T_QUAY or t_atl == T_INDUSTRIAL or t_atl == T_SIDEWALK:
					c = Color(0.54, 0.54, 0.56)
				elif t_atl == T_TURF_A or t_atl == T_TURF_B or t_atl == T_TURF_LINE_H or t_atl == T_TURF_LINE_V:
					c = Color(0.26, 0.60, 0.28)
				elif t_atl == T_STANDS:
					c = Color(0.70, 0.30, 0.28)
				elif t_atl == T_LAWN:
					c = Color(0.36, 0.56, 0.34)
				elif t_atl == T_BRIDGE:
					c = Color(0.68, 0.30, 0.26)

			if roads.get_cell_source_id(cell) != -1:
				var r_atl: Vector2i = roads.get_cell_atlas_coords(cell)
				if r_atl == T_RAIL_H or r_atl == T_RAIL_V:
					c = Color(0.45, 0.36, 0.26)
				elif r_atl == T_RUNWAY or r_atl == T_RUNWAY_END:
					c = Color(0.70, 0.72, 0.74)
				else:
					c = Color(0.30, 0.31, 0.35)

			if walls.get_cell_source_id(cell) != -1:
				c = Color(0.88, 0.86, 0.78)

			_minimap.set_pixel(x, y, c)
