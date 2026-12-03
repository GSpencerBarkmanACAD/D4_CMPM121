extends "res://tests/test_case.gd"


func test_replay_saves_data() -> void:
	var replay := Replay.new(10, "level_1")

	replay.record_turn(0, Vector2i.RIGHT)
	replay.record_turn(5, Vector2i.DOWN)

	var json = replay.to_json()
	var data = JSON.parse_string(json)

	assert_eq(data["seed"], 10)
	assert_eq(data["level"], "level_1")
	assert_eq(data["turns"].size(), 2)


func test_the_golden_replay_ends_as_recorded() -> void:
	var data = Replay.load_replay("res://tests/golden_replay.json")

	assert_true(not data.is_empty())

	var session := Session.new(Vector2i(48, 48), int(data["seed"]), data["level"])

	session.replay.turns = data["turns"]
	session.replay.food_locations = data["food_locations"]

	var first_food = data["food_locations"][0]
	session.food = Food.new(Vector2i(int(first_food[0]), int(first_food[1])))

	session.replay.start_playback()
	session.run_started = true

	var ticks := 0

	while not session.game_over and ticks < 1000:
		session.replay.play_current_tick(session.replay.current_tick, session.dragon)
		session.tick()
		session.replay.current_tick += 1
		ticks += 1

	assert_true(session.game_over)
	assert_eq(session.score, 4)
