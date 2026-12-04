extends EnemyBase
# Walks like a slime but its back is spiky: you can't stomp it, use the sword!

@export var speed := 35.0
var direction := 1

func _ready() -> void:
	super()
	stompable = false

func _physics_process(delta: float) -> void:
	if dead:
		return
	if direction > 0 and ($WallRight.is_colliding() or not $FloorRight.is_colliding()):
		direction = -1
	elif direction < 0 and ($WallLeft.is_colliding() or not $FloorLeft.is_colliding()):
		direction = 1
	$AnimatedSprite2D.flip_h = direction < 0
	position.x += direction * speed * delta
