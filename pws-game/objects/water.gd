@tool
extends Area2D

@export var size := Vector2(64, 16):
	set(value):
		size = value
		queue_redraw()

func _ready():
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = 4
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	shape.position = size / 2
	add_child(shape)
	body_entered.connect(_on_body_entered)

func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0.45, 0.9, 0.7))

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.get_node("SafeSpot").respawn()
