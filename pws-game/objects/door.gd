extends Area2D

@export_file("*.tscn") var target_room: String
@export var target_spawn: String

var player_inside = false

func _ready():
	body_entered.connect(func(body): if body.is_in_group("player"): player_inside = true)
	body_exited.connect(func(body): if body.is_in_group("player"): player_inside = false)

func _unhandled_input(event):
	if player_inside and event.is_action_pressed("interact"):
		get_tree().current_scene.call_deferred("change_room", target_room, target_spawn)
