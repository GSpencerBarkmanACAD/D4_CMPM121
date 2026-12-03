class_name Replay
extends RefCounted

var seed_value: int
var level_name: String
var turns: Array = []
var food_locations: Array = []
var food_queue: int = 0

var current_tick: int = 0

var playback_queue: int = 0
var is_playing: bool = false


func _init(cur_seed: int, cur_level: String) -> void:
	seed_value = cur_seed
	level_name = cur_level


func record_turn(tick: int, direction: Vector2i) -> void:
	turns.append({"tick": tick, "direction": [direction.x, direction.y]})


func play_current_tick(tick: int, dragon: Dragon) -> void:
	if not is_playing:
		return

	while playback_queue < turns.size():
		var turn = turns[playback_queue]

		if turn["tick"] > tick:
			break

		var direction = turn["direction"]
		dragon.turn(Vector2i(direction[0], direction[1]))
		playback_queue += 1


func start_playback() -> void:
	playback_queue = 0
	food_queue = 1
	current_tick = 0
	is_playing = true


func replay_to_dict() -> Dictionary:
	return {
		"seed": seed_value, "level": level_name, "turns": turns, "food_locations": food_locations
	}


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
