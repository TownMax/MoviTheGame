extends Area2D
# A rolling hay bale: jump over it! Drops into pits and breaks on walls.
var direction := -1.0
var speed := 90.0
var fall := 0.0
var travelled := 0.0

func _ready() -> void:
	body_entered.connect(_on_body)

func _on_body(b: Node2D) -> void:
	if b.has_method("die"):
		b.die()
	elif b is TileMapLayer or b is StaticBody2D:
		_break()

func _physics_process(delta: float) -> void:
	var space := get_world_2d().direct_space_state
	var q := PhysicsRayQueryParameters2D.create(global_position, global_position + Vector2(0, 10), 1)
	if space.intersect_ray(q).is_empty():
		fall = minf(fall + 600.0 * delta, 400.0)
	else:
		fall = 0.0
	position += Vector2(direction * speed, fall) * delta
	$Sprite2D.rotation += direction * speed * delta / 8.0
	travelled += speed * delta
	if travelled > 900.0 or fall > 390.0:
		queue_free()

func _break() -> void:
	var p := CPUParticles2D.new()
	p.position = position
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.spread = 180.0
	p.initial_velocity_max = 80.0
	p.color = Color(0.95, 0.8, 0.35)
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)
	queue_free()
