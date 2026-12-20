extends "res://scripts/aw_film.gd"
# F07 - After level 80: the relay is down.
var keeper: Sprite2D
var shade: Sprite2D
func _ready() -> void:
	forest(Color(0.82, 0.74, 0.86))
	team(-90.0)
	keeper = sprite_strip(GUARD, 20, 20, Vector2(80, -14), 3.0)
	keeper.flip_h = true
	shade = shade_at(Vector2(40, -150), 3.0)
	cam.position = Vector2(0, -30)
	var folk: Array = []
	beats([
		[func() -> void:
			create_tween().tween_property(keeper, "rotation", 0.5, 0.8)
			purple(keeper.position, 40), "Zara: The relay is down!"],
		[func() -> void:
			for i in 3:
				var p := person(Vector2(170 + i * 24, 4), Color(1, 0.85, 0.7), 0.85)
				folk.append(p)
				move(p, Vector2(110 + i * 24, 4), 1.6)
			gold(Vector2(130, -10), 40), "DZ: And every prisoner is free."],
		[func() -> void:
			appear(shade, 0.7, 1.0)
			shake(3.0, 0.8)
			pan(Vector2(30, -90), 1.0), "Shade: Bring me the crystal, or watch the roots die."],
		[func() -> void:
			appear(shade, 0.0, 0.8)
			crystal(movi.position + Vector2(0, -26))
			pan(Vector2(160, -80), 2.5), "Movi: We are coming. But not on your terms."],
	])

func _on_finished() -> void:
	LevelManager.start_level(80)
