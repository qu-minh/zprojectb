class_name CraftingSystem
extends Node
## Stateless/data-driven crafting validator & executor operating on InventoryComponent and CraftingRecipeData.

@export var available_recipes: Array[CraftingRecipeData] = []


func can_craft(
	recipe: CraftingRecipeData,
	inventory: InventoryComponent,
	nearby_station_id: StringName = &""
) -> bool:
	if recipe == null or inventory == null or recipe.output_item == null:
		return false
	if recipe.required_station_id != &"" and recipe.required_station_id != nearby_station_id:
		return false
	return inventory.has_items(recipe.ingredients)


func craft(
	recipe: CraftingRecipeData,
	inventory: InventoryComponent,
	nearby_station_id: StringName = &""
) -> bool:
	if not can_craft(recipe, inventory, nearby_station_id):
		return false

	for req_id: Variant in recipe.ingredients.keys():
		var item_id: StringName = StringName(req_id)
		var qty: int = int(recipe.ingredients[req_id])
		inventory.remove_item_by_id(item_id, qty)

	inventory.add_item(recipe.output_item, recipe.output_quantity)
	EventBus.item_crafted.emit(recipe.id)
	return true
