extends "res://scripts/cutscene_base.gd"
# 20-second victory film: final hit, the boss bursts, VICTORY, Movi on the hill,
# fireworks, next world unlocked.

var movi: AnimatedSprite2D
var boss: Sprite2D

func _ready() -> void:
	setup(Color(0.35, 0.65, 1.0), Color(0.85, 0.95, 1.0))
	ground(-30, 40)
	var hill := TileMapLayer.new()
	hill.tile_set = TILESET
	for x in range(14, 19):
		hill.set_cell(Vector2i(x, -1), 0, Vector2i(0, 0))
		hill.set_cell(Vector2i(x, 0), 0, Vector2i(0, 1))
	add_child(hill)
	decor({Vector2i(-6, -2): Vector2i(0, 3), Vector2i(-6, -1): Vector2i(0, 4), Vector2i(-6, 0): Vector2i(0, 5),
		Vector2i(22, -2): Vector2i(6, 3), Vector2i(22, -1): Vector2i(6, 4), Vector2i(22, 0): Vector2i(6, 5)})
	boss = make_slime(Vector2(70, -17), 3.0)
	movi = make_movi(Vector2(-40, 4))
	cam.position = Vector2(20, -20)

	var tl := create_tween()
	tl.tween_callback(say.bind("One last hit...", 1.2))
	tl.tween_interval(0.6)
	tl.tween_callback(_final_jump)          # 0.6 - 2.0
	tl.tween_interval(1.4)
	tl.tween_callback(_impact)              # 2.0
	tl.tween_interval(3.0)
	tl.tween_callback(_burst)               # 5.0
	tl.tween_interval(2.0)
	tl.tween_callback(_victory_banner)      # 7.0
	tl.tween_interval(2.0)
	tl.tween_callback(_walk_to_hill)        # 9.0
	tl.tween_interval(2.0)
	tl.tween_callback(_pose)                # 11.0
	tl.tween_interval(3.0)
	tl.tween_callback(_fireworks)           # 14.0
	tl.tween_interval(2.5)
	tl.tween_callback(_unlocked)            # 16.5
	tl.tween_interval(2.6)
	tl.tween_callback(fade.bind(1.0, 0.8))  # 19.1
	tl.tween_interval(0.9)
	tl.tween_callback(finish)               # 20.0

func _final_jump() -> void:
	movi.play("run")
	var t := create_tween()
	t.tween_property(movi, "position:x", 30.0, 0.6)
	t.tween_callback(movi.play.bind("jump"))
	t.tween_property(movi, "position", Vector2(55, -60), 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_property(movi, "position", Vector2(68, -44), 0.25).set_ease(Tween.EASE_IN)
	AudioManager.play_sfx("jump")

func _impact() -> void:
	movi.play("attack")
	AudioManager.play_sfx("slash")
	shake(5.0, 0.5)
	fader.color = Color(1, 1, 1, 0.9)
	fade(0.0, 0.4)
	Engine.time_scale = 0.4
	var t := create_tween().set_ignore_time_scale()
	t.tween_property(movi, "position", Vector2(30, 4), 0.6).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(movi.play.bind("idle"))
	t.tween_interval(0.4)
	t.tween_callback(func() -> void: Engine.time_scale = 1.0)
	# the boss wobbles, flashes and swells
	var w := create_tween()
	for i in 6:
		w.tween_property(boss, "scale", Vector2(3.6, 2.5), 0.18)
		w.tween_property(boss, "modulate", Color(1.8, 1.8, 1.8), 0.0)
		w.tween_property(boss, "scale", Vector2(2.6, 3.5), 0.18)
		w.tween_property(boss, "modulate", Color.WHITE, 0.0)
	w.tween_property(boss, "scale", Vector2(4.5, 4.5), 0.3)
	say("King Slime is wobbling...!", 1.6)

func _burst() -> void:
	AudioManager.play_sfx("stomp")
	shake(7.0, 0.7)
	var pos := boss.position
	create_tween().tween_property(boss, "scale", Vector2.ZERO, 0.12)
	particles(pos, Color(0.45, 0.85, 0.3), 70, 220.0)
	var coin_tex := AtlasTexture.new()
	coin_tex.atlas = COIN_SHEET
	coin_tex.region = Rect2(0, 0, 16, 16)
	particles(pos, Color.WHITE, 30, 200.0, true, coin_tex)
	for i in 6:  # little slimes fly away
		var s := make_slime(pos, 1.0)
		var dir := 1.0 if i % 2 == 0 else -1.0
		var end := pos + Vector2(dir * (60 + i * 25), 21)
		var t := create_tween().set_parallel()
		t.tween_property(s, "position:x", end.x, 1.2)
		t.tween_property(s, "position:y", pos.y - 60 - i * 8, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.chain().tween_property(s, "position:y", end.y, 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.chain().tween_property(s, "modulate:a", 0.0, 0.8)
	AudioManager.play_sfx("coin")

func _victory_banner() -> void:
	banner("VICTORY!", Color(1, 0.84, 0.3), 96, 60.0)
	AudioManager.play_sfx("powerup")
	var confetti := particles(Vector2(20, -140), Color(1, 1, 1), 80, 60.0, false)
	confetti.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	confetti.emission_rect_extents = Vector2(220, 4)
	confetti.gravity = Vector2(0, 60)
	confetti.lifetime = 3.0
	confetti.hue_variation_min = -1.0
	confetti.hue_variation_max = 1.0
	confetti.color = Color(1, 0.4, 0.4)

func _walk_to_hill() -> void:
	movi.play("run")
	var t := create_tween()
	t.tween_property(movi, "position:x", 220.0, 1.1)
	t.tween_callback(movi.play.bind("jump"))
	t.tween_property(movi, "position", Vector2(256, -28), 0.4).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(movi.play.bind("idle"))
	create_tween().tween_property(cam, "position", Vector2(256, -40), 1.6).set_trans(Tween.TRANS_SINE)

func _pose() -> void:
	movi.play("attack")
	movi.pause()
	movi.frame = 1           # sword raised high
	create_tween().tween_property(cam, "zoom", Vector2(4.5, 4.5), 0.8).set_trans(Tween.TRANS_QUAD)
	particles(movi.position + Vector2(10, -18), Color(1, 1, 0.7), 20, 50.0)
	say("\"Is that all you've got? Bring on the next one!\"", 2.4)

func _fireworks() -> void:
	create_tween().tween_property(cam, "zoom", Vector2(2.4, 2.4), 1.0)
	for i in 4:
		var t := create_tween()
		t.tween_interval(i * 0.5)
		t.tween_callback(_firework)

func _firework() -> void:
	particles(Vector2(150 + randf_range(-140, 140), -150 + randf_range(-30, 30)), Color.from_hsv(randf(), 0.7, 1.0), 60, 160.0)
	AudioManager.play_sfx("coin")

func _unlocked() -> void:
	var next_unlock := LevelManager.current_level + 2
	banner("LEVEL %d UNLOCKED!" % next_unlock, Color(1, 0.85, 0.35), 40, 190.0)
	say("...but the Greenlands still need you.", 2.0)

func _on_finished() -> void:
	Engine.time_scale = 1.0
	# straight on to the next level (its story film plays first, the first time)
	if LevelManager.current_level + 1 < LevelManager.LEVELS.size():
		LevelManager.start_level(LevelManager.current_level + 1)
	else:
		get_tree().change_scene_to_file(LevelManager.WORLD_SELECT)
