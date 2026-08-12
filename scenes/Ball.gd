class_name Ball
extends CharacterBody2D

const RADIUS := 8.0
const INITIAL_SPEED := 260.0
const MAX_SPEED := 520.0
const SPEED_INCREASE_PER_HIT := 6.0
const MAX_BOUNCE_ANGLE := deg_to_rad(75.0)

var speed := INITIAL_SPEED
var launched := false

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = CollisionLayers.BALL
	collision_mask = CollisionLayers.WALLS | CollisionLayers.PADDLE | CollisionLayers.BRICKS
	_build_collision_shape()
	_build_visual()

func _build_collision_shape() -> void:
	var shape := CircleShape2D.new()
	shape.radius = RADIUS
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

func _build_visual() -> void:
	var visual := Polygon2D.new()
	var points := PackedVector2Array()
	var segments := 16
	for i in range(segments):
		var angle := TAU * i / segments
		points.append(Vector2(cos(angle), sin(angle)) * RADIUS)
	visual.polygon = points
	visual.color = Color(1.0, 1.0, 1.0)
	add_child(visual)

func launch(direction: Vector2) -> void:
	velocity = direction.normalized() * speed
	launched = true

func stick_to(pos: Vector2) -> void:
	launched = false
	speed = INITIAL_SPEED
	velocity = Vector2.ZERO
	global_position = pos

func _physics_process(delta: float) -> void:
	if GameState.state != GameState.State.PLAYING or not launched:
		return
	var collision := move_and_collide(velocity * delta)
	if collision:
		_handle_collision(collision)

func _handle_collision(collision: KinematicCollision2D) -> void:
	var collider := collision.get_collider()
	if collider and collider.is_in_group("paddle"):
		_bounce_off_paddle(collider)
	elif collider and collider.is_in_group("bricks"):
		velocity = velocity.bounce(collision.get_normal())
		collider.hit()
	else:
		velocity = velocity.bounce(collision.get_normal())

func _bounce_off_paddle(paddle: Node) -> void:
	var half_width: float = paddle.width / 2.0
	var offset: float = (global_position.x - paddle.global_position.x) / half_width
	offset = clamp(offset, -1.0, 1.0)
	var angle: float = offset * MAX_BOUNCE_ANGLE
	speed = min(speed + SPEED_INCREASE_PER_HIT, MAX_SPEED)
	velocity = Vector2(sin(angle), -cos(angle)) * speed
