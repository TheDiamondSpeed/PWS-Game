extends Area2D

@export var safe_spawn_paths: Array[NodePath] = [^"../../Spawn_Left"]
@export_range(1, 10, 1) var damage := 1
@export_range(0.0, 10.0, 0.1) var invincibility_time := 1.0

var safe_spawns: Array[Node2D] = []

func _ready():
	for spawn_path in safe_spawn_paths:
		var spawn = get_node_or_null(spawn_path) as Node2D
		if spawn == null:
			push_error("LavaTile: Every safe spawn path must point to a Node2D in the room.")
			return
		safe_spawns.append(spawn)

	if safe_spawns.is_empty():
		push_error("LavaTile: Add at least one safe spawn path.")
		return

	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if not body.is_in_group("player") or not body.has_method("respawn_at"):
		return

	var closest_spawn: Node2D = safe_spawns[0]
	var closest_distance = body.global_position.distance_squared_to(closest_spawn.global_position)
	for spawn in safe_spawns:
		var distance = body.global_position.distance_squared_to(spawn.global_position)
		if distance < closest_distance:
			closest_spawn = spawn
			closest_distance = distance

	body.respawn_at(closest_spawn.global_position, invincibility_time, damage)
