extends EnemyBase
# Candle Wisp: a floating flame that drifts slowly towards Movi. Strike it first!
@export var range_x := 110.0
var home: Vector2
var t := 0.0

func _ready() -> void:
	super()
	home = position
	t = randf() * TAU

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	var target := home
	if p and p.global_position.distance_to(home) < range_x:
		target = p.global_position + Vector2(0, -10)
	position = position.move_toward(target, 28.0 * delta)
	position.y += sin(t * 3.0) * 0.25
	$AnimatedSprite2D.flip_h = p != null and p.global_position.x < global_position.x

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
