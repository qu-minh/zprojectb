class_name DayNightController
extends CanvasModulate
## Synchronizes world lighting tint smoothly with WorldTimeManager.

@export var blend_speed: float = 3.0


func _ready() -> void:
	color = WorldTimeManager.get_ambient_color()


func _process(delta: float) -> void:
	var target: Color = WorldTimeManager.get_ambient_color()
	color = color.lerp(target, clampf(delta * blend_speed, 0.0, 1.0))
