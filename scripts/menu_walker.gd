extends AnimatedSprite2D
# Walks left and right between two points, resting at each end.
# Used for the knight and the slime on the menu screens.

@export var speed := 40.0
@export var left_x := -150.0
@export var right_x := 150.0
@export var walk_animation := "run"
@export var rest_animation := "idle"
@export var rest_time := 1.2

var direction := 1.0
var resting := 0.0

func _ready() -> void:
	play(walk_animation)

func _process(delta: float) -> void:
	if resting > 0.0:
		resting -= delta
		if resting <= 0.0:
			play(walk_animation)
		return
	position.x += direction * speed * delta
	if (direction > 0 and position.x >= right_x) or (direction < 0 and position.x <= left_x):
		direction = -direction
		flip_h = direction < 0
		resting = rest_time
		play(rest_animation)
