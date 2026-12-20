extends "res://scripts/aw_film.gd"
# F04 - After level 70: the Warden is free, and remembers.
var warden: Sprite2D
func _ready() -> void:
	forest()
	team(-90.0)
	warden = sprite_strip(WARDEN, 40, 48, Vector2(70, -36), 2.2)
	warden.flip_h = true
	warden.self_modulate = Color(0.85, 0.6, 1.0)
	shrine(Vector2(170, 16))
	cam.position = Vector2(0, -30)
	beats([
		[func() -> void:
			create_tween().tween_property(warden, "self_modulate", Color.WHITE, 2.0)
			purple(warden.position, 30)
			move(warden, warden.position + Vector2(0, 14), 1.5), "Warden: At last... the roots are my own."],
		[func() -> void:
			pan(Vector2(150, -40), 1.4)
			crystal(Vector2(170, -78), 0.8), "Warden: Shade was once the keeper of the light."],
		[func() -> void:
			pan(Vector2(60, -20), 1.0)
			for f in [movi, lira, zara, dz]:
				move(f, f.position + Vector2(120, 0), 2.5), "Movi: Then we will find out why he fell."],
	])

func _on_finished() -> void:
	LevelManager.start_level(70)
