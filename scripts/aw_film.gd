extends "res://scripts/cutscene_base.gd"
# Shared set for the Autumnwood films: the forest, the four friends, Pip, Shade.
const PANO := preload("res://assets/sprites/bg_autumnwood.png")
const AUTUMN := preload("res://assets/autumn_tileset.tres")
const KNIGHT := "res://assets/sprites/knight.png"
const RANGER := "res://assets/sprites/hero_ranger.png"
const ROGUE := "res://assets/sprites/hero_rogue.png"
const MAGE := "res://assets/sprites/hero_mage.png"
const PIP := "res://assets/sprites/pip.png"
const SHADE := "res://assets/sprites/lord_shade.png"
const WARDEN := "res://assets/sprites/amber_warden.png"
const GUARD := "res://assets/sprites/rust_guard.png"
var movi: Sprite2D
var lira: Sprite2D
var zara: Sprite2D
var dz: Sprite2D
var pip: Sprite2D
var bg: Sprite2D

func forest(tint := Color.WHITE) -> void:
	setup(Color(0.84, 0.38, 0.24), Color(0.99, 0.77, 0.44))
	bg = Sprite2D.new()
	bg.texture = PANO
	bg.centered = false
	bg.position = Vector2(-520, -268)
	bg.z_index = -5
	bg.modulate = tint
	add_child(bg)
	ground(-40, 40)
	for c in get_children():
		if c is TileMapLayer:
			c.tile_set = AUTUMN
			c.modulate = tint
	var leaves := particles(Vector2(0, -200), Color(1, 0.6, 0.2, 0.85), 30, 30.0, false)
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(400, 10)
	leaves.gravity = Vector2(-6, 18)
	leaves.lifetime = 8.0
	leaves.preprocess = 8.0

func team(x := -70.0) -> void:   # the four friends + Pip, left to right
	movi = hero(KNIGHT, Vector2(x, 4))
	lira = hero(RANGER, Vector2(x - 28, 4))
	zara = hero(ROGUE, Vector2(x - 56, 4))
	dz = hero(MAGE, Vector2(x - 84, 4))
	pip = sprite_strip(PIP, 16, 16, Vector2(x + 20, 8), 1.0)

func person(pos: Vector2, tint: Color, s := 1.0) -> Sprite2D:   # villagers, the messenger, a child
	var p := hero(KNIGHT, pos, true)
	p.self_modulate = tint
	p.scale = Vector2(s, s)
	return p

func shade_at(pos: Vector2, s := 1.6) -> Sprite2D:
	var sh := sprite_strip(SHADE, 24, 32, pos, s)
	sh.modulate.a = 0.0
	return sh

func strings(from: Vector2, to: Vector2, n := 3) -> Line2D:
	var l := Line2D.new()
	var pts := PackedVector2Array()
	for i in n:
		pts.append(from + Vector2(i * 14 - n * 7, 0))
		pts.append(to + Vector2(i * 10 - n * 5, 0))
	l.points = pts
	l.width = 1.5
	l.default_color = Color(0.75, 0.4, 1.0, 0.8)
	add_child(l)
	return l

func crystal(pos: Vector2, s := 1.0) -> Polygon2D:   # the Sun Crystal
	var c := Polygon2D.new()
	c.polygon = PackedVector2Array([Vector2(0, -10), Vector2(7, 0), Vector2(0, 10), Vector2(-7, 0)])
	c.color = Color(1, 0.9, 0.35)
	c.position = pos
	c.scale = Vector2(s, s)
	add_child(c)
	var glow := create_tween().set_loops()
	glow.tween_property(c, "modulate", Color(1.5, 1.4, 1.0), 0.6)
	glow.tween_property(c, "modulate", Color.WHITE, 0.6)
	return c

func lantern(pos: Vector2) -> Polygon2D:
	var l := Polygon2D.new()
	l.polygon = PackedVector2Array([Vector2(-4, -6), Vector2(4, -6), Vector2(5, 5), Vector2(-5, 5)])
	l.color = Color(1, 0.8, 0.35)
	l.position = pos
	add_child(l)
	return l

func shrine(pos: Vector2) -> void:
	for part in [[[-30, 0, 30, -10], Color(0.5, 0.42, 0.4)], [[-22, -10, -14, -60], Color(0.6, 0.5, 0.46)], [[14, -10, 22, -60], Color(0.6, 0.5, 0.46)], [[-26, -60, 26, -68], Color(0.5, 0.42, 0.4)]]:
		var r: Array = part[0]
		var p := Polygon2D.new()
		p.polygon = PackedVector2Array([Vector2(r[0], r[1]), Vector2(r[2], r[1]), Vector2(r[2], r[3]), Vector2(r[0], r[3])])
		p.color = part[1]
		p.position = pos
		p.z_index = -2
		add_child(p)

func hop(n: Node2D, h := 10.0, times := 1) -> void:
	var t := create_tween()
	for i in times:
		t.tween_property(n, "position:y", n.position.y - h, 0.15).set_ease(Tween.EASE_OUT)
		t.tween_property(n, "position:y", n.position.y, 0.15).set_ease(Tween.EASE_IN)

func move(n: Node2D, to: Vector2, t := 1.2) -> void:
	create_tween().tween_property(n, "position", to, t).set_trans(Tween.TRANS_SINE)

func pan(to: Vector2, t := 1.2) -> void:
	create_tween().tween_property(cam, "position", to, t).set_trans(Tween.TRANS_SINE)

func appear(n: CanvasItem, a := 1.0, t := 1.0) -> void:
	create_tween().tween_property(n, "modulate:a", a, t)

func gold(pos: Vector2, amount := 40) -> void:
	particles(pos, Color(1, 0.9, 0.5), amount, 80.0)

func purple(pos: Vector2, amount := 40) -> void:
	particles(pos, Color(0.72, 0.4, 1.0), amount, 70.0)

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

func seen(key) -> void:
	if not key in SaveData.intros_seen:
		SaveData.intros_seen.append(key)
		SaveData.save_game()
