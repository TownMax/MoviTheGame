extends "res://scripts/cutscene_base.gd"
# Before level 50: the Puppet King wakes up on Shade's strings.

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
var lines: Array[Line2D] = []

func _ready() -> void:
	setup(Color(0.15, 0.08, 0.25), Color(0.45, 0.25, 0.5))
	backdrop(Color(0.5, 0.38, 0.75))
	ground(-40, 40)
	movi = make_movi(Vector2(-80, 4))
	pip = pip_at(Vector2(-105, 8))
	king = sprite_strip(KING, 48, 64, Vector2(60, -16), 1.0)
	king.flip_h = true
	cluck_frame_king(2)
	cam.position = Vector2(-10, -30)
	beats([
		[func() -> void: create_tween().tween_property(cam, "position", Vector2(10, -40), 3.0), "Pip: The throne room... why is it so quiet?"],
		[func() -> void:
			for x in [-40.0, 0.0, 40.0]:
				var l := Line2D.new()
				l.width = 1.5
				l.default_color = Color(0.8, 0.45, 1.0, 0.9)
				l.points = PackedVector2Array([Vector2(60 + x, -220), Vector2(60 + x * 0.3, -40)])
				add_child(l)
				lines.append(l)
			smoke(Vector2(60, -60), 30), "Shade: Rise, my puppet. Guard my crystals."],
		[func() -> void:
			cluck_frame_king(0)
			shake(5.0, 0.6)
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom * 1.4, 0.8)
			t.tween_property(cam, "position", king.position + Vector2(0, -16), 0.8), "Puppet King: NONE... SHALL... PASS."],
		[func() -> void:
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom / 1.4, 0.6)
			t.tween_property(cam, "position", Vector2(-20, -30), 0.6)
			hop(pip, 12.0, 3)
			create_tween().tween_property(pip, "position:x", -130.0, 0.8), "Pip: It's a statue. Statues can't move. RIGHT?!"],
		[func() -> void: movi.play("attack"), "Movi: Those strings! Break the crystals and he'll fall!"],
		[func() -> void:
			banner("THE PUPPET KING", Color(1, 0.85, 0.4), 60, 110.0)
			banner("PRISONER OF LORD SHADE", Color(1, 1, 1), 28, 190.0)
			shake(3.0, 0.4), ""],
	])

func cluck_frame_king(f: int) -> void:
	(king.texture as AtlasTexture).region = Rect2(f * 48, 0, 48, 64)

func _on_finished() -> void:
	LevelManager.start_level(49, true)
