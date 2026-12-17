extends "res://scripts/cutscene_base.gd"
# After level 29: Movi rallies the village; they send him as their champion.
var movi: AnimatedSprite2D
var folk: Array[Sprite2D] = []
var asked := false

func _ready() -> void:
	setup(Color(0.2, 0.25, 0.5), Color(1.0, 0.55, 0.35))
	ground(-40, 60)
	house(Vector2(-150, 16), Color(0.85, 0.3, 0.25))
	house(Vector2(-95, 16), Color(0.3, 0.5, 0.85))
	var sheets: Array = ["res://assets/sprites/knight.png", "res://assets/sprites/hero_mage.png", "res://assets/sprites/hero_ranger.png", "res://assets/sprites/hero_rogue.png"]
	for i in 6:
		folk.append(hero(sheets[i % 4], Vector2(-170 + i * 24, 4), true))
	movi = make_movi(Vector2(30, 4))
	movi.flip_h = true
	cam.position = Vector2(-50, -20)
	var tl := create_tween()
	tl.tween_callback(say.bind("Movi: \"The time has come to reclaim our land from the destroyers!\"", 2.8))
	tl.tween_interval(3.2)
	tl.tween_callback(_cheer)
	tl.tween_interval(3.0)
	tl.tween_callback(say.bind("Villagers: \"We'll send YOU, Movi - you are the strongest of us all!\"", 2.6))
	tl.tween_interval(3.0)
	tl.tween_callback(func() -> void:
		movi.flip_h = false
		movi.play("run")
		create_tween().tween_property(movi, "position:x", 200.0, 1.6)
		say("Krishku's fortress waits beyond the lava...", 1.8))
	tl.tween_interval(2.2)
	tl.tween_callback(_ask)

func _cheer() -> void:
	AudioManager.play_sfx("powerup")
	for v in folk:
		var t := create_tween().set_loops(4)
		t.tween_property(v, "position:y", v.position.y - 8.0, 0.18)
		t.tween_property(v, "position:y", v.position.y, 0.18)
	var c := particles(Vector2(-90, -90), Color(1, 0.5, 0.4), 50, 40.0, false)
	c.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	c.emission_rect_extents = Vector2(120, 4)
	c.gravity = Vector2(0, 50)
	c.hue_variation_min = -1.0
	c.hue_variation_max = 1.0

func _ask() -> void:
	if asked:
		return
	asked = true
	# lift the camera so the buttons sit in the sky, not on top of the villagers
	create_tween().tween_property(cam, "position", Vector2(-50, -95), 0.8).set_trans(Tween.TRANS_SINE)
	say("Last chance to visit the shop before the final boss!", 3.0)
	choice_buttons([["GO TO SHOP", _go_shop, &"YellowButton"], ["FIGHT!", _continue, &"RedButton"]])

func _go_shop() -> void:
	LevelManager.shop_return_level = 29
	get_tree().change_scene_to_file("res://scenes/ui/shop.tscn")

func _continue() -> void:
	LevelManager.start_level(29)

func _on_finished() -> void:
	_ask()
