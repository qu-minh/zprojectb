extends Node
## Multi-slot Save/Load manager designed for Open-World Chunk Delta persistence.
## Stores world metadata + player state in meta.json, and only modified chunks in chunks/<x>_<y>.json.


func get_slot_dir(slot_name: String) -> String:
	return "%s/%s" % [GameConstants.SAVE_ROOT_DIR, slot_name]


func get_chunks_dir(slot_name: String) -> String:
	return "%s/chunks" % get_slot_dir(slot_name)


func slot_exists(slot_name: String) -> bool:
	return FileAccess.file_exists("%s/meta.json" % get_slot_dir(slot_name))


## Saves world metadata and player snapshot for a given slot.
func save_world_meta(slot_name: String, payload: Dictionary) -> Error:
	var slot_dir: String = get_slot_dir(slot_name)
	var err: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(slot_dir))
	if err != OK:
		return err

	var data: Dictionary = payload.duplicate(true)
	data["format_version"] = GameConstants.SAVE_FORMAT_VERSION
	data["saved_at_unix"] = Time.get_unix_time_from_system()
	data["world_seed"] = GameManager.current_world_seed
	data["day_count"] = WorldTimeManager.day_count
	data["time_of_day_hours"] = WorldTimeManager.time_of_day_hours

	return _write_json("%s/meta.json" % slot_dir, data)


## Loads world metadata dictionary for a save slot, or returns empty Dictionary on failure.
func load_world_meta(slot_name: String) -> Dictionary:
	return _read_json("%s/meta.json" % get_slot_dir(slot_name))


## Saves delta modifications for a single world chunk (placed walls, looted containers, removed trees).
func save_chunk_delta(slot_name: String, chunk_coord: Vector2i, chunk_delta: Dictionary) -> Error:
	var chunks_dir: String = get_chunks_dir(slot_name)
	var err: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(chunks_dir))
	if err != OK:
		return err
	var file_path: String = "%s/%s.json" % [chunks_dir, ChunkMath.chunk_key(chunk_coord)]
	return _write_json(file_path, chunk_delta)


## Loads previously saved delta modifications for a chunk, or empty Dictionary if untouched.
func load_chunk_delta(slot_name: String, chunk_coord: Vector2i) -> Dictionary:
	var file_path: String = "%s/%s.json" % [get_chunks_dir(slot_name), ChunkMath.chunk_key(chunk_coord)]
	if not FileAccess.file_exists(file_path):
		return {}
	return _read_json(file_path)


func _write_json(path: String, data: Dictionary) -> Error:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return OK


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}
