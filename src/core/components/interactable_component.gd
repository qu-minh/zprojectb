class_name InteractableComponent
extends Area2D
## Attachable Area2D making any object (container, pickup, door, vehicle) interactable via [E].

signal interacted(interactor: Node)

@export var prompt_text: String = "Interact [E]"
@export var is_enabled: bool = true


func _ready() -> void:
	collision_layer = GameConstants.LAYER_INTERACTABLES
	collision_mask = 0
	add_to_group(GameConstants.GROUP_INTERACTABLES)


func interact(interactor: Node) -> void:
	if not is_enabled:
		return
	interacted.emit(interactor)
