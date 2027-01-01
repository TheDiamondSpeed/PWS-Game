extends StaticBody2D

var boss = null
var rect = ColorRect.new()

func _ready():
	top_level = true
	collision_layer = 2
	collision_mask = 0
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(40, 32)
	add_child(shape)
	rect.size = Vector2(40, 32)
	rect.position = Vector2(-20, -16)
	rect.color = Color.SLATE_GRAY
	add_child(rect)

func take_damage(amount, from_pos):
	boss.take_damage(amount, from_pos)
