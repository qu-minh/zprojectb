extends SceneTree
## Generates res://src/world/maps/pixel_asset_palette.tscn — a clean LEGO-style kitbash palette
## containing all 36 high-detail pixel-art landmarks arranged in 4 themed rows with ready-made
## StaticBody2D colliders so the user can Ctrl+C / Ctrl+V any building onto their own maps.
## Run via: godot_console.exe --headless --path . --script res://tools/build_pixel_palette.gd


func _init() -> void:
	var root_node := Node2D.new()
	root_node.name = "PixelAssetPalette"

	var rows: Array[Dictionary] = [
		{
			"title": "1. CITY, SEAPORT & AIRPORT (Thanh Pho, Cang & San Bay)",
			"folder": "CityPort",
			"dir": "res://assets/art/objects/PixelCityPack/city_port",
			"items": [
				"skyscraper_overgrown", "apartment_ruined", "suburban_house_red",
				"suburban_house_blue", "city_stadium", "port_gantry_crane",
				"cargo_ship", "passenger_airplane", "coastal_lighthouse",
			],
		},
		{
			"title": "2. NUCLEAR INDUSTRIAL & VOLCANO (Cong Nghiep & Nui Lua)",
			"folder": "IndustrialVolcano",
			"dir": "res://assets/art/objects/PixelCityPack/industrial_volcano",
			"items": [
				"nuclear_cooling_tower", "industrial_factory", "fuel_silo_tanks",
				"power_pylon", "radio_tower", "volcano_active",
				"military_watchtower", "military_tent", "charred_dead_tree",
			],
		},
		{
			"title": "3. ARCTIC SNOW FRONTIER (Vung Tuyet Bac Cuc)",
			"folder": "ArcticFrontier",
			"dir": "res://assets/art/objects/PixelCityPack/arctic",
			"items": [
				"arctic_hangar", "arctic_radar_dome", "arctic_oil_rig",
				"snow_log_cabin", "snow_pine_tree", "snow_mountain_peak",
				"sea_ice_floe", "arctic_humvee", "survivor_campfire",
			],
		},
		{
			"title": "4. DESERT WASTELAND & PRISON FORT (Sa Mac & Nha Tu Quan Su)",
			"folder": "DesertPrison",
			"dir": "res://assets/art/objects/PixelCityPack/desert_prison",
			"items": [
				"desert_prison_hq", "fortress_watchtower", "oil_pumpjack",
				"desert_oil_refinery", "crashed_airplane_wreck", "solar_panel_array",
				"oasis_palm_cluster", "desert_sandstone_ruins", "freight_locomotive",
			],
		},
	]

	var spacing_x: float = 170.0
	var spacing_y: float = 190.0

	for r_idx: int in range(rows.size()):
		var row_cfg: Dictionary = rows[r_idx]
		var base_y: float = 64.0 + float(r_idx) * spacing_y

		var header := Label.new()
		header.name = "Header_%s" % (row_cfg["folder"] as String)
		header.position = Vector2(24.0, base_y - 36.0)
		header.text = row_cfg["title"] as String
		header.add_theme_font_size_override(&"font_size", 14)
		header.add_theme_color_override(&"font_color", Color(0.96, 0.90, 0.62, 1.0))
		root_node.add_child(header)
		header.owner = root_node

		var group_node := Node2D.new()
		group_node.name = row_cfg["folder"] as String
		root_node.add_child(group_node)
		group_node.owner = root_node

		var dir_path: String = row_cfg["dir"] as String
		var items: Array = row_cfg["items"] as Array
		for c_idx: int in range(items.size()):
			var item_id: String = items[c_idx] as String
			var tex_path: String = "%s/%s.png" % [dir_path, item_id]
			var tex: Texture2D = load(tex_path) as Texture2D
			if tex == null:
				push_error("Missing texture: %s" % tex_path)
				continue

			var pos := Vector2(90.0 + float(c_idx) * spacing_x, base_y + 52.0)

			var body := StaticBody2D.new()
			body.name = _to_pascal(item_id)
			body.position = pos
			body.collision_layer = 1
			body.collision_mask = 0
			group_node.add_child(body)
			body.owner = root_node

			var spr := Sprite2D.new()
			spr.name = "Sprite2D"
			spr.texture = tex
			body.add_child(spr)
			spr.owner = root_node

			var col := CollisionShape2D.new()
			col.name = "CollisionShape2D"
			var rect := RectangleShape2D.new()
			rect.size = Vector2(maxf(16.0, float(tex.get_width()) * 0.72), maxf(14.0, float(tex.get_height()) * 0.42))
			col.shape = rect
			col.position = Vector2(0.0, float(tex.get_height()) * 0.22)
			body.add_child(col)
			col.owner = root_node

			var tag := Label.new()
			tag.name = "Tag_%s" % item_id
			tag.position = Vector2(pos.x - 68.0, pos.y + 62.0)
			tag.size = Vector2(136.0, 20.0)
			tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tag.text = item_id
			tag.add_theme_font_size_override(&"font_size", 8)
			tag.add_theme_color_override(&"font_color", Color(0.82, 0.86, 0.90, 1.0))
			root_node.add_child(tag)
			tag.owner = root_node

	var packed := PackedScene.new()
	var err: Error = packed.pack(root_node)
	if err != OK:
		push_error("Failed to pack pixel_asset_palette.tscn (err=%d)" % err)
		quit(1)
		return

	var save_path: String = "res://src/world/maps/pixel_asset_palette.tscn"
	var save_err: Error = ResourceSaver.save(packed, save_path)
	root_node.free()
	if save_err != OK:
		push_error("Failed to save %s (err=%d)" % [save_path, save_err])
		quit(1)
		return

	print("[PIXEL ASSET PALETTE] Saved 36 kitbash buildings/landmarks to %s." % save_path)
	quit(0)


func _to_pascal(snake: String) -> String:
	var parts: PackedStringArray = snake.split("_")
	var out: String = ""
	for p: String in parts:
		if p.length() > 0:
			out += p.substr(0, 1).to_upper() + p.substr(1)
	return out
