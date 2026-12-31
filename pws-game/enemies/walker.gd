extends Enemy

@export var speed := 40.0

var direction := 1

func _behavior(_delta):
	if is_on_floor():
		var ahead = global_transform.translated(Vector2(direction * 10, 0))
		var hit_wall = is_on_wall() and get_wall_normal().x * direction < 0
		if hit_wall or not test_move(ahead, Vector2(0, 4)):
			direction *= -1
	velocity.x = direction * speed
