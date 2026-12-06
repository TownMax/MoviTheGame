extends Area2D
# A blob of slime: flies in an arc, hurts Movi, pops on walls. The sword can pop it.
var velocity := Vector2.ZERO
const GRAVITY := 500.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(func(_a: Area2D) -> void: pass)

func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	position += velocity * delta
	rotation += delta * 8.0
	if position.y > 400.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
	queue_free()

func hurt() -> void:
	queue_free()
