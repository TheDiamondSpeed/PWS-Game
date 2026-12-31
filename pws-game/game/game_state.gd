extends Node

var slot = 1
var room_path = "res://rooms/room_01.tscn"
var spawn_name = "Spawn_Left"

var abilities = {
	"dash": false
}
var scrap = 0
var items = []
var collected = []
const PROSTHETICS = {"Blaster Arm": "arm"}
var equipped = {"arm": "", "legs": "", "core": ""}

func has_ability(flag_name: String) -> bool:
	return abilities.get(flag_name, false)

func unlock(flag_name: String):
	abilities[flag_name] = true
	print("Unlocked: ", flag_name)

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func save_path(number):
	return "user://save_%d.json" % number

func save_game():
	var data = {"room_path": room_path, "spawn_name": spawn_name, "abilities": abilities, "scrap": scrap, "items": items, "collected": collected, "equipped": equipped}
	var file = FileAccess.open(save_path(slot), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	
func load_game(number):
	slot = number
	room_path = "res://rooms/room_01.tscn"
	spawn_name = "Spawn_Left"
	abilities = {"dash": false}
	scrap = 0
	items = []
	collected = []
	equipped = {"arm": "", "legs": "", "core": ""}
	if not FileAccess.file_exists(save_path(slot)):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(save_path(slot)))
	if data == null:
		return
	room_path = data["room_path"]
	spawn_name = data["spawn_name"]
	abilities.merge(data["abilities"], true)
	scrap = int(data.get("scrap", 0))
	items = data.get("items", [])
	collected = data.get("collected", [])
	equipped.merge(data.get("equipped", {}), true)	
