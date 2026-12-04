## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const ReplayScript = preload("res://core/replay.gd")

const GRID := Vector2i(48, 48)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session := Session.new(GRID)
var replaying: bool = false
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var food_instance: MeshInstance3D
var camera := Camera3D.new()
var scoreboard: Label
var end_score: Label
var eat_sound: AudioStreamPlayer
var wall_hit_sound: AudioStreamPlayer
var self_hit_sound: AudioStreamPlayer
var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	food_instance = MeshInstance3D.new()
	add_child(food_instance)
	var canvas = CanvasLayer.new()
	scoreboard = Label.new()
	scoreboard.text = "Score: %d" % session.score
	scoreboard.add_theme_font_size_override("font_size", 64)
	scoreboard.add_theme_color_override("font_outline_color", Color.BLACK)
	scoreboard.add_theme_constant_override("outline_size", 10)
	scoreboard.position = Vector2(16, 16)
	canvas.add_child(scoreboard)
	add_child(canvas)
	end_score = Label.new()
	end_score.text = ""
	end_score.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	end_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_score.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	end_score.add_theme_font_size_override("font_size", 64)
	end_score.add_theme_color_override("font_outline_color", Color.BLACK)
	end_score.add_theme_constant_override("outline_size", 10)
	canvas.add_child(end_score)
	eat_sound = AudioStreamPlayer.new()
	eat_sound.stream = load("res://sfx/eat.wav")
	add_child(eat_sound)
	session.food_eaten.connect(_on_food_eaten)
	wall_hit_sound = AudioStreamPlayer.new()
	wall_hit_sound.stream = load("res://sfx/die.wav")
	add_child(wall_hit_sound)
	session.wall_hit.connect(_on_wall_hit)
	self_hit_sound = AudioStreamPlayer.new()
	self_hit_sound.stream = load("res://sfx/ping.wav")
	add_child(self_hit_sound)
	session.self_hit.connect(_on_self_hit)
	_build_stage()
	_draw_dragon()
	_draw_food()


func _on_food_eaten():
	eat_sound.play()


func _on_wall_hit():
	wall_hit_sound.play()


func _on_self_hit():
	self_hit_sound.play()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	if replaying and not session.game_over:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R and session.game_over:
			var replay_data = ReplayScript.load_replay("user://replay.json")

			if not replay_data.is_empty():
				session = Session.new(GRID, int(replay_data["seed"]), replay_data["level"])
				session.replay.turns = replay_data["turns"]
				session.replay.food_locations = replay_data["food_locations"]

				var first_food = replay_data["food_locations"][0]
				session.food = Food.new(Vector2i(int(first_food[0]), int(first_food[1])))

				session.replay.start_playback()

				replaying = true

				session.run_started = true
				_clock = 0.0

				end_score.text = ""
				scoreboard.text = "Score: 0"
			return
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			if session.game_over:
				session.restart()
				replaying = false
				end_score.text = ""
				scoreboard.text = "Score: 0"
			if session.dragon.turn(DIRECTIONS[action]):
				session.replay.record_turn(session.replay.current_tick, DIRECTIONS[action])
			session.run_started = true


func _process(delta: float) -> void:
	_clock += delta
	while _clock >= TICK_SECONDS:
		_clock -= TICK_SECONDS
		if session.run_started and not session.game_over:
			if replaying:
				session.replay.play_current_tick(session.replay.current_tick, session.dragon)

			session.tick()
			session.replay.current_tick += 1

		scoreboard.text = "Score: %d" % session.score

		if replaying and not session.game_over:
			scoreboard.text = ""
			end_score.text = "REPLAYING"

		elif session.game_over and session.run_started:
			scoreboard.text = ""
			if replaying:
				end_score.text = (
					"Replay Finished!\nFinal Score: %d\nPress an Arrow Key to Try Again"
					% session.score
				)
			else:
				end_score.text = (
					"Game Over!\nFinal Score: %d\nPress R to Replay\nPress an Arrow Key to Try Again"
					% session.score
				)

		else:
			end_score.text = ""

		_draw_dragon()
		_draw_food()
	_follow(delta)


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	add_child(Stage.new(session.board.tiles, meshes))
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _draw_food() -> void:
	food_instance.mesh = meshes["food"]
	food_instance.position = _center(session.food.cell)


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)
