extends "res://scripts/aw_film.gd"
# F09 - Before level 90: Lord Shade.
var shade: Sprite2D
var lamp: Polygon2D
func _ready() -> void:
	forest(Color(0.62, 0.5, 0.72))
	team(-60.0)
	lamp = lantern(Vector2(-40, 8))
	shade = shade_at(Vector2(90, -30), 2.4)
	cam.position = Vector2(0, -30)
	var webs: Array = []
	beats([
		[func() -> void:
			appear(shade, 1.0, 1.2)
			move(shade, Vector2(60, -30), 2.0), "Shade: With that light, no one will suffer again."],
		[func() -> void:
			for i in 5:
				webs.append(strings(Vector2(60, -30), Vector2(-120 + i * 60, -220), 1))
			shake(2.0, 0.8), "Shade: No hunger. No war. No choices left to fail."],
		[func() -> void:
			move(movi, Vector2(0, 4), 0.8)
			move(lira, Vector2(-24, 4), 0.8)
			move(zara, Vector2(24, -2), 0.8), "Movi: A world without choice is not peace."],
		[func() -> void: hop(lira, 10.0), "Lira: Four friends. One fight. On your feet!"],
		[func() -> void:
			var g := particles(lamp.position, Color(1, 0.9, 0.5), 90, 160.0)
			g.spread = 180.0
			for w in webs:
				create_tween().tween_property(w, "modulate:a", 0.0, 0.6)
			banner("LORD SHADE", Color(0.8, 0.5, 1.0), 56, 60.0), "Pip: Light is on!"],
	])

func _on_finished() -> void:
	LevelManager.start_level(89, true)
