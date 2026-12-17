extends EnemyBase
# Armoured brute: 3 hits. Patrols slowly, then CHARGES when Movi is in front of it.
@export var speed := 30.0
@export var charge_speed := 170.0
var direction := -1
var charge := 0.0
var rest := 0.0

func _ready() -> void:
	hp = 3
	super()

func _physics_process(delta: float) -> void:
	if dead:
		return
	rest -= delta
	var spd := speed
	if charge > 0.0:
		charge -= delta
		spd = charge_speed
		if charge <= 0.0:
			rest = 1.4
	else:
		var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
		if p and rest <= 0.0 and absf(p.global_position.y - global_position.y) < 24.0 and absf(p.global_position.x - global_position.x) < 160.0:
			direction = 1 if p.global_position.x > global_position.x else -1
			charge = 0.9
			AudioManager.play_sfx("jump")
	if direction > 0 and ($WallRight.is_colliding() or not $FloorRight.is_colliding()):
		direction = -1
		charge = 0.0
	elif direction < 0 and ($WallLeft.is_colliding() or not $FloorLeft.is_colliding()):
		direction = 1
		charge = 0.0
	$AnimatedSprite2D.flip_h = direction < 0
	$AnimatedSprite2D.speed_scale = 3.0 if charge > 0.0 else 1.0
	position.x += direction * spd * delta
