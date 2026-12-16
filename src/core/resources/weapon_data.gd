class_name WeaponData
extends ItemData
## Melee and firearm configuration including damage, fire rate, ammo type, and noise radius.

@export var weapon_type: GameEnums.WeaponType = GameEnums.WeaponType.MELEE
@export var damage_type: GameEnums.DamageType = GameEnums.DamageType.BLUNT
@export var damage: float = 18.0
@export var knockback_force: float = 90.0
@export var attack_cooldown: float = 0.45
@export var attack_range: float = 28.0
@export var ammo_item_id: StringName = &""
@export var magazine_size: int = 0
@export var reload_time: float = 1.4
@export var projectile_speed: float = 360.0
@export var pellets_per_shot: int = 1
@export var spread_degrees: float = 2.0
@export var noise_radius: float = 48.0
@export var attack_sfx: AudioStream = null
@export var reload_sfx: AudioStream = null
