extends "res://scripts/aw_film.gd"
# F10 - The final dawn (after level 90). 56 seconds, then the end credits.
var shade: Sprite2D
var messenger: Sprite2D
var lamp: Polygon2D
var sun: Polygon2D
var folk: Array = []
var webs: Array = []
func _ready() -> void:
	forest(Color(0.55, 0.45, 0.65))
	team(-40.0)
	shade = shade_at(Vector2(70, -14), 2.0)
	shade.modulate.a = 1.0
	shrine(Vector2(170, 16))
	messenger = person(Vector2(230, 4), Color(0.7, 0.85, 1.0))
	lamp = lantern(pip.position + Vector2(10, 0))
	for i in 4:
		webs.append(strings(Vector2(-200 + i * 120, 16), Vector2(-160 + i * 120, -260), 2))
	cam.position = Vector2(20, -30)
	beats([
		[func() -> void:
			purple(shade.position + Vector2(0, -30), 70)
			shake(4.0, 0.6)
			move(shade, shade.position + Vector2(0, 10), 0.8), "Shade: I only wanted to save them."],
		[func() -> void:
			pan(Vector2(30, -20), 1.5)
			movi.flip_h = false, "Movi: You cannot save people by taking their freedom."],
		[func() -> void: create_tween().tween_property(shade, "self_modulate", Color(0.75, 0.7, 0.8), 2.0), "Shade: Then what am I supposed to do?"],
		[func() -> void:
			move(zara, Vector2(40, 4), 1.0)
			move(messenger, Vector2(110, 4), 2.0), "Zara: Start by answering for what you have done."],
		[func() -> void:
			shake(5.0, 3.5)
			for w in webs:
				create_tween().tween_property(w, "modulate:a", 0.0, 2.0), "DZ: The roots are collapsing!"],
		[func() -> void:
			for i in 3:
				var p := person(Vector2(-180 - i * 22, 4), Color(1, 0.85, 0.7), 0.8)
				folk.append(p)
				move(p, Vector2(-100 + i * 22, 4), 3.0)
			hop(lira, 8.0), "Lira: Everyone behind me!"],
		[func() -> void:
			var sh := Polygon2D.new()
			var pts := PackedVector2Array()
			for i in 24:
				pts.append(Vector2(cos(TAU * i / 24.0), sin(TAU * i / 24.0)) * 10.0)
			sh.polygon = pts
			sh.color = Color(1, 0.85, 0.4, 0.35)
			sh.position = pip.position
			add_child(sh)
			create_tween().tween_property(sh, "scale", Vector2(14, 14), 2.5)
			hop(pip, 12.0, 2), "Pip: I promised to keep the light on!"],
		[func() -> void:
			for f in [movi, lira, zara, dz]:
				move(f, Vector2(130 + [movi, lira, zara, dz].find(f) * 16, 4), 2.0)
			pan(Vector2(150, -40), 2.0), "Movi: Now, together!"],
		[func() -> void:   # silent beat: the gold races through the roots - sunrise
			var c := crystal(Vector2(170, -78), 1.2)
			var g := particles(Vector2(170, -78), Color(1, 0.9, 0.5), 150, 260.0)
			g.spread = 180.0
			shake(3.0, 1.5)
			sun = Polygon2D.new()
			var pts := PackedVector2Array()
			for i in 32:
				pts.append(Vector2(cos(TAU * i / 32.0), sin(TAU * i / 32.0)) * 30.0)
			sun.polygon = pts
			sun.color = Color(1, 0.92, 0.6)
			sun.position = Vector2(170, 60)
			sun.z_index = -4
			add_child(sun)
			create_tween().tween_property(sun, "position:y", -170.0, 3.5).set_trans(Tween.TRANS_SINE)
			create_tween().tween_property(bg, "modulate", Color(1.15, 1.05, 0.95), 3.5)
			pan(Vector2(150, -90), 3.5), ""],
		[func() -> void:
			pan(Vector2(80, -30), 1.5)
			for p in folk:
				move(p, p.position + Vector2(120, 0), 3.0)
			move(shade, Vector2(260, -14), 3.5)
			appear(shade, 0.6, 3.0), "Messenger: The light belongs to everyone now."],
		[func() -> void:
			shade.self_modulate = Color(0.8, 0.8, 0.85)
			shade.modulate.a = 1.0
			shade.position = Vector2(200, -14), "Shade: I cannot undo it. But I can begin to repair it."],
		[func() -> void:
			for f in [movi, lira, zara, dz, pip]:
				hop(f, 8.0, 2)
			pan(Vector2(80, -160), 3.5), "Pip: So... breakfast? We did save the world."],
		[func() -> void:
			for f in [movi, lira, zara, dz, pip]:
				f.flip_h = false
				move(f, f.position + Vector2(260, 0), 4.0)
			pan(Vector2(260, -60), 4.0), "Movi: Wherever we go next, we go together."],
		[func() -> void:
			fade(0.0, 0.1)
			banner("MOVI & FRIENDS", Color(1, 0.85, 0.4), 64, 120.0)
			banner("THE END", Color(1, 0.95, 0.85), 40, 200.0), ""],
	])

func _on_finished() -> void:
	SaveData.game_finished = true
	SaveData.save_game()
	get_tree().change_scene_to_file("res://scenes/ui/credits.tscn")
