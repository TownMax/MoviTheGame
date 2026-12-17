extends Area2D
# A falling bomb (dropped by bomb bats): explodes when it lands or touches Movi.
const BOOM := preload("res://scenes/explosion.tscn")
var velocity := Vector2.ZERO

func _ready() -> void:
	body_entered.connect(func(_b: Node2D) -> void: _boom())

func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + 500.0 * delta, 400.0)
	position += velocity * delta
	rotation += delta * 6.0
	if position.y > 600.0:
		queue_free()

func hurt() -> void:
	_boom()

func _boom() -> void:
	if is_queued_for_deletion():
		return
	var e := BOOM.instantiate()
	e.position = position
	get_parent().add_child.call_deferred(e)
	queue_free()
