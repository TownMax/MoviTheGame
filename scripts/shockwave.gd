extends Area2D
# Belly-slam shockwave: runs along the ground. Jump over it!
var direction := 1.0
var speed := 150.0
var travelled := 0.0

func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void:
		if b.has_method("die"):
			b.die())
	$Sprite2D.flip_h = direction < 0.0

func _physics_process(delta: float) -> void:
	position.x += direction * speed * delta
	travelled += speed * delta
	modulate.a = clampf(1.6 - travelled / 220.0, 0.0, 1.0)
	if travelled > 340.0:
		queue_free()
