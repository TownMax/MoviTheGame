extends EnemyBase
# Armoured beetle: walks fast, takes 2 hits (stomp or weapon).
@export var speed := 50.0
var direction := -1

func _ready() -> void:
	hp = 2
	super()

func _physics_process(delta: float) -> void:
	if dead:
		return
	if direction > 0 and ($WallRight.is_colliding() or not $FloorRight.is_colliding()):
		direction = -1
	elif direction < 0 and ($WallLeft.is_colliding() or not $FloorLeft.is_colliding()):
		direction = 1
	$AnimatedSprite2D.flip_h = direction < 0
	position.x += direction * speed * delta
