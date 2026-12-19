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

# Before level 60: the Hollow Hero steps out of the snow.
func _ready() -> void:
	cast()
	hollow.modulate.a = 0.0
	beats([
		[func() -> void: create_tween().tween_property(shade, "modulate:a", 0.8, 1.2), "Shade: You climbed my whole mountain? How... tiring."],
		[func() -> void:
			create_tween().tween_property(hollow, "modulate:a", 1.0, 1.4)
			particles(hollow.position, Color(0.6, 0.3, 1.0), 40, 60.0), "Shade: Meet my finest puppet. The HOLLOW HERO."],
		[func() -> void: hop(pip, 12.0, 2), "Pip: Movi... he looks exactly like YOU!"],
		[func() -> void: create_tween().tween_property(shade, "modulate:a", 0.0, 1.0), "Shade: He has your moves. Let's see who is the better hero."],
		[func() -> void: hop(movi, 8.0), "Movi: Whoever you were before Shade... I'll set you free."],
	])

func _on_finished() -> void:
	LevelManager.start_level(59, true)
