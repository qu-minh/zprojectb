extends Node
## Central Game Manager handling high-level game state, pause mode, world seed, and player lookup.

var current_state: GameEnums.GameState = GameEnums.GameState.BOOT
var active_save_slot: String = "slot_1"
var current_world_seed: int = 20260420
var player_ref: Node2D = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if current_state == GameEnums.GameState.PLAYING:
			set_paused(true)
		elif current_state == GameEnums.GameState.PAUSED:
			set_paused(false)


## Transitions to a new top-level game state and notifies listeners via EventBus.
func set_state(new_state: GameEnums.GameState) -> void:
	if new_state == current_state:
		return
	var previous: GameEnums.GameState = current_state
	current_state = new_state
	get_tree().paused = (new_state == GameEnums.GameState.PAUSED)
	EventBus.game_state_changed.emit(previous, new_state)


## Convenience toggle for gameplay pause state.
func set_paused(should_pause: bool) -> void:
	if should_pause and current_state == GameEnums.GameState.PLAYING:
		set_state(GameEnums.GameState.PAUSED)
		EventBus.game_paused_changed.emit(true)
	elif not should_pause and current_state == GameEnums.GameState.PAUSED:
		set_state(GameEnums.GameState.PLAYING)
		EventBus.game_paused_changed.emit(false)


## Registers the active player instance for decoupled access across world & UI systems.
func register_player(player: Node2D) -> void:
	player_ref = player
	EventBus.player_spawned.emit(player)


## Starts a new survival world with an optional deterministic seed.
func start_new_world(world_seed: int = 0, slot_name: String = "slot_1") -> void:
	active_save_slot = slot_name
	current_world_seed = world_seed if world_seed != 0 else randi()
	WorldTimeManager.reset_clock(1, 8.0)
	set_state(GameEnums.GameState.PLAYING)
	SceneManager.go_to_world()
