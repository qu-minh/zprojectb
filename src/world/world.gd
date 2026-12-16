class_name World
extends Node2D
## Root gameplay scene coordinating editable WorldMap / Custom Map, Hybrid Chunk Streaming,
## Entities, Systems, Lighting, and HUD.

## Optional: Drag any custom map scene from src/world/maps/ here to replace the default WorldMap at runtime.
@export var custom_map_scene: PackedScene = null

@onready var chunk_manager: WorldChunkManager = $WorldChunkManager
@onready var player: Player = $Entities/Player
@onready var building_system: BuildingSystem = $Systems/BuildingSystem
@onready var zombie_director: ZombieDirector = $Systems/ZombieDirector
@onready var hud: HUD = $HUD


func _ready() -> void:
	GameManager.set_state(GameEnums.GameState.PLAYING)
	_apply_custom_map_if_assigned()

	# Keep Player at placed position (or PlayerSpawn marker if custom_map_scene provides one).
	chunk_manager.initialize(GameManager.current_world_seed, player)

	building_system.chunk_manager = chunk_manager
	hud.chunk_manager_ref = chunk_manager


func _apply_custom_map_if_assigned() -> void:
	if custom_map_scene == null:
		return

	var default_map: Node = get_node_or_null("WorldMap")
	if default_map != null:
		default_map.queue_free()

	var map_instance: Node = custom_map_scene.instantiate()
	map_instance.name = "ActiveCustomMap"
	add_child(map_instance)
	move_child(map_instance, 1)

	var spawn_marker: Marker2D = map_instance.get_node_or_null("PlayerSpawn") as Marker2D
	if spawn_marker != null:
		player.global_position = spawn_marker.global_position


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_before_exit()


func _save_before_exit() -> void:
	if chunk_manager != null:
		chunk_manager.save_all_dirty_chunks()
	if player != null and is_instance_valid(player):
		SaveManager.save_world_meta(GameManager.active_save_slot, {
			"player_position": { "x": player.global_position.x, "y": player.global_position.y },
			"player_health": player.health_component.current_health,
			"player_hunger": player.hunger_component.current_hunger,
		})
