class_name HitboxComponent
extends Area2D
## Area2D emitting damage payload when overlapping a compatible HurtboxComponent.

signal hit_confirmed(hurtbox: HurtboxComponent)

@export var damage: float = 15.0
@export var knockback_force: float = 80.0
@export var damage_type: GameEnums.DamageType = GameEnums.DamageType.BLUNT
@export var faction: GameEnums.Faction = GameEnums.Faction.PLAYER
@export var damage_source: Node = null


func _ready() -> void:
	if damage_source == null:
		damage_source = get_parent()


func get_hit_direction(target_position: Vector2) -> Vector2:
	return (target_position - global_position).normalized()


func notify_hit(hurtbox: HurtboxComponent) -> void:
	hit_confirmed.emit(hurtbox)
