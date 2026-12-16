class_name BuildableData
extends ItemData
## Configuration for player-built structures (walls, gates, barricades, crafting stations).

@export var buildable_scene: PackedScene = null
@export var footprint_tiles: Vector2i = Vector2i.ONE
@export var max_health: float = 150.0
@export var blocks_movement: bool = true
@export var blocks_sight: bool = false
@export var allow_rotation: bool = false
@export var place_sfx: AudioStream = null
