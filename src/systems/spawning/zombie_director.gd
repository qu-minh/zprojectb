class_name ZombieDirector
extends Node
## Open-world AI Director controlling zombie spawn budgets around the player based on
## time of day, biome density, active cap, and stealth noise events.

@export var zombie_scene: PackedScene = null
@export var entities_root: Node2D = null
@export var max_active_zombies: int = 40
@export var spawn_interval_seconds: float = 6.0
@export var min_spawn_distance: float = 220.0
@export var max_spawn_distance: float = 360.0
@export var enabled: bool = false

var _spawn_timer: float = 0.0


func _ready() -> void:
	EventBus.night_started.connect(_on_night_started)


func _process(delta: float) -> void:
	if not enabled or GameManager.current_state != GameEnums.GameState.PLAYING:
		return
	if zombie_scene == null or entities_root == null or GameManager.player_ref == null:
		return

	_spawn_timer += delta
	var effective_interval: float = spawn_interval_seconds * (0.6 if WorldTimeManager.is_night() else 1.0)
	if _spawn_timer >= effective_interval:
		_spawn_timer = 0.0
		_try_spawn_zombie()


func _try_spawn_zombie() -> void:
	var active_count: int = get_tree().get_nodes_in_group(GameConstants.GROUP_ENEMIES).size()
	if active_count >= max_active_zombies:
		return

	var angle: float = randf() * TAU
	var dist: float = randf_range(min_spawn_distance, max_spawn_distance)
	var spawn_pos: Vector2 = GameManager.player_ref.global_position + Vector2.from_angle(angle) * dist

	var zombie_node: Node = zombie_scene.instantiate()
	if zombie_node is Node2D:
		(zombie_node as Node2D).global_position = spawn_pos.round()
		entities_root.add_child(zombie_node)


func _on_night_started(day_count: int) -> void:
	EventBus.notification_requested.emit("Night %d has fallen. Stay quiet." % day_count, &"warning")
