extends "res://scripts/cutscene_base.gd"
# After level 50: the strings snap, one of Shade's links is broken.

const PANO := preload("res://assets/sprites/bg_grasslands.png")
const PIP := "res://assets/sprites/pip.png"
const CLUCK := "res://assets/sprites/cluck.png"

func backdrop(tint := Color.WHITE) -> Sprite2D:   # the Grasslands valley with the castle
	var b := Sprite2D.new()
	b.texture = PANO
	b.centered = false
	b.position = Vector2(-520, -268)
	b.modulate = tint
	b.z_index = -5
	add_child(b)
	return b

func castle_gate(pos: Vector2) -> void:   # the royal castle entrance, up close
	for part in [[[-60, 0, 60, -70], Color(0.62, 0.6, 0.68)], [[-80, 0, -50, -100], Color(0.55, 0.53, 0.62)], [[50, 0, 80, -100], Color(0.55, 0.53, 0.62)],
			[[-16, 0, 16, -34], Color(0.22, 0.16, 0.2)]]:
		var r: Array = part[0]
		var p := Polygon2D.new()
		p.polygon = PackedVector2Array([Vector2(r[0], r[1]), Vector2(r[2], r[1]), Vector2(r[2], r[3]), Vector2(r[0], r[3])])
		p.color = part[1]
		p.position = pos
		p.z_index = -2
		add_child(p)
	for x in [-65.0, 65.0]:
		var roof := Polygon2D.new()
		roof.polygon = PackedVector2Array([Vector2(-18, 0), Vector2(18, 0), Vector2(0, -26)])
		roof.color = Color(0.55, 0.25, 0.5)
		roof.position = pos + Vector2(x, -100)
		roof.z_index = -2
		add_child(roof)

func pip_at(pos: Vector2) -> Sprite2D:
	return sprite_strip(PIP, 16, 16, pos, 1.0)

func cluck_frame(sp: Sprite2D, f: int) -> void:
	(sp.texture as AtlasTexture).region = Rect2(f * 48, 0, 48, 48)

func hop(n: Node2D, h := 10.0, times := 1) -> void:
	var t := create_tween()
	for i in times:
		t.tween_property(n, "position:y", n.position.y - h, 0.15).set_ease(Tween.EASE_OUT)
		t.tween_property(n, "position:y", n.position.y, 0.15).set_ease(Tween.EASE_IN)

func smoke(pos: Vector2, amount := 30) -> CPUParticles2D:   # purple magic
	var p := particles(pos, Color(0.72, 0.4, 1.0, 0.85), amount, 40.0, false)
	p.gravity = Vector2(0, -40)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 18.0
	return p

# eight 4-second beats: [callable, caption]
func beats(list: Array) -> void:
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

const SHADE := "res://assets/sprites/lord_shade.png"
const KING := "res://assets/sprites/puppet_king.png"

var movi: AnimatedSprite2D
var pip: Sprite2D
var king: Sprite2D
var shade: Sprite2D

func _ready() -> void:
	setup(Color(0.2, 0.12, 0.32), Color(0.6, 0.4, 0.6))
	backdrop(Color(0.6, 0.48, 0.85))
	ground(-40, 40)
	movi = make_movi(Vector2(-60, 4))
	pip = pip_at(Vector2(-90, 8))
	king = sprite_strip(KING, 48, 64, Vector2(50, -16), 1.0)
	king.flip_h = true
	(king.texture as AtlasTexture).region = Rect2(96, 0, 48, 64)
	shade = sprite_strip(SHADE, 24, 32, Vector2(60, -160), 1.6)
	shade.modulate.a = 0.0
	cam.position = Vector2(0, -30)
	beats([
		[func() -> void:
			var s := particles(king.position + Vector2(0, -20), Color(0.75, 0.4, 1.0), 70, 90.0)
			s.gravity = Vector2(0, -120)
			shake(4.0, 0.5), "The purple strings snap!"],
		[func() -> void:
			king.modulate = Color(1.2, 1.1, 0.8)
			particles(king.position + Vector2(0, -20), Color(1, 0.95, 0.6), 40, 80.0), "The golden King is just a statue again."],
		[func() -> void: hop(pip, 14.0, 2), "Pip: You did it! One of Shade's links is BROKEN!"],
		[func() -> void:
			create_tween().tween_property(cam, "position", Vector2(30, -110), 1.0).set_trans(Tween.TRANS_SINE)
			create_tween().tween_property(shade, "modulate:a", 0.7, 1.4), "Shade: Clever little hero... but the Sun Crystal is still MINE."],
		[func() -> void:
			create_tween().tween_property(shade, "modulate:a", 0.0, 1.2)
			create_tween().tween_property(cam, "position", Vector2(0, -30), 1.2), "Movi: Then we'll take it back - and free the Hollow Hero too."],
		[func() -> void: banner("NEXT: FROSTPEAK SUMMIT", Color(1, 0.85, 0.4), 40, 60.0), "Pip: Can we have a snack first? Heroes need snacks."],
	])

func _on_finished() -> void:
	LevelManager.start_level(50)   # on to the summit
