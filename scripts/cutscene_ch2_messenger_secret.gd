extends "res://scripts/cutscene_base.gd"
# Film 04 - The Messenger's Secret (before level 48, after the Tower Stairs)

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
var messenger: Sprite2D
var hollow: AnimatedSprite2D
var shade: Sprite2D

func _ready() -> void:
	setup(Color(0.18, 0.1, 0.3), Color(0.55, 0.3, 0.6))
	backdrop(Color(0.55, 0.42, 0.8))
	ground(-40, 40)
	castle_gate(Vector2(120, 16))
	movi = make_movi(Vector2(-60, 4))
	pip = pip_at(Vector2(-85, 8))
	messenger = hero("res://assets/sprites/hero_ranger.png", Vector2(110, 4), true)
	messenger.modulate = Color(1, 0.9, 0.7)
	hollow = make_movi(Vector2(30, 4))
	hollow.flip_h = true
	hollow.modulate = Color(0.45, 0.25, 0.75, 0.0)
	shade = sprite_strip(SHADE, 24, 32, Vector2(120, -150), 1.6)
	shade.modulate.a = 0.0
	cam.position = Vector2(20, -20)
	beats([
		[func() -> void: create_tween().tween_property(messenger, "position:x", 30.0, 2.4), "Messenger: You've done wonderfully, hero. Just as planned."],
		[func() -> void:
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom * 1.4, 1.0)
			t.tween_property(cam, "position", movi.position + Vector2(20, -14), 1.0), "Movi: What do you mean, planned?"],
		[func() -> void:
			smoke(messenger.position, 50)
			create_tween().tween_property(cam, "position", messenger.position + Vector2(0, -14), 1.0), "Messenger: Did you really think your arrival was an accident?"],
		[func() -> void:   # the messenger crossfades into the Hollow Hero
			create_tween().tween_property(messenger, "modulate:a", 0.0, 1.2)
			create_tween().tween_property(hollow, "modulate:a", 1.0, 1.2)
			shake(2.0, 0.4), "Hollow Hero: Surprise. I'm the hero they've been looking for."],
		[func() -> void:
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom / 1.4, 0.8)
			t.tween_property(cam, "position", Vector2(20, -40), 0.8)
			var j := create_tween()
			j.tween_property(pip, "position", pip.position + Vector2(-26, -18), 0.25)
			j.tween_property(pip, "position", pip.position + Vector2(-34, 0), 0.25), "Pip: I KNEW IT! Actually, no. I had absolutely no idea."],
		[func() -> void:
			create_tween().tween_property(cam, "position", Vector2(80, -110), 1.2).set_trans(Tween.TRANS_SINE)
			create_tween().tween_property(shade, "modulate:a", 1.0, 1.6), "Shade: Krishku was my servant. And now your victories serve me."],
		[func() -> void:
			var s := smoke(shade.position, 50)
			s.emission_sphere_radius = 30.0
			s.color = Color(0.85, 0.6, 1.0), "Shade: Every monster you defeat makes my magic stronger."],
		[func() -> void:
			create_tween().tween_property(cam, "position", Vector2(20, -50), 0.8)
			var t := create_tween()
			t.tween_property(movi, "position", movi.position + Vector2(40, -30), 0.3).set_ease(Tween.EASE_OUT)
			t.tween_property(movi, "position", movi.position + Vector2(70, 0), 0.3).set_ease(Tween.EASE_IN)
			movi.play("attack"), "Movi: Then I'll find a way to stop you without playing your game."],
	])

func _on_finished() -> void:
	if not "L47" in SaveData.intros_seen:
		SaveData.intros_seen.append("L47")
		SaveData.save_game()
	LevelManager.start_level(47, true)
