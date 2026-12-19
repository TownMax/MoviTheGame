extends EnemyBase
# Rumble Root: an angry radish that marches back and forth. Stomp it or use the sword.
@export var speed := 32.0
var direction := -1

func _physics_process(delta: float) -> void:
	if dead:
		return
	if direction > 0 and ($WallRight.is_colliding() or not $FloorRight.is_colliding()):
		direction = -1
	elif direction < 0 and ($WallLeft.is_colliding() or not $FloorLeft.is_colliding()):
		direction = 1
	position.x += direction * speed * delta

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
