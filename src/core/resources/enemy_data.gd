class_name EnemyData
extends Resource
## Data-driven stats and AI parameters for a zombie archetype.

@export var id: StringName = &""
@export var display_name: String = ""
@export var archetype: GameEnums.EnemyArchetype = GameEnums.EnemyArchetype.ZOMBIE_SMALL
@export var max_health: float = 60.0
@export var move_speed: float = 44.0
@export var chase_speed: float = 68.0
@export var attack_damage: float = 12.0
@export var attack_cooldown: float = 1.1
@export var attack_range: float = 18.0
@export var vision_radius: float = 128.0
@export var hearing_multiplier: float = 1.0
@export var loot_table: LootTableData = null
@export var spawn_weight: float = 1.0
@export var night_spawn_multiplier: float = 1.8
