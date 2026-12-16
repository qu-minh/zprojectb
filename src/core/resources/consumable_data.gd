class_name ConsumableData
extends ItemData
## Food, water, and medical items that restore survival stats or cure ailments.

@export var heal_amount: float = 0.0
@export var hunger_restore: float = 0.0
@export var stamina_restore: float = 0.0
@export var cures_bleeding: bool = false
@export var use_duration: float = 0.8
@export var use_sfx: AudioStream = null
