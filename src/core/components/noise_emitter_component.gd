class_name NoiseEmitterComponent
extends Node2D
## Emits stealth/sound events (gunshots, footsteps, breaking glass) that attract nearby zombies.

@export var default_radius: float = 96.0


func emit_noise(radius: float = -1.0, intensity: float = 1.0) -> void:
	var final_radius: float = radius if radius > 0.0 else default_radius
	EventBus.noise_emitted.emit(global_position, final_radius, intensity, get_parent())
