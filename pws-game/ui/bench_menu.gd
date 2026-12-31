extends CanvasLayer

var panel = PanelContainer.new()
var buttons = {}

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("bench_menu")
	add_child(panel)
	panel.position = Vector2(140, 70)
	panel.custom_minimum_size = Vector2(200, 0)
	var list = VBoxContainer.new()
	panel.add_child(list)
	for part in GameState.equipped:
		buttons[part] = Button.new()
		buttons[part].pressed.connect(next_item.bind(part))
		list.add_child(buttons[part])
	var done = Button.new()
	done.text = "Done"
	done.pressed.connect(close)
	list.add_child(done)
	panel.visible = false

func open():
	refresh()
	panel.visible = true
	get_tree().paused = true
	buttons["arm"].grab_focus()

func close():
	panel.visible = false
	get_tree().paused = false
	GameState.save_game()

func next_item(part):
	var options = [""]
	for item in GameState.items:
		if GameState.PROSTHETICS.get(item, "") == part and item not in options:
			options.append(item)
	var index = options.find(GameState.equipped[part])
	GameState.equipped[part] = options[(index + 1) % options.size()]
	refresh()

func refresh():
	for part in buttons:
		var item = GameState.equipped[part]
		buttons[part].text = "%s: %s" % [part.capitalize(), item if item != "" else "Empty"]

func _unhandled_input(event):
	if panel.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
