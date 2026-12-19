extends "res://scripts/cutscene_base.gd"
# After the Toad Baron: the Greenlands are almost free.
var movi: AnimatedSprite2D
var toad: Sprite2D

func _ready() -> void:
	setup(Color(0.35, 0.65, 1.0), Color(0.85, 0.95, 1.0))
	ground(-30, 40)
	var hill := TileMapLayer.new()
	hill.tile_set = TILESET
	for x in range(14, 19):
		hill.set_cell(Vector2i(x, -1), 0, Vector2i(0, 0))
		hill.set_cell(Vector2i(x, 0), 0, Vector2i(0, 1))
	add_child(hill)
	toad = sprite_strip("res://assets/sprites/toad.png", 32, 24, Vector2(70, -17), 3.0)
	toad.flip_h = true
	movi = make_movi(Vector2(-40, 4))
	cam.position = Vector2(20, -20)
	var tl := create_tween()
	tl.tween_callback(_deflate)
	tl.tween_interval(3.0)
	tl.tween_callback(_burst)
	tl.tween_interval(2.0)
	tl.tween_callback(_victory)
	tl.tween_interval(2.2)
	tl.tween_callback(_hill)
	tl.tween_interval(2.4)
	tl.tween_callback(_pose)
	tl.tween_interval(3.4)
	tl.tween_callback(banner.bind("LEVEL 21 UNLOCKED!", Color(1, 0.85, 0.35), 40, 190.0))
	tl.tween_interval(2.6)
	tl.tween_callback(fade.bind(1.0, 0.8))
	tl.tween_interval(0.9)
	tl.tween_callback(finish)

func _victory() -> void:
	banner("VICTORY!", Color(1, 0.84, 0.3), 96, 60.0)
	AudioManager.play_sfx("powerup")

func _deflate() -> void:
	say("The Toad Baron wheezes...", 2.0)
	var t := create_tween()
	for i in 5:
		t.tween_property(toad, "scale", Vector2(3.5, 2.4), 0.2)
		t.tween_property(toad, "scale", Vector2(2.6, 3.4), 0.2)
	shake(2.0, 1.5)

func _burst() -> void:
	AudioManager.play_sfx("stomp")
	shake(6.0, 0.6)
	particles(toad.position, Color(0.55, 0.9, 0.35), 60, 200.0)
	particles(toad.position, Color(0.75, 0.5, 1), 40, 160.0)
	create_tween().tween_property(toad, "scale", Vector2.ZERO, 0.15)
	for i in 4:   # its slimes flee
		var s := make_slime(toad.position + Vector2(0, 22), 1.0)
		create_tween().tween_property(s, "position:x", s.position.x + (200 if i % 2 == 0 else -200), 1.4)

func _hill() -> void:
	movi.play("run")
	var t := create_tween()
	t.tween_property(movi, "position:x", 220.0, 1.1)
	t.tween_callback(movi.play.bind("jump"))
	t.tween_property(movi, "position", Vector2(256, -28), 0.4)
	t.tween_callback(movi.play.bind("idle"))
	create_tween().tween_property(cam, "position", Vector2(256, -40), 1.6).set_trans(Tween.TRANS_SINE)

func _pose() -> void:
	movi.play("attack")
	movi.pause()
	movi.frame = 1
	create_tween().tween_property(cam, "zoom", Vector2(4.4, 4.4), 0.8)
	say("\"The Greenlands are almost free... just a little bit more to go!\"", 3.0)

func _on_finished() -> void:
	Engine.time_scale = 1.0
	# straight on to the next level (its story film plays first, the first time)
	if LevelManager.current_level + 1 < LevelManager.LEVELS.size():
		LevelManager.start_level(LevelManager.current_level + 1)
	else:
		get_tree().change_scene_to_file(LevelManager.WORLD_SELECT)
