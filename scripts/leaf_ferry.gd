extends AnimatableBody2D
# Leaf ferry: a big floating leaf that carries Movi back and forth (pauses at each end).
@export var travel := Vector2(96, 0)
@export var speed := 70.0
@export var pause := 0.6
@export var start_delay := 0.0
var start: Vector2
var t := 0.0

func _ready() -> void:
	start = position
	t = -start_delay

func _physics_process(delta: float) -> void:
	t += delta
	var dur := maxf(0.1, travel.length() / speed)
	var k := fposmod(maxf(t, 0.0), 2.0 * (dur + pause))
	var f := 0.0
	if k < pause:
		f = 0.0
	elif k < pause + dur:
		f = (k - pause) / dur
	elif k < 2.0 * pause + dur:
		f = 1.0
	else:
		f = 1.0 - (k - 2.0 * pause - dur) / dur
	position = start + travel * smoothstep(0.0, 1.0, f)
