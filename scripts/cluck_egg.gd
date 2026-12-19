extends Area2D
# Captain Cluck's egg: flies to a marked spot, shakes, then bursts into purple magic.
const BOOM := preload("res://scenes/explosion.tscn")
var target := Vector2.ZERO
var start := Vector2.ZERO
var t := 0.0
var landed := false
var mark: Polygon2D

func _ready() -> void:
	start = position
	mark = Polygon2D.new()
	mark.polygon = PackedVector2Array([Vector2(-14, 0), Vector2(-8, -3), Vector2(8, -3), Vector2(14, 0), Vector2(8, 3), Vector2(-8, 3)])
	mark.color = Color(0.75, 0.35, 1.0, 0.6)
	mark.position = target + Vector2(0, 5)
	get_parent().add_child.call_deferred(mark)

func _physics_process(delta: float) -> void:
	t += delta
	if not landed:
		var k := minf(t / 0.7, 1.0)
		position = start.lerp(target, k) + Vector2(0, -90.0 * 4.0 * k * (1.0 - k))
		rotation += delta * 8.0
		if k >= 1.0:
			landed = true
			t = 0.0
			rotation = 0.0
		return
	$Sprite2D.position.x = sin(t * 60.0) * 1.2
	if is_instance_valid(mark):
		mark.modulate.a = 0.5 + 0.5 * sin(t * 20.0)
	if t > 0.8:
		var e := BOOM.instantiate()
		e.position = position
		e.scale = Vector2(0.75, 0.75)
		e.modulate = Color(0.8, 0.45, 1.0)
		get_parent().add_child(e)
		if is_instance_valid(mark):
			mark.queue_free()
		queue_free()
