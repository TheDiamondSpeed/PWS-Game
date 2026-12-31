extends Area2D

var direction = 1

func _ready():
	collision_layer = 0
	collision_mask = 3
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(12, 8)
	add_child(shape)
	var rect = ColorRect.new()
	rect.size = Vector2(12, 8)
	rect.position = Vector2(-6, -4)
	add_child(rect)
	body_entered.connect(_on_hit)
	get_tree().create_timer(1.0, false).timeout.connect(queue_free)

func _physics_process(delta):
	position.x += direction * 250 * delta

func _on_hit(body):
	if body.has_method("take_damage"):
		body.take_damage(3, global_position - Vector2(direction * 10, 0))
	queue_free()
