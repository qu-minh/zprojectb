class_name ZombieBase
extends CharacterBody2D
## Base Zombie entity driven by EnemyData resource, Health/Hitbox/Hurtbox components,
## and open-world stealth noise investigation.

@export var enemy_data: EnemyData = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var hitbox_component: HitboxComponent = $HitboxComponent

var _investigate_target: Vector2 = Vector2.ZERO
var _has_investigate_target: bool = false


func _ready() -> void:
	add_to_group(GameConstants.GROUP_ENEMIES)
	add_to_group(GameConstants.GROUP_NOISE_LISTENERS)
	_apply_enemy_data()
	if animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation(&"idle"):
		animated_sprite.play(&"idle")
	health_component.died.connect(_on_died)
	EventBus.noise_emitted.connect(_on_noise_emitted)


func _physics_process(_delta: float) -> void:
	if GameManager.current_state != GameEnums.GameState.PLAYING or health_component.is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var chase_speed: float = enemy_data.chase_speed if enemy_data != null else 56.0
	var move_speed: float = enemy_data.move_speed if enemy_data != null else 38.0
	var vision: float = enemy_data.vision_radius if enemy_data != null else 112.0

	if GameManager.player_ref != null and is_instance_valid(GameManager.player_ref):
		var to_player: Vector2 = GameManager.player_ref.global_position - global_position
		if to_player.length() <= vision:
			velocity = to_player.normalized() * chase_speed
			_has_investigate_target = false
			animated_sprite.play(&"walk")
			move_and_slide()
			return

	if _has_investigate_target:
		var to_noise: Vector2 = _investigate_target - global_position
		if to_noise.length() <= 10.0:
			_has_investigate_target = false
			velocity = Vector2.ZERO
			animated_sprite.play(&"idle")
		else:
			velocity = to_noise.normalized() * move_speed
			animated_sprite.play(&"walk")
	else:
		velocity = Vector2.ZERO
		animated_sprite.play(&"idle")

	move_and_slide()


func _apply_enemy_data() -> void:
	if enemy_data == null:
		return
	health_component.max_health = enemy_data.max_health
	health_component.current_health = enemy_data.max_health
	hitbox_component.damage = enemy_data.attack_damage


func _on_noise_emitted(world_position: Vector2, radius: float, _intensity: float, source: Node) -> void:
	if source == self or health_component.is_dead:
		return
	var hearing: float = enemy_data.hearing_multiplier if enemy_data != null else 1.0
	if global_position.distance_to(world_position) <= radius * hearing:
		_investigate_target = world_position
		_has_investigate_target = true


func _on_died(_killer: Node) -> void:
	queue_free()
