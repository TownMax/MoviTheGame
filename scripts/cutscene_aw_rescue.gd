extends "res://scripts/aw_film.gd"
# F02 - The rescue (before level 66, after The Lost Child).
var child: Sprite2D
func _ready() -> void:
	forest()
	for c in get_children():   # the broken bridge: a hole down to a lower ledge
		if c is TileMapLayer:
			for x in range(2, 7):
				for y in range(1, 5):
					c.erase_cell(Vector2i(x, y))
	team(-40.0)
	child = person(Vector2(72, 72), Color(1, 0.85, 0.7), 0.7)
	var s := strings(Vector2(72, 66), Vector2(72, -60), 3)
	cam.position = Vector2(0, -30)
	beats([
		[func() -> void: pan(Vector2(40, 40), 1.2), "Pip: Someone is trapped down there!"],
		[func() -> void:
			move(lira, Vector2(56, 68), 1.6)
			hop(zara, 4.0), "Lira: Hold the rope. I can reach them."],
		[func() -> void:
			particles(Vector2(72, 30), Color(1, 0.5, 0.15), 50, 90.0)
			create_tween().tween_property(s, "modulate:a", 0.0, 1.5), "DZ: The strings are breaking!"],
		[func() -> void:
			move(child, Vector2(10, 4), 1.4)
			move(lira, Vector2(30, 4), 1.4)
			pan(Vector2(0, -30), 1.2)
			gold(Vector2(10, -10), 50), "Lira: You are safe. No one gets left behind."],
	])

func _on_finished() -> void:
	seen("L65")
	LevelManager.start_level(65, true)
