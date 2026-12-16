class_name HealthComponent
extends Node
## Reusable health & damage component attachable to Player, Zombies, Buildables, or Vehicles.

signal health_changed(current: float, max_value: float)
signal damaged(amount: float, damage_type: GameEnums.DamageType, source: Node)
signal healed(amount: float)
signal died(killer: Node)

@export var max_health: float = 100.0
@export var invulnerability_duration: float = 0.0

var current_health: float = 100.0
var is_dead: bool = false
var _invulnerable_timer: float = 0.0


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


func _process(delta: float) -> void:
	if _invulnerable_timer > 0.0:
		_invulnerable_timer = maxf(0.0, _invulnerable_timer - delta)


func apply_damage(
	amount: float,
	damage_type: GameEnums.DamageType = GameEnums.DamageType.BLUNT,
	source: Node = null
) -> bool:
	if is_dead or amount <= 0.0 or _invulnerable_timer > 0.0:
		return false

	current_health = maxf(0.0, current_health - amount)
	if invulnerability_duration > 0.0:
		_invulnerable_timer = invulnerability_duration

	damaged.emit(amount, damage_type, source)
	health_changed.emit(current_health, max_health)
	EventBus.entity_damaged.emit(get_parent(), amount, damage_type, source)

	if current_health <= 0.0:
		is_dead = true
		died.emit(source)
		EventBus.entity_killed.emit(get_parent(), source)
	return true


func heal(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return
	var previous: float = current_health
	current_health = minf(max_health, current_health + amount)
	var delta_healed: float = current_health - previous
	if delta_healed > 0.0:
		healed.emit(delta_healed)
		health_changed.emit(current_health, max_health)


func get_ratio() -> float:
	return current_health / maxf(max_health, 1.0)
