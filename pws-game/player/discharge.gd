extends Node

const COST = 50.0
const RADIUS = 48.0
const DAMAGE = 2

var cooldown = 0.0

@onready var player = get_parent()

func _physics_process(delta):
	cooldown -= delta
	if cooldown <= 0 and player.charge >= COST and GameState.has_ability("discharge") and Input.is_action_just_pressed("discharge"):
		cooldown = 0.8
		player.charge -= COST
		fire()

func fire():
	var query = PhysicsShapeQueryParameters2D.new()
	var shape = CircleShape2D.new()
	shape.radius = RADIUS
	query.shape = shape
	query.transform = Transform2D(0, player.global_position)
	query.collision_mask = 3
	for hit in player.get_world_2d().direct_space_state.intersect_shape(query, 64):
		var body = hit.collider
		if body.has_method("shatter"):
			body.shatter()
		elif body.has_method("take_damage"):
			body.take_damage(DAMAGE, player.global_position)
	flash()

func flash():
	var ring = Polygon2D.new()
	var points = PackedVector2Array()
	for i in 24:
		points.append(Vector2.from_angle(TAU * i / 24) * RADIUS)
	ring.polygon = points
	ring.color = Color(0.5, 0.8, 1.0, 0.6)
	player.add_child(ring)
	var fade = ring.create_tween()
	fade.tween_property(ring, "modulate:a", 0.0, 0.25)
	fade.tween_callback(ring.queue_free)
