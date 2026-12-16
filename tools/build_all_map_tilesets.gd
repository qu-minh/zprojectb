extends SceneTree
## Scans assets/art/ and packs all static map-making assets into clean visual sprite-sheet atlases
## under res://assets/art/tiles/atlases/, then builds 8 specialized TileSet .tres palettes under
## res://assets/art/tiles/palettes/ with automatic Y-Sort trunk/base pivots and collisions.
##
## Usage (2-phase so Godot imports generated atlas PNGs cleanly):
##   Phase 1: godot_console.exe --headless --path . --script res://tools/build_all_map_tilesets.gd -- --pack-atlases
##   Import:  godot_console.exe --headless --path . --import --quit
##   Phase 2: godot_console.exe --headless --path . --script res://tools/build_all_map_tilesets.gd -- --build-tilesets

const ATLAS_DIR: String = "res://assets/art/tiles/atlases"
const PALETTE_DIR: String = "res://assets/art/tiles/palettes"
const MANIFEST_PATH: String = "res://assets/art/tiles/atlases/_atlas_meta.json"


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var do_pack: bool = args.has("--pack-atlases") or args.is_empty()
	var do_build: bool = args.has("--build-tilesets") or args.is_empty()

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ATLAS_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PALETTE_DIR))

	if do_pack:
		_pack_all_atlases()
	if do_build:
		_build_all_tilesets()

	quit(0)


# ==============================================================================
# PHASE 1: PACK ORGANIZED VISUAL ATLAS PNGs FROM ALL ASSETS IN assets/art/
# ==============================================================================

func _pack_all_atlases() -> void:
	var meta: Dictionary = {}

	# --- 4_TreesLayer groups (ALL 63+ trees across 7 biomes/seasons!) ---
	_pack_group(meta, "trees_1_green", _find_pngs("res://assets/art/objects/Nature/Green", "Tree"), 6)
	_pack_group(meta, "trees_2_dark_green", _find_pngs("res://assets/art/objects/Nature/Dark-Green", "Tree"), 6)
	_pack_group(meta, "trees_3_bleak_yellow", _find_pngs("res://assets/art/objects/Nature/Bleak-Yellow", "Tree"), 6)
	_pack_group(meta, "trees_4_autumn_orange", _find_pngs("res://assets/art/objects/Nature/Orange", "Tree"), 6)
	_pack_group(meta, "trees_5_autumn_red", _find_pngs("res://assets/art/objects/Nature/Red", "Tree"), 6)
	_pack_group(meta, "trees_6_autumn_yellow", _find_pngs("res://assets/art/objects/Nature/Yellow", "Tree"), 6)
	_pack_group(meta, "trees_7_special_biomes", [
		"res://assets/art/objects/PixelCityPack/arctic/snow_pine_tree.png",
		"res://assets/art/objects/PixelCityPack/desert_prison/oasis_palm_cluster.png",
		"res://assets/art/objects/PixelCityPack/industrial_volcano/charred_dead_tree.png",
	], 4)

	# --- 5_BushesAndRocksLayer groups ---
	var all_bushes: Array[String] = []
	for sub: String in ["Green", "Dark-Green", "Bleak-Yellow", "Orange", "Red", "Yellow"]:
		all_bushes.append_array(_find_pngs("res://assets/art/objects/Nature/" + sub, "Bush"))
	_pack_group(meta, "bushes_all_biomes", all_bushes, 6)

	var all_rocks: Array[String] = []
	all_rocks.append_array(_find_pngs("res://assets/art/objects/Nature/Green/Rocks", ""))
	all_rocks.append_array(_find_pngs("res://assets/art/objects/Nature/Dark-Green/Rocks", ""))
	all_rocks.append_array(_find_pngs("res://assets/art/objects/Nature/Bleak-Yellow/Rocks", ""))
	all_rocks.append_array(_find_pngs("res://assets/art/objects/Nature/Flowers_Mashrooms_Other-nature-stuff/Rocks", ""))
	_pack_group(meta, "rocks_all_biomes", all_rocks, 8)

	# --- 2_RoadsAndGroundDetailLayer decorative groups ---
	var flowers_mush: Array[String] = _find_pngs("res://assets/art/objects/Nature/Flowers_Mashrooms_Other-nature-stuff", "")
	_pack_group(meta, "ground_flowers_mushrooms", flowers_mush, 10)

	var grass_tufts: Array[String] = []
	for sub: String in ["Green", "Dark-Green", "Bleak-Yellow"]:
		grass_tufts.append_array(_find_pngs("res://assets/art/objects/Nature/" + sub, "Grass_"))
	_pack_group(meta, "ground_grass_tufts", grass_tufts, 8)

	# --- 3_WallsAndFencesLayer buildable walls/gates ---
	var buildables: Array[String] = []
	buildables.append_array(_find_pngs("res://assets/art/objects/Buildable/Wooden", ""))
	buildables.append_array(_find_pngs("res://assets/art/objects/Buildable/Reinforced", ""))
	_pack_group(meta, "walls_buildable_wood_reinforced", buildables, 8)

	# --- 6_StreetPropsLayer groups ---
	_pack_group(meta, "props_1_street_furniture", _find_pngs("res://assets/art/objects", ""), 10)
	_pack_group(meta, "props_2_containers", _find_pngs("res://assets/art/objects/Container", ""), 6)
	_pack_group(meta, "props_3_building_details", _find_pngs("res://assets/art/objects/Buildings", ""), 8)
	_pack_group(meta, "props_4_windows", _find_pngs("res://assets/art/objects/Windows", ""), 7)

	# --- 7_VehiclesLayer groups ---
	_pack_group(meta, "vehicles_1_normal", _find_pngs_recursive("res://assets/art/objects/Vehicles/Normal"), 8)
	_pack_group(meta, "vehicles_2_rust", _find_pngs_recursive("res://assets/art/objects/Vehicles/Rust"), 8)
	_pack_group(meta, "vehicles_3_overgrown", _find_pngs_recursive("res://assets/art/objects/Vehicles/Overgrown"), 10)
	_pack_group(meta, "vehicles_4_military_train", [
		"res://assets/art/objects/PixelCityPack/arctic/arctic_humvee.png",
		"res://assets/art/objects/PixelCityPack/desert_prison/freight_locomotive.png",
	], 4)

	# --- 8_LandmarksLayer groups (PixelCityPack hero structures!) ---
	_pack_group(meta, "landmarks_1_city_port", _find_pngs("res://assets/art/objects/PixelCityPack/city_port", ""), 5)
	_pack_group(meta, "landmarks_2_industrial_volcano", _find_pngs("res://assets/art/objects/PixelCityPack/industrial_volcano", ""), 5)
	_pack_group(meta, "landmarks_3_arctic", _find_pngs("res://assets/art/objects/PixelCityPack/arctic", ""), 5)
	_pack_group(meta, "landmarks_4_desert_prison", _find_pngs("res://assets/art/objects/PixelCityPack/desert_prison", ""), 5)
	_pack_group(meta, "landmarks_5_mountain_farm", _find_pngs("res://assets/art/objects/PixelCityPack/mountain_farm", ""), 3)
	_pack_group(meta, "landmarks_6_town_services", _find_pngs("res://assets/art/objects/PixelCityPack/town_services", ""), 3)

	var f: FileAccess = FileAccess.open(MANIFEST_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, "\t"))
	f.close()
	print("[PACK ATLASES] Packed %d grouped sprite atlases into %s." % [meta.size(), ATLAS_DIR])


func _pack_group(meta: Dictionary, group_name: String, paths: Array, cols: int) -> void:
	if paths.is_empty():
		return

	var images: Array[Image] = []
	var max_w: int = 16
	var max_h: int = 16
	for p: Variant in paths:
		var path_str: String = String(p)
		var img := Image.new()
		if img.load(ProjectSettings.globalize_path(path_str)) == OK:
			img.convert(Image.FORMAT_RGBA8)
			images.append(img)
			if img.get_width() > max_w:
				max_w = img.get_width()
			if img.get_height() > max_h:
				max_h = img.get_height()

	if images.is_empty():
		return

	var cell_w: int = max_w + (max_w % 2)
	var cell_h: int = max_h + (max_h % 2)
	var use_cols: int = mini(cols, images.size())
	var rows: int = int(ceil(float(images.size()) / float(use_cols)))

	var atlas := Image.create_empty(use_cols * cell_w, rows * cell_h, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))

	for i: int in range(images.size()):
		var img: Image = images[i]
		var cx: int = i % use_cols
		var cy: int = int(i / use_cols)
		# Bottom-center align inside cell so every item's ground/trunk base aligns cleanly for Y-Sort!
		var dst_x: int = cx * cell_w + int((cell_w - img.get_width()) / 2)
		var dst_y: int = cy * cell_h + (cell_h - img.get_height())
		atlas.blit_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i(dst_x, dst_y))

	var out_path: String = "%s/%s.png" % [ATLAS_DIR, group_name]
	atlas.save_png(ProjectSettings.globalize_path(out_path))
	meta[group_name] = {
		"path": out_path,
		"cell_w": cell_w,
		"cell_h": cell_h,
		"cols": use_cols,
		"count": images.size(),
	}


func _find_pngs(dir_res: String, prefix_filter: String) -> Array[String]:
	var results: Array[String] = []
	var da: DirAccess = DirAccess.open(dir_res)
	if da == null:
		return results
	da.list_dir_begin()
	var fname: String = da.get_next()
	while fname != "":
		if not da.current_is_dir() and fname.ends_with(".png"):
			if not fname.contains("-Sheet") and not fname.contains("Stepping-On"):
				if prefix_filter == "" or fname.begins_with(prefix_filter):
					results.append("%s/%s" % [dir_res, fname])
		fname = da.get_next()
	da.list_dir_end()
	results.sort()
	return results


func _find_pngs_recursive(dir_res: String) -> Array[String]:
	var results: Array[String] = []
	var da: DirAccess = DirAccess.open(dir_res)
	if da == null:
		return results
	da.list_dir_begin()
	var entry: String = da.get_next()
	while entry != "":
		if entry.begins_with(".") or entry == "Gif" or entry == "_raw" or entry == "PNG Frames":
			entry = da.get_next()
			continue
		var full: String = "%s/%s" % [dir_res, entry]
		if da.current_is_dir():
			results.append_array(_find_pngs_recursive(full))
		elif entry.ends_with(".png") and not entry.contains("-Sheet"):
			results.append(full)
		entry = da.get_next()
	da.list_dir_end()
	results.sort()
	return results


# ==============================================================================
# PHASE 2: BUILD 8 SPECIALIZED TILESET .TRES PALETTES
# ==============================================================================

func _build_all_tilesets() -> void:
	var f: FileAccess = FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if f == null:
		push_error("Missing atlas manifest at %s" % MANIFEST_PATH)
		return
	var meta: Dictionary = JSON.parse_string(f.get_as_text()) as Dictionary
	f.close()

	_build_terrain_tileset()
	_build_ground_detail_tileset(meta)
	_build_walls_fences_tileset(meta)
	_build_packed_tileset(meta, "trees_tileset.tres", [
		["1_Trees_Green", "trees_1_green"],
		["2_Trees_DarkGreen", "trees_2_dark_green"],
		["3_Trees_BleakYellow", "trees_3_bleak_yellow"],
		["4_Trees_Orange", "trees_4_autumn_orange"],
		["5_Trees_Red", "trees_5_autumn_red"],
		["6_Trees_Yellow", "trees_6_autumn_yellow"],
		["7_Trees_Snow_Palm_Dead", "trees_7_special_biomes"],
	], true, "trunk")

	_build_packed_tileset(meta, "bushes_rocks_tileset.tres", [
		["1_Bushes_AllBiomes", "bushes_all_biomes"],
		["2_Rocks_AllBiomes", "rocks_all_biomes"],
	], true, "small_base")

	_build_packed_tileset(meta, "street_props_tileset.tres", [
		["1_Street_Furniture", "props_1_street_furniture"],
		["2_Containers", "props_2_containers"],
		["3_Building_Details", "props_3_building_details"],
		["4_Windows", "props_4_windows"],
	], true, "small_base")

	_build_packed_tileset(meta, "vehicles_tileset.tres", [
		["1_Vehicles_Normal", "vehicles_1_normal"],
		["2_Vehicles_Rust", "vehicles_2_rust"],
		["3_Vehicles_Overgrown", "vehicles_3_overgrown"],
		["4_Military_And_Train", "vehicles_4_military_train"],
	], true, "vehicle")

	_build_packed_tileset(meta, "landmarks_tileset.tres", [
		["1_City_Port_Airport", "landmarks_1_city_port"],
		["2_Industrial_Volcano", "landmarks_2_industrial_volcano"],
		["3_Arctic_Frontier", "landmarks_3_arctic"],
		["4_Desert_Prison", "landmarks_4_desert_prison"],
		["5_Mountain_And_Farmstead", "landmarks_5_mountain_farm"],
		["6_Town_Services", "landmarks_6_town_services"],
	], true, "building")

	print("[BUILD PALETTES] Built all 8 specialized map TileSets in %s." % PALETTE_DIR)


func _build_terrain_tileset() -> void:
	var ts := _new_tileset(1)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "hazard_damage")
	ts.set_custom_data_layer_type(0, TYPE_INT)

	var custom_solids: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0),
		Vector2i(4, 1), Vector2i(5, 1), Vector2i(3, 2), Vector2i(4, 2),
		Vector2i(2, 3), Vector2i(3, 3), Vector2i(10, 4), Vector2i(15, 4),
		Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5),
		Vector2i(6, 5), Vector2i(7, 5), Vector2i(10, 5),
	]
	_add_grid16_source(ts, 0, "1_Grass_Green", "res://assets/art/tiles/Background_Green_TileSet.png", false, [])
	_add_grid16_source(ts, 1, "2_Forest_DarkGreen", "res://assets/art/tiles/Background_Dark-Green_TileSet.png", false, [])
	_add_grid16_source(ts, 2, "3_Wasteland_BleakYellow", "res://assets/art/tiles/Background_Bleak-Yellow_TileSet.png", false, [])
	_add_grid16_source(ts, 3, "4_Ocean_Snow_Desert_Lava_Roads", "res://assets/art/tiles/custom_biomes_tileset.png", false, custom_solids)

	var src3: TileSetAtlasSource = ts.get_source(3) as TileSetAtlasSource
	if src3 != null and src3.has_tile(Vector2i(2, 3)):
		src3.get_tile_data(Vector2i(2, 3), 0).set_custom_data("hazard_damage", 15)

	ResourceSaver.save(ts, "%s/terrain_tileset.tres" % PALETTE_DIR)


func _build_ground_detail_tileset(meta: Dictionary) -> void:
	var ts := _new_tileset(0) # Purely walkable details (no collision)
	_add_grid16_source(ts, 0, "1_Roads_Runways_Rails", "res://assets/art/tiles/custom_biomes_tileset.png", false, [])
	_add_grid16_source(ts, 1, "2_Garbage_Debris", "res://assets/art/tiles/Garbage_TileSet.png", false, [])
	_add_grid16_source(ts, 2, "3_Grass_On_Top", "res://assets/art/tiles/Grass_On-Top_TileSet.png", false, [])
	_add_packed_source(ts, 3, "4_Flowers_Mushrooms_Puddles", meta, "ground_flowers_mushrooms", false, "none")
	_add_packed_source(ts, 4, "5_Grass_Tufts", meta, "ground_grass_tufts", false, "none")
	ResourceSaver.save(ts, "%s/ground_detail_tileset.tres" % PALETTE_DIR)


func _build_walls_fences_tileset(meta: Dictionary) -> void:
	var ts := _new_tileset(1)
	_add_grid16_source(ts, 0, "1_Brick_Wall", "res://assets/art/tiles/Brick-Wall_TileSet.png", true, [])
	_add_grid16_source(ts, 1, "2_Iron_Fence", "res://assets/art/tiles/Iron-Fence_TileSet.png", true, [])
	_add_grid16_source(ts, 2, "3_Wire_Fence", "res://assets/art/tiles/Wire-Fence/Wire-Fence_TileSet.png", true, [])
	_add_grid16_source(ts, 3, "4_Buildings_Gray", "res://assets/art/tiles/Buildings/Buildings_gray_TileSet.png", true, [])
	_add_grid16_source(ts, 4, "5_Buildings_Beige", "res://assets/art/tiles/Buildings/Buildings_beige_TileSet.png", true, [])
	_add_grid16_source(ts, 5, "6_Buildings_Dark", "res://assets/art/tiles/Buildings/Buildings_dark_TileSet.png", true, [])
	_add_grid16_source(ts, 6, "7_Buildings_White", "res://assets/art/tiles/Buildings/Buildings_white_TileSet.png", true, [])
	_add_grid16_source(ts, 7, "8_Roofs", "res://assets/art/tiles/Roof_TileSet.png", false, [])
	_add_grid16_source(ts, 8, "9_Quarantine_Concrete_Wall", "res://assets/art/tiles/custom_biomes_tileset.png", false, [
		Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5), Vector2i(15, 4),
	])
	_add_packed_source(ts, 9, "10_Buildable_Wood_Reinforced", meta, "walls_buildable_wood_reinforced", true, "small_base")
	ResourceSaver.save(ts, "%s/walls_fences_tileset.tres" % PALETTE_DIR)


func _build_packed_tileset(
	meta: Dictionary,
	filename: String,
	groups: Array[Array],
	has_collision: bool,
	collision_shape: String
) -> void:
	var layer_bits: int = 16 if collision_shape == "vehicle" else (1 if has_collision else 0)
	var ts := _new_tileset(layer_bits)
	for i: int in range(groups.size()):
		var g: Array = groups[i]
		_add_packed_source(ts, i, g[0] as String, meta, g[1] as String, has_collision, collision_shape)
	ResourceSaver.save(ts, "%s/%s" % [PALETTE_DIR, filename])


func _new_tileset(collision_layer_bits: int) -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	if collision_layer_bits > 0:
		ts.add_physics_layer()
		ts.set_physics_layer_collision_layer(0, collision_layer_bits)
		ts.set_physics_layer_collision_mask(0, 0)
	return ts


func _add_grid16_source(
	ts: TileSet,
	source_id: int,
	src_name: String,
	tex_path: String,
	all_solid: bool,
	selective_solids: Array[Vector2i]
) -> void:
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null:
		push_error("Missing texture: %s" % tex_path)
		return
	var atlas := TileSetAtlasSource.new()
	atlas.resource_name = src_name
	atlas.texture = tex
	atlas.texture_region_size = Vector2i(16, 16)
	ts.add_source(atlas, source_id)

	var img: Image = tex.get_image()
	var cols: int = int(img.get_width() / 16)
	var rows: int = int(img.get_height() / 16)
	var box := PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)])

	for y: int in range(rows):
		for x: int in range(cols):
			if _has_opaque_pixel(img, x * 16, y * 16, 16, 16):
				var coord := Vector2i(x, y)
				atlas.create_tile(coord)
				if ts.get_physics_layers_count() > 0 and (all_solid or selective_solids.has(coord)):
					var td: TileData = atlas.get_tile_data(coord, 0)
					td.add_collision_polygon(0)
					td.set_collision_polygon_points(0, 0, box)


func _add_packed_source(
	ts: TileSet,
	source_id: int,
	src_name: String,
	meta: Dictionary,
	group_key: String,
	has_collision: bool,
	collision_shape: String
) -> void:
	if not meta.has(group_key):
		return
	var info: Dictionary = meta[group_key] as Dictionary
	var tex: Texture2D = load(info["path"] as String) as Texture2D
	if tex == null:
		push_error("Missing packed atlas: %s" % (info["path"] as String))
		return

	var cell_w: int = int(info["cell_w"])
	var cell_h: int = int(info["cell_h"])
	var cols: int = int(info["cols"])
	var count: int = int(info["count"])

	var atlas := TileSetAtlasSource.new()
	atlas.resource_name = src_name
	atlas.texture = tex
	atlas.texture_region_size = Vector2i(cell_w, cell_h)
	ts.add_source(atlas, source_id)

	# Bottom-align visual pivot so base/trunk sits cleanly at the 16x16 cell center for Y-Sort!
	var origin_y: int = maxi(0, int(cell_h / 2) - 6)

	var poly := PackedVector2Array()
	match collision_shape:
		"trunk":
			poly = PackedVector2Array([Vector2(-6, -4), Vector2(6, -4), Vector2(6, 4), Vector2(-6, 4)])
		"small_base":
			var hw: float = clampf(float(cell_w) * 0.35, 6.0, 20.0)
			poly = PackedVector2Array([Vector2(-hw, -5), Vector2(hw, -5), Vector2(hw, 5), Vector2(-hw, 5)])
		"vehicle":
			poly = PackedVector2Array([Vector2(-18, -8), Vector2(18, -8), Vector2(18, 8), Vector2(-18, 8)])
		"building":
			var bhw: float = clampf(float(cell_w) * 0.36, 16.0, 48.0)
			var bhh: float = clampf(float(cell_h) * 0.22, 12.0, 30.0)
			poly = PackedVector2Array([Vector2(-bhw, -bhh), Vector2(bhw, -bhh), Vector2(bhw, bhh), Vector2(-bhw, bhh)])

	for i: int in range(count):
		var cx: int = i % cols
		var cy: int = int(i / cols)
		var coord := Vector2i(cx, cy)
		atlas.create_tile(coord)
		var td: TileData = atlas.get_tile_data(coord, 0)
		td.texture_origin = Vector2i(0, origin_y)
		td.y_sort_origin = 0
		if has_collision and ts.get_physics_layers_count() > 0 and not poly.is_empty():
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, poly)


func _has_opaque_pixel(img: Image, sx: int, sy: int, w: int, h: int) -> bool:
	for y: int in range(sy, sy + h):
		for x: int in range(sx, sx + w):
			if img.get_pixel(x, y).a > 0.05:
				return true
	return false
