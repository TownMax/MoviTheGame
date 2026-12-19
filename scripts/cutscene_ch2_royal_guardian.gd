extends "res://scripts/cutscene_base.gd"
# Film 02 - The Royal Guardian (before the level 40 boss)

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
	setup(Color(0.3, 0.22, 0.5), Color(0.85, 0.6, 0.8))
	backdrop(Color(0.75, 0.62, 0.95))
	ground(-40, 40)
	castle_gate(Vector2(60, 16))
	smoke(Vector2(60, -60), 20)
	movi = make_movi(Vector2(-90, 4))
	pip = pip_at(Vector2(-115, 8))
	cluck = sprite_strip(CLUCK, 48, 48, Vector2(140, -120), 1.0)
	cluck.flip_h = true
	cam.position = Vector2(20, 30)
	beats([
		[func() -> void: create_tween().tween_property(cam, "position", Vector2(20, -40), 3.4).set_trans(Tween.TRANS_SINE), "Pip: Finally! The royal castle!"],
		[func() -> void:
			var t := create_tween()
			t.tween_property(cluck, "position", Vector2(40, -8), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(shake.bind(5.0, 0.4)), "Cluck: HALT! Nobody enters the royal castle!"],
		[func() -> void: create_tween().tween_property(pip, "position:x", -30.0, 1.5), "Pip: Excuse me, sir. Are you a giant chicken?"],
		[func() -> void:
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom * 1.5, 1.0)
			t.tween_property(cam, "position", cluck.position + Vector2(0, -10), 1.0), "Cluck: I am CAPTAIN CLUCK! Commander of the Royal Guard!"],
		[func() -> void:
			smoke(cluck.position, 40)
			cluck.modulate = Color(0.9, 0.75, 1.1), "Cluck: The thief must be stopped!"],
		[func() -> void:
			cluck_frame(cluck, 1)
			shake(4.0, 0.5)
			particles(cluck.position + Vector2(-20, -10), Color(1, 1, 1), 16, 120.0)
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom / 1.5, 0.6)
			t.tween_property(cam, "position", Vector2(-20, -20), 0.6), "Movi: That purple magic is controlling him!"],
		[func() -> void:
			cluck_frame(cluck, 0)
			pip.flip_h = true
			create_tween().tween_property(pip, "position:x", -118.0, 0.6), "Pip: I'll protect our escape route. Very important job."],
		[func() -> void:
			banner("CAPTAIN CLUCK", Color(1, 0.85, 0.4), 60, 110.0)
			banner("COMMANDER OF THE ROYAL GUARD", Color(1, 1, 1), 28, 190.0)
			shake(3.0, 0.4), ""],
	])

func _on_finished() -> void:
	LevelManager.start_level(39, true)
