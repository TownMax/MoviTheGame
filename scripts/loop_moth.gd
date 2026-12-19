extends EnemyBase
# Loop Moth: flutters in a figure-eight. Stomp, sword, or just avoid it.
@export var range_x := 40.0
@export var range_y := 18.0
@export var speed := 1.6
var start: Vector2
var t := 0.0

func _ready() -> void:
	super()
	start = position
	t = randf() * TAU

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta * speed
	position = start + Vector2(sin(t) * range_x, sin(t * 2.0) * range_y)
	$AnimatedSprite2D.flip_h = cos(t) < 0.0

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
