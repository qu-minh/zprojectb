class_name MainMenu
extends Control
## Entry menu screen allowing the player to start a new survival world or quit cleanly.

@onready var play_button: TextureButton = $CenterContainer/VBoxContainer/PlayButton
@onready var quit_button: TextureButton = $CenterContainer/VBoxContainer/QuitButton


func _ready() -> void:
	GameManager.set_state(GameEnums.GameState.MAIN_MENU)
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	play_button.grab_focus()


func _on_play_pressed() -> void:
	GameManager.start_new_world(20260420, "slot_1")


func _on_quit_pressed() -> void:
	get_tree().quit()
