extends Control

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center= CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var list = VBoxContainer.new()
	center.add_child(list)
	
	for number in [1, 2, 3]:
		var row = HBoxContainer.new()
		list.add_child(row)
		var used = FileAccess.file_exists(GameState.save_path(number))
		var play = add_button(row, "Slot %d - %s" % [number, "Continue" if used else "New Game"])
		play.custom_minimum_size.x = 180
		play.pressed.connect(start_game.bind(number))
		var delete = add_button(row, "Delete")
		delete.disabled = not used
		delete.pressed.connect(delete_save.bind(number, delete))
		if number == 1:
			play.grab_focus()
			
	add_button(list, "Quit").pressed.connect(get_tree().quit)

func add_button(parent, text):
	var button = Button.new()
	button.text = text
	parent.add_child(button)
	return button

func start_game(number):
	GameState.slot = number
	get_tree().change_scene_to_file("res://game/game_manager.tscn")

func delete_save(number, button):
	if button.text != "Sure?":
		button.text = "Sure?"
		return
	DirAccess.remove_absolute(GameState.save_path(number))
	get_tree().reload_current_scene()
