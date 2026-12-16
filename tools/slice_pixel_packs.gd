extends SceneTree
## Slices the 4 generated 3x3 pixel-art sheets into 36 crisp transparent PNG sprites,
## removes magenta (#FF00FF) chroma-key + JPG fringe halos, auto-crops, and scales cleanly
## to game-ready pixel art dimensions in res://assets/art/objects/PixelCityPack/.
## Run via: godot_console.exe --headless --path . --script res://tools/slice_pixel_packs.gd


func _init() -> void:
	var packs: Array[Dictionary] = [
		{
			"src": "res://assets/art/objects/PixelCityPack/_raw/sheet_city_port.jpg",
			"out_dir": "res://assets/art/objects/PixelCityPack/city_port",
			"items": [
				["skyscraper_overgrown", 120], ["apartment_ruined", 104], ["suburban_house_red", 84],
				["suburban_house_blue", 84], ["city_stadium", 144], ["port_gantry_crane", 112],
				["cargo_ship", 136], ["passenger_airplane", 120], ["coastal_lighthouse", 96],
			],
		},
		{
			"src": "res://assets/art/objects/PixelCityPack/_raw/sheet_industrial_volcano.jpg",
			"out_dir": "res://assets/art/objects/PixelCityPack/industrial_volcano",
			"items": [
				["nuclear_cooling_tower", 112], ["industrial_factory", 120], ["fuel_silo_tanks", 96],
				["power_pylon", 96], ["radio_tower", 96], ["volcano_active", 136],
				["military_watchtower", 88], ["military_tent", 76], ["charred_dead_tree", 64],
			],
		},
		{
			"src": "res://assets/art/objects/PixelCityPack/_raw/sheet_arctic.jpg",
			"out_dir": "res://assets/art/objects/PixelCityPack/arctic",
			"items": [
				["arctic_hangar", 104], ["arctic_radar_dome", 88], ["arctic_oil_rig", 128],
				["snow_log_cabin", 84], ["snow_pine_tree", 76], ["snow_mountain_peak", 104],
				["sea_ice_floe", 72], ["arctic_humvee", 76], ["survivor_campfire", 44],
			],
		},
		{
			"src": "res://assets/art/objects/PixelCityPack/_raw/sheet_desert_prison.jpg",
			"out_dir": "res://assets/art/objects/PixelCityPack/desert_prison",
			"items": [
				["desert_prison_hq", 128], ["fortress_watchtower", 104], ["oil_pumpjack", 88],
				["desert_oil_refinery", 128], ["crashed_airplane_wreck", 120], ["solar_panel_array", 84],
				["oasis_palm_cluster", 76], ["desert_sandstone_ruins", 88], ["freight_locomotive", 108],
			],
		},
	]

	var total_saved: int = 0
	for pack: Dictionary in packs:
		var src_path: String = pack["src"] as String
		var out_dir: String = pack["out_dir"] as String
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))

		var sheet := Image.new()
		var err: Error = sheet.load(ProjectSettings.globalize_path(src_path))
		if err != OK:
			push_error("Failed to load sheet: %s (err=%d)" % [src_path, err])
			continue
		sheet.convert(Image.FORMAT_RGBA8)

		var cell_w: int = int(sheet.get_width() / 3)
		var cell_h: int = int(sheet.get_height() / 3)
		var items: Array = pack["items"] as Array

		for idx: int in range(items.size()):
			var col: int = idx % 3
			var row: int = int(idx / 3)
			var entry: Array = items[idx] as Array
			var item_name: String = entry[0] as String
			var target_max_dim: int = int(entry[1])

			var cell_img := Image.create_empty(cell_w, cell_h, false, Image.FORMAT_RGBA8)
			cell_img.blit_rect(sheet, Rect2i(col * cell_w, row * cell_h, cell_w, cell_h), Vector2i.ZERO)

			_key_out_magenta(cell_img)
			var cropped: Image = _crop_to_opaque(cell_img, 2)
			var final_img: Image = _scale_pixel_crisp(cropped, target_max_dim)
			_cleanup_alpha_and_despill(final_img)

			var out_path: String = "%s/%s.png" % [out_dir, item_name]
			var save_err: Error = final_img.save_png(ProjectSettings.globalize_path(out_path))
			if save_err == OK:
				total_saved += 1
			else:
				push_error("Failed to save %s" % out_path)

	print("[SLICE PIXEL PACKS] Saved %d clean transparent PNG sprites." % total_saved)
	quit(0)


func _is_magenta_bg(c: Color) -> bool:
	var min_rb: float = minf(c.r, c.b)
	var magenta_excess: float = min_rb - c.g
	# Pure magenta chroma-key: BOTH red and blue must be high while green is much lower.
	# Never eats orange/red crane booms (which have low blue).
	if magenta_excess > 0.20 and c.r > 0.48 and c.b > 0.48:
		return true
	# Soft pink-white bleed around searchlight beam (still requires elevated blue > green).
	if c.r > 0.78 and c.b > 0.62 and (c.b - c.g) > 0.14:
		return true
	return false


func _key_out_magenta(img: Image) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()

	# Pass 1: Clear all strong magenta pixels (including interior steel-lattice holes!)
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			if _is_magenta_bg(c):
				img.set_pixel(x, y, Color(0, 0, 0, 0))

	# Pass 2: Erode 1-2 px of residual pinkish JPG anti-aliasing fringe touching transparent pixels
	for _pass: int in range(2):
		var to_clear: Array[Vector2i] = []
		for y: int in range(h):
			for x: int in range(w):
				var c: Color = img.get_pixel(x, y)
				if c.a < 0.5:
					continue
				if not _touches_transparent(img, x, y, w, h):
					continue
				var pinkness: float = minf(c.r, c.b) - c.g
				if pinkness > 0.07 and c.r > 0.30 and c.b > 0.30:
					to_clear.append(Vector2i(x, y))
		for p: Vector2i in to_clear:
			img.set_pixel(p.x, p.y, Color(0, 0, 0, 0))


func _touches_transparent(img: Image, x: int, y: int, w: int, h: int) -> bool:
	if x <= 0 or y <= 0 or x >= w - 1 or y >= h - 1:
		return true
	if img.get_pixel(x - 1, y).a < 0.5:
		return true
	if img.get_pixel(x + 1, y).a < 0.5:
		return true
	if img.get_pixel(x, y - 1).a < 0.5:
		return true
	if img.get_pixel(x, y + 1).a < 0.5:
		return true
	return false


func _crop_to_opaque(img: Image, pad: int) -> Image:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var min_x: int = w
	var min_y: int = h
	var max_x: int = -1
	var max_y: int = -1

	for y: int in range(h):
		for x: int in range(w):
			if img.get_pixel(x, y).a >= 0.5:
				if x < min_x:
					min_x = x
				if y < min_y:
					min_y = y
				if x > max_x:
					max_x = x
				if y > max_y:
					max_y = y

	if max_x < min_x or max_y < min_y:
		return img

	var cw: int = (max_x - min_x + 1) + pad * 2
	var ch: int = (max_y - min_y + 1) + pad * 2
	var out := Image.create_empty(cw, ch, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	out.blit_rect(img, Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1), Vector2i(pad, pad))
	return out


func _scale_pixel_crisp(img: Image, target_max_dim: int) -> Image:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var max_dim: int = maxi(w, h)
	if max_dim <= target_max_dim:
		return img
	var scale: float = float(target_max_dim) / float(max_dim)
	var nw: int = maxi(8, int(round(float(w) * scale)))
	var nh: int = maxi(8, int(round(float(h) * scale)))
	var copy: Image = img.duplicate() as Image
	copy.resize(nw, nh, Image.INTERPOLATE_NEAREST)
	return copy


func _cleanup_alpha_and_despill(img: Image) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.5:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			# Despill magenta reflection inside thin trusses and edge pixels
			var min_rb: float = minf(c.r, c.b)
			if min_rb - c.g > 0.12 and c.b > 0.35:
				var avg_rg: float = (c.r + c.g) * 0.5
				img.set_pixel(x, y, Color(avg_rg, c.g, minf(c.b, avg_rg), 1.0))
			elif _touches_transparent(img, x, y, w, h) and (min_rb - c.g > 0.05) and c.b > 0.35:
				var neutral: float = (c.r + c.g + c.b) / 3.0 * 0.75
				img.set_pixel(x, y, Color(neutral, neutral, neutral, 1.0))
			else:
				img.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
