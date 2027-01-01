extends Node2D

var x = 0.0
var floor_y = 0.0
var delay = 0.0
var block = ColorRect.new()

func _ready():
	top_level = true
	global_position = Vector2.ZERO
	var warning = ColorRect.new()
	warning.color = Color.RED
	warning.size = Vector2(16, 3)
	warning.position = Vector2(x - 8, floor_y - 3)
	add_child(warning)
	block.color = Color.SADDLE_BROWN
	block.size = Vector2(16, 16)
	block.position = Vector2(x - 8, floor_y - 140)
	block.visible = false
	add_child(block)

func _physics_process(delta):
	delay -= delta
	if delay > 0:
		return
	block.visible = true
	block.position.y += 320 * delta
	var player = get_tree().get_first_node_in_group("player")
	if player and Rect2(block.position, block.size).intersects(Rect2(player.global_position - Vector2(7, 15), Vector2(14, 30))):
		player.take_damage(1, block.position + Vector2(8, 8))
		queue_free()
	elif block.position.y + 16 >= floor_y:
		queue_free()
