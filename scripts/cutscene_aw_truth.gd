extends "res://scripts/aw_film.gd"
# F05 - The messenger's truth (before level 76).
var messenger: Sprite2D
var shade: Sprite2D
var lamps: Array = []
func _ready() -> void:
	forest(Color(0.75, 0.68, 0.8))
	team(-90.0)
	shrine(Vector2(80, 16))
	messenger = person(Vector2(40, 4), Color(0.7, 0.85, 1.0))
	shade = shade_at(Vector2(80, -110), 1.8)
	cam.position = Vector2(0, -30)
	beats([
		[null, "Messenger: Shade begged the crown to share the light."],
		[func() -> void:
			for i in 2:
				var l := lantern(Vector2(70 + i * 20, -20))
				lamps.append(l)
				create_tween().tween_property(l, "modulate:a", 0.0, 3.0)
			create_tween().tween_property(bg, "modulate", Color(0.4, 0.38, 0.5), 2.0), "Messenger: They waited. His family did not survive."],
		[func() -> void:
			appear(shade, 0.75, 1.2)
			purple(shade.position, 40), "Shade: Never again. I will make them obey."],
		[func() -> void:
			move(zara, Vector2(10, 4), 1.0)
			var t := create_tween().set_loops(5)
			t.tween_property(shade, "modulate:a", 0.2, 0.1)
			t.tween_property(shade, "modulate:a", 0.7, 0.1), "Zara: What they did was wrong. So is this."],
		[func() -> void:
			move(dz, Vector2(50, 4), 1.0)
			particles(Vector2(80, -60), Color(1, 0.55, 0.2), 60, 90.0)
			appear(shade, 0.0, 0.6)
			create_tween().tween_property(bg, "modulate", Color.WHITE, 2.0), "DZ: We can save people without owning them."],
	])

func _on_finished() -> void:
	seen("L75")
	LevelManager.start_level(75, true)
