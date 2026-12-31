extends Node

var spot = Vector2.ZERO
var busy = false

@onready var player = get_parent()

func _physics_process(_delta):
	if not busy and player.is_on_floor() and floor_at(-20) and floor_at(20):
		spot = player.global_position

func floor_at(offset):
	return player.test_move(player.global_transform.translated(Vector2(offset, 0)), Vector2(0, 4))

func respawn():
	if busy:
		return
	busy = true
	player.health -= 1
	if player.health <= 0:
		player.die()
		for i in 3:
			await get_tree().physics_frame
		busy = false
		return
	player.invincible_timer = 1.0
	player.set_physics_process(false)
	player.modulate = Color(0.4, 0.7, 1.0)
	await get_tree().create_timer(0.4, false).timeout
	var layer = CanvasLayer.new()
	var black = ColorRect.new()
	black.color = Color.BLACK
	black.modulate.a = 0.0
	add_child(layer)
	layer.add_child(black)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fade = create_tween()
	fade.tween_property(black, "modulate:a", 1.0, 0.2)
	await fade.finished
	player.global_position = spot
	player.velocity = Vector2.ZERO
	player.state = player.State.NORMAL
	player.hurt_knockback = 0.0
	player.recoil_velocity = 0.0
	player.attack_timer = 0.0
	player.end_attack()
	player.modulate = Color.WHITE
	player.get_node("Camera2D").reset_smoothing()
	fade = create_tween()
	fade.tween_property(black, "modulate:a", 0.0, 0.2)
	await fade.finished
	layer.queue_free()
	player.set_physics_process(true)
	busy = false
