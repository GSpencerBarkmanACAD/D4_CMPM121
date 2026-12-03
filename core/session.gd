## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

signal food_eaten
signal wall_hit
signal self_hit

const ReplayScript = preload("res://core/replay.gd")

const DEFAULT_SEED := 10
const DEFAULT_LEVEL := "level_1"

var board: Board
var dragon: Dragon
var food: Food

var random = RandomNumberGenerator.new()
var score = 0

var game_over := false
var run_started := false

var seed_value: int
var level_name: String

var replay: Replay


func _init(
	grid_size: Vector2i, cur_seed: int = DEFAULT_SEED, cur_level: String = DEFAULT_LEVEL
) -> void:
	score = 0
	seed_value = cur_seed
	level_name = cur_level
	random.seed = seed_value
	replay = ReplayScript.new(seed_value, level_name)
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	var empty_cell = findempty()
	replay.food_locations.append([empty_cell.x, empty_cell.y])
	food = Food.new(empty_cell)


func findempty() -> Vector2i:
	var candidates: Array[Vector2i] = []
	var curr: Vector2i
	for i in board.size.x:
		for j in board.size.y:
			curr = Vector2i(i, j)
			if not board.is_solid(curr) and not dragon.body.has(curr):
				candidates.append(curr)
	return candidates[random.randi_range(0, candidates.size() - 1)]


func eatfood() -> void:
	if dragon.body[0] == (food.cell):
		dragon.grow()
		food_eaten.emit()
		score += 1

		var empty_cell: Vector2i

		if replay.is_playing:
			var position = replay.food_locations[replay.food_queue]
			empty_cell = Vector2i(position[0], position[1])
			replay.food_queue += 1
		else:
			empty_cell = findempty()
			replay.food_locations.append([empty_cell.x, empty_cell.y])

		food = Food.new(empty_cell)


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	if game_over:
		return

	if not run_started:
		return

	var previous_tail = dragon.body.back()
	dragon.tick()

	var head = dragon.body.front()

	if board.is_solid(head):
		wall_hit.emit()
		game_over = true
		replay.save("user://replay.json")
		return

	for i in range(1, dragon.body.size()):
		if dragon.body[i] == head:
			if head == previous_tail:
				continue
			self_hit.emit()
			game_over = true
			replay.save("user://replay.json")
			return

	eatfood()


func restart() -> void:
	replay = ReplayScript.new(seed_value, level_name)
	game_over = false
	run_started = false
	score = 0
	dragon = Dragon.new(board.size)
	var empty_cell = findempty()
	replay.food_locations.append([empty_cell.x, empty_cell.y])
	food = Food.new(empty_cell)
