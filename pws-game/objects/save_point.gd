extends Area2D

var player_inside = null

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_inside = body

func _on_body_exited(body):
	if body == player_inside:
		player_inside = null

func _unhandled_input(event):
	if player_inside and event.is_action_pressed("interact"):
		GameState.room_path = get_tree().current_scene.current_room.scene_file_path
		GameState.spawn_name = String(name)
		GameState.save_game()
		player_inside.health = player_inside.max_health
		print("Saved")
