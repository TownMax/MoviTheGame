extends Area2D
# A stone shaken loose from the ceiling: a shadow marks where it lands.
var ground_y := 16.0
var t := 0.0
var falling := false
var mark: Polygon2D

func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void:
		if b.has_method("die"):
			b.die())
	monitoring = false
	visible = false
	mark = Polygon2D.new()
	mark.polygon = PackedVector2Array([Vector2(-9, 0), Vector2(-5, -2), Vector2(5, -2), Vector2(9, 0), Vector2(5, 2), Vector2(-5, 2)])
	mark.color = Color(0.1, 0.05, 0.15, 0.5)
	mark.position = Vector2(position.x, ground_y)
	get_parent().add_child.call_deferred(mark)

func _physics_process(delta: float) -> void:
	t += delta
	if not falling:
		if t > 0.8:
			falling = true
			visible = true
			monitoring = true
			position.y = ground_y - 180.0
		return
	position.y += 320.0 * delta
	rotation += delta * 5.0
	if position.y >= ground_y - 5.0:
		if is_instance_valid(mark):
			mark.queue_free()
		queue_free()
