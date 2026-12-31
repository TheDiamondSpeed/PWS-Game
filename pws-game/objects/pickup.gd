extends "res://objects/interactable.gd"

@export var item_name = "Scrap"
@export var scrap_amount = 0

var id = ""

func _ready():
	super()
	id = owner.scene_file_path + "/" + name
	if id in GameState.collected:
		queue_free()

func interact(_player):
	if scrap_amount > 0:
		GameState.scrap += scrap_amount
	else:
		GameState.items.append(item_name)
	GameState.collected.append(id)
	get_tree().call_group("dialogue", "open", ["Picked up %s. Press I for your inventory." % item_name])
	queue_free()
