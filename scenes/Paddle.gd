class_name Paddle
extends CharacterBody2D

const WIDTH := 120.0
const HEIGHT := 18.0
const SPEED := 480.0

var width: float = WIDTH
var screen_width: float = 800.0

func _ready() -> void:
	collision_layer = CollisionLayers.PADDLE
	collision_mask = 0
	add_to_group("paddle")
	_build_collision_shape()
	_build_visual()

func _build_collision_shape() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, HEIGHT)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

func _build_visual() -> void:
	var panel := Panel.new()
	panel.size = Vector2(width, HEIGHT)
	panel.position = Vector2(-width / 2.0, -HEIGHT / 2.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.25, 0.65, 1.0)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

func _physics_process(delta: float) -> void:
	if GameState.state != GameState.State.PLAYING and GameState.state != GameState.State.MENU:
		return
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		global_position.x += direction * SPEED * delta
	else:
		var mouse_x := get_global_mouse_position().x
		global_position.x = move_toward(global_position.x, mouse_x, SPEED * delta)
	global_position.x = clamp(global_position.x, width / 2.0, screen_width - width / 2.0)
