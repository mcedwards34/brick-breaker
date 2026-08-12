class_name Brick
extends StaticBody2D

signal destroyed(brick)

const WIDTH := 64.0
const HEIGHT := 24.0

var color: Color = Color(0.9, 0.3, 0.3)
var points: int = 10

func _ready() -> void:
	collision_layer = CollisionLayers.BRICKS
	collision_mask = 0
	add_to_group("bricks")
	_build_collision_shape()
	_build_visual()

func _build_collision_shape() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(WIDTH, HEIGHT)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

func _build_visual() -> void:
	var panel := Panel.new()
	panel.size = Vector2(WIDTH, HEIGHT)
	panel.position = Vector2(-WIDTH / 2.0, -HEIGHT / 2.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

func hit() -> void:
	destroyed.emit(self)
	queue_free()
