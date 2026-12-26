extends Enemy

enum State { IDLE, CHASE, WINDUP, LUNGE, RECOVER }

const DETECT_RANGE := 240.0
const ATTACK_RANGE := 96.0
const CHASE_SPEED := 42.0
const LUNGE_SPEED := 260.0
const LUNGE_DURATION := 0.35
const RECOVER_DURATION := 0.8

var state := State.IDLE
var state_timer := 0.0
var lunge_direction := 1.0
var target: Node2D

@onready var boss_visual: ColorRect = $ColorRect

func _ready():
	super()
	uses_gravity = true

func _behavior(delta):
	if target == null or not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player") as Node2D
	if target == null:
		return

	var to_player = target.global_position - global_position
	var horizontal_distance = absf(to_player.x)
	state_timer -= delta

	match state:
		State.IDLE:
			velocity.x = 0.0
			if to_player.length() <= DETECT_RANGE:
				state = State.CHASE
		State.CHASE:
			velocity.x = signf(to_player.x) * CHASE_SPEED
			if horizontal_distance <= ATTACK_RANGE and absf(to_player.y) < 56.0:
				state = State.WINDUP
				state_timer = 0.55
				velocity.x = 0.0
				boss_visual.color = Color("ffb347")
			elif to_player.length() > DETECT_RANGE * 1.5:
				state = State.IDLE
		State.WINDUP:
			velocity.x = 0.0
			if state_timer <= 0.0:
				lunge_direction = signf(to_player.x)
				if lunge_direction == 0.0:
					lunge_direction = 1.0
				state = State.LUNGE
				state_timer = LUNGE_DURATION
				boss_visual.color = Color("ff3b30")
		State.LUNGE:
			velocity.x = lunge_direction * LUNGE_SPEED
			if state_timer <= 0.0:
				state = State.RECOVER
				state_timer = RECOVER_DURATION
				boss_visual.color = Color("8f2424")
		State.RECOVER:
			velocity.x = 0.0
			if state_timer <= 0.0:
				state = State.CHASE
				boss_visual.color = Color("b52b2b")
