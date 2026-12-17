extends EnemyBase
# Walking bomb: chases Movi when he's close, lights its fuse, then BOOM.
# Stomp it or hit it first and it fizzles out safely.
const BOOM := preload("res://scenes/explosion.tscn")
@export var speed := 40.0
@export var chase_speed := 75.0
var direction := -1
var fuse := -1.0

func _physics_process(delta: float) -> void:
	if dead:
		return
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	if fuse >= 0.0:
		fuse += delta
		modulate = Color(2, 0.6, 0.6) if int(fuse * 12.0) % 2 == 0 else Color.WHITE
		if fuse > 0.8:
			var e := BOOM.instantiate()
			e.position = position + Vector2(0, -8)
			get_parent().add_child(e)
			dead = true
			queue_free()
		return
	var spd := speed
	if p and absf(p.global_position.x - global_position.x) < 150.0 and absf(p.global_position.y - global_position.y) < 40.0:
		direction = 1 if p.global_position.x > global_position.x else -1
		spd = chase_speed
		if global_position.distance_to(p.global_position) < 30.0:
			fuse = 0.0
			AudioManager.play_sfx("tap")
	if direction > 0 and ($WallRight.is_colliding() or not $FloorRight.is_colliding()):
		direction = -1
	elif direction < 0 and ($WallLeft.is_colliding() or not $FloorLeft.is_colliding()):
		direction = 1
	$AnimatedSprite2D.flip_h = direction < 0
	position.x += direction * spd * delta
