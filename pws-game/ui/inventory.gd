extends CanvasLayer

var panel = PanelContainer.new()
var label = Label.new()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(panel)
	panel.position = Vector2(120, 60)
	panel.size = Vector2(240, 150)
	label.add_theme_font_size_override("font_size", 10)
	panel.add_child(label)
	panel.visible = false

func _unhandled_input(event):
	if event.is_action_pressed("inventory") and (panel.visible or not get_tree().paused):
		panel.visible = not panel.visible
		get_tree().paused = panel.visible
		label.text = "Scrap: %d\n\n%s" % [GameState.scrap, "\n".join(GameState.items)]
