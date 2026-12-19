extends "res://scripts/cutscene_base.gd"
# Film 03 - The Truth Behind the Feathers (after Captain Cluck is freed)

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

var movi: AnimatedSprite2D
var pip: Sprite2D
var cluck: Sprite2D

func _ready() -> void:
	setup(Color(0.35, 0.3, 0.55), Color(0.9, 0.7, 0.75))
	backdrop(Color(0.8, 0.7, 0.95))
	ground(-40, 40)
	castle_gate(Vector2(60, 16))
	movi = make_movi(Vector2(-90, 4))
	pip = pip_at(Vector2(-118, 8))
	cluck = sprite_strip(CLUCK, 48, 48, Vector2(30, -8), 1.0)
	cluck.flip_h = true
	cam.position = Vector2(-20, -20)
	beats([
		[func() -> void:
			cluck_frame(cluck, 3)
			create_tween().tween_property(cluck, "position:y", 0.0, 0.3)
			shake(4.0, 0.3)
			particles(cluck.position, Color(1, 1, 1), 20, 90.0), "Cluck: My magnificent feathers!"],
		[func() -> void: particles(cluck.position + Vector2(0, -10), Color(0.75, 0.4, 1.0), 50, 70.0).gravity = Vector2(0, -80), "Cluck: Wait... my head feels clear again."],
		[func() -> void:
			movi.play("run")
			var t := create_tween()
			t.tween_property(movi, "position:x", -20.0, 1.4)
			t.tween_callback(movi.play.bind("idle")), "Movi: Who stole the Sun Crystal?"],
		[func() -> void:
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom * 1.4, 1.0)
			t.tween_property(cam, "position", cluck.position + Vector2(0, -8), 1.0), "Cluck: I saw the thief. They looked exactly like you."],
		[func() -> void:
			create_tween().tween_property(pip, "position:x", -40.0, 0.8)
			hop(pip, 12.0, 2)
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom / 1.4, 0.8)
			t.tween_property(cam, "position", Vector2(-10, -20), 0.8), "Pip: TWO Movis? One was already enough trouble!"],
		[func() -> void: create_tween().tween_property(cam, "position", Vector2(60, -70), 3.0).set_trans(Tween.TRANS_SINE), "Cluck: Someone inside the castle is controlling the monsters."],
		[func() -> void:
			cluck_frame(cluck, 4)
			cluck.position.y = -8.0
			cluck.flip_h = false
			create_tween().tween_property(cluck, "position:x", 170.0, 2.6)
			create_tween().tween_property(cam, "position", Vector2(-10, -20), 1.0), "Cluck: Go, hero. And forgive this foolish old chicken."],
		[func() -> void:
			var s := smoke(Vector2(60, -150), 40)
			s.emission_sphere_radius = 40.0
			banner("NEXT: THE FORGOTTEN CASTLE", Color(1, 0.85, 0.4), 40, 60.0), "Movi: Whoever is behind this... I'm coming for you."],
	])

func _on_finished() -> void:
	LevelManager.start_level(40)   # on to the Forgotten Castle
