extends Area2D

@export var damage := 1
@export_range(0.1, 10.0, 0.1) var damage_interval := 1.0

var damage_timer := 0.0

func _ready():
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	var overlapping_bodies = get_overlapping_bodies()
	if overlapping_bodies.is_empty():
		damage_timer = 0.0
		return

	damage_timer = maxf(damage_timer - delta, 0.0)
	if damage_timer > 0.0:
		return

	var hit_player := false
	for body in overlapping_bodies:
		if _damage_player(body):
			hit_player = true

	if hit_player:
		damage_timer = damage_interval

func _on_body_entered(body):
	if _damage_player(body):
		damage_timer = damage_interval

func _damage_player(body: Node2D) -> bool:
	if not body.is_in_group("player") or not body.has_method("take_damage"):
		return false

	body.take_damage(damage, global_position)
	return true
