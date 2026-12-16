@tool
class_name BiomeData
extends Resource
## Visual, environmental, and spawning parameters for an open-world biome region.

@export var id: StringName = &""
@export var display_name: String = ""
@export var biome_type: GameEnums.BiomeType = GameEnums.BiomeType.GRASSLAND
@export var ground_base_color: Color = Color(0.28, 0.42, 0.24, 1.0)
@export var ground_accent_color: Color = Color(0.22, 0.35, 0.19, 1.0)
@export var tileset_texture: Texture2D = null
@export_range(0.0, 1.0) var prop_density: float = 0.08
@export_range(0.0, 1.0) var zombie_density: float = 0.35
@export var default_loot_table: LootTableData = null
