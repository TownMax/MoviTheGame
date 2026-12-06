extends "res://scripts/cutscene_base.gd"
# Before level 20: the Toad Baron taunts Movi.
var movi: AnimatedSprite2D
var toad: Sprite2D

func _ready() -> void:
	setup(Color(0.1, 0.12, 0.1), Color(0.35, 0.45, 0.25))
	var swamp := CanvasModulate.new()
	swamp.color = Color(0.75, 0.85, 0.7)
	add_child(swamp)
	ground(-30, 40, 1, Color(0.7, 0.85, 0.6))
	movi = make_movi(Vector2(-60, 4))
	toad = sprite_strip("res://assets/sprites/toad.png", 32, 24, Vector2(90, 60), 3.0)
	toad.flip_h = true
	cam.position = Vector2(0, -20)
	var tl := create_tween()
	tl.tween_callback(say.bind("The air turns thick and green...", 1.8))
	tl.tween_interval(2.0)
	tl.tween_callback(_rise)
	tl.tween_interval(2.4)
	tl.tween_callback(_taunt)
	tl.tween_interval(3.2)
	tl.tween_callback(_gas)
	tl.tween_interval(1.4)
	tl.tween_callback(_title)
	tl.tween_interval(1.4)
	tl.tween_callback(finish)

func _rise() -> void:
	create_tween().tween_property(toad, "position:y", -17.0, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	shake(4.0, 1.0)
	AudioManager.play_sfx("stomp")

func _taunt() -> void:
	create_tween().tween_property(cam, "zoom", Vector2(3.6, 3.6), 0.5)
	say("TOAD BARON: \"You might have defeated the Slime King... but ME? You'll never free the Greenlands of us!\"", 3.0)

func _gas() -> void:
	(toad.texture as AtlasTexture).region = Rect2(32, 0, 32, 24)
	particles(toad.position + Vector2(-20, -10), Color(0.55, 0.9, 0.35, 0.7), 50, 70.0)
	for i in 3:
		var s := make_slime(toad.position + Vector2(-30, 0), 1.0)
		create_tween().tween_property(s, "position", Vector2(30 - i * 22, 5), 0.6 + i * 0.1)
	AudioManager.play_sfx("hurt")

func _title() -> void:
	banner("BOSS: TOAD BARON", Color(0.75, 0.5, 1), 56, 230.0)
	shake(3.0, 0.4)
	var t := create_tween()
	t.tween_interval(0.9)
	t.tween_callback(fade.bind(1.0, 0.4))

func _on_finished() -> void:
	LevelManager.start_level(19, true)
