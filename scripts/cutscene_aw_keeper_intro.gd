extends "res://scripts/aw_film.gd"
# F06 - Before level 80: the Threadkeeper.
var keeper: Sprite2D
func _ready() -> void:
	forest(Color(0.82, 0.74, 0.86))
	team(-90.0)
	keeper = sprite_strip(GUARD, 20, 20, Vector2(90, -14), 3.0)
	keeper.flip_h = true
	keeper.self_modulate = Color(0.85, 0.65, 1.0)
	for i in 4:
		strings(Vector2(-60 + i * 60, 16), Vector2(-40 + i * 60, -240), 2)
	cam.position = Vector2(0, -30)
	beats([
		[func() -> void: pan(Vector2(60, -70), 2.0), "Pip: That thing is tying the whole forest in knots."],
		[func() -> void:
			pan(Vector2(0, -30), 0.8)
			var t := create_tween()
			t.tween_property(zara, "position:x", 30.0, 0.4)
			t.tween_property(zara, "position:x", -30.0, 0.4), "Zara: I found the weak points. Follow my lead."],
		[func() -> void:
			particles(dz.position + Vector2(0, -10), Color(1, 0.55, 0.2), 50, 60.0)
			banner("THE THREADKEEPER", Color(0.85, 0.6, 1.0), 48, 60.0), "DZ: I will burn the bonds, not the people."],
	])

func _on_finished() -> void:
	LevelManager.start_level(79, true)
