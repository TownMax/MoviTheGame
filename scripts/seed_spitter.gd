extends EnemyBase
# Seed Spitter: a sunflower that puffs its cheeks, then spits a seed. Jump the seed, then attack.
const SEED := preload("res://scenes/arrow.tscn")
const SEED_TEX := preload("res://assets/sprites/seed.png")
@export var direction := -1
@export var interval := 2.6
var t := 0.0

func _ready() -> void:
	super()
	t = randf() * interval
	$AnimatedSprite2D.flip_h = direction > 0

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta
	var f := 0
	if t > interval - 0.6:
		f = 1        # cheeks puffed: a seed is coming!
	if t > interval:
		t = 0.0
		f = 2
		if $VisibleOnScreenNotifier2D.is_on_screen():
			var s := SEED.instantiate()
			s.dir = Vector2(direction, 0)
			s.speed = 115.0
			s.position = position + Vector2(direction * 10, -16)
			get_parent().add_child(s)
			s.get_node("Sprite2D").texture = SEED_TEX
			AudioManager.play_sfx("jump")
	if t > 0.3 or f != 0:
		$AnimatedSprite2D.frame = f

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
