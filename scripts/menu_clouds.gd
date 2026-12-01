extends Node2D
# Draws simple pixel clouds that drift slowly across the sky.

const CLOUDS := [Vector2(-270, -175), Vector2(-150, -125), Vector2(120, -150), Vector2(240, -185)]
const WIDTH := 640.0

var drift := 0.0

func _process(delta: float) -> void:
	drift = fmod(drift + delta * 6.0, WIDTH)
	queue_redraw()

func _draw() -> void:
	for cloud in CLOUDS:
		var x := fmod(cloud.x + drift + WIDTH / 2.0, WIDTH) - WIDTH / 2.0
		_draw_cloud(Vector2(roundf(x), cloud.y))

func _draw_cloud(p: Vector2) -> void:
	var white := Color(1, 1, 1)
	draw_rect(Rect2(p + Vector2(0, 4), Vector2(26, 6)), white)
	draw_rect(Rect2(p + Vector2(4, 1), Vector2(9, 4)), white)
	draw_rect(Rect2(p + Vector2(12, 0), Vector2(9, 5)), white)
	draw_rect(Rect2(p + Vector2(2, 10), Vector2(22, 1)), Color(0.82, 0.92, 1))
