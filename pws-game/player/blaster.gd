extends Node

var cooldown = 0.0
const COST = 25.0
@onready var player = get_parent()

func _physics_process(delta):
	cooldown -= delta
	if cooldown <= 0 and player.charge >= COST and Input.is_action_just_pressed("shoot") and GameState.equipped["arm"] == "Blaster Arm":
		cooldown = 0.6
		player.charge -= COST
		var shot = preload("res://player/shot.gd").new()
		shot.direction = player.facing
		shot.position = player.global_position + Vector2(player.facing * 12, -4)
		get_tree().current_scene.current_room.add_child(shot)
