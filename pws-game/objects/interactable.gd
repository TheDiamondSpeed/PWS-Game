extends Area2D

@export var prompt = "Interact"

var player_inside = null
var label = Label.new()

func _ready():
	label.text = "[E] " + prompt
	label.add_theme_font_size_override("font_size", 8)
	label.z_index = 10
	label.visible = false
	add_child(label)
	label.reset_size()
	label.position = Vector2(-label.size.x / 2, -32)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_inside = body
		label.visible = true

func _on_body_exited(body):
	if body == player_inside:
		player_inside = null
		label.visible = false

func _unhandled_input(event):
	if player_inside and event.is_action_pressed("interact"):
		interact(player_inside)

func interact(_player):
	pass
