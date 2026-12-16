@tool
class_name GameConstants
extends RefCounted
## Global compile-time constants for world dimensions, physics layers, groups, and save paths.

## Pixel size of a single map tile (matches 16x16 pixel art tilesets).
const TILE_SIZE: int = 16

## Number of tiles per chunk edge (32x32 tiles = 512x512 px per chunk).
const CHUNK_SIZE_TILES: int = 32

## Pixel width/height of a single world chunk.
const CHUNK_SIZE_PX: int = TILE_SIZE * CHUNK_SIZE_TILES

## Chunk radius kept loaded around the streaming anchor (2 => 5x5 chunks).
const DEFAULT_LOAD_RADIUS: int = 2

## Chunk radius beyond which chunks are unloaded (hysteresis prevents border thrashing).
const DEFAULT_UNLOAD_RADIUS: int = 3

## Max chunks generated per frame to prevent frame spikes while sprinting/driving.
const MAX_CHUNKS_GENERATED_PER_FRAME: int = 1

## Physics 2D layer bitmasks (kept in sync with project.godot [layer_names]).
const LAYER_WORLD_WALLS: int = 1 << 0
const LAYER_PLAYER: int = 1 << 1
const LAYER_ENEMIES: int = 1 << 2
const LAYER_BUILDABLES: int = 1 << 3
const LAYER_VEHICLES: int = 1 << 4
const LAYER_PLAYER_HITBOX: int = 1 << 5
const LAYER_PLAYER_HURTBOX: int = 1 << 6
const LAYER_ENEMY_HITBOX: int = 1 << 7
const LAYER_ENEMY_HURTBOX: int = 1 << 8
const LAYER_INTERACTABLES: int = 1 << 9
const LAYER_PROJECTILES: int = 1 << 10
const LAYER_NOISE_SENSORS: int = 1 << 11

## Standardized SceneTree group names.
const GROUP_PLAYER: StringName = &"player"
const GROUP_ENEMIES: StringName = &"enemies"
const GROUP_BUILDABLES: StringName = &"buildables"
const GROUP_INTERACTABLES: StringName = &"interactables"
const GROUP_NOISE_LISTENERS: StringName = &"noise_listeners"

## Save directory layout.
const SAVE_ROOT_DIR: String = "user://saves"
const SAVE_FORMAT_VERSION: int = 1

## Default scene paths.
const SCENE_MAIN_MENU: String = "res://src/ui/menus/main_menu.tscn"
const SCENE_WORLD: String = "res://src/world/world.tscn"
