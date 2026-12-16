@tool
class_name GameEnums
extends RefCounted
## Shared domain enumerations used across systems, resources, and entities.

enum GameState {
	BOOT,
	MAIN_MENU,
	LOADING,
	PLAYING,
	PAUSED,
	GAME_OVER,
}

enum BiomeType {
	GRASSLAND,
	DARK_FOREST,
	BLEAK_WASTELAND,
	URBAN_RUINS,
}

enum WeatherType {
	CLEAR,
	OVERCAST,
	RAIN,
	STORM,
	FOG,
}

enum ItemCategory {
	MATERIAL,
	CONSUMABLE,
	WEAPON,
	AMMO,
	ARMOR,
	BUILDABLE,
	TOOL,
	KEY_ITEM,
}

enum WeaponType {
	MELEE,
	PISTOL,
	SHOTGUN,
	RIFLE,
	THROWN,
}

enum DamageType {
	BLUNT,
	SLASH,
	BALLISTIC,
	BITE,
	BLEED,
	STARVATION,
	EXPLOSIVE,
}

enum Faction {
	NEUTRAL,
	PLAYER,
	ZOMBIE,
	HOSTILE_SURVIVOR,
}

enum EnemyArchetype {
	ZOMBIE_SMALL,
	ZOMBIE_BIG,
	ZOMBIE_AXE,
	ZOMBIE_RANGED,
}

enum Direction4 {
	DOWN,
	UP,
	LEFT,
	RIGHT,
}
