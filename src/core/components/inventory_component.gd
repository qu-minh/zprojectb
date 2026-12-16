class_name InventoryComponent
extends Node
## Slot-based inventory component shared by Player, Loot Containers, Vehicles, and Storage Boxes.

signal inventory_changed()
signal item_added(item: ItemData, quantity: int)
signal item_removed(item_id: StringName, quantity: int)

@export_range(1, 100) var slot_count: int = 20

## Each slot is either {} (empty) or { "item": ItemData, "quantity": int }.
var slots: Array[Dictionary] = []


func _ready() -> void:
	_init_slots()


func _init_slots() -> void:
	if slots.size() == slot_count:
		return
	slots.clear()
	for _i: int in range(slot_count):
		slots.append({})


## Adds up to quantity of item. Returns leftover amount that could not fit.
func add_item(item: ItemData, quantity: int = 1) -> int:
	if item == null or quantity <= 0:
		return quantity
	_init_slots()

	var remaining: int = quantity

	# Pass 1: stack onto existing matching slots.
	for slot: Dictionary in slots:
		if remaining <= 0:
			break
		if slot.is_empty():
			continue
		var slot_item: ItemData = slot["item"] as ItemData
		if slot_item != null and slot_item.id == item.id:
			var current_qty: int = int(slot["quantity"])
			var space: int = item.max_stack - current_qty
			if space > 0:
				var added: int = mini(space, remaining)
				slot["quantity"] = current_qty + added
				remaining -= added

	# Pass 2: fill empty slots.
	for i: int in range(slots.size()):
		if remaining <= 0:
			break
		if slots[i].is_empty():
			var added: int = mini(item.max_stack, remaining)
			slots[i] = {
				"item": item,
				"quantity": added,
			}
			remaining -= added

	var total_added: int = quantity - remaining
	if total_added > 0:
		item_added.emit(item, total_added)
		inventory_changed.emit()
	return remaining


## Removes up to quantity of an item by ID. Returns true if the full requested amount was removed.
func remove_item_by_id(item_id: StringName, quantity: int = 1) -> bool:
	if quantity <= 0 or get_item_count(item_id) < quantity:
		return false

	var remaining: int = quantity
	for i: int in range(slots.size() - 1, -1, -1):
		if remaining <= 0:
			break
		var slot: Dictionary = slots[i]
		if slot.is_empty():
			continue
		var slot_item: ItemData = slot["item"] as ItemData
		if slot_item != null and slot_item.id == item_id:
			var take: int = mini(int(slot["quantity"]), remaining)
			slot["quantity"] = int(slot["quantity"]) - take
			remaining -= take
			if int(slot["quantity"]) <= 0:
				slots[i] = {}

	item_removed.emit(item_id, quantity)
	inventory_changed.emit()
	return true


func get_item_count(item_id: StringName) -> int:
	var total: int = 0
	for slot: Dictionary in slots:
		if slot.is_empty():
			continue
		var slot_item: ItemData = slot["item"] as ItemData
		if slot_item != null and slot_item.id == item_id:
			total += int(slot["quantity"])
	return total


func has_items(requirements: Dictionary) -> bool:
	for req_id: Variant in requirements.keys():
		var item_id: StringName = StringName(req_id)
		var needed: int = int(requirements[req_id])
		if get_item_count(item_id) < needed:
			return false
	return true
