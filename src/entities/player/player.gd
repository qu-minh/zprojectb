class_name Player
extends CharacterBody2D
## Top-down 2D survival Player controller composed from modular Health, Hunger, Stamina,
## Inventory, Hurtbox, and NoiseEmitter components.

@export var walk_speed: float = 78.0
@export var sprint_speed: float = 126.0
@export var sprint_stamina_cost_per_sec: float = 24.0
@export var sprint_noise_interval: float = 0.45

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var hunger_component: HungerComponent = $HungerComponent
@onready var stamina_component: StaminaComponent = $StaminaComponent
@onready var inventory_component: InventoryComponent = $InventoryComponent
@onready var noise_emitter: NoiseEmitterComponent = $NoiseEmitterComponent

var facing: GameEnums.Direction4 = GameEnums.Direction4.DOWN
var _noise_timer: float = 0.0


func _ready() -> void:
	add_to_group(GameConstants.GROUP_PLAYER)
	if animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation(&"idle_down"):
		animated_sprite.play(&"idle_down")
	_wire_components()
	GameManager.register_player(self)


func _physics_process(delta: float) -> void:
	if GameManager.current_state != GameEnums.GameState.PLAYING or health_component.is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var input_dir: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var is_moving: bool = input_dir.length_squared() > 0.001
	var wants_sprint: bool = Input.is_action_pressed(&"sprint") and is_moving
	var is_sprinting: bool = false

	if wants_sprint and stamina_component.can_consume(sprint_stamina_cost_per_sec * delta):
		stamina_component.consume(sprint_stamina_cost_per_sec * delta)
		is_sprinting = true
		_noise_timer += delta
		if _noise_timer >= sprint_noise_interval:
			_noise_timer = 0.0
			noise_emitter.emit_noise(96.0, 0.7)
	else:
		_noise_timer = 0.0

	var target_speed: float = sprint_speed if is_sprinting else walk_speed
	velocity = input_dir * target_speed
	move_and_slide()

	if is_moving:
		_update_facing(input_dir)
	_update_animation(is_moving, is_sprinting)


func _wire_components() -> void:
	hunger_component.linked_health = health_component
	health_component.health_changed.connect(
		func(cur: float, mx: float) -> void: EventBus.player_health_changed.emit(cur, mx)
	)
	health_component.died.connect(
		func(_killer: Node) -> void:
			EventBus.player_died.emit()
			GameManager.set_state(GameEnums.GameState.GAME_OVER)
	)
	hunger_component.hunger_changed.connect(
		func(cur: float, mx: float) -> void: EventBus.player_hunger_changed.emit(cur, mx)
	)
	stamina_component.stamina_changed.connect(
		func(cur: float, mx: float) -> void: EventBus.player_stamina_changed.emit(cur, mx)
	)
	inventory_component.inventory_changed.connect(
		func() -> void: EventBus.player_inventory_changed.emit()
	)

	EventBus.player_health_changed.emit(health_component.current_health, health_component.max_health)
	EventBus.player_hunger_changed.emit(hunger_component.current_hunger, hunger_component.max_hunger)
	EventBus.player_stamina_changed.emit(stamina_component.current_stamina, stamina_component.max_stamina)


func _update_facing(dir: Vector2) -> void:
	if absf(dir.x) > absf(dir.y):
		facing = GameEnums.Direction4.RIGHT if dir.x > 0.0 else GameEnums.Direction4.LEFT
	else:
		facing = GameEnums.Direction4.DOWN if dir.y > 0.0 else GameEnums.Direction4.UP


func _update_animation(is_moving: bool, is_sprinting: bool) -> void:
	var prefix: String = "run_" if is_moving else "idle_"
	var dir_suffix: String = "down"
	match facing:
		GameEnums.Direction4.UP:
			dir_suffix = "up"
		GameEnums.Direction4.LEFT:
			dir_suffix = "left"
		GameEnums.Direction4.RIGHT:
			dir_suffix = "right"
		_:
			dir_suffix = "down"

	var anim_name: StringName = StringName(prefix + dir_suffix)
	if animated_sprite.animation != anim_name:
		animated_sprite.play(anim_name)
	animated_sprite.speed_scale = 1.45 if is_sprinting else 1.0
