class_name ItemData
extends Resource
## Base data definition for every item in the game (materials, gear, consumables, buildables).

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var category: GameEnums.ItemCategory = GameEnums.ItemCategory.MATERIAL
@export var icon: Texture2D = null
@export_range(1, 999) var max_stack: int = 16
@export_range(0.0, 100.0, 0.1) var weight: float = 0.5
@export var droppable: bool = true
