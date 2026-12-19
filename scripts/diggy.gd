extends EnemyBase
# Diggy: a mole that tunnels towards Movi (watch the dirt trail!) and pops up under him.
# It can only be hit while it's above ground.
@export var range_x := 90.0
var home: Vector2
var state := "under"
var t := 0.0

func _ready() -> void:
	super()
	home = position
	_set_up(false)

func _set_up(up: bool) -> void:
	invulnerable = not up
	$Hitbox.set_deferred("monitoring", up)
	$Hitbox.set_deferred("monitorable", up)
	$AnimatedSprite2D.frame = 0 if up else 1
	$Dirt.emitting = not up

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	if state == "under":
		if p and t > 1.0 and absf(p.global_position.y - global_position.y) < 40.0:
			var tx := clampf(p.global_position.x, home.x - range_x, home.x + range_x)
			position.x = move_toward(position.x, tx, 48.0 * delta)
			if absf(position.x - p.global_position.x) < 8.0:
				state = "up"
				t = 0.0
				_set_up(true)
				AudioManager.play_sfx("stomp")
	elif t > 1.4:
		state = "under"
		t = 0.0
		_set_up(false)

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
