extends CanvasLayer

var lines = []
var index = 0
var panel = PanelContainer.new()
var label = Label.new()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("dialogue")
	add_child(panel)
	panel.position = Vector2(40, 190)
	panel.size = Vector2(400, 60)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 10)
	panel.add_child(label)
	panel.visible = false

func open(new_lines):
	lines = new_lines
	index = 0
	label.text = lines[index]
	panel.visible = true
	get_tree().paused = true
	get_viewport().set_input_as_handled()

func _unhandled_input(event):
	if panel.visible and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		index += 1
		if index < lines.size():
			label.text = lines[index]
		else:
			panel.visible = false
			get_tree().paused = false
