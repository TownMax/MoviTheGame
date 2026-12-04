extends EnemyBase
# Flies left/right in a wave. Stomp it or slash it.

@export var range_x := 48.0   # how far it flies from its start (pixels)
@export var speed := 1.6      # how fast it goes back and forth
@export var bob := 6.0        # up/down wobble

var start: Vector2
var t := 0.0

func _ready() -> void:
	super()
	start = position
	t = randf() * TAU   # bats don't all move in sync

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta
	position = start + Vector2(sin(t * speed) * range_x, sin(t * 4.0) * bob)
	$AnimatedSprite2D.flip_h = cos(t * speed) < 0.0
