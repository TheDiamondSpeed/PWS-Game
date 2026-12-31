extends "res://objects/interactable.gd"

func interact(player):
	GameState.room_path = get_tree().current_scene.current_room.scene_file_path
	GameState.spawn_name = String(name)
	GameState.save_game()
	player.health = player.max_health
	get_tree().call_group("bench_menu", "open")
