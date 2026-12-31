extends Enemy

enum State { WAIT, WINDUP, CHARGE, STUCK }

@export var speed := 260.0
@export var sight := 200.0

var state = State.WAIT
var timer := 0.0
var direction := 1

func _ready():
	super()
	if GameState.has_ability("dash"):
		queue_free()

func _behavior(delta):
	timer -= delta
	velocity.x = 0
	match state:
		State.WAIT:
			var player = get_tree().get_first_node_in_group("player")
			if timer <= 0 and player and global_position.distance_to(player.global_position) < sight:
				direction = 1 if player.global_position.x > global_position.x else -1
				change(State.WINDUP, 0.6, Color.YELLOW)
		State.WINDUP:
			if timer <= 0:
				change(State.CHARGE, 0.0, Color.ORANGE_RED)
		State.CHARGE:
			velocity.x = direction * speed
			if is_on_wall() and get_wall_normal().x * direction < 0:
				change(State.STUCK, 1.5, Color.GRAY)
		State.STUCK:
			if timer <= 0:
				change(State.WAIT, 0.4, Color.ORANGE)

func change(new_state, time, color):
	state = new_state
	timer = time
	$ColorRect.color = color

func _on_death():
	var pickup = preload("res://objects/ability_pickup.tscn").instantiate()
	pickup.ability = "dash"
	pickup.prompt = "Take"
	pickup.message = "You got the dash!"
	pickup.position = position + Vector2(0, 10)
	get_parent().call_deferred("add_child", pickup)
	super()
