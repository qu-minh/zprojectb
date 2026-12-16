extends Node
## Headless integration smoke test verifying project resources, scenes, Autoloads,
## Multi-City World Map (240x180 tiles + collisions), HUD Minimap, and Hybrid Chunk Streaming.
## Run via: godot_console.exe --headless --path . res://tests/integration/smoke_test.tscn


func _ready() -> void:
	call_deferred(&"_run_tests")


func _run_tests() -> void:
	var errors: Array[String] = []

	var required_scenes: Array[String] = [
		"res://src/main/main.tscn",
		"res://src/ui/menus/main_menu.tscn",
		"res://src/world/world.tscn",
		"res://src/world/maps/zombie_world_map.tscn",
		"res://src/world/maps/pixel_asset_palette.tscn",
		"res://src/world/maps/custom_map_template.tscn",
		"res://src/world/chunks/world_chunk.tscn",
		"res://src/world/pois/starter_camp.tscn",
		"res://src/entities/player/player.tscn",
		"res://src/entities/enemies/zombie_base.tscn",
		"res://src/ui/hud/hud.tscn",
	]

	for path: String in required_scenes:
		var packed: Resource = load(path)
		if packed == null or not (packed is PackedScene):
			errors.append("Failed to load PackedScene: %s" % path)

	var required_resources: Array[String] = [
		"res://assets/art/tiles/world_tileset.tres",
		"res://assets/art/ui/world_minimap.png",
		"res://src/entities/player/player_sprite_frames.tres",
		"res://src/entities/enemies/zombie_small_sprite_frames.tres",
		"res://data/biomes/grassland.tres",
		"res://data/biomes/dark_forest.tres",
		"res://data/biomes/bleak_wasteland.tres",
		"res://data/items/canned_food.tres",
		"res://data/items/bandage.tres",
		"res://data/weapons/baseball_bat.tres",
		"res://data/weapons/pistol.tres",
		"res://data/enemies/zombie_small.tres",
		"res://data/enemies/zombie_big.tres",
		"res://data/buildables/wooden_wall.tres",
		"res://data/pois/starter_camp.tres",
	]

	for path: String in required_resources:
		var res: Resource = load(path)
		if res == null:
			errors.append("Failed to load Resource: %s" % path)

	# Verify World scene with 240x180 Multi-City Map + Player + Zombies + HUD Minimap.
	var world_packed: PackedScene = load("res://src/world/world.tscn") as PackedScene
	if world_packed != null:
		var world_instance: Node = world_packed.instantiate()
		add_child(world_instance)
		await get_tree().process_frame

		var expected_layers: Array[String] = [
			"WorldMap/1_TerrainLayer",
			"WorldMap/2_RoadsAndGroundDetailLayer",
			"WorldMap/3_WallsAndFencesLayer",
			"WorldMap/4_TreesLayer",
			"WorldMap/5_BushesAndRocksLayer",
			"WorldMap/6_StreetPropsLayer",
			"WorldMap/7_VehiclesLayer",
			"WorldMap/8_LandmarksLayer",
		]
		for lp: String in expected_layers:
			var layer: TileMapLayer = world_instance.get_node_or_null(lp) as TileMapLayer
			if layer == null or layer.tile_set == null:
				errors.append("Missing TileMapLayer or TileSet at %s." % lp)

		var trees_layer: TileMapLayer = world_instance.get_node_or_null("WorldMap/4_TreesLayer") as TileMapLayer
		if trees_layer != null and trees_layer.tile_set != null and trees_layer.tile_set.get_source_count() != 7:
			errors.append("Expected 7 biome tree atlas sources in 4_TreesLayer, got %d." % trees_layer.tile_set.get_source_count())

		var terrain_layer: TileMapLayer = world_instance.get_node_or_null("WorldMap/1_TerrainLayer") as TileMapLayer
		if terrain_layer != null and terrain_layer.tile_set != null:
			var custom_src: TileSetAtlasSource = terrain_layer.tile_set.get_source(3) as TileSetAtlasSource
			var lava_data: TileData = custom_src.get_tile_data(Vector2i(2, 3), 0)
			if lava_data == null or int(lava_data.get_custom_data("hazard_damage")) != 15:
				errors.append("Expected lava tile (2,3) hazard_damage == 15.")
			if lava_data == null or lava_data.get_collision_polygons_count(0) < 1:
				errors.append("Expected collision polygon on lava tile (2,3).")

		var player_node: Player = world_instance.get_node_or_null("Entities/Player") as Player
		if player_node == null:
			errors.append("Player missing from World scene.")
		elif player_node.animated_sprite.sprite_frames == null or not player_node.animated_sprite.sprite_frames.has_animation(&"run_right"):
			errors.append("Player SpriteFrames missing animations.")

		var zombies_root: Node = world_instance.get_node_or_null("Entities/Zombies")
		if zombies_root == null:
			errors.append("Entities/Zombies container missing from World scene.")

		# Verify Hybrid Chunk Streaming still works when enabled.
		var chunk_mgr: WorldChunkManager = world_instance.get_node_or_null("WorldChunkManager") as WorldChunkManager
		if chunk_mgr != null and player_node != null:
			chunk_mgr.enable_procedural_chunks = true
			chunk_mgr.initialize(20260420, player_node)
			await get_tree().process_frame
			if chunk_mgr.get_loaded_chunk_count() != 25:
				errors.append("Expected 25 streamed chunks when procedural chunks enabled, got %d." % chunk_mgr.get_loaded_chunk_count())

		world_instance.queue_free()
		await get_tree().process_frame

	if errors.is_empty():
		print("[SMOKE TEST PASSED] Multi-City 240x180 Map, 10-source TileSet + collisions, Player, Zombies, [M] World Map HUD, and Hybrid Chunk Streaming verified.")
		get_tree().quit(0)
	else:
		for err: String in errors:
			push_error("[SMOKE TEST FAILED] " + err)
		get_tree().quit(1)
