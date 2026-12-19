extends EnemyBase
# Spring Bun: crouches, then leaps at Movi. Hit it or stomp it after it lands.
@export var hop_range := 72.0
var home: Vector2
var state := "wait"
var t := 0.0
var vel := Vector2.ZERO

func _ready() -> void:
	super()
	home = position

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	match state:
		"wait":
			$AnimatedSprite2D.frame = 0
			$AnimatedSprite2D.scale = Vector2.ONE
			if p and t > 1.0 and absf(p.global_position.x - global_position.x) < 120.0 and absf(p.global_position.y - global_position.y) < 60.0:
				state = "crouch"
				t = 0.0
				$AnimatedSprite2D.flip_h = p.global_position.x < global_position.x
		"crouch":
			$AnimatedSprite2D.scale = Vector2(1.15, 0.8)   # warning: it's about to jump
			if t > 0.55:
				var tx := home.x
				if p:
					tx = clampf(p.global_position.x, home.x - hop_range, home.x + hop_range)
				vel = Vector2((tx - position.x) / 0.62, -235.0)
				state = "air"
				t = 0.0
				$AnimatedSprite2D.scale = Vector2.ONE
				$AnimatedSprite2D.frame = 1
		"air":
			vel.y += 760.0 * delta
			position += vel * delta
			if vel.y > 0.0 and position.y >= home.y:
				position.y = home.y
				state = "land"
				t = 0.0
				$AnimatedSprite2D.frame = 0
		"land":
			if t > 0.9:
				state = "wait"
				t = 0.0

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
