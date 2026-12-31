extends "res://objects/interactable.gd"

@export var ability = "dash"
@export_multiline var message = "You got the dash!"

func _ready():
	super()
	if GameState.has_ability(ability):
		queue_free()

func interact(_player):
	GameState.unlock(ability)
	get_tree().call_group("dialogue", "open", [message])
	queue_free()
