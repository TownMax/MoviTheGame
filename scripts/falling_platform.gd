extends AnimatableBody2D
# Shakes when you land on it, then drops. Comes back after a while.

@export var shake_time := 0.5
@export var respawn_time := 2.5

var start: Vector2
var triggered := false
var falling := false
var fall_speed := 0.0

func _ready() -> void:
	start = position
	$Detector.body_entered.connect(_on_detector_body_entered)

func _on_detector_body_entered(body: Node2D) -> void:
	if triggered or not body.has_method("die"):
		return
	triggered = true
	var tween := create_tween()
	for i in int(shake_time / 0.1):
		tween.tween_property($Sprite2D, "position:x", 1.5, 0.05)
		tween.tween_property($Sprite2D, "position:x", -1.5, 0.05)
	tween.tween_callback(_start_fall)

func _start_fall() -> void:
	$Sprite2D.position.x = 0.0
	falling = true

func _physics_process(delta: float) -> void:
	if not falling:
		return
	fall_speed = minf(fall_speed + 700.0 * delta, 420.0)
	position.y += fall_speed * delta
	if position.y > start.y + 260.0:
		_respawn()

func _respawn() -> void:
	falling = false
	fall_speed = 0.0
	position = start
	modulate.a = 0.0
	$CollisionShape2D.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_interval(respawn_time)
	tween.tween_callback(func() -> void: $CollisionShape2D.set_deferred("disabled", false))
	tween.tween_property(self, "modulate:a", 1.0, 0.3)
	tween.tween_callback(func() -> void: triggered = false)
