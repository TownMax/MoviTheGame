extends "res://scripts/aw_film.gd"
# F01 - Arrival, before level 61.
func _ready() -> void:
	forest()
	team(-150.0)
	cam.position = Vector2(-200, -60)
	var root := strings(Vector2(90, 16), Vector2(90, -30), 2)
	root.default_color = Color(0.5, 0.3, 0.2)
	beats([
		[func() -> void: pan(Vector2(60, -60), 3.6), "Pip: Autumnwood? It looks like the sky is on fire."],
		[func() -> void:
			pan(Vector2(0, -30), 1.0)
			hop(lira, 6.0)
			root.default_color = Color(0.75, 0.4, 1.0)
			purple(Vector2(90, 0), 20), "Lira: Stay close. Something is wrong with these trees."],
		[func() -> void:
			crystal(movi.position + Vector2(0, -26))
			gold(movi.position + Vector2(0, -26)), "Movi: The Sun Crystal is safe. We end this together."],
		[func() -> void:
			move(pip, pip.position + Vector2(40, 0), 1.0)
			hop(pip, 10.0, 3)
			banner("AUTUMNWOOD", Color(1, 0.75, 0.3), 60, 60.0), "Pip: Together. Good. I vote for together."],
	])

func _on_finished() -> void:
	seen(2)
	LevelManager.start_level(60, true)
