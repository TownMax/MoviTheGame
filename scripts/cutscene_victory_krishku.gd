extends "res://scripts/cutscene_base.gd"
# The Greenlands are free: the village is rebuilt in stone, and a messenger arrives.
var movi: AnimatedSprite2D
var k: Sprite2D
var town := Node2D.new()
var vic: Label

func _gone(l: Label) -> void:   # fade a banner away so it doesn't cover the village
	if is_instance_valid(l):
		create_tween().tween_property(l, "modulate:a", 0.0, 0.6)

func _ready() -> void:
	setup(Color(0.35, 0.65, 1.0), Color(0.9, 0.97, 1.0))
	ground(-60, 80)
	add_child(town)
	town.modulate.a = 0.0
	for i in 5:
		_manor(Vector2(-260 + i * 70, 16), [Color(0.7, 0.2, 0.2), Color(0.2, 0.35, 0.7), Color(0.25, 0.5, 0.3)][i % 3], i % 2 == 0)
	k = sprite_strip("res://assets/sprites/krishku.png", 32, 32, Vector2(140, -32), 3.0)
	k.flip_h = true
	movi = make_movi(Vector2(60, 4))
	cam.position = Vector2(100, -30)
	var tl := create_tween()
	tl.tween_callback(func() -> void:
		say("Krishku staggers... the World Conqueror is beaten!", 2.4)
		shake(3.0, 2.0)
		var t := create_tween()
		for i in 6:
			t.tween_property(k, "rotation", 0.15, 0.12)
			t.tween_property(k, "rotation", -0.15, 0.12))
	tl.tween_interval(2.6)
	tl.tween_callback(func() -> void:
		particles(k.position, Color(1, 0.45, 0.1), 80, 220.0)
		particles(k.position, Color(0.3, 0.2, 0.3), 50, 160.0)
		create_tween().tween_property(k, "scale", Vector2.ZERO, 0.2)
		AudioManager.play_sfx("stomp")
		shake(7.0, 0.7))
	tl.tween_interval(1.6)
	tl.tween_callback(func() -> void:
		vic = banner("VICTORY!", Color(1, 0.84, 0.3), 96, 40.0)
		AudioManager.play_sfx("powerup"))
	tl.tween_interval(2.4)
	tl.tween_callback(func() -> void:   # the village is rebuilt
		_gone(vic)
		create_tween().tween_property(cam, "position", Vector2(-120, -50), 2.0).set_trans(Tween.TRANS_SINE)
		create_tween().tween_property(cam, "zoom", Vector2(2.2, 2.2), 2.0)
		create_tween().tween_property(town, "modulate:a", 1.0, 2.0)
		say("Peace returns. The village is rebuilt, more beautiful than ever.", 3.0))
	tl.tween_interval(3.6)
	tl.tween_callback(_celebrate)
	tl.tween_interval(3.0)
	tl.tween_callback(func() -> void:
		var coins := banner("+25,000 COINS", Color(1, 0.86, 0.35), 48, 40.0)
		get_tree().create_timer(2.2).timeout.connect(_gone.bind(coins))
		AudioManager.play_sfx("coin"))
	tl.tween_interval(2.4)
	tl.tween_callback(_messenger)
	tl.tween_interval(5.6)
	tl.tween_callback(func() -> void: banner("NEXT: THE GRASSLANDS KINGDOM", Color(1, 0.9, 0.5), 40, 40.0))
	tl.tween_interval(2.6)
	tl.tween_callback(fade.bind(1.0, 0.8))
	tl.tween_interval(0.9)
	tl.tween_callback(finish)

func _manor(pos: Vector2, roof: Color, tower: bool) -> void:
	var parts := [
		[PackedVector2Array([Vector2(-26, 0), Vector2(26, 0), Vector2(26, -44), Vector2(-26, -44)]), Color(0.9, 0.86, 0.78)],   # stone walls
		[PackedVector2Array([Vector2(-26, -44), Vector2(26, -44), Vector2(26, -40), Vector2(-26, -40)]), Color(0.45, 0.3, 0.18)],  # timber beam
		[PackedVector2Array([Vector2(-30, -44), Vector2(30, -44), Vector2(0, -70)]), roof],                                      # roof
		[PackedVector2Array([Vector2(-6, 0), Vector2(6, 0), Vector2(6, -16), Vector2(0, -20), Vector2(-6, -16)]), Color(0.45, 0.28, 0.12)],  # arched door
	]
	for wx in [-17.0, 11.0]:
		for wy in [-36.0, -22.0]:
			parts.append([PackedVector2Array([Vector2(wx, wy), Vector2(wx + 6, wy), Vector2(wx + 6, wy + 7), Vector2(wx, wy + 7)]), Color(1, 0.9, 0.5)])
	if tower:
		parts.append([PackedVector2Array([Vector2(18, -44), Vector2(30, -44), Vector2(30, -82), Vector2(18, -82)]), Color(0.85, 0.8, 0.72)])
		parts.append([PackedVector2Array([Vector2(16, -82), Vector2(32, -82), Vector2(24, -98)]), roof])
		parts.append([PackedVector2Array([Vector2(24, -98), Vector2(24, -110), Vector2(32, -106), Vector2(24, -103)]), Color(1, 0.84, 0.3)])   # flag
	for p in parts:
		var poly := Polygon2D.new()
		poly.polygon = p[0]
		poly.color = p[1]
		poly.position = pos
		town.add_child(poly)
	for i in 2:   # happy villagers in the street
		var v := hero(["res://assets/sprites/hero_mage.png", "res://assets/sprites/hero_ranger.png"][i], pos + Vector2(-18 + i * 36, -12), i == 1)
		v.reparent(town)

func _celebrate() -> void:
	say("The Greenlands are FREE!", 2.4)
	for i in 5:
		var t := create_tween()
		t.tween_interval(i * 0.4)
		t.tween_callback(func() -> void:
			particles(Vector2(-260 + randf() * 320, -150 + randf() * 40), Color.from_hsv(randf(), 0.7, 1.0), 60, 160.0)
			AudioManager.play_sfx("coin"))

func _messenger() -> void:
	var m := hero("res://assets/sprites/hero_ranger.png", Vector2(-360, 4))
	m.modulate = Color(1, 0.9, 0.7)
	create_tween().tween_property(m, "position:x", -150.0, 1.4)
	say("A messenger: \"Movi! The Grasslands Kingdom has heard of your deeds...\"", 2.6)
	var t := create_tween()
	t.tween_interval(2.9)
	t.tween_callback(say.bind("\"...they beg for your help to free their kingdom next!\"", 2.4))

func _on_finished() -> void:
	Engine.time_scale = 1.0
	# straight on to the next level (its story film plays first, the first time)
	if LevelManager.current_level + 1 < LevelManager.LEVELS.size():
		LevelManager.start_level(LevelManager.current_level + 1)
	else:
		get_tree().change_scene_to_file(LevelManager.WORLD_SELECT)
