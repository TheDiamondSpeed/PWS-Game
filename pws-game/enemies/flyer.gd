extends Enemy

@export var speed := 50.0
@export var sight := 120.0

var home := Vector2.ZERO

func _ready():
	super()
	uses_gravity = false
	home = global_position

func _behavior(_delta):
	var target = home
	var player = get_tree().get_first_node_in_group("player")
	if player and global_position.distance_to(player.global_position) < sight:
		target = player.global_position
	velocity = Vector2.ZERO
	if global_position.distance_to(target) > 2:
		velocity = global_position.direction_to(target) * speed
