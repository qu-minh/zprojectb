class_name HungerComponent
extends Node
## Survival hunger drain & starvation tick component.

signal hunger_changed(current: float, max_value: float)
signal starvation_tick(damage_amount: float)

@export var max_hunger: float = 100.0
@export var drain_per_second: float = 0.15
@export var starvation_damage_per_second: float = 2.0
@export var linked_health: HealthComponent = null

var current_hunger: float = 100.0
var _starvation_accum: float = 0.0


func _ready() -> void:
	current_hunger = max_hunger
	hunger_changed.emit(current_hunger, max_hunger)


func _process(delta: float) -> void:
	if GameManager.current_state != GameEnums.GameState.PLAYING:
		return

	if current_hunger > 0.0:
		var prev: float = current_hunger
		current_hunger = maxf(0.0, current_hunger - drain_per_second * delta)
		if not is_equal_approx(prev, current_hunger):
			hunger_changed.emit(current_hunger, max_hunger)
	else:
		_starvation_accum += delta
		if _starvation_accum >= 1.0:
			_starvation_accum -= 1.0
			starvation_tick.emit(starvation_damage_per_second)
			if linked_health != null:
				linked_health.apply_damage(
					starvation_damage_per_second,
					GameEnums.DamageType.STARVATION,
					self
				)


func restore(amount: float) -> void:
	if amount <= 0.0:
		return
	current_hunger = minf(max_hunger, current_hunger + amount)
	hunger_changed.emit(current_hunger, max_hunger)


func get_ratio() -> float:
	return current_hunger / maxf(max_hunger, 1.0)
