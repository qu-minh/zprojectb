extends SceneTree
## Generates native Godot 4.7 .tres TileSet (with per-tile collisions & hazard custom data)
## and SpriteFrames resources for Player and Zombie.
## Run via: godot_console.exe --headless --path . --script res://tools/build_resources.gd


func _init() -> void:
	_build_world_tileset()
	_build_player_sprite_frames()
	_build_zombie_sprite_frames()
	print("[BUILD RESOURCES] Generated world_tileset.tres (10 sources + collisions), player_sprite_frames.tres, zombie_small_sprite_frames.tres.")
	quit(0)


func _build_world_tileset() -> void:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(16, 16)

	# Physics layer 0 -> Layer 1 ("world_walls")
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)

	# Custom data layer 0 -> "hazard_damage" (e.g. molten lava)
	tileset.add_custom_data_layer()
	tileset.set_custom_data_layer_name(0, "hazard_damage")
	tileset.set_custom_data_layer_type(0, TYPE_INT)

	# Source index map:
	# 0: Background_Green, 1: Background_Dark-Green, 2: Background_Bleak-Yellow
	# 3: Brick-Wall (solid), 4: Iron-Fence (solid), 5: Buildings_gray (solid)
	# 6: Roof, 7: Garbage, 8: Wire-Fence (solid), 9: Custom Biomes (selective solids + lava hazard)
	var source_paths: Array[String] = [
		"res://assets/art/tiles/Background_Green_TileSet.png",
		"res://assets/art/tiles/Background_Dark-Green_TileSet.png",
		"res://assets/art/tiles/Background_Bleak-Yellow_TileSet.png",
		"res://assets/art/tiles/Brick-Wall_TileSet.png",
		"res://assets/art/tiles/Iron-Fence_TileSet.png",
		"res://assets/art/tiles/Buildings/Buildings_gray_TileSet.png",
		"res://assets/art/tiles/Roof_TileSet.png",
		"res://assets/art/tiles/Garbage_TileSet.png",
		"res://assets/art/tiles/Wire-Fence/Wire-Fence_TileSet.png",
		"res://assets/art/tiles/custom_biomes_tileset.png",
	]

	var solid_sources: Array[int] = [3, 4, 5, 8]
	var custom_solid_tiles: Array[Vector2i] = [
		Vector2i(0, 0), # Deep ocean
		Vector2i(1, 0), # Shallow ocean
		Vector2i(2, 0), # Arctic ocean
		Vector2i(4, 1), # Snow cliff
		Vector2i(5, 1), # Snow mountain
		Vector2i(3, 2), # Desert cliff
		Vector2i(4, 2), # Oasis water
		Vector2i(2, 3), # Lava
		Vector2i(3, 3), # Quarry wall
		Vector2i(10, 4), # Broken bridge gap
		Vector2i(15, 4), # Stadium stands
		Vector2i(0, 5), # Quarantine concrete wall H
		Vector2i(1, 5), # Quarantine concrete wall V
		Vector2i(2, 5), # Quarantine concrete corner
	]
	var full_box := PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8),
	])

	for source_id: int in range(source_paths.size()):
		var tex: Texture2D = load(source_paths[source_id]) as Texture2D
		if tex == null:
			push_error("Failed to load tileset texture: %s" % source_paths[source_id])
			continue

		var atlas := TileSetAtlasSource.new()
		atlas.texture = tex
		atlas.texture_region_size = Vector2i(16, 16)
		# Per godot-tilemap best practice: add source BEFORE create_tile so TileData sees physics/custom layers!
		tileset.add_source(atlas, source_id)

		var img: Image = tex.get_image()
		var cols: int = int(img.get_width() / 16)
		var rows: int = int(img.get_height() / 16)
		for y: int in range(rows):
			for x: int in range(cols):
				if _tile_has_visible_pixels(img, x * 16, y * 16, 16, 16):
					var coord := Vector2i(x, y)
					atlas.create_tile(coord)
					var tile_data: TileData = atlas.get_tile_data(coord, 0)
					if tile_data == null:
						continue
					if solid_sources.has(source_id) or (source_id == 9 and custom_solid_tiles.has(coord)):
						tile_data.add_collision_polygon(0)
						tile_data.set_collision_polygon_points(0, 0, full_box)
					if source_id == 9 and coord == Vector2i(2, 3):
						tile_data.set_custom_data("hazard_damage", 15)

	var err: Error = ResourceSaver.save(tileset, "res://assets/art/tiles/world_tileset.tres")
	if err != OK:
		push_error("Failed to save world_tileset.tres (err=%d)" % err)


func _tile_has_visible_pixels(img: Image, start_x: int, start_y: int, w: int, h: int) -> bool:
	for py: int in range(start_y, start_y + h):
		for px: int in range(start_x, start_x + w):
			if img.get_pixel(px, py).a > 0.05:
				return true
	return false


func _build_player_sprite_frames() -> void:
	var frames := SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")

	var defs: Array[Array] = [
		[&"idle_down", "res://assets/art/characters/Main/Idle/Character_down_idle-Sheet6.png", 6, 7.0],
		[&"idle_up", "res://assets/art/characters/Main/Idle/Character_up_idle-Sheet6.png", 6, 7.0],
		[&"idle_right", "res://assets/art/characters/Main/Idle/Character_side_idle-Sheet6.png", 6, 7.0],
		[&"idle_left", "res://assets/art/characters/Main/Idle/Character_side-left_idle-Sheet6.png", 6, 7.0],
		[&"run_down", "res://assets/art/characters/Main/Run/Character_down_run-Sheet6.png", 6, 10.0],
		[&"run_up", "res://assets/art/characters/Main/Run/Character_up_run-Sheet6.png", 6, 10.0],
		[&"run_right", "res://assets/art/characters/Main/Run/Character_side_run-Sheet6.png", 6, 10.0],
		[&"run_left", "res://assets/art/characters/Main/Run/Character_side-left_run-Sheet6.png", 6, 10.0],
	]

	for d: Array in defs:
		_add_strip(frames, d[0] as StringName, d[1] as String, int(d[2]), float(d[3]))

	var err: Error = ResourceSaver.save(frames, "res://src/entities/player/player_sprite_frames.tres")
	if err != OK:
		push_error("Failed to save player_sprite_frames.tres (err=%d)" % err)


func _build_zombie_sprite_frames() -> void:
	var frames := SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")

	_add_strip(frames, &"idle", "res://assets/art/enemies/Zombie_Small/Zombie_Small_Down_Idle-Sheet6.png", 6, 6.0)
	_add_strip(frames, &"walk", "res://assets/art/enemies/Zombie_Small/Zombie_Small_Down_walk-Sheet6.png", 6, 8.0)

	var err: Error = ResourceSaver.save(frames, "res://src/entities/enemies/zombie_small_sprite_frames.tres")
	if err != OK:
		push_error("Failed to save zombie_small_sprite_frames.tres (err=%d)" % err)


func _add_strip(frames: SpriteFrames, anim_name: StringName, texture_path: String, frame_count: int, fps: float) -> void:
	var sheet: Texture2D = load(texture_path) as Texture2D
	if sheet == null:
		push_error("Failed to load spritesheet: %s" % texture_path)
		return

	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, true)

	var fw: int = int(sheet.get_width() / maxi(frame_count, 1))
	var fh: int = sheet.get_height()
	for i: int in range(frame_count):
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(i * fw, 0, fw, fh)
		frames.add_frame(anim_name, atlas)
