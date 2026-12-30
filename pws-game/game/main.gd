extends Node

@onready var world = $World
@onready var player = $Player

var current_room = null
var changing = false

func _ready():
	GameState.load_game(GameState.slot)
	change_room(GameState.room_path, GameState.spawn_name)
	
func change_room(room_path: String, spawn_name: String):
	if changing:
		return
	changing = true
	
	if current_room:
		current_room.queue_free()
		await current_room.tree_exited
		
	var room = load(room_path).instantiate()
	world.add_child(room)
	current_room = room
	
	player.global_position = room.get_node(spawn_name).global_position
	player.velocity = Vector2.ZERO
	set_camera_limits(room)
	
	await get_tree().physics_frame
	changing = false
	
func set_camera_limits(room):
	var tilemap = room.get_node("TileMapLayer")
	var rect = tilemap.get_used_rect()
	var tile_size = tilemap.tile_set.tile_size
	var cam = player.get_node("Camera2D")
	var view = get_viewport().get_visible_rect().size
	
	cam.limit_left = rect.position.x * tile_size.x
	cam.limit_right = rect.end.x * tile_size.x
	cam.limit_top = rect.position.y * tile_size.y
	cam.limit_bottom = rect.end.y * tile_size.y
	
	var room_w = cam.limit_right - cam.limit_left
	if room_w < view.x:
		var extra = (view.x - room_w) / 2.0
		cam.limit_left -= int(extra)
		cam.limit_right += int(extra)
	
	var room_h = cam.limit_bottom - cam.limit_top
	if room_h < view.y:
		var extra_h = (view.y - room_h) / 2.0
		cam.limit_top -= int(extra_h)
		cam.limit_bottom += int(extra_h)
	
	cam.reset_smoothing()
	print("Room rect: ", rect, " limits: ", cam.limit_left, " ", cam.limit_right, " ", cam.limit_top, " ", cam.limit_bottom)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://ui/menu.tscn")
