extends CanvasLayer

const HEART_TEXTURE = preload("res://Sprites/heart.png")
const CELL_SIZE = Vector2(16, 16)
const COLOR_FULL = Color.WHITE
const COLOR_EMPTY = Color("593333")

var player = null
var cells = []
var shown_max = -1

@onready var cell_box = $Margin/VBox/HealthCells
@onready var charge_bar = $Margin/VBox/ChargeBar

func _process(_delta):
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		return
	if player.max_health != shown_max:
		_rebuild_cells()
	
	for i in cells.size():
		cells[i].self_modulate = COLOR_FULL if i < player.health else COLOR_EMPTY
		
	charge_bar.max_value = player.max_charge
	charge_bar.value = player.charge
	
func _rebuild_cells():
	for c in cells:
		c.queue_free()
	cells.clear()
	for i in player.max_health:
		var cell = TextureRect.new()
		cell.texture = HEART_TEXTURE
		cell.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cell.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cell.custom_minimum_size = CELL_SIZE
		cell_box.add_child(cell)
		cells.append(cell)
	shown_max = player.max_health
