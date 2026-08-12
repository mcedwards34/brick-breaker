extends Node2D

const ROWS := 5
const COLS := 10
const TOP_MARGIN := 60.0
const SIDE_MARGIN := 40.0
const ROW_SPACING := 8.0
const ROW_COLORS := [
	Color(0.9, 0.25, 0.25),
	Color(0.95, 0.55, 0.2),
	Color(0.95, 0.85, 0.2),
	Color(0.35, 0.8, 0.35),
	Color(0.25, 0.55, 0.95),
]

const PaddleScene := preload("res://scenes/Paddle.tscn")
const BallScene := preload("res://scenes/Ball.tscn")
const BrickScene := preload("res://scenes/Brick.tscn")
const HUDScene := preload("res://scenes/ui/HUD.tscn")

var paddle: CharacterBody2D
var ball: CharacterBody2D
var bricks_container: Node2D
var screen_size: Vector2

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	screen_size = get_viewport_rect().size
	GameState.return_to_menu()
	add_child(HUDScene.instantiate())
	_build_walls()
	_build_death_zone()
	_spawn_paddle()
	_spawn_ball()
	_spawn_bricks()

func _process(_delta: float) -> void:
	match GameState.state:
		GameState.State.MENU:
			if Input.is_action_just_pressed("ui_accept"):
				GameState.start_game()
		GameState.State.PLAYING:
			if not ball.launched:
				ball.global_position = paddle.global_position + Vector2(0, -30)
				if Input.is_action_just_pressed("ui_accept"):
					ball.launch(Vector2(randf_range(-0.4, 0.4), -1.0))
			if Input.is_action_just_pressed("pause_game"):
				GameState.toggle_pause()
		GameState.State.PAUSED:
			if Input.is_action_just_pressed("pause_game"):
				GameState.toggle_pause()
		GameState.State.GAME_OVER, GameState.State.WIN:
			if Input.is_action_just_pressed("restart_game"):
				get_tree().paused = false
				get_tree().reload_current_scene()

func _spawn_paddle() -> void:
	paddle = PaddleScene.instantiate()
	paddle.screen_width = screen_size.x
	add_child(paddle)
	paddle.global_position = Vector2(screen_size.x / 2.0, screen_size.y - 40.0)

func _spawn_ball() -> void:
	ball = BallScene.instantiate()
	add_child(ball)
	_reset_ball()

func _reset_ball() -> void:
	ball.stick_to(paddle.global_position + Vector2(0, -30))

func _spawn_bricks() -> void:
	bricks_container = Node2D.new()
	add_child(bricks_container)
	var grid_width: float = screen_size.x - SIDE_MARGIN * 2.0
	var spacing: float = (grid_width - COLS * Brick.WIDTH) / float(COLS - 1)
	for row in range(ROWS):
		for col in range(COLS):
			var brick := BrickScene.instantiate()
			brick.color = ROW_COLORS[row % ROW_COLORS.size()]
			brick.points = (ROWS - row) * 10
			brick.destroyed.connect(_on_brick_destroyed)
			bricks_container.add_child(brick)
			var x: float = SIDE_MARGIN + Brick.WIDTH / 2.0 + col * (Brick.WIDTH + spacing)
			var y: float = TOP_MARGIN + row * (Brick.HEIGHT + ROW_SPACING)
			brick.global_position = Vector2(x, y)

func _on_brick_destroyed(brick: Node) -> void:
	GameState.add_score(brick.points)
	if get_tree().get_nodes_in_group("bricks").size() <= 1:
		GameState.win_game()

func _build_walls() -> void:
	_add_wall(Vector2(-10, screen_size.y / 2.0), Vector2(20, screen_size.y * 2.0))
	_add_wall(Vector2(screen_size.x + 10, screen_size.y / 2.0), Vector2(20, screen_size.y * 2.0))
	_add_wall(Vector2(screen_size.x / 2.0, -10), Vector2(screen_size.x * 2.0, 20))

func _add_wall(pos: Vector2, size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.collision_layer = CollisionLayers.WALLS
	wall.collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	wall.add_child(collision)
	add_child(wall)
	wall.global_position = pos

func _build_death_zone() -> void:
	var zone := Area2D.new()
	zone.collision_layer = 0
	zone.collision_mask = CollisionLayers.BALL
	var shape := RectangleShape2D.new()
	shape.size = Vector2(screen_size.x * 2.0, 40.0)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	zone.add_child(collision)
	add_child(zone)
	zone.global_position = Vector2(screen_size.x / 2.0, screen_size.y + 20.0)
	zone.body_entered.connect(_on_ball_lost)

func _on_ball_lost(body: Node) -> void:
	if body != ball or GameState.state != GameState.State.PLAYING:
		return
	GameState.lose_life()
	if GameState.state == GameState.State.PLAYING:
		_reset_ball()
