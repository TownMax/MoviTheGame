extends EnemyBase
# Puff Cloud: rests, inflates, then blows a gust that pushes Movi away. Stomp it or slash it.
@export var push := 75.0
var start: Vector2
var t := 0.0
var state := "rest"

func _ready() -> void:
	super()
	start = position
	t = randf()

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta
	position.y = start.y + sin(t * 2.0) * 3.0
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	var dx := 0.0
	if p:
		dx = p.global_position.x - global_position.x
		$AnimatedSprite2D.flip_h = dx < 0.0
	match state:
		"rest":
			$AnimatedSprite2D.frame = 0
			if t > 1.4:
				state = "inflate"
				t = 0.0
		"inflate":
			$AnimatedSprite2D.frame = 1
			if t > 0.8:
				state = "blow"
				t = 0.0
				$Gust.emitting = true
		"blow":
			$AnimatedSprite2D.frame = 2
			$Gust.direction = Vector2(signf(dx) if dx != 0.0 else 1.0, 0)
			if p and absf(dx) < 140.0 and absf(p.global_position.y - global_position.y) < 56.0 and "wind_push" in p:
				p.wind_push += signf(dx) * push
			if t > 1.6:
				state = "rest"
				t = 0.0
				$Gust.emitting = false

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
