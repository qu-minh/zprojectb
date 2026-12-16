extends Node
## Handles high-level scene transitions cleanly without scattering hardcoded paths across UI scripts.


## Transitions to an arbitrary scene path on the next safe frame.
func change_scene(scene_path: String) -> void:
	if not ResourceLoader.exists(scene_path):
		push_error("SceneManager: scene does not exist at '%s'." % scene_path)
		return
	get_tree().paused = false
	call_deferred(&"_apply_scene_change", scene_path)


func go_to_main_menu() -> void:
	GameManager.set_state(GameEnums.GameState.MAIN_MENU)
	change_scene(GameConstants.SCENE_MAIN_MENU)


func go_to_world() -> void:
	GameManager.set_state(GameEnums.GameState.PLAYING)
	change_scene(GameConstants.SCENE_WORLD)


func reload_current_scene() -> void:
	get_tree().paused = false
	get_tree().call_deferred(&"reload_current_scene")


func _apply_scene_change(scene_path: String) -> void:
	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneManager: failed to load '%s' (err=%d)." % [scene_path, err])
