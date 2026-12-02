extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.run_started = true
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_the_food_is_not_in_the_dragon() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(not session.board.is_solid(session.food.cell))
	assert_true(not session.dragon.body.has(session.food.cell))


func test_hitting_wall_ends_game() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.run_started = true
	session.dragon.body[0] = Vector2i(9, 5)
	session.dragon.heading = Vector2i.RIGHT

	session.tick()

	assert_true(session.game_over)


func test_chasing_tail_safe() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.run_started = true
	session.dragon.body = [
		Vector2i(5, 5),
		Vector2i(5, 6),
		Vector2i(6, 6),
		Vector2i(6, 5),
	]
	session.dragon.heading = Vector2i.RIGHT

	session.tick()

	assert_eq(session.dragon.body.front(), Vector2i(6, 5))
	assert_true(not session.game_over)


func test_biting_self_ends_game() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.run_started = true
	session.dragon.body = [
		Vector2i(5, 5),
		Vector2i(5, 6),
		Vector2i(6, 6),
		Vector2i(6, 5),
	]
	session.dragon.heading = Vector2i.DOWN

	session.tick()

	assert_eq(session.dragon.body.front(), Vector2i(5, 6))
	assert_true(session.game_over)


func test_nothing_moves_till_key() -> void:
	var session := Session.new(Vector2i(10, 10))
	var starting_position = session.dragon.body[0]

	session.tick()

	assert_eq(session.dragon.body[0], starting_position)
	assert_true(not session.run_started)
