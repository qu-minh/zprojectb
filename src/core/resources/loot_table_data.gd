class_name LootTableData
extends Resource
## Weighted drop table used by loot containers, zombies, and world pickups.

@export var id: StringName = &""
@export_range(0, 10) var min_rolls: int = 1
@export_range(1, 15) var max_rolls: int = 3
## Array of Dictionaries: { "item": ItemData, "weight": float, "min_qty": int, "max_qty": int }
@export var entries: Array[Dictionary] = []


## Rolls random item stacks using a provided RandomNumberGenerator for deterministic world loot.
func roll(rng: RandomNumberGenerator) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	if entries.is_empty():
		return results

	var total_weight: float = 0.0
	for entry: Dictionary in entries:
		total_weight += maxf(float(entry.get("weight", 0.0)), 0.0)
	if total_weight <= 0.0:
		return results

	var rolls: int = rng.randi_range(min_rolls, maxi(min_rolls, max_rolls))
	for _i: int in range(rolls):
		var pick: float = rng.randf() * total_weight
		var accum: float = 0.0
		for entry: Dictionary in entries:
			accum += maxf(float(entry.get("weight", 0.0)), 0.0)
			if pick <= accum:
				var min_q: int = int(entry.get("min_qty", 1))
				var max_q: int = maxi(min_q, int(entry.get("max_qty", 1)))
				results.append({
					"item": entry.get("item", null),
					"quantity": rng.randi_range(min_q, max_q),
				})
				break
	return results
