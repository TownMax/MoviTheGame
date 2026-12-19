extends "res://scripts/cutscene_base.gd"
# Film 01 - Arrival in the Grasslands (before level 31)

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
var folk: Array[Sprite2D] = []
var pip: Sprite2D

func _ready() -> void:
	setup(Color(0.3, 0.55, 0.95), Color(0.75, 0.9, 1.0))
	backdrop()
	ground(-60, 60)
	house(Vector2(-60, 16), Color(0.9, 0.35, 0.3))
	house(Vector2(10, 16), Color(0.95, 0.7, 0.2))
	house(Vector2(80, 16), Color(0.3, 0.55, 0.9))
	var sheets := ["res://assets/sprites/hero_mage.png", "res://assets/sprites/hero_ranger.png", "res://assets/sprites/hero_rogue.png"]
	for i in 4:
		folk.append(hero(sheets[i % 3], Vector2(-20 + i * 30, 4), true))
	movi = make_movi(Vector2(-260, 4))
	cam.position = Vector2(-240, -20)
	beats([
		[func() -> void: create_tween().tween_property(cam, "position:x", -110.0, 3.6).set_trans(Tween.TRANS_SINE), "Welcome to the Grasslands Kingdom!"],
		[func() -> void:
			movi.play("run")
			var t := create_tween()
			t.tween_property(movi, "position:x", -120.0, 2.4)
			t.tween_callback(movi.play.bind("idle")), "Movi: Another adventure! What could possibly go wrong?"],
		[func() -> void:
			for v in folk:
				v.flip_h = false
				create_tween().tween_property(v, "position:x", v.position.x + 320.0, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				hop(v, 6.0, 4), "Villager: It's the crystal thief! Run!"],
		[func() -> void:
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom * 1.35, 1.0)
			t.tween_property(cam, "position", movi.position + Vector2(0, -16), 1.0), "Movi: Crystal thief? What did I do?!"],
		[func() -> void:
			var copy := make_movi(Vector2(-40, 4))
			copy.modulate = Color(0.45, 0.25, 0.75)
			copy.z_index = -1
			copy.play("run")
			smoke(Vector2(-40, -6), 12)
			create_tween().tween_property(copy, "position:x", 160.0, 1.6)
			var t := create_tween().set_parallel()
			t.tween_property(cam, "zoom", cam.zoom / 1.35, 0.8)
			t.tween_property(cam, "position", Vector2(-60, -20), 0.8), "Movi: Wait... was that ME?!"],
		[func() -> void:
			pip = pip_at(Vector2(-100, -160))
			var t := create_tween()
			t.tween_property(pip, "position:y", 8.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(func() -> void:
				shake(2.0, 0.2)
				particles(pip.position + Vector2(0, 6), Color(0.9, 0.85, 0.7), 12, 50.0)), "Pip: Fear not! A legendary adventurer has arrived!"],
		[func() -> void: hop(pip, 14.0, 2), "Pip: That was a planned landing. Mostly."],
		[func() -> void: create_tween().tween_property(cam, "position", Vector2(160, -60), 3.4).set_trans(Tween.TRANS_SINE), "Movi: Come on, Pip. Let's find out who's behind this."],
	])

func _on_finished() -> void:
	if not 1 in SaveData.intros_seen:
		SaveData.intros_seen.append(1)
		SaveData.save_game()
	LevelManager.start_level(30, true)
