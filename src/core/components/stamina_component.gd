class_name StaminaComponent
extends Node
## Reusable stamina component for sprinting, melee swings, and dodging.

signal stamina_changed(current: float, max_value: float)
signal exhausted()

@export var max_stamina: float = 100.0
@export var regen_per_second: float = 18.0
@export var regen_delay: float = 1.1

var current_stamina: float = 100.0
var is_exhausted: bool = false
var _regen_cooldown: float = 0.0


func _ready() -> void:
	current_stamina = max_stamina
	stamina_changed.emit(current_stamina, max_stamina)


func _process(delta: float) -> void:
	if _regen_cooldown > 0.0:
		_regen_cooldown = maxf(0.0, _regen_cooldown - delta)
		return

	if current_stamina < max_stamina:
		current_stamina = minf(max_stamina, current_stamina + regen_per_second * delta)
		if is_exhausted and current_stamina >= max_stamina * 0.25:
			is_exhausted = false
		stamina_changed.emit(current_stamina, max_stamina)


func can_consume(amount: float) -> bool:
	return not is_exhausted and current_stamina >= amount


func consume(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if is_exhausted or current_stamina <= 0.0:
		return false

	current_stamina = maxf(0.0, current_stamina - amount)
	_regen_cooldown = regen_delay
	stamina_changed.emit(current_stamina, max_stamina)

	if current_stamina <= 0.0:
		is_exhausted = true
		exhausted.emit()
	return true


func get_ratio() -> float:
	return current_stamina / maxf(max_stamina, 1.0)
