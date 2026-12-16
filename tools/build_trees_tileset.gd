extends SceneTree
## Generates res://assets/art/tiles/trees_tileset.tres for painting full Y-sorted trees
## directly with Godot's TileMapLayer brush, complete with trunk-base pivot & trunk-only collision.
## Run via: godot_console.exe --headless --path . --script res://tools/build_trees_tileset.gd


func _init() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1) # Layer 1: world_walls
	ts.set_physics_layer_collision_mask(0, 0)

	# [source_name, texture_path, texture_origin_y (shifts canopy UP so trunk sits at cell center), trunk_half_w, trunk_half_h]
	var tree_defs: Array[Array] = [
		["BigOakGreen", "res://assets/art/objects/Nature/Green/Tree_5_Big_Green.png", 22, 6.0, 3.5],
		["NormalTreeGreen", "res://assets/art/objects/Nature/Green/Tree_3_Normal_Green.png", 12, 4.5, 3.0],
		["SpruceGreen", "res://assets/art/objects/Nature/Green/Tree_1_Spruce_Green.png", 12, 4.0, 3.0],
		["SnowPine", "res://assets/art/objects/PixelCityPack/arctic/snow_pine_tree.png", 32, 7.0, 4.0],
		["OasisPalms", "res://assets/art/objects/PixelCityPack/desert_prison/oasis_palm_cluster.png", 28, 12.0, 5.0],
		["CharredDeadTree", "res://assets/art/objects/PixelCityPack/industrial_volcano/charred_dead_tree.png", 26, 6.0, 3.5],
	]

	for i: int in range(tree_defs.size()):
		var d: Array = tree_defs[i]
		var tex: Texture2D = load(d[1] as String) as Texture2D
		if tex == null:
			push_error("Missing tree texture: %s" % (d[1] as String))
			continue

		var atlas := TileSetAtlasSource.new()
		atlas.resource_name = d[0] as String
		atlas.texture = tex
		atlas.texture_region_size = Vector2i(tex.get_width(), tex.get_height())
		ts.add_source(atlas, i)

		atlas.create_tile(Vector2i.ZERO)
		var td: TileData = atlas.get_tile_data(Vector2i.ZERO, 0)
		td.texture_origin = Vector2i(0, int(d[2]))
		td.y_sort_origin = 0
		var hw: float = float(d[3])
		var hh: float = float(d[4])
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh),
		]))

	var err: Error = ResourceSaver.save(ts, "res://assets/art/tiles/trees_tileset.tres")
	if err != OK:
		push_error("Failed to save trees_tileset.tres (err=%d)" % err)
		quit(1)
		return

	print("[TREES TILESET] Saved 6 Y-sorted brush trees to res://assets/art/tiles/trees_tileset.tres.")
	quit(0)
