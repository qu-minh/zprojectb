class_name CraftingRecipeData
extends Resource
## Data-driven crafting recipe mapping ingredient item IDs to output items.

@export var id: StringName = &""
@export var output_item: ItemData = null
@export_range(1, 99) var output_quantity: int = 1
## Dictionary mapping StringName (item_id) -> int (required quantity).
@export var ingredients: Dictionary = {}
@export var required_station_id: StringName = &""
@export_range(0.0, 30.0, 0.1) var craft_time: float = 1.0
