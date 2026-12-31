extends "res://objects/interactable.gd"

@export_file("*.tscn") var target_room: String
@export var target_spawn: String

func interact(_player):
	get_tree().current_scene.call_deferred("change_room", target_room, target_spawn)
