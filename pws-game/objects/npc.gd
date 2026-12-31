extends "res://objects/interactable.gd"

@export_multiline var lines: Array[String]

func interact(_player):
	if lines.size() > 0:
		get_tree().call_group("dialogue", "open", lines)
