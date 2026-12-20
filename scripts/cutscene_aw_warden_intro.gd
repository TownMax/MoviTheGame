extends "res://scripts/aw_film.gd"
# F03 - Before level 70: the Amber Warden.
var warden: Sprite2D
func _ready() -> void:
	forest()
	team(-90.0)
	warden = sprite_strip(WARDEN, 40, 48, Vector2(80, -36), 2.2)
	warden.flip_h = true
	strings(Vector2(80, -30), Vector2(80, -260), 3)
	cam.position = Vector2(0, -30)
	beats([
		[func() -> void: pan(Vector2(60, -50), 1.2), "Pip: That tree has teeth. Of course it has teeth."],
		[func() -> void:
			var t := create_tween().set_loops(4)
			t.tween_property(warden, "self_modulate", Color(1, 0.7, 0.3), 0.25)
			t.tween_property(warden, "self_modulate", Color(0.8, 0.5, 1.0), 0.25)
			shake(3.0, 1.0), "Movi: Look at its eyes. It is fighting the strings."],
		[func() -> void:
			pan(Vector2(0, -30), 1.0)
			banner("THE AMBER WARDEN", Color(1, 0.7, 0.3), 48, 60.0), "Lira: Break the anchors, not the forest."],
	])

func _on_finished() -> void:
	LevelManager.start_level(69, true)
