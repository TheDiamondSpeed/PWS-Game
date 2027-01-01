extends Enemy

enum State { WAIT, SLAM_READY, SLAM, SWEEP_READY, SWEEP, RAIN, CHARGE_READY, CHARGE, BURST, STUCK, RETURN, ROAR }

const BURST_RADIUS = 80.0
const STUN_LIMIT = 5

@export var sight := 300.0

var state = State.WAIT
var timer := 1.5
var side := -1
var target := Vector2.ZERO
var slams := 0
var taken := 0
var angry := false
var last := -1
var fist = preload("res://enemies/fist.gd").new()
var ring = Polygon2D.new()

@export var gate_left := -300.0
@export var gate_right := 200.0
var awake := false
var waking := false
var dying := false

func _ready():
	super()
	if GameState.has_ability("discharge"):
		queue_free()
		return
	knockback_strength = 0.0
	fist.boss = self
	add_child(fist)
	fist.global_position = rest_spot()
	var points = PackedVector2Array()
	for i in 32:
		points.append(Vector2.from_angle(TAU * i / 32) * BURST_RADIUS)
	ring.polygon = points
	ring.color = Color(0.5, 0.8, 1.0, 0.4)
	ring.visible = false
	add_child(ring)
	$ColorRect.visible = false
	fist.visible = false
	contact_area.collision_mask = 0

func rest_spot():
	return global_position + Vector2(side * 44, -8)

func _behavior(delta):
	velocity.x = 0
	if dying:
		return
	timer -= delta * (1.35 if angry else 1.0)
	velocity.x = 0
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return
	var offset = player.global_position.x - global_position.x
	if not awake:
		var distance = player.global_position.x - global_position.x
		if not waking and distance > gate_left + 32 and distance < gate_right - 32:
			intro(player)
		return
	var low = global_position.y + 16
	match state:
		State.WAIT:
			fist.global_position = rest_spot()
			if abs(offset) < sight:
				side = 1 if offset > 0 else -1
				if abs(offset) > 60:
					velocity.x = side * 45
				if timer <= 0:
					pick_attack(player)
		State.SLAM_READY:
			if timer > 0.2:
				target = Vector2(player.global_position.x, low)
			move_fist(Vector2(target.x, global_position.y - 80), 600, delta)
			if timer <= 0:
				change(State.SLAM, 0.0, Color.ORANGE_RED)
		State.SLAM:
			move_fist(target, 800, delta)
			hurt_player(player)
			if fist.global_position == target:
				slams -= 1
				if slams > 0:
					change(State.SLAM_READY, 0.45, Color.YELLOW)
				else:
					stick(1.1)
		State.SWEEP_READY:
			move_fist(Vector2(global_position.x - side * 20, low), 500, delta)
			if timer <= 0:
				target = Vector2(global_position.x + side * 240, low)
				change(State.SWEEP, 0.0, Color.ORANGE_RED)
		State.SWEEP:
			move_fist(target, 300, delta)
			hurt_player(player)
			if fist.global_position == target:
				change(State.RETURN, 0.0, Color.SLATE_GRAY)
		State.RAIN:
			move_fist(Vector2(global_position.x + side * 44, low), 500, delta)
			if timer <= 0:
				change(State.RETURN, 0.0, Color.SLATE_GRAY)
		State.CHARGE_READY:
			move_fist(global_position + Vector2(side * 36, 8), 500, delta)
			if timer <= 0:
				change(State.CHARGE, 2.5, Color.ORANGE_RED)
		State.CHARGE:
			velocity.x = side * 230
			fist.global_position = global_position + Vector2(side * 36, 8)
			hurt_player(player)
			if timer <= 0 or (is_on_wall() and get_wall_normal().x * side < 0):
				stick(1.3)
		State.BURST:
			ring.scale = Vector2.ONE * clamp(1.0 - timer, 0.1, 1.0)
			if timer <= 0:
				ring.visible = false
				if global_position.distance_to(player.global_position) < BURST_RADIUS + 7:
					player.take_damage(2, global_position)
				change(State.RETURN, 0.0, Color.SLATE_GRAY)
		State.STUCK:
			if timer <= 0:
				change(State.RETURN, 0.0, Color.SLATE_GRAY)
		State.RETURN:
			move_fist(rest_spot(), 350, delta)
			if fist.global_position.distance_to(rest_spot()) < 2:
				change(State.WAIT, 0.5, Color.SLATE_GRAY)
		State.ROAR:
			$ColorRect.position.x = -24 + randf_range(-2, 2)
			if timer <= 0:
				$ColorRect.position.x = -24
				change(State.RETURN, 0.0, Color.SLATE_GRAY)

func intro(player):
	waking = true
	add_gate(gate_left)
	add_gate(gate_right)
	if "colossus_intro" in GameState.collected:
		await assemble(0.6)
	else:
		GameState.collected.append("colossus_intro")
		await shake(player.get_node("Camera2D"), 1.2)
		await assemble(2.0)
		await show_name()
	awake = true
	timer = 1.0
	contact_area.collision_mask = 4

func add_gate(x):
	var gate = StaticBody2D.new()
	gate.top_level = true
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(16, 128)
	gate.add_child(shape)
	var rect = ColorRect.new()
	rect.size = Vector2(16, 128)
	rect.position = Vector2(-8, -64)
	rect.color = Color.SADDLE_BROWN
	gate.add_child(rect)
	gate.position = global_position + Vector2(x, -32)
	call_deferred("add_child", gate)

func shake(camera, time):
	for i in int(time / 0.05):
		camera.offset = Vector2(randf_range(-3, 3), randf_range(-3, 3))
		await get_tree().create_timer(0.05, false).timeout
	camera.offset = Vector2.ZERO

func assemble(time):
	var pieces = []
	for i in 40:
		var piece = ColorRect.new()
		piece.top_level = true
		piece.color = [Color.SLATE_GRAY, Color.DIM_GRAY, Color.SADDLE_BROWN].pick_random()
		piece.size = Vector2(8, 8)
		piece.position = global_position + Vector2(randf_range(-160, 160), 24)
		add_child(piece)
		pieces.append(piece)
		var end = global_position + Vector2(randf_range(-24, 16), randf_range(-32, 24))
		create_tween().tween_property(piece, "position", end, time * 0.6).set_delay(randf() * time * 0.4).set_trans(Tween.TRANS_BACK)
	await get_tree().create_timer(time, false).timeout
	for piece in pieces:
		piece.queue_free()
	$ColorRect.visible = true
	fist.visible = true

func show_name():
	var layer = CanvasLayer.new()
	var title = Label.new()
	title.text = "SCRAP COLOSSUS"
	title.add_theme_font_size_override("font_size", 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(title)
	add_child(layer)
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.position.y = 60
	await get_tree().create_timer(1.5, false).timeout
	layer.queue_free()

func pick_attack(player):
	var options = [0, 1, 2]
	if angry:
		options = [0, 1, 2, 3, 4]
		if global_position.distance_to(player.global_position) < 60:
			options.append(4)
	options.erase(last)
	last = options.pick_random()
	match last:
		0:
			slams = 3 if angry else 2
			change(State.SLAM_READY, 0.65, Color.YELLOW)
		1:
			change(State.SWEEP_READY, 0.7, Color.YELLOW)
		2:
			rain(player)
			change(State.RAIN, 1.4, Color.YELLOW)
		3:
			change(State.CHARGE_READY, 0.7, Color.YELLOW)
		4:
			ring.visible = true
			change(State.BURST, 1.0, Color.CYAN)

func rain(player):
	for i in (8 if angry else 5):
		var junk = preload("res://enemies/junk.gd").new()
		junk.x = player.global_position.x + (0.0 if i == 0 else randf_range(-160, 160))
		junk.floor_y = global_position.y + 32
		junk.delay = 0.7 + i * 0.12
		add_child(junk)

func move_fist(to, speed, delta):
	fist.global_position = fist.global_position.move_toward(to, speed * delta)

func hurt_player(player):
	var hit_area = Rect2(fist.global_position - Vector2(20, 16), Vector2(40, 32))
	var player_area = Rect2(player.global_position - Vector2(7, 15), Vector2(14, 30))
	if hit_area.intersects(player_area):
		player.take_damage(2, fist.global_position)

func stick(time):
	taken = 0
	change(State.STUCK, time, Color.WHITE)

func change(new_state, time, color):
	state = new_state
	timer = time
	fist.rect.color = color

func take_damage(amount, from_pos):
	if dying or state != State.STUCK:
		return
	super(amount, from_pos)
	if dying:
		return
	taken += amount
	if not angry and health <= max_health / 2.0:
		angry = true
		$ColorRect.color = Color.DARK_RED
		change(State.ROAR, 1.5, Color.ORANGE_RED)
	elif taken >= STUN_LIMIT:
		change(State.RETURN, 0.0, Color.SLATE_GRAY)

func _on_death():
	dying = true
	contact_area.collision_mask = 0
	ring.visible = false
	$ColorRect.position.x = -24
	for child in get_children():
		if child.has_method("_physics_process") and child is Node2D and child != fist:
			child.queue_free()
	var player = get_tree().get_first_node_in_group("player")
	player.invincible_timer = 10.0
	await get_tree().create_timer(0.5, false).timeout
	sparks()
	await shake(player.get_node("Camera2D"), 1.6)
	create_tween().tween_property(fist, "global_position", Vector2(fist.global_position.x, global_position.y + 16), 0.3).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(0.8, false).timeout
	fall_apart()
	await get_tree().create_timer(2.0, false).timeout
	var pickup = preload("res://objects/ability_pickup.tscn").instantiate()
	pickup.ability = "discharge"
	pickup.prompt = "Take"
	pickup.message = "You got Discharge!"
	pickup.position = position + Vector2(0, -70)
	get_parent().add_child(pickup)
	var drop = pickup.create_tween()
	drop.tween_property(pickup, "position", position + Vector2(0, 26), 2.0).set_trans(Tween.TRANS_SINE)
	await drop.finished
	queue_free()

func sparks():
	for i in 30:
		var spark = ColorRect.new()
		spark.color = Color.CYAN
		spark.size = Vector2(3, 3)
		spark.position = Vector2(randf_range(-24, 24), randf_range(-32, 32))
		add_child(spark)
		var fly = spark.create_tween()
		fly.tween_property(spark, "position", spark.position * 2.5, 0.3)
		fly.tween_callback(spark.queue_free)
		await get_tree().create_timer(0.05, false).timeout

func fall_apart():
	$ColorRect.visible = false
	fist.visible = false
	fist.collision_layer = 0
	for i in 40:
		var piece = ColorRect.new()
		piece.color = [Color.SLATE_GRAY, Color.DIM_GRAY, Color.SADDLE_BROWN].pick_random()
		piece.size = Vector2(8, 8)
		piece.position = position + Vector2(randf_range(-24, 16), randf_range(-32, 24))
		get_parent().add_child(piece)
		var end = Vector2(piece.position.x + randf_range(-50, 50), position.y + randf_range(20, 24))
		piece.create_tween().tween_property(piece, "position", end, randf_range(0.5, 1.2)).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
