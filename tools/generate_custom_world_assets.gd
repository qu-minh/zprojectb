extends SceneTree
## Generates cohesive 16x16 pixel-art custom biome tileset and landmark props matching the
## post-apocalyptic muted palette and dark purple-charcoal outlines of the existing asset pack.
## Run via: godot_console.exe --headless --path . --script res://tools/generate_custom_world_assets.gd

const OUTLINE := Color(0.16, 0.14, 0.19, 1.0)
const TRANSPARENT := Color(0.0, 0.0, 0.0, 0.0)


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://assets/art/objects/CustomLandmarks")
	)
	_generate_custom_biomes_tileset()
	_generate_all_landmarks()
	print("[CUSTOM ASSETS] Generated custom_biomes_tileset.png and all landmark sprites.")
	quit(0)


# ==============================================================================
# 1. CUSTOM BIOMES & URBAN INFRASTRUCTURE TILESET (16x6 grid of 16x16 tiles)
# ==============================================================================

func _generate_custom_biomes_tileset() -> void:
	var img := Image.create_empty(256, 96, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)

	# Row 0: Water, Coast, Docks
	_draw_water_tile(img, 0, 0, Color(0.13, 0.34, 0.52), Color(0.18, 0.44, 0.62), Color(0.28, 0.56, 0.72))
	_draw_water_tile(img, 1, 0, Color(0.24, 0.54, 0.68), Color(0.32, 0.64, 0.76), Color(0.68, 0.86, 0.90))
	_draw_arctic_water_tile(img, 2, 0)
	_draw_speckled_ground(img, 3, 0, Color(0.84, 0.76, 0.54), Color(0.76, 0.67, 0.46), Color(0.90, 0.83, 0.62), 101)
	_draw_speckled_ground(img, 4, 0, Color(0.82, 0.73, 0.51), Color(0.68, 0.58, 0.40), Color(0.90, 0.82, 0.60), 102)
	_draw_pier_tile(img, 5, 0, true)
	_draw_pier_tile(img, 6, 0, false)
	_draw_concrete_slab(img, 7, 0, Color(0.55, 0.54, 0.56), Color(0.42, 0.41, 0.44))

	# Row 1: Arctic Snow & Mountains
	_draw_speckled_ground(img, 0, 1, Color(0.87, 0.91, 0.95), Color(0.78, 0.84, 0.90), Color(0.95, 0.97, 0.99), 201)
	_draw_speckled_ground(img, 1, 1, Color(0.84, 0.89, 0.94), Color(0.72, 0.79, 0.87), Color(0.94, 0.96, 0.99), 202)
	_draw_snow_road(img, 2, 1)
	_draw_ice_sheet(img, 3, 1)
	_draw_rock_cliff(img, 4, 1, Color(0.52, 0.58, 0.66), Color(0.34, 0.39, 0.47), Color(0.90, 0.94, 0.98))
	_draw_rock_cliff(img, 5, 1, Color(0.74, 0.80, 0.88), Color(0.45, 0.52, 0.60), Color(0.96, 0.98, 1.00))

	# Row 2: Desert Wasteland & Oasis
	_draw_desert_sand(img, 0, 2, 301)
	_draw_desert_sand(img, 1, 2, 302)
	_draw_speckled_ground(img, 2, 2, Color(0.67, 0.51, 0.34), Color(0.56, 0.41, 0.27), Color(0.74, 0.58, 0.39), 303)
	_draw_rock_cliff(img, 3, 2, Color(0.68, 0.45, 0.28), Color(0.46, 0.29, 0.18), Color(0.82, 0.61, 0.41))
	_draw_water_tile(img, 4, 2, Color(0.22, 0.60, 0.72), Color(0.34, 0.72, 0.80), Color(0.75, 0.92, 0.94))

	# Row 3: Volcanic & Industrial
	_draw_speckled_ground(img, 0, 3, Color(0.26, 0.24, 0.25), Color(0.19, 0.17, 0.19), Color(0.34, 0.31, 0.32), 401)
	_draw_magma_crack_ground(img, 1, 3)
	_draw_lava_tile(img, 2, 3)
	_draw_rock_cliff(img, 3, 3, Color(0.56, 0.43, 0.31), Color(0.38, 0.28, 0.20), Color(0.70, 0.56, 0.41))
	_draw_concrete_slab(img, 4, 3, Color(0.48, 0.48, 0.50), Color(0.36, 0.36, 0.39))
	_draw_hazard_concrete(img, 5, 3)

	# Row 4: Urban Roads, Runways, Rails, Bridges, Stadium
	_draw_asphalt_tile(img, 0, 4, "plain")
	_draw_asphalt_tile(img, 1, 4, "dash_h")
	_draw_asphalt_tile(img, 2, 4, "dash_v")
	_draw_asphalt_tile(img, 3, 4, "cross_h")
	_draw_asphalt_tile(img, 4, 4, "cross_v")
	_draw_runway_tile(img, 5, 4, false)
	_draw_runway_tile(img, 6, 4, true)
	_draw_railroad_tile(img, 7, 4, true)
	_draw_railroad_tile(img, 8, 4, false)
	_draw_bridge_tile(img, 9, 4, false)
	_draw_bridge_tile(img, 10, 4, true)
	_draw_stadium_turf(img, 11, 4, Color(0.28, 0.56, 0.29), "none")
	_draw_stadium_turf(img, 12, 4, Color(0.23, 0.49, 0.25), "none")
	_draw_stadium_turf(img, 13, 4, Color(0.28, 0.56, 0.29), "line_h")
	_draw_stadium_turf(img, 14, 4, Color(0.28, 0.56, 0.29), "line_v")
	_draw_stadium_stands(img, 15, 4)

	# Row 5: Quarantine Concrete Walls, Suburbs & Rural Mountain/Farm Tiles
	_draw_quarantine_wall(img, 0, 5, "h")
	_draw_quarantine_wall(img, 1, 5, "v")
	_draw_quarantine_wall(img, 2, 5, "corner")
	_draw_concrete_slab(img, 3, 5, Color(0.45, 0.46, 0.47), Color(0.33, 0.34, 0.36))
	_draw_concrete_slab(img, 4, 5, Color(0.68, 0.67, 0.65), Color(0.54, 0.53, 0.52))
	_draw_speckled_ground(img, 5, 5, Color(0.38, 0.56, 0.34), Color(0.32, 0.49, 0.29), Color(0.46, 0.64, 0.40), 501)
	# (6,5) Mossy rocky mountain cliff face (impassable)
	_draw_rock_cliff(img, 6, 5, Color(0.46, 0.41, 0.37), Color(0.30, 0.26, 0.25), Color(0.35, 0.52, 0.30))
	# (7,5) High mossy mountain plateau rock (impassable)
	_draw_rock_cliff(img, 7, 5, Color(0.55, 0.50, 0.45), Color(0.36, 0.32, 0.30), Color(0.42, 0.58, 0.34))
	# (8,5) Tilled farm crop rows with green sprouts (walkable)
	_draw_crop_row_tile(img, 8, 5)
	# (9,5) Winding rustic dirt path (walkable)
	_draw_speckled_ground(img, 9, 5, Color(0.71, 0.58, 0.41), Color(0.58, 0.45, 0.31), Color(0.79, 0.67, 0.49), 509)
	# (10,5) Mountain river water (impassable)
	_draw_water_tile(img, 10, 5, Color(0.20, 0.50, 0.62), Color(0.28, 0.60, 0.72), Color(0.72, 0.88, 0.92))

	img.save_png("res://assets/art/tiles/custom_biomes_tileset.png")


func _tile_origin(cx: int, cy: int) -> Vector2i:
	return Vector2i(cx * 16, cy * 16)


func _fill_tile(img: Image, cx: int, cy: int, c: Color) -> void:
	img.fill_rect(Rect2i(cx * 16, cy * 16, 16, 16), c)


func _draw_speckled_ground(img: Image, cx: int, cy: int, base: Color, dark: Color, light: Color, seed_val: int) -> void:
	_fill_tile(img, cx, cy, base)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var ox: int = cx * 16
	var oy: int = cy * 16
	for _i: int in range(18):
		var px: int = ox + rng.randi_range(0, 15)
		var py: int = oy + rng.randi_range(0, 15)
		img.set_pixel(px, py, dark if rng.randf() < 0.55 else light)


func _draw_water_tile(img: Image, cx: int, cy: int, base: Color, mid: Color, crest: Color) -> void:
	_fill_tile(img, cx, cy, base)
	var ox: int = cx * 16
	var oy: int = cy * 16
	for y: int in [3, 8, 13]:
		for x: int in range(16):
			if ((x + y) % 7) < 3:
				img.set_pixel(ox + x, oy + y, mid)
			if ((x + y * 2) % 11) == 0:
				img.set_pixel(ox + x, oy + y, crest)


func _draw_arctic_water_tile(img: Image, cx: int, cy: int) -> void:
	_draw_water_tile(img, cx, cy, Color(0.14, 0.37, 0.55), Color(0.20, 0.46, 0.64), Color(0.55, 0.78, 0.88))
	var ox: int = cx * 16
	var oy: int = cy * 16
	# Ice floe chunk
	img.fill_rect(Rect2i(ox + 3, oy + 4, 8, 6), Color(0.84, 0.92, 0.96))
	img.fill_rect(Rect2i(ox + 4, oy + 5, 6, 4), Color(0.95, 0.98, 1.00))
	img.fill_rect(Rect2i(ox + 3, oy + 9, 8, 1), Color(0.58, 0.76, 0.86))


func _draw_pier_tile(img: Image, cx: int, cy: int, horizontal: bool) -> void:
	_fill_tile(img, cx, cy, Color(0.52, 0.38, 0.25))
	var ox: int = cx * 16
	var oy: int = cy * 16
	if horizontal:
		for x: int in range(0, 16, 4):
			img.fill_rect(Rect2i(ox + x, oy, 1, 16), Color(0.32, 0.22, 0.14))
		img.fill_rect(Rect2i(ox, oy, 16, 2), Color(0.38, 0.27, 0.18))
		img.fill_rect(Rect2i(ox, oy + 14, 16, 2), Color(0.38, 0.27, 0.18))
	else:
		for y: int in range(0, 16, 4):
			img.fill_rect(Rect2i(ox, oy + y, 16, 1), Color(0.32, 0.22, 0.14))
		img.fill_rect(Rect2i(ox, oy, 2, 16), Color(0.38, 0.27, 0.18))
		img.fill_rect(Rect2i(ox + 14, oy, 2, 16), Color(0.38, 0.27, 0.18))


func _draw_concrete_slab(img: Image, cx: int, cy: int, base: Color, line_c: Color) -> void:
	_fill_tile(img, cx, cy, base)
	var ox: int = cx * 16
	var oy: int = cy * 16
	img.fill_rect(Rect2i(ox, oy, 16, 1), line_c)
	img.fill_rect(Rect2i(ox, oy, 1, 16), line_c)
	img.set_pixel(ox + 4, oy + 5, line_c)
	img.set_pixel(ox + 11, oy + 12, line_c)


func _draw_snow_road(img: Image, cx: int, cy: int) -> void:
	_draw_speckled_ground(img, cx, cy, Color(0.71, 0.75, 0.80), Color(0.58, 0.63, 0.70), Color(0.85, 0.89, 0.93), 209)
	var ox: int = cx * 16
	var oy: int = cy * 16
	img.fill_rect(Rect2i(ox + 3, oy, 2, 16), Color(0.55, 0.59, 0.66))
	img.fill_rect(Rect2i(ox + 11, oy, 2, 16), Color(0.55, 0.59, 0.66))


func _draw_ice_sheet(img: Image, cx: int, cy: int) -> void:
	_fill_tile(img, cx, cy, Color(0.70, 0.86, 0.94))
	var ox: int = cx * 16
	var oy: int = cy * 16
	for i: int in range(12):
		img.set_pixel(ox + 2 + i, oy + 2 + int(i / 2), Color(0.88, 0.96, 1.0))
	img.fill_rect(Rect2i(ox + 4, oy + 11, 7, 1), Color(0.52, 0.72, 0.84))


func _draw_desert_sand(img: Image, cx: int, cy: int, seed_val: int) -> void:
	_draw_speckled_ground(img, cx, cy, Color(0.84, 0.70, 0.45), Color(0.76, 0.60, 0.37), Color(0.91, 0.78, 0.52), seed_val)
	var ox: int = cx * 16
	var oy: int = cy * 16
	for x: int in range(2, 13):
		img.set_pixel(ox + x, oy + 6 + (x % 2), Color(0.76, 0.60, 0.37))


func _draw_rock_cliff(img: Image, cx: int, cy: int, base: Color, dark: Color, light: Color) -> void:
	_fill_tile(img, cx, cy, base)
	var ox: int = cx * 16
	var oy: int = cy * 16
	img.fill_rect(Rect2i(ox, oy, 16, 3), light)
	img.fill_rect(Rect2i(ox, oy + 12, 16, 4), dark)
	img.fill_rect(Rect2i(ox, oy + 15, 16, 1), OUTLINE)
	img.fill_rect(Rect2i(ox + 4, oy + 3, 2, 9), dark)
	img.fill_rect(Rect2i(ox + 11, oy + 5, 2, 7), dark)


func _draw_magma_crack_ground(img: Image, cx: int, cy: int) -> void:
	_draw_speckled_ground(img, cx, cy, Color(0.24, 0.21, 0.22), Color(0.16, 0.14, 0.16), Color(0.32, 0.28, 0.29), 411)
	var ox: int = cx * 16
	var oy: int = cy * 16
	for i: int in range(10):
		img.set_pixel(ox + 3 + i, oy + 4 + (i % 3), Color(0.92, 0.38, 0.10))
		if i % 3 == 0:
			img.set_pixel(ox + 3 + i, oy + 5 + (i % 3), Color(0.98, 0.72, 0.18))


func _draw_lava_tile(img: Image, cx: int, cy: int) -> void:
	_fill_tile(img, cx, cy, Color(0.86, 0.25, 0.08))
	var ox: int = cx * 16
	var oy: int = cy * 16
	img.fill_rect(Rect2i(ox + 2, oy + 3, 7, 4), Color(0.96, 0.54, 0.12))
	img.fill_rect(Rect2i(ox + 4, oy + 4, 4, 2), Color(1.00, 0.84, 0.26))
	img.fill_rect(Rect2i(ox + 8, oy + 10, 6, 4), Color(0.96, 0.54, 0.12))
	img.fill_rect(Rect2i(ox + 10, oy + 11, 3, 2), Color(1.00, 0.84, 0.26))


func _draw_hazard_concrete(img: Image, cx: int, cy: int) -> void:
	_draw_concrete_slab(img, cx, cy, Color(0.46, 0.46, 0.48), Color(0.34, 0.34, 0.37))
	var ox: int = cx * 16
	var oy: int = cy * 16
	for x: int in range(16):
		for y: int in range(12, 16):
			var stripe: bool = ((x + y) / 3) % 2 == 0
			img.set_pixel(ox + x, oy + y, Color(0.86, 0.68, 0.16) if stripe else Color(0.18, 0.17, 0.19))


func _draw_asphalt_tile(img: Image, cx: int, cy: int, variant: String) -> void:
	_draw_speckled_ground(img, cx, cy, Color(0.32, 0.33, 0.37), Color(0.26, 0.27, 0.31), Color(0.38, 0.39, 0.43), 600 + cx)
	var ox: int = cx * 16
	var oy: int = cy * 16
	match variant:
		"dash_h":
			img.fill_rect(Rect2i(ox + 2, oy + 7, 8, 2), Color(0.85, 0.74, 0.32))
		"dash_v":
			img.fill_rect(Rect2i(ox + 7, oy + 2, 2, 8), Color(0.85, 0.74, 0.32))
		"cross_h":
			for y: int in [2, 6, 10, 14]:
				img.fill_rect(Rect2i(ox + 2, oy + y, 12, 2), Color(0.84, 0.84, 0.82))
		"cross_v":
			for x: int in [2, 6, 10, 14]:
				img.fill_rect(Rect2i(ox + x, oy + 2, 2, 12), Color(0.84, 0.84, 0.82))


func _draw_runway_tile(img: Image, cx: int, cy: int, is_threshold: bool) -> void:
	_draw_speckled_ground(img, cx, cy, Color(0.40, 0.41, 0.44), Color(0.34, 0.35, 0.38), Color(0.46, 0.47, 0.50), 650 + cx)
	var ox: int = cx * 16
	var oy: int = cy * 16
	if is_threshold:
		for y: int in [2, 6, 10, 14]:
			img.fill_rect(Rect2i(ox + 2, oy + y, 12, 2), Color(0.90, 0.90, 0.88))
	else:
		img.fill_rect(Rect2i(ox + 2, oy + 7, 10, 2), Color(0.90, 0.90, 0.88))


func _draw_railroad_tile(img: Image, cx: int, cy: int, horizontal: bool) -> void:
	_draw_speckled_ground(img, cx, cy, Color(0.47, 0.43, 0.38), Color(0.38, 0.34, 0.30), Color(0.55, 0.51, 0.46), 700 + cx)
	var ox: int = cx * 16
	var oy: int = cy * 16
	if horizontal:
		for x: int in range(1, 16, 4):
			img.fill_rect(Rect2i(ox + x, oy + 2, 2, 12), Color(0.38, 0.27, 0.19))
		img.fill_rect(Rect2i(ox, oy + 4, 16, 2), Color(0.66, 0.68, 0.72))
		img.fill_rect(Rect2i(ox, oy + 10, 16, 2), Color(0.66, 0.68, 0.72))
	else:
		for y: int in range(1, 16, 4):
			img.fill_rect(Rect2i(ox + 2, oy + y, 12, 2), Color(0.38, 0.27, 0.19))
		img.fill_rect(Rect2i(ox + 4, oy, 2, 16), Color(0.66, 0.68, 0.72))
		img.fill_rect(Rect2i(ox + 10, oy, 2, 16), Color(0.66, 0.68, 0.72))


func _draw_bridge_tile(img: Image, cx: int, cy: int, broken: bool) -> void:
	var ox: int = cx * 16
	var oy: int = cy * 16
	if broken:
		_draw_water_tile(img, cx, cy, Color(0.16, 0.40, 0.58), Color(0.24, 0.50, 0.66), Color(0.65, 0.84, 0.90))
		img.fill_rect(Rect2i(ox, oy + 2, 9, 12), Color(0.34, 0.35, 0.39))
		img.fill_rect(Rect2i(ox, oy + 1, 10, 2), Color(0.66, 0.28, 0.24))
		img.fill_rect(Rect2i(ox, oy + 13, 8, 2), Color(0.66, 0.28, 0.24))
		img.fill_rect(Rect2i(ox + 9, oy + 5, 4, 1), Color(0.26, 0.22, 0.22))
		img.fill_rect(Rect2i(ox + 8, oy + 10, 5, 1), Color(0.26, 0.22, 0.22))
	else:
		_fill_tile(img, cx, cy, Color(0.34, 0.35, 0.39))
		img.fill_rect(Rect2i(ox, oy, 16, 2), Color(0.72, 0.28, 0.24))
		img.fill_rect(Rect2i(ox, oy + 14, 16, 2), Color(0.72, 0.28, 0.24))
		img.fill_rect(Rect2i(ox + 3, oy + 7, 8, 2), Color(0.85, 0.74, 0.32))


func _draw_stadium_turf(img: Image, cx: int, cy: int, base: Color, line_mode: String) -> void:
	_fill_tile(img, cx, cy, base)
	var ox: int = cx * 16
	var oy: int = cy * 16
	if line_mode == "line_h":
		img.fill_rect(Rect2i(ox, oy + 7, 16, 2), Color(0.92, 0.94, 0.90))
	elif line_mode == "line_v":
		img.fill_rect(Rect2i(ox + 7, oy, 2, 16), Color(0.92, 0.94, 0.90))


func _draw_stadium_stands(img: Image, cx: int, cy: int) -> void:
	_fill_tile(img, cx, cy, Color(0.56, 0.57, 0.60))
	var ox: int = cx * 16
	var oy: int = cy * 16
	for y: int in [2, 6, 10, 14]:
		img.fill_rect(Rect2i(ox, oy + y, 16, 2), Color(0.72, 0.26, 0.24) if y % 4 == 2 else Color(0.40, 0.42, 0.46))


func _draw_crop_row_tile(img: Image, cx: int, cy: int) -> void:
	_fill_tile(img, cx, cy, Color(0.44, 0.31, 0.21))
	var ox: int = cx * 16
	var oy: int = cy * 16
	for y: int in [2, 6, 10, 14]:
		img.fill_rect(Rect2i(ox, oy + y, 16, 2), Color(0.32, 0.22, 0.14))
	for y: int in [1, 5, 9, 13]:
		for x: int in [2, 6, 10, 14]:
			img.fill_rect(Rect2i(ox + x, oy + y, 2, 2), Color(0.34, 0.60, 0.28))
			img.set_pixel(ox + x, oy + y, Color(0.48, 0.74, 0.36))


func _draw_quarantine_wall(img: Image, cx: int, cy: int, mode: String) -> void:
	var ox: int = cx * 16
	var oy: int = cy * 16
	_fill_tile(img, cx, cy, Color(0.52, 0.53, 0.55))
	img.fill_rect(Rect2i(ox, oy, 16, 2), Color(0.70, 0.71, 0.72))
	img.fill_rect(Rect2i(ox, oy + 12, 16, 4), Color(0.32, 0.33, 0.36))
	img.fill_rect(Rect2i(ox, oy + 15, 16, 1), OUTLINE)
	if mode == "h":
		img.fill_rect(Rect2i(ox + 7, oy + 2, 1, 10), Color(0.38, 0.39, 0.42))
	elif mode == "v":
		img.fill_rect(Rect2i(ox, oy, 2, 16), Color(0.70, 0.71, 0.72))
		img.fill_rect(Rect2i(ox + 13, oy, 3, 16), Color(0.32, 0.33, 0.36))
	else:
		img.fill_rect(Rect2i(ox + 2, oy + 2, 12, 10), Color(0.62, 0.63, 0.65))
		img.fill_rect(Rect2i(ox + 4, oy + 4, 8, 6), Color(0.44, 0.45, 0.48))


# ==============================================================================
# 2. MULTI-TILE PIXEL ART LANDMARK SPRITES (TRUE RGBA TRANSPARENCY)
# ==============================================================================

func _generate_all_landmarks() -> void:
	_make_watchtower()
	_make_military_tent()
	_make_campfire()
	_make_sandbag()
	_make_airplane(false, "res://assets/art/objects/CustomLandmarks/airplane_white.png")
	_make_airplane(true, "res://assets/art/objects/CustomLandmarks/airplane_wreck.png")
	_make_cargo_ship()
	_make_port_crane()
	_make_lighthouse()
	_make_cooling_tower()
	_make_oil_tank()
	_make_radar_dome()
	_make_oil_rig()
	_make_solar_panel()
	_make_palm_tree()
	_make_snow_pine()
	_make_dead_tree()
	_make_volcano_crater()
	_make_suburban_house(Color(0.62, 0.27, 0.24), Color(0.84, 0.79, 0.70), "res://assets/art/objects/CustomLandmarks/suburban_house_red.png")
	_make_suburban_house(Color(0.30, 0.44, 0.56), Color(0.76, 0.78, 0.74), "res://assets/art/objects/CustomLandmarks/suburban_house_blue.png")
	_make_city_skyscraper()
	_make_city_ruin_block()
	_make_factory_hall()
	_make_snow_cabin()
	_make_prison_block()
	_make_hangar()


func _box(img: Image, x: int, y: int, w: int, h: int, fill: Color, border: Color = OUTLINE) -> void:
	img.fill_rect(Rect2i(x, y, w, h), border)
	if w > 2 and h > 2:
		img.fill_rect(Rect2i(x + 1, y + 1, w - 2, h - 2), fill)


func _circle(img: Image, cx: int, cy: int, r: int, fill: Color, border: Color = OUTLINE) -> void:
	for y: int in range(cy - r - 1, cy + r + 2):
		for x: int in range(cx - r - 1, cx + r + 2):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var d: float = Vector2(x - cx, y - cy).length()
			if d <= float(r) - 0.5:
				img.set_pixel(x, y, fill)
			elif d <= float(r) + 0.6:
				img.set_pixel(x, y, border)


func _make_watchtower() -> void:
	var img := Image.create_empty(32, 48, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	# Legs
	_box(img, 6, 22, 4, 24, Color(0.48, 0.35, 0.23))
	_box(img, 22, 22, 4, 24, Color(0.48, 0.35, 0.23))
	_box(img, 8, 32, 16, 3, Color(0.40, 0.29, 0.19))
	# Platform & Cabin
	_box(img, 3, 14, 26, 12, Color(0.56, 0.42, 0.28))
	_box(img, 6, 6, 20, 12, Color(0.44, 0.46, 0.42))
	img.fill_rect(Rect2i(9, 10, 5, 4), Color(0.20, 0.28, 0.34))
	img.fill_rect(Rect2i(18, 10, 5, 4), Color(0.20, 0.28, 0.34))
	# Roof
	_box(img, 2, 2, 28, 6, Color(0.38, 0.40, 0.44))
	img.save_png("res://assets/art/objects/CustomLandmarks/watchtower.png")


func _make_military_tent() -> void:
	var img := Image.create_empty(48, 32, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 4, 6, 40, 22, Color(0.36, 0.45, 0.29))
	img.fill_rect(Rect2i(5, 7, 38, 9), Color(0.44, 0.54, 0.36))
	img.fill_rect(Rect2i(5, 16, 38, 2), Color(0.28, 0.36, 0.23))
	# Tent entrance dark flap
	_box(img, 19, 19, 10, 9, Color(0.15, 0.17, 0.14))
	img.save_png("res://assets/art/objects/CustomLandmarks/military_tent.png")


func _make_campfire() -> void:
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_circle(img, 8, 9, 6, Color(0.42, 0.40, 0.42))
	_box(img, 4, 8, 8, 3, Color(0.46, 0.29, 0.16))
	_circle(img, 8, 8, 3, Color(0.96, 0.46, 0.12), Color(0.84, 0.24, 0.08))
	img.fill_rect(Rect2i(7, 6, 2, 3), Color(1.0, 0.88, 0.32))
	img.save_png("res://assets/art/objects/CustomLandmarks/campfire.png")


func _make_sandbag() -> void:
	var img := Image.create_empty(32, 16, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	for x: int in [1, 11, 21]:
		_box(img, x, 6, 10, 7, Color(0.72, 0.64, 0.46))
	for x: int in [5, 16]:
		_box(img, x, 3, 10, 6, Color(0.78, 0.70, 0.52))
	img.save_png("res://assets/art/objects/CustomLandmarks/sandbag_h.png")


func _make_airplane(wrecked: bool, out_path: String) -> void:
	var w: int = 64 if wrecked else 80
	var h: int = 48 if wrecked else 64
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	var body_c := Color(0.76, 0.74, 0.70) if wrecked else Color(0.90, 0.92, 0.94)
	var wing_c := Color(0.62, 0.62, 0.60) if wrecked else Color(0.76, 0.79, 0.84)
	var accent := Color(0.68, 0.26, 0.20)
	var cy: int = int(h / 2)
	# Wings
	_box(img, int(w * 0.38), 4, 14, h - 8, wing_c)
	# Tail wings
	_box(img, 6, cy - 12, 10, 24, wing_c)
	# Fuselage
	_box(img, 8, cy - 6, w - 16, 12, body_c)
	img.fill_rect(Rect2i(10, cy - 1, w - 22, 2), accent)
	# Cockpit glass
	img.fill_rect(Rect2i(w - 16, cy - 4, 5, 8), Color(0.20, 0.32, 0.44))
	if wrecked:
		# Scorch & missing wing tip
		img.fill_rect(Rect2i(int(w * 0.38), 4, 14, 12), TRANSPARENT)
		_circle(img, int(w * 0.52), cy, 5, Color(0.22, 0.20, 0.20))
		img.fill_rect(Rect2i(26, cy - 5, 4, 10), Color(0.46, 0.28, 0.18))
	img.save_png(out_path)


func _make_cargo_ship() -> void:
	var img := Image.create_empty(112, 48, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	# Hull
	_box(img, 6, 8, 96, 32, Color(0.48, 0.21, 0.19))
	_box(img, 10, 12, 86, 24, Color(0.32, 0.35, 0.38))
	# Bow taper
	_box(img, 96, 14, 12, 20, Color(0.48, 0.21, 0.19))
	# Bridge superstructure
	_box(img, 14, 14, 16, 20, Color(0.86, 0.87, 0.88))
	img.fill_rect(Rect2i(25, 17, 3, 14), Color(0.20, 0.32, 0.44))
	# Shipping containers on deck
	var colors: Array[Color] = [
		Color(0.74, 0.28, 0.24),
		Color(0.24, 0.50, 0.64),
		Color(0.32, 0.56, 0.34),
		Color(0.78, 0.54, 0.22),
	]
	for col: int in range(4):
		for row: int in range(2):
			_box(img, 34 + col * 15, 14 + row * 10, 13, 9, colors[(col + row) % colors.size()])
	img.save_png("res://assets/art/objects/CustomLandmarks/cargo_ship.png")


func _make_port_crane() -> void:
	var img := Image.create_empty(48, 64, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	var red := Color(0.78, 0.30, 0.20)
	var dark_red := Color(0.56, 0.20, 0.14)
	_box(img, 8, 8, 32, 8, red)
	_box(img, 8, 48, 32, 8, red)
	_box(img, 12, 14, 6, 36, dark_red)
	_box(img, 30, 14, 6, 36, dark_red)
	_box(img, 4, 24, 40, 10, red)
	_box(img, 18, 22, 12, 14, Color(0.84, 0.66, 0.22))
	img.save_png("res://assets/art/objects/CustomLandmarks/port_crane.png")


func _make_lighthouse() -> void:
	var img := Image.create_empty(32, 64, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 8, 44, 16, 16, Color(0.88, 0.88, 0.86))
	_box(img, 9, 32, 14, 12, Color(0.78, 0.24, 0.22))
	_box(img, 10, 20, 12, 12, Color(0.88, 0.88, 0.86))
	_box(img, 10, 10, 12, 10, Color(0.95, 0.88, 0.44))
	_box(img, 8, 4, 16, 7, Color(0.76, 0.22, 0.20))
	img.save_png("res://assets/art/objects/CustomLandmarks/lighthouse.png")


func _make_cooling_tower() -> void:
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_circle(img, 32, 36, 26, Color(0.64, 0.63, 0.62))
	_circle(img, 32, 28, 21, Color(0.74, 0.73, 0.72))
	_circle(img, 32, 26, 14, Color(0.24, 0.24, 0.27))
	# Crack
	for i: int in range(14):
		img.set_pixel(44 + (i % 3), 30 + i, OUTLINE)
	img.save_png("res://assets/art/objects/CustomLandmarks/cooling_tower.png")


func _make_oil_tank() -> void:
	var img := Image.create_empty(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_circle(img, 24, 26, 20, Color(0.64, 0.66, 0.68))
	_circle(img, 24, 22, 18, Color(0.80, 0.82, 0.84))
	_box(img, 18, 18, 12, 6, Color(0.54, 0.56, 0.58))
	img.save_png("res://assets/art/objects/CustomLandmarks/oil_tank.png")


func _make_radar_dome() -> void:
	var img := Image.create_empty(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 10, 26, 28, 18, Color(0.56, 0.58, 0.62))
	_circle(img, 24, 20, 16, Color(0.88, 0.91, 0.94))
	_circle(img, 21, 17, 10, Color(0.95, 0.97, 0.99), Color(0.76, 0.81, 0.86))
	img.save_png("res://assets/art/objects/CustomLandmarks/radar_dome.png")


func _make_oil_rig() -> void:
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	# Legs
	_box(img, 10, 44, 8, 16, Color(0.76, 0.34, 0.20))
	_box(img, 46, 44, 8, 16, Color(0.76, 0.34, 0.20))
	# Platform deck
	_box(img, 6, 18, 52, 28, Color(0.46, 0.48, 0.52))
	_box(img, 10, 22, 18, 16, Color(0.78, 0.34, 0.20))
	# Helipad circle
	_circle(img, 44, 32, 10, Color(0.32, 0.36, 0.40), Color(0.90, 0.78, 0.26))
	# Derrick tower
	_box(img, 27, 4, 10, 26, Color(0.76, 0.34, 0.20))
	img.save_png("res://assets/art/objects/CustomLandmarks/oil_rig.png")


func _make_solar_panel() -> void:
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 3, 6, 26, 20, Color(0.20, 0.40, 0.64))
	for x: int in [10, 17, 24]:
		img.fill_rect(Rect2i(x, 7, 1, 18), Color(0.68, 0.80, 0.90))
	img.fill_rect(Rect2i(4, 15, 24, 1), Color(0.68, 0.80, 0.90))
	img.save_png("res://assets/art/objects/CustomLandmarks/solar_panel.png")


func _make_palm_tree() -> void:
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 14, 14, 4, 16, Color(0.56, 0.40, 0.24))
	_circle(img, 16, 12, 8, Color(0.30, 0.56, 0.28))
	_circle(img, 9, 14, 5, Color(0.38, 0.64, 0.32))
	_circle(img, 23, 14, 5, Color(0.38, 0.64, 0.32))
	_circle(img, 16, 6, 5, Color(0.42, 0.68, 0.34))
	img.save_png("res://assets/art/objects/CustomLandmarks/palm_tree.png")


func _make_snow_pine() -> void:
	var img := Image.create_empty(32, 48, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 13, 34, 6, 12, Color(0.42, 0.29, 0.19))
	_circle(img, 16, 28, 12, Color(0.24, 0.42, 0.34))
	_circle(img, 16, 20, 10, Color(0.30, 0.48, 0.40))
	_circle(img, 16, 12, 7, Color(0.88, 0.93, 0.98))
	img.fill_rect(Rect2i(8, 22, 16, 4), Color(0.86, 0.92, 0.97))
	img.save_png("res://assets/art/objects/CustomLandmarks/snow_pine.png")


func _make_dead_tree() -> void:
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 13, 12, 6, 18, Color(0.30, 0.24, 0.20))
	_box(img, 6, 8, 9, 4, Color(0.30, 0.24, 0.20))
	_box(img, 17, 6, 9, 4, Color(0.30, 0.24, 0.20))
	img.save_png("res://assets/art/objects/CustomLandmarks/dead_tree.png")


func _make_volcano_crater() -> void:
	var img := Image.create_empty(96, 80, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	# Organic jagged rocky cone
	for y: int in range(4, 78):
		for x: int in range(6, 90):
			var dx: float = (x - 48.0) / 39.0
			var dy: float = (y - 44.0) / 32.0
			var wobble: float = sin(atan2(dy, dx) * 7.0) * 0.08 + cos(atan2(dy, dx) * 11.0) * 0.05
			var dist: float = sqrt(dx * dx + dy * dy) + wobble
			if dist <= 1.0:
				if dist > 0.94:
					img.set_pixel(x, y, OUTLINE)
				elif dist > 0.68:
					img.set_pixel(x, y, Color(0.28, 0.22, 0.21) if rng.randf() < 0.7 else Color(0.38, 0.30, 0.27))
				elif dist > 0.42:
					img.set_pixel(x, y, Color(0.22, 0.17, 0.17) if rng.randf() < 0.75 else Color(0.32, 0.25, 0.23))
				else:
					img.set_pixel(x, y, Color(0.18, 0.14, 0.15))
	# Glowing caldera
	_circle(img, 48, 30, 14, Color(0.88, 0.26, 0.08), Color(0.20, 0.14, 0.14))
	_circle(img, 48, 29, 9, Color(0.98, 0.56, 0.14), Color(0.92, 0.34, 0.08))
	_circle(img, 47, 28, 5, Color(1.00, 0.86, 0.30), Color(1.00, 0.68, 0.18))
	# Winding lava fissures flowing south & west
	for i: int in range(36):
		var lx: int = 47 + int(sin(float(i) * 0.25) * 4.0)
		var ly: int = 38 + i
		if ly < 76:
			img.fill_rect(Rect2i(lx - 2, ly, 5, 2), Color(0.92, 0.32, 0.08))
			img.fill_rect(Rect2i(lx - 1, ly, 3, 2), Color(1.00, 0.76, 0.20))
	for i: int in range(22):
		var lx: int = 40 - i
		var ly: int = 38 + int(float(i) * 0.55) + int(cos(float(i) * 0.4) * 2.0)
		img.fill_rect(Rect2i(lx, ly, 3, 3), Color(0.94, 0.38, 0.10))
		img.set_pixel(lx + 1, ly + 1, Color(1.00, 0.80, 0.22))
	img.save_png("res://assets/art/objects/CustomLandmarks/volcano_crater.png")


func _make_suburban_house(roof_c: Color, wall_c: Color, out_path: String) -> void:
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	# Wall facade
	_box(img, 6, 30, 52, 30, wall_c)
	# Roof
	_box(img, 3, 6, 58, 28, roof_c)
	img.fill_rect(Rect2i(5, 18, 54, 3), roof_c.darkened(0.25))
	# Door & windows
	_box(img, 27, 44, 10, 15, Color(0.45, 0.30, 0.20))
	_box(img, 12, 40, 10, 10, Color(0.28, 0.40, 0.50))
	_box(img, 42, 40, 10, 10, Color(0.28, 0.40, 0.50))
	img.save_png(out_path)


func _make_city_skyscraper() -> void:
	var img := Image.create_empty(80, 96, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	# Concrete tower facade with subtle horizontal floor seams and shadow edge
	_box(img, 6, 26, 68, 66, Color(0.47, 0.50, 0.54))
	img.fill_rect(Rect2i(65, 27, 8, 64), Color(0.36, 0.39, 0.43))
	for fy: int in [45, 59, 73, 87]:
		img.fill_rect(Rect2i(7, fy, 66, 1), Color(0.36, 0.38, 0.42))
	# Roof deck with parapet highlight, HVAC units & overgrown moss
	_box(img, 4, 4, 72, 26, Color(0.64, 0.66, 0.68))
	_box(img, 9, 9, 62, 16, Color(0.44, 0.46, 0.49))
	_box(img, 14, 12, 14, 10, Color(0.72, 0.74, 0.76))
	img.fill_rect(Rect2i(16, 14, 10, 2), Color(0.46, 0.48, 0.52))
	_circle(img, 58, 16, 6, Color(0.28, 0.48, 0.28), Color(0.18, 0.32, 0.19))
	_circle(img, 63, 20, 4, Color(0.35, 0.56, 0.32), Color(0.18, 0.32, 0.19))
	# Windows with glass glare and broken dark holes
	for wy: int in [33, 47, 61, 75]:
		for wx: int in [12, 26, 42, 56]:
			var broken: bool = ((wx * 3 + wy) % 5) == 0
			_box(img, wx, wy, 10, 9, Color(0.15, 0.16, 0.19) if broken else Color(0.28, 0.45, 0.58))
			if not broken:
				img.fill_rect(Rect2i(wx + 2, wy + 2, 3, 2), Color(0.56, 0.74, 0.84))
	# Vine tendrils hanging down right corner
	img.fill_rect(Rect2i(64, 24, 3, 18), Color(0.28, 0.48, 0.28))
	img.fill_rect(Rect2i(61, 30, 3, 10), Color(0.34, 0.54, 0.32))
	img.save_png("res://assets/art/objects/CustomLandmarks/city_skyscraper.png")


func _make_city_ruin_block() -> void:
	var img := Image.create_empty(64, 80, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 6, 22, 52, 54, Color(0.56, 0.52, 0.48))
	_box(img, 4, 6, 56, 20, Color(0.46, 0.44, 0.42))
	# Overgrown vines & fire scorch
	_circle(img, 46, 16, 8, Color(0.28, 0.48, 0.28))
	_circle(img, 20, 38, 9, Color(0.20, 0.18, 0.19))
	for wy: int in [32, 48, 62]:
		for wx: int in [12, 27, 42]:
			_box(img, wx, wy, 10, 8, Color(0.18, 0.19, 0.22))
	img.save_png("res://assets/art/objects/CustomLandmarks/city_ruin_block.png")


func _make_factory_hall() -> void:
	var img := Image.create_empty(96, 64, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 4, 24, 88, 36, Color(0.52, 0.50, 0.48))
	_box(img, 2, 8, 92, 20, Color(0.42, 0.36, 0.34))
	# Corrugated roof stripes & rust
	for x: int in range(6, 90, 6):
		img.fill_rect(Rect2i(x, 10, 2, 16), Color(0.56, 0.34, 0.24))
	# Loading bay door
	_box(img, 36, 36, 24, 23, Color(0.28, 0.30, 0.34))
	# Smokestack
	_box(img, 76, 2, 12, 24, Color(0.76, 0.26, 0.22))
	img.fill_rect(Rect2i(77, 8, 10, 4), Color(0.88, 0.88, 0.86))
	img.save_png("res://assets/art/objects/CustomLandmarks/factory_hall.png")


func _make_snow_cabin() -> void:
	var img := Image.create_empty(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 6, 22, 36, 22, Color(0.50, 0.34, 0.21))
	_box(img, 3, 6, 42, 19, Color(0.88, 0.92, 0.96))
	_box(img, 19, 32, 10, 12, Color(0.32, 0.21, 0.13))
	_box(img, 9, 28, 7, 7, Color(0.95, 0.78, 0.34)) # Warm lit window
	img.save_png("res://assets/art/objects/CustomLandmarks/snow_cabin.png")


func _make_prison_block() -> void:
	var img := Image.create_empty(96, 64, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 6, 22, 84, 38, Color(0.62, 0.62, 0.60))
	_box(img, 4, 4, 88, 22, Color(0.50, 0.51, 0.52))
	# Cell barred windows
	for wx: int in [12, 26, 40, 56, 70]:
		_box(img, wx, 32, 10, 10, Color(0.20, 0.22, 0.25))
		img.fill_rect(Rect2i(wx + 3, 33, 1, 8), Color(0.70, 0.72, 0.74))
		img.fill_rect(Rect2i(wx + 6, 33, 1, 8), Color(0.70, 0.72, 0.74))
	# Heavy steel entrance
	_box(img, 41, 46, 14, 14, Color(0.30, 0.32, 0.36))
	img.save_png("res://assets/art/objects/CustomLandmarks/prison_block.png")


func _make_hangar() -> void:
	var img := Image.create_empty(64, 48, false, Image.FORMAT_RGBA8)
	img.fill(TRANSPARENT)
	_box(img, 4, 8, 56, 36, Color(0.58, 0.62, 0.64))
	img.fill_rect(Rect2i(6, 10, 52, 10), Color(0.84, 0.89, 0.93)) # Snow dusted arched roof
	_box(img, 18, 26, 28, 18, Color(0.20, 0.22, 0.26))
	img.save_png("res://assets/art/objects/CustomLandmarks/hangar.png")
