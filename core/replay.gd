class_name Replay
extends RefCounted

var seed_value: int
var level_name: String
var turns: Array = []


func _init(cur_seed: int, cur_level: String) -> void:
	seed_value = cur_seed
	level_name = cur_level


func replay_to_dict() -> Dictionary:
	return {"seed": seed_value, "level": level_name, "turns": turns}


func to_json() -> String:
	return JSON.stringify(replay_to_dict())


func save(path: String) -> Error:
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()

	file.store_string(to_json())
	file.close()
	return OK


static func load_replay(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}

	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}

	var json_text = file.get_as_text()
	file.close()

	var data = JSON.parse_string(json_text)
	if data == null:
		return {}

	return data
