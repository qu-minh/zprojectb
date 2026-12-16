class_name HurtboxComponent
extends Area2D
## Area2D receiving hits from HitboxComponent and forwarding damage to a HealthComponent.

signal hit_received(hitbox: HitboxComponent, knockback_vector: Vector2)

@export var health_component: HealthComponent = null
@export var faction: GameEnums.Faction = GameEnums.Faction.ZOMBIE


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if not (area is HitboxComponent):
		return
	var hitbox: HitboxComponent = area as HitboxComponent
	if hitbox.faction == faction:
		return

	var knockback_dir: Vector2 = hitbox.get_hit_direction(global_position)
	var knockback_vec: Vector2 = knockback_dir * hitbox.knockback_force

	if health_component != null:
		var applied: bool = health_component.apply_damage(
			hitbox.damage,
			hitbox.damage_type,
			hitbox.damage_source
		)
		if applied:
			hitbox.notify_hit(self)
			hit_received.emit(hitbox, knockback_vec)
	else:
		hitbox.notify_hit(self)
		hit_received.emit(hitbox, knockback_vec)
