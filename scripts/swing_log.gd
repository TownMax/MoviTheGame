extends Node2D
# Swinging log: hangs from a rope and swings. Ride it, then jump off at the right moment.
@export var length := 56.0
@export var angle := 50.0
@export var period := 1.8
@export var start_delay := 0.0
var t := 0.0

func _ready() -> void:
	t = -start_delay
	_place()

func _physics_process(delta: float) -> void:
	t += delta
	_place()

func _place() -> void:
	var a := deg_to_rad(angle) * sin(TAU * maxf(t, 0.0) / period)
	$Log.position = Vector2(sin(a), cos(a)) * length
	$Rope.points = PackedVector2Array([Vector2.ZERO, $Log.position + Vector2(0, -3)])
