extends Area2D
# Arrow: flies in a straight line (any direction). Hits Movi or a wall and is gone.
var direction := -1          # old traps: -1 = left, 1 = right
var dir := Vector2.ZERO      # wheels: any direction
var speed := 150.0

func _ready() -> void:
	if dir == Vector2.ZERO:
		dir = Vector2(direction, 0)
	rotation = dir.angle() + PI   # the sprite points left
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += dir * speed * delta
	if absf(position.x) > 100000.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
	queue_free()
