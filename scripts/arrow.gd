extends Area2D
const SPEED := 150.0
var direction := -1

func _ready() -> void:
	$Sprite2D.flip_h = direction > 0
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta
	if absf(position.x) > 100000.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
	queue_free()   # hit the player or a wall: gone
