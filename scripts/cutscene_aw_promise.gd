extends "res://scripts/aw_film.gd"
# F08 - Pip's promise (before level 86).
var lamp: Polygon2D
func _ready() -> void:
	forest(Color(0.6, 0.55, 0.72))
	team(-60.0)
	pip.position = Vector2(60, 8)
	lamp = lantern(Vector2(76, 8))
	lamp.modulate = Color(0.5, 0.5, 0.5)
	cam.position = Vector2(0, -20)
	beats([
		[func() -> void: pan(Vector2(50, -10), 1.0), "Pip: What if I am too small to help?"],
		[func() -> void:
			move(movi, Vector2(40, 4), 1.2)
			for f in [lira, zara, dz]:
				f.flip_h = false, "Movi: You kept us going when we wanted to quit."],
		[func() -> void:
			move(lira, Vector2(84, 4), 1.2)
			crystal(Vector2(76, -4), 0.6), "Lira: Strength is not the same as size."],
		[func() -> void:
			create_tween().tween_property(lamp, "modulate", Color(1.6, 1.5, 1.1), 1.0)
			gold(Vector2(76, 0), 60)
			hop(pip, 12.0, 2)
			create_tween().tween_property(bg, "modulate", Color.WHITE, 2.0), "Pip: Then I will keep the light on. I promise."],
	])

func _on_finished() -> void:
	seen("L85")
	LevelManager.start_level(85, true)
