class_name HUD
extends CanvasLayer
## Primary gameplay HUD displaying survival vitals, day/time clock, live city/district banner,
## toggleable [M] Tactical World Map overlay, pause overlay, and [F3] Open-World telemetry.

const WORLD_WIDTH_PX: float = 288.0 * 16.0
const WORLD_HEIGHT_PX: float = 192.0 * 16.0

@onready var hp_bar: ProgressBar = $MarginContainer/TopLeftVitals/HPBar
@onready var hunger_bar: ProgressBar = $MarginContainer/TopLeftVitals/HungerBar
@onready var stamina_bar: ProgressBar = $MarginContainer/TopLeftVitals/StaminaBar
@onready var district_label: Label = $MarginContainer/TopCenterDistrict/DistrictLabel
@onready var clock_label: Label = $MarginContainer/TopRightClock/ClockLabel
@onready var debug_panel: PanelContainer = $DebugPanel
@onready var debug_text: Label = $DebugPanel/DebugLabel
@onready var world_map_overlay: ColorRect = $WorldMapOverlay
@onready var map_texture_rect: TextureRect = $WorldMapOverlay/CenterContainer/MapFrame/VBox/MapImageHolder/MapTextureRect
@onready var player_dot: ColorRect = $WorldMapOverlay/CenterContainer/MapFrame/VBox/MapImageHolder/PlayerDot
@onready var pause_overlay: ColorRect = $PauseOverlay

var chunk_manager_ref: WorldChunkManager = null
var _debug_enabled: bool = true
var _map_open: bool = false
var _blink_timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.player_hunger_changed.connect(_on_hunger_changed)
	EventBus.player_stamina_changed.connect(_on_stamina_changed)
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.game_paused_changed.connect(_on_paused_changed)

	debug_panel.visible = _debug_enabled
	world_map_overlay.visible = false
	pause_overlay.visible = false
	_update_clock_label(WorldTimeManager.day_count)
	EventBus.debug_overlay_toggled.emit(_debug_enabled)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_overlay"):
		_debug_enabled = not _debug_enabled
		debug_panel.visible = _debug_enabled
		EventBus.debug_overlay_toggled.emit(_debug_enabled)
	elif event.is_action_pressed(&"map_toggle"):
		_map_open = not _map_open
		world_map_overlay.visible = _map_open


func _process(delta: float) -> void:
	var player: Node2D = GameManager.player_ref
	var pos: Vector2 = player.global_position if player != null and is_instance_valid(player) else Vector2.ZERO
	var tile: Vector2i = ChunkMath.world_to_tile(pos)
	district_label.text = _resolve_district_name(tile)

	if _map_open:
		_blink_timer += delta
		var nx: float = clampf(pos.x / WORLD_WIDTH_PX, 0.0, 1.0)
		var ny: float = clampf(pos.y / WORLD_HEIGHT_PX, 0.0, 1.0)
		player_dot.position = Vector2(
			nx * map_texture_rect.size.x - player_dot.size.x * 0.5,
			ny * map_texture_rect.size.y - player_dot.size.y * 0.5
		)
		player_dot.modulate.a = 1.0 if int(_blink_timer * 4.0) % 2 == 0 else 0.45

	if _debug_enabled:
		_refresh_debug_overlay(pos, tile)


func _on_health_changed(current: float, max_value: float) -> void:
	hp_bar.max_value = max_value
	hp_bar.value = current


func _on_hunger_changed(current: float, max_value: float) -> void:
	hunger_bar.max_value = max_value
	hunger_bar.value = current


func _on_stamina_changed(current: float, max_value: float) -> void:
	stamina_bar.max_value = max_value
	stamina_bar.value = current


func _on_time_updated(day_count: int, _hour: float) -> void:
	_update_clock_label(day_count)


func _on_paused_changed(is_paused: bool) -> void:
	pause_overlay.visible = is_paused


func _update_clock_label(day_count: int) -> void:
	var period: String = "NIGHT" if WorldTimeManager.is_night() else "DAY"
	clock_label.text = "DAY %d | %s (%s)" % [day_count, WorldTimeManager.get_formatted_time(), period]


func _resolve_district_name(tile: Vector2i) -> String:
	if tile.x < 102 and tile.y < 63:
		return "GREENFIELD — KHU DÂN CƯ"
	if tile.x >= 102 and tile.x < 189 and tile.y < 51:
		return "RỪNG PHÍA BẮC"
	if tile.x >= 189 and tile.y < 57:
		return "BLACKWOOD — CĂN CỨ QUÂN SỰ"
	if tile.x >= 237 and tile.y >= 57 and tile.y < 96:
		return "PHÒNG THÍ NGHIỆM"
	if tile.x >= 171 and tile.y >= 96:
		return "DEAD ZONE — KHU CÔNG NGHIỆP"
	if tile.x < 144 and tile.y >= 81:
		return "RIVERSIDE — NÔNG TRẠI VEN SÔNG"
	return "CENTRAL CITY — TRUNG TÂM THÀNH PHỐ"


func _refresh_debug_overlay(pos: Vector2, tile: Vector2i) -> void:
	var chunk_coord: Vector2i = ChunkMath.world_to_chunk(pos)
	var district: String = _resolve_district_name(tile)
	var zombies: int = get_tree().get_nodes_in_group(GameConstants.GROUP_ENEMIES).size()

	debug_text.text = (
		"[F3] WORLD TELEMETRY | [M] TACTICAL MAP\n"
		+ "FPS: %d | Tile: (%d, %d) | Chunk: (%d, %d)\n" % [
			Engine.get_frames_per_second(), tile.x, tile.y, chunk_coord.x, chunk_coord.y
		]
		+ "Zone: %s | Zombies: %d\n" % [district, zombies]
		+ "WASD Move | Shift Sprint | M World Map | Esc Pause"
	)
