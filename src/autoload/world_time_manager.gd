extends Node
## Simulates the 24-hour survival day/night cycle and provides ambient lighting curves.

## Length of a full 24-hour in-game day in real seconds (default: 12 minutes).
@export var real_seconds_per_game_day: float = 720.0

## Starting day number and hour (0.0 - 24.0).
var day_count: int = 1
var time_of_day_hours: float = 8.0
var current_weather: GameEnums.WeatherType = GameEnums.WeatherType.CLEAR
var is_running: bool = true

var _last_hour_int: int = 8
var _was_night: bool = false


func _process(delta: float) -> void:
	if not is_running or GameManager.current_state != GameEnums.GameState.PLAYING:
		return

	var hours_per_second: float = 24.0 / maxf(real_seconds_per_game_day, 1.0)
	time_of_day_hours += delta * hours_per_second

	if time_of_day_hours >= 24.0:
		time_of_day_hours -= 24.0
		day_count += 1
		EventBus.day_started.emit(day_count)

	var current_hour_int: int = int(floor(time_of_day_hours))
	if current_hour_int != _last_hour_int:
		_last_hour_int = current_hour_int
		EventBus.hour_changed.emit(day_count, current_hour_int)

	var now_night: bool = is_night()
	if now_night != _was_night:
		_was_night = now_night
		if now_night:
			EventBus.night_started.emit(day_count)

	EventBus.time_updated.emit(day_count, time_of_day_hours)


## Resets the clock for a new game or loaded save slot.
func reset_clock(new_day: int = 1, start_hour: float = 8.0) -> void:
	day_count = maxi(new_day, 1)
	time_of_day_hours = clampf(start_hour, 0.0, 23.99)
	_last_hour_int = int(floor(time_of_day_hours))
	_was_night = is_night()
	EventBus.time_updated.emit(day_count, time_of_day_hours)


## Returns true during night hours (20:00 -> 05:30).
func is_night() -> bool:
	return time_of_day_hours >= 20.0 or time_of_day_hours < 5.5


## Returns formatted HH:MM clock text for HUD display.
func get_formatted_time() -> String:
	var hours: int = int(floor(time_of_day_hours)) % 24
	var minutes: int = int(floor((time_of_day_hours - floor(time_of_day_hours)) * 60.0))
	return "%02d:%02d" % [hours, minutes]


## Computes a smooth ambient tint color for CanvasModulate based on time of day.
func get_ambient_color() -> Color:
	var night_color := Color(0.24, 0.28, 0.42, 1.0)
	var dawn_color := Color(0.95, 0.76, 0.62, 1.0)
	var day_color := Color(1.0, 1.0, 1.0, 1.0)
	var dusk_color := Color(0.92, 0.58, 0.48, 1.0)

	var h: float = time_of_day_hours
	if h < 5.0:
		return night_color
	if h < 7.0:
		return night_color.lerp(dawn_color, (h - 5.0) / 2.0)
	if h < 9.0:
		return dawn_color.lerp(day_color, (h - 7.0) / 2.0)
	if h < 17.5:
		return day_color
	if h < 19.5:
		return day_color.lerp(dusk_color, (h - 17.5) / 2.0)
	if h < 21.5:
		return dusk_color.lerp(night_color, (h - 19.5) / 2.0)
	return night_color


## Updates active weather state and notifies environment/audio systems.
func set_weather(new_weather: GameEnums.WeatherType) -> void:
	if new_weather == current_weather:
		return
	current_weather = new_weather
	EventBus.weather_changed.emit(new_weather)
