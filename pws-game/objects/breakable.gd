@tool
extends StaticBody2D

@export var size := Vector2(16, 48):
	set(value):
		size = value
		queue_redraw()

var id = ""

func _ready():
	if Engine.is_editor_hint():
		return
	id = owner.scene_file_path + "/" + name
	if id in GameState.collected:
		queue_free()
		return
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	shape.position = size / 2
	add_child(shape)

func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.4, 0.3))

func shatter():
	GameState.collected.append(id)
	queue_free()
