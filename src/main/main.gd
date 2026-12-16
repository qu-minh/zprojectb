class_name Main
extends Control
## Root entry scene hosting MainMenu visibly in Editor and at startup.


func _ready() -> void:
	GameManager.set_state(GameEnums.GameState.MAIN_MENU)
