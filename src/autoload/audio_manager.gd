extends Node
## Centralized Audio Manager with pooled SFX channels, music playback, and audio bus controls.

const SFX_POOL_SIZE: int = 12
const BUS_MASTER: StringName = &"Master"
const BUS_MUSIC: StringName = &"Music"
const BUS_SFX: StringName = &"SFX"
const BUS_AMBIENCE: StringName = &"Ambience"
const BUS_UI: StringName = &"UI"

var _music_player: AudioStreamPlayer = null
var _ambience_player: AudioStreamPlayer = null
var _ui_player: AudioStreamPlayer = null
var _sfx_pool_2d: Array[AudioStreamPlayer2D] = []
var _next_sfx_index: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player = _create_player(BUS_MUSIC)
	_ambience_player = _create_player(BUS_AMBIENCE)
	_ui_player = _create_player(BUS_UI)

	for i: int in range(SFX_POOL_SIZE):
		var player_2d := AudioStreamPlayer2D.new()
		player_2d.bus = BUS_SFX
		player_2d.max_distance = 480.0
		add_child(player_2d)
		_sfx_pool_2d.append(player_2d)


func _create_player(bus_name: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	add_child(player)
	return player


## Plays background music on the Music bus.
func play_music(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	if _music_player.stream == stream and _music_player.playing:
		return
	_music_player.stream = stream
	_music_player.volume_db = volume_db
	_music_player.play()


## Stops background music playback.
func stop_music() -> void:
	_music_player.stop()


## Plays a looping ambient soundscape (wind, rain, night crickets).
func play_ambience(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	_ambience_player.stream = stream
	_ambience_player.volume_db = volume_db
	_ambience_player.play()


## Plays a non-positional UI sound effect.
func play_ui_sfx(stream: AudioStream, pitch_scale: float = 1.0) -> void:
	if stream == null:
		return
	_ui_player.stream = stream
	_ui_player.pitch_scale = pitch_scale
	_ui_player.play()


## Plays a positional 2D sound effect using a round-robin pool.
func play_sfx_2d(
	stream: AudioStream,
	world_position: Vector2,
	volume_db: float = 0.0,
	pitch_jitter: float = 0.06
) -> void:
	if stream == null or _sfx_pool_2d.is_empty():
		return
	var player_2d: AudioStreamPlayer2D = _sfx_pool_2d[_next_sfx_index]
	_next_sfx_index = (_next_sfx_index + 1) % _sfx_pool_2d.size()
	player_2d.global_position = world_position
	player_2d.stream = stream
	player_2d.volume_db = volume_db
	player_2d.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	player_2d.play()


## Sets linear volume [0.0..1.0] for an audio bus by name.
func set_bus_volume_linear(bus_name: StringName, linear_value: float) -> void:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		push_warning("AudioManager: bus '%s' not found." % bus_name)
		return
	var clamped: float = clampf(linear_value, 0.0, 1.0)
	AudioServer.set_bus_mute(bus_idx, clamped <= 0.001)
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(maxf(clamped, 0.001)))


## Returns linear volume [0.0..1.0] for an audio bus by name.
func get_bus_volume_linear(bus_name: StringName) -> float:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1 or AudioServer.is_bus_mute(bus_idx):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(bus_idx))
