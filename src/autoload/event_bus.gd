@warning_ignore_start("unused_signal")
extends Node
## Global decoupled Signal Bus connecting World, Entities, Systems, Audio, and UI.
## Rule: Use EventBus for cross-system events; keep tightly coupled parent/child signals local.

# --- Game Lifecycle ---
signal game_state_changed(previous_state: GameEnums.GameState, new_state: GameEnums.GameState)
signal game_paused_changed(is_paused: bool)

# --- Open World & Chunk Streaming ---
signal world_initialized(world_seed: int)
signal player_chunk_changed(new_chunk: Vector2i, previous_chunk: Vector2i)
signal chunk_loaded(chunk_coord: Vector2i, biome: GameEnums.BiomeType)
signal chunk_unloaded(chunk_coord: Vector2i)
signal chunk_modified(chunk_coord: Vector2i)
signal poi_discovered(poi_id: StringName, chunk_coord: Vector2i)

# --- Time & Weather ---
signal time_updated(day_count: int, hour: float)
signal hour_changed(day_count: int, hour_int: int)
signal day_started(day_count: int)
signal night_started(day_count: int)
signal weather_changed(new_weather: GameEnums.WeatherType)

# --- Player & Survival Stats ---
signal player_spawned(player: Node2D)
signal player_died()
signal player_health_changed(current: float, max_value: float)
signal player_hunger_changed(current: float, max_value: float)
signal player_stamina_changed(current: float, max_value: float)
signal player_inventory_changed()
signal hotbar_slot_selected(slot_index: int)

# --- Combat & Stealth Noise ---
signal entity_damaged(target: Node, amount: float, damage_type: GameEnums.DamageType, source: Node)
signal entity_killed(target: Node, killer: Node)
signal noise_emitted(world_position: Vector2, radius: float, intensity: float, source: Node)

# --- Building, Crafting & Interaction ---
signal build_mode_toggled(is_active: bool)
signal buildable_placed(buildable_id: StringName, tile_coord: Vector2i)
signal item_crafted(recipe_id: StringName)
signal interactable_focused(prompt_text: String, target: Node)
signal interactable_unfocused(target: Node)

# --- UI & Notifications ---
signal notification_requested(message: String, severity: StringName)
signal debug_overlay_toggled(is_visible: bool)
@warning_ignore_restore("unused_signal")
