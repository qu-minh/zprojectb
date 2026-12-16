class_name DamageInfo
extends RefCounted
## Structured combat damage payload passed between weapons, projectiles, and entities.

var amount: float = 0.0
var damage_type: GameEnums.DamageType = GameEnums.DamageType.BLUNT
var knockback_vector: Vector2 = Vector2.ZERO
var source: Node = null
var is_critical: bool = false


static func create(
	p_amount: float,
	p_type: GameEnums.DamageType = GameEnums.DamageType.BLUNT,
	p_knockback: Vector2 = Vector2.ZERO,
	p_source: Node = null,
	p_crit: bool = false
) -> DamageInfo:
	var info := DamageInfo.new()
	info.amount = p_amount
	info.damage_type = p_type
	info.knockback_vector = p_knockback
	info.source = p_source
	info.is_critical = p_crit
	return info
