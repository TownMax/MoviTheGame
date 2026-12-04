extends "res://scripts/cutscene_base.gd"
# 15-second opening film for World 1: the quest for freedom begins.

const HEROES := ["res://assets/sprites/knight.png", "res://assets/sprites/hero_mage.png",
	"res://assets/sprites/hero_ranger.png", "res://assets/sprites/hero_rogue.png", "res://assets/sprites/knight.png"]

var movi: AnimatedSprite2D
var elder: Sprite2D
var villagers: Array[Sprite2D] = []
var sun: Polygon2D

func _ready() -> void:
	setup(Color(0.25, 0.3, 0.6), Color(1.0, 0.65, 0.45))   # dawn
	sun = _circle(Vector2(-40, 10), 22.0, Color(1, 0.85, 0.45))
	_castle(Vector2(330, 16))
	ground(-40, 50)
	decor({Vector2i(-16, -2): Vector2i(0, 3), Vector2i(-16, -1): Vector2i(0, 4), Vector2i(-16, 0): Vector2i(0, 5),
		Vector2i(9, -2): Vector2i(5, 3), Vector2i(9, -1): Vector2i(5, 4), Vector2i(9, 0): Vector2i(5, 5), Vector2i(12, 0): Vector2i(8, 3)})
	_house(Vector2(-150, 16), Color(0.85, 0.3, 0.25))
	_house(Vector2(-95, 16), Color(0.3, 0.5, 0.85))
	_house(Vector2(-40, 16), Color(0.85, 0.6, 0.2))
	for i in 5:   # worried villagers (knight-family recolours)
		var v := _hero(HEROES[i], Vector2(-165 + i * 26, 4), i % 2 == 1)
		v.modulate = Color(0.85, 0.85, 0.9)
		villagers.append(v)
	elder = _hero("res://assets/sprites/hero_mage.png", Vector2(-10, 4), true)
	movi = make_movi(Vector2(20, 4))
	movi.flip_h = true
	for i in 4:   # slime army near the castle
		make_slime(Vector2(250 + i * 30, 5), 1.0)
	cam.position = Vector2(300, -30)

	var tl := create_tween()
	tl.tween_callback(say.bind("For years, the Slime King's army has ruled our land...", 2.4))
	tl.tween_interval(3.0)
	tl.tween_callback(_to_village)            # 3.0
	tl.tween_interval(3.0)
	tl.tween_callback(_elder_speaks)          # 6.0
	tl.tween_interval(3.0)
	tl.tween_callback(_cheer)                 # 9.0
	tl.tween_interval(2.5)
	tl.tween_callback(_set_off)               # 11.5
	tl.tween_interval(1.5)
	tl.tween_callback(_title)                 # 13.0
	tl.tween_interval(1.3)
	tl.tween_callback(fade.bind(1.0, 0.6))    # 14.3
	tl.tween_interval(0.7)
	tl.tween_callback(finish)                 # 15.0

func _to_village() -> void:
	create_tween().tween_property(cam, "position", Vector2(-60, -20), 2.2).set_trans(Tween.TRANS_SINE)
	say("Our people live in fear. Someone has to stand up.", 2.4)
	for v in villagers:   # nervous shuffling
		var t := create_tween().set_loops(3)
		t.tween_property(v, "position:x", v.position.x - 1.5, 0.25)
		t.tween_property(v, "position:x", v.position.x + 1.5, 0.25)

func _elder_speaks() -> void:
	create_tween().tween_property(cam, "zoom", Vector2(4.2, 4.2), 0.6).set_trans(Tween.TRANS_QUAD)
	create_tween().tween_property(cam, "position", Vector2(6, -10), 0.6)
	say("Elder: \"Take this sword, Movi. It's now or never.\"", 2.4)
	var t := create_tween()
	t.tween_interval(1.0)
	t.tween_callback(movi.play.bind("attack"))
	t.tween_callback(AudioManager.play_sfx.bind("slash"))
	t.tween_callback(particles.bind(Vector2(24, -6), Color(1, 1, 0.7), 18, 50.0))

func _cheer() -> void:
	create_tween().tween_property(cam, "zoom", Vector2(3, 3), 0.6)
	create_tween().tween_property(cam, "position", Vector2(-60, -20), 0.6)
	say("\"We're all counting on you, Movi!\"", 2.0)
	AudioManager.play_sfx("powerup")
	for v in villagers + [elder]:
		v.modulate = Color.WHITE
		var t := create_tween().set_loops(3)
		t.tween_interval(randf() * 0.15)
		t.tween_property(v, "position:y", v.position.y - 8.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_property(v, "position:y", v.position.y, 0.18).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	var confetti := particles(Vector2(-90, -90), Color(1, 0.5, 0.4), 50, 40.0, false)
	confetti.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	confetti.emission_rect_extents = Vector2(120, 4)
	confetti.gravity = Vector2(0, 50)
	confetti.lifetime = 2.5
	confetti.hue_variation_min = -1.0
	confetti.hue_variation_max = 1.0

func _set_off() -> void:
	movi.flip_h = false
	movi.play("run")
	var t := create_tween().set_parallel()
	t.tween_property(movi, "position:x", 200.0, 1.8)
	t.tween_property(cam, "position", Vector2(140, -30), 1.8).set_trans(Tween.TRANS_SINE)
	t.tween_property(sun, "position:y", -70.0, 2.5).set_trans(Tween.TRANS_SINE)

func _title() -> void:
	banner("WORLD 1: GREENLANDS", Color(1, 0.84, 0.3), 56, 120.0)
	var sub := banner("The Quest for Freedom Begins", Color(1, 1, 1), 32, 210.0)
	sub.add_theme_constant_override("outline_size", 8)
	AudioManager.play_sfx("powerup")

# --- little set pieces ---
func _hero(sheet: String, pos: Vector2, flip: bool) -> Sprite2D:
	var sp := Sprite2D.new()
	var at := AtlasTexture.new()
	at.atlas = load(sheet)
	at.region = Rect2(0, 0, 32, 32)
	sp.texture = at
	sp.position = pos
	sp.flip_h = flip
	add_child(sp)
	return sp

func _circle(pos: Vector2, r: float, color: Color) -> Polygon2D:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 28:
		pts.append(Vector2(cos(i * TAU / 28), sin(i * TAU / 28)) * r)
	p.polygon = pts
	p.color = color
	p.position = pos
	add_child(p)
	return p

func _house(pos: Vector2, roof: Color) -> void:
	var wall := Polygon2D.new()
	wall.polygon = PackedVector2Array([Vector2(-18, 0), Vector2(18, 0), Vector2(18, -24), Vector2(-18, -24)])
	wall.color = Color(0.95, 0.88, 0.7)
	wall.position = pos
	add_child(wall)
	var door := Polygon2D.new()
	door.polygon = PackedVector2Array([Vector2(-5, 0), Vector2(5, 0), Vector2(5, -12), Vector2(-5, -12)])
	door.color = Color(0.5, 0.3, 0.12)
	door.position = pos
	add_child(door)
	var top := Polygon2D.new()
	top.polygon = PackedVector2Array([Vector2(-24, -24), Vector2(24, -24), Vector2(0, -44)])
	top.color = roof
	top.position = pos
	add_child(top)

func _castle(pos: Vector2) -> void:
	var c := Polygon2D.new()
	c.polygon = PackedVector2Array([Vector2(-60, 0), Vector2(-60, -50), Vector2(-48, -50), Vector2(-48, -42), Vector2(-36, -42), Vector2(-36, -70),
		Vector2(-24, -80), Vector2(-12, -70), Vector2(-12, -42), Vector2(12, -42), Vector2(12, -90), Vector2(24, -102), Vector2(36, -90),
		Vector2(36, -42), Vector2(48, -42), Vector2(48, -50), Vector2(60, -50), Vector2(60, 0)])
	c.color = Color(0.22, 0.12, 0.3)
	c.position = pos
	add_child(c)
	var eye := _circle(pos + Vector2(24, -70), 4.0, Color(0.6, 1, 0.3))   # a creepy green window
	var t := create_tween().set_loops()
	t.tween_property(eye, "modulate:a", 0.3, 0.6)
	t.tween_property(eye, "modulate:a", 1.0, 0.6)

func _on_finished() -> void:
	if not LevelManager.current_world in SaveData.intros_seen:
		SaveData.intros_seen.append(LevelManager.current_world)
		SaveData.save_game()
	LevelManager.start_level(LevelManager.current_level, true)
