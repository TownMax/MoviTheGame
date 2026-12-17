extends "res://scripts/cutscene_base.gd"
# Before level 30: Krishku rises from the lava.
var movi: AnimatedSprite2D
var k: Sprite2D

func _ready() -> void:
	setup(Color(0.15, 0.02, 0.02), Color(0.9, 0.3, 0.1))
	var glow := CanvasModulate.new()
	glow.color = Color(1, 0.8, 0.7)
	add_child(glow)
	ground(-30, -2, 1, Color(0.6, 0.45, 0.4))
	ground(12, 40, 1, Color(0.6, 0.45, 0.4))
	var lava := particles(Vector2(80, 40), Color(1, 0.5, 0.1), 40, 30.0, false)
	lava.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	lava.emission_rect_extents = Vector2(110, 6)
	lava.gravity = Vector2(0, -40)
	movi = make_movi(Vector2(-80, 4))
	k = sprite_strip("res://assets/sprites/krishku.png", 32, 32, Vector2(260, 120), 3.0)
	k.flip_h = true
	cam.position = Vector2(60, -30)
	var tl := create_tween()
	tl.tween_callback(say.bind("The ground glows red. Lava bubbles everywhere...", 1.8))
	tl.tween_interval(2.2)
	tl.tween_callback(func() -> void:
		create_tween().tween_property(k, "position:y", -32.0, 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		shake(5.0, 1.4)
		AudioManager.play_sfx("stomp"))
	tl.tween_interval(2.0)
	tl.tween_callback(func() -> void:
		create_tween().tween_property(cam, "zoom", Vector2(3.6, 3.6), 0.5)
		say("KRISHKU: \"A little knight? I have conquered kingdoms. I learn how you fight... and I WIN.\"", 3.2))
	tl.tween_interval(3.6)
	tl.tween_callback(func() -> void:
		particles(k.position + Vector2(-10, -20), Color(1, 0.4, 0.1), 50, 160.0)
		AudioManager.play_sfx("hurt")
		say("Movi: \"Then learn this - the Greenlands will be free!\"", 2.0))
	tl.tween_interval(2.4)
	tl.tween_callback(func() -> void:
		banner("FINAL BOSS: KRISHKU", Color(1, 0.4, 0.3), 56, 220.0)
		shake(3.0, 0.4))
	tl.tween_interval(1.6)
	tl.tween_callback(fade.bind(1.0, 0.4))
	tl.tween_interval(0.5)
	tl.tween_callback(finish)

func _on_finished() -> void:
	LevelManager.start_level(29, true)
