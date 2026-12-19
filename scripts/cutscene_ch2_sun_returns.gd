extends "res://scripts/cutscene_base.gd"
const PANO := preload("res://assets/sprites/bg_frostpeak.png")
const FROST := preload("res://assets/frost_tileset.tres")
const PIP := "res://assets/sprites/pip.png"
const SHADE := "res://assets/sprites/lord_shade.png"
const KNIGHT := "res://assets/sprites/knight.png"
var movi: AnimatedSprite2D
var pip: Sprite2D
var hollow: Sprite2D
var shade: Sprite2D

func snowy() -> void:   # Frostpeak backdrop + snowy ground
	var b := Sprite2D.new()
	b.texture = PANO
	b.centered = false
	b.position = Vector2(-520, -268)
	b.z_index = -5
	add_child(b)
	ground(-40, 40)
	for c in get_children():
		if c is TileMapLayer:
			c.tile_set = FROST

func hop(n: Node2D, h := 10.0, times := 1) -> void:
	var t := create_tween()
	for i in times:
		t.tween_property(n, "position:y", n.position.y - h, 0.15).set_ease(Tween.EASE_OUT)
		t.tween_property(n, "position:y", n.position.y, 0.15).set_ease(Tween.EASE_IN)

func beats(list: Array) -> void:   # 4-second beats: [callable, caption]
	var tl := create_tween()
	for b in list:
		tl.tween_callback(func() -> void:
			if b[0] != null:
				b[0].call()
			if b[1] != "":
				say(b[1], 3.4))
		tl.tween_interval(4.0)
	tl.tween_callback(fade.bind(1.0, 0.6))
	tl.tween_interval(0.7)
	tl.tween_callback(finish)

func cast() -> void:
	setup(Color(0.36, 0.58, 0.84), Color(0.78, 0.88, 0.96))
	snowy()
	movi = make_movi(Vector2(-60, 4))
	pip = sprite_strip(PIP, 16, 16, Vector2(-90, 8), 1.0)
	hollow = sprite_strip(KNIGHT, 32, 32, Vector2(60, 4), 1.0)
	hollow.flip_h = true
	hollow.self_modulate = Color(0.42, 0.26, 0.62)
	shade = sprite_strip(SHADE, 24, 32, Vector2(70, -105), 1.6)
	shade.modulate.a = 0.0
	cam.position = Vector2(0, -30)

# After level 60: the Hollow Hero is freed, the Sun Crystal returns. World 2 is complete.
var crystal: Polygon2D

func _ready() -> void:
	cast()
	crystal = Polygon2D.new()
	crystal.polygon = PackedVector2Array([Vector2(0, -12), Vector2(8, 0), Vector2(0, 12), Vector2(-8, 0)])
	crystal.color = Color(1, 0.9, 0.35)
	crystal.position = Vector2(0, -170)
	add_child(crystal)
	beats([
		[func() -> void:
			var t := create_tween()
			t.tween_property(hollow, "self_modulate", Color(1.4, 1.3, 1.0), 1.2)
			particles(hollow.position, Color(1, 0.95, 0.6), 50, 80.0), "The shadows melt away from the Hollow Hero..."],
		[func() -> void: hop(hollow, 8.0), "Messenger: I... I'm free? Shade had me for so long. Thank you, " + hero_name() + "!"],
		[func() -> void:
			create_tween().tween_property(crystal, "position:y", -40.0, 1.6).set_trans(Tween.TRANS_SINE)
			particles(Vector2(0, -60), Color(1, 0.9, 0.4), 60, 100.0)
			shake(3.0, 0.5), "The Sun Crystal falls from the peak - its light is back!"],
		[func() -> void: create_tween().tween_property(shade, "modulate:a", 0.8, 0.8), "Shade: Keep your shiny rock. I'll find new puppets... in AUTUMNWOOD!"],
		[func() -> void:
			create_tween().tween_property(shade, "modulate:a", 0.0, 0.6)
			hop(pip, 14.0, 3), "Pip: We did it! Now can we PLEASE go somewhere warm?"],
		[func() -> void: banner("WORLD 2 COMPLETE!", Color(1, 0.85, 0.4), 56, 60.0), "Movi: Rest up, Pip. Autumnwood is next."],
	])

func _on_finished() -> void:
	LevelManager.current_world = 1
	get_tree().change_scene_to_file(LevelManager.WORLD_SELECT)
