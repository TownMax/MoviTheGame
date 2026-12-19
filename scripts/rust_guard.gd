extends EnemyBase
# Rust Guard: an empty suit of armour. Its shield blocks hits from the FRONT.
# Jump on its head, or get behind it.
@export var speed := 26.0
var direction := -1

func _ready() -> void:
	hp = 2
	super()

func _physics_process(delta: float) -> void:
	if dead:
		return
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	if p and absf(p.global_position.y - global_position.y) < 30.0 and absf(p.global_position.x - global_position.x) < 90.0:
		direction = 1 if p.global_position.x > global_position.x else -1   # turns to face Movi
	if direction > 0 and ($WallRight.is_colliding() or not $FloorRight.is_colliding()):
		direction = -1
	elif direction < 0 and ($WallLeft.is_colliding() or not $FloorLeft.is_colliding()):
		direction = 1
	$AnimatedSprite2D.flip_h = direction < 0
	position.x += direction * speed * delta

func hurt() -> void:
	if dead or invulnerable:
		return
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	if p and p.global_position.y > global_position.y - 14.0 and (p.global_position.x > global_position.x) == (direction > 0):
		AudioManager.play_sfx("tap")   # CLANK - blocked by the shield
		var t := create_tween()
		t.tween_property(self, "modulate", Color(1.8, 1.8, 1.8), 0.05)
		t.tween_property(self, "modulate", Color.WHITE, 0.1)
		return
	super()

func _purple_poof() -> void:   # Chapter 2 monsters are under purple magic
	var p := CPUParticles2D.new()
	p.position = position + Vector2(0, -8)
	p.one_shot = true
	p.explosiveness = 0.8
	p.amount = 16
	p.lifetime = 0.9
	p.direction = Vector2.UP
	p.spread = 60.0
	p.gravity = Vector2(0, -40)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 50.0
	p.scale_amount_max = 2.0
	p.color = Color(0.75, 0.45, 1.0)
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)

func _die() -> void:
	_purple_poof()
	super()
