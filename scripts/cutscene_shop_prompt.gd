extends "res://scripts/cutscene_base.gd"
# After level 19: Movi wonders if he's ready, then: GO TO SHOP or CONTINUE.
var movi: AnimatedSprite2D

func _ready() -> void:
	setup(Color(0.15, 0.1, 0.3), Color(0.8, 0.45, 0.35))
	ground(-30, 30)
	movi = make_movi(Vector2(0, 4))
	var shadow := sprite_strip("res://assets/sprites/toad.png", 32, 24, Vector2(170, -60), 5.0)
	shadow.modulate = Color(0, 0, 0, 0.0)
	cam.position = Vector2(30, -20)
	var tl := create_tween()
	tl.tween_callback(say.bind("The next boss is close... I can feel the ground shaking.", 2.4))
	tl.tween_interval(2.8)
	tl.tween_callback(func() -> void: create_tween().tween_property(shadow, "modulate:a", 0.45, 1.0))
	tl.tween_callback(say.bind("Movi: \"Will I manage this one? Maybe it's a good time to visit the shop...\"", 2.6))
	tl.tween_interval(3.0)
	tl.tween_callback(_ask)

var asked := false

func _ask() -> void:
	if asked:
		return
	asked = true
	choice_buttons([["GO TO SHOP", _go_shop, &"YellowButton"], ["CONTINUE", _continue, &"Button"]])

func _go_shop() -> void:
	AudioManager.play_sfx("tap")
	LevelManager.shop_return_level = LevelManager.current_level + 1
	get_tree().change_scene_to_file("res://scenes/ui/shop.tscn")

func _continue() -> void:
	AudioManager.play_sfx("tap")
	LevelManager.start_level(LevelManager.current_level + 1)   # next_boss

func _on_finished() -> void:
	_ask()   # skipping jumps straight to the choice
