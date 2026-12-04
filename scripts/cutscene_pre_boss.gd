extends "res://scripts/cutscene_base.gd"
# 10-second story before a boss: campfire, rumble, a giant shadow, Movi gears up.

var movi: AnimatedSprite2D
var shadow: Sprite2D
var fire: CPUParticles2D

func _ready() -> void:
	setup(Color(0.05, 0.04, 0.15), Color(0.45, 0.2, 0.3))
	var night := CanvasModulate.new()
	night.color = Color(0.55, 0.5, 0.8)
	add_child(night)
	# a big pale moon
	var moon := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(Vector2(cos(i * TAU / 24), sin(i * TAU / 24)) * 18.0)
	moon.polygon = pts
	moon.color = Color(1, 0.95, 0.8)
	moon.position = Vector2(110, -80)
	add_child(moon)
	shadow = make_slime(Vector2(-260, -70), 7.0)
	shadow.modulate = Color(0, 0, 0, 0.0)
	ground(-30, 30)
	decor({Vector2i(-9, -2): Vector2i(0, 3), Vector2i(-9, -1): Vector2i(0, 4), Vector2i(-9, 0): Vector2i(0, 5),
		Vector2i(7, -2): Vector2i(5, 3), Vector2i(7, -1): Vector2i(5, 4), Vector2i(7, 0): Vector2i(5, 5), Vector2i(3, 0): Vector2i(8, 3)})
	# campfire: two logs + flames
	var logs := Polygon2D.new()
	logs.polygon = PackedVector2Array([Vector2(-8, 14), Vector2(8, 10), Vector2(9, 13), Vector2(-7, 17)])
	logs.color = Color(0.45, 0.25, 0.1)
	logs.position = Vector2(16, 0)
	add_child(logs)
	fire = particles(Vector2(16, 10), Color(1, 0.6, 0.15), 30, 30.0, false)
	fire.gravity = Vector2(0, -60)
	fire.spread = 25.0
	fire.lifetime = 0.7
	fire.color_ramp = Gradient.new()
	fire.color_ramp.set_color(0, Color(1, 0.9, 0.3))
	fire.color_ramp.set_color(1, Color(0.9, 0.2, 0.05, 0))
	movi = make_movi(Vector2(-4, 4))
	cam.position = Vector2(4, -10)

	var tl := create_tween()
	tl.tween_callback(say.bind("Night falls over the Greenlands...", 1.6))
	tl.tween_interval(2.0)
	tl.tween_callback(_rumble)
	tl.tween_interval(1.6)
	tl.tween_callback(_shadow_passes)
	tl.tween_interval(2.0)
	tl.tween_callback(_gear_up)
	tl.tween_interval(2.0)
	tl.tween_callback(_march)
	tl.tween_interval(1.6)
	tl.tween_callback(_title)
	tl.tween_interval(1.4)
	tl.tween_callback(finish)

func _rumble() -> void:
	say("...the ground starts to shake.", 1.2)
	shake(3.0, 1.2)
	AudioManager.play_sfx("stomp")
	particles(Vector2(0, -60), Color(0.4, 0.7, 0.3), 25, 40.0)   # leaves falling

func _shadow_passes() -> void:
	movi.flip_h = true   # Movi turns to look
	var t := create_tween().set_parallel()
	t.tween_property(shadow, "modulate:a", 0.55, 0.4)
	t.tween_property(shadow, "position:x", 260.0, 2.2)
	say("A huge shadow... KING SLIME is back.", 1.6)

func _gear_up() -> void:
	movi.flip_h = false
	movi.play("attack")
	AudioManager.play_sfx("slash")
	say("\"Time to finish another one of these. Better be prepared.\"", 1.6)
	var t := create_tween()
	t.tween_property(cam, "zoom", Vector2(4.2, 4.2), 0.5).set_trans(Tween.TRANS_QUAD)

func _march() -> void:
	movi.play("run")
	var t := create_tween().set_parallel()
	t.tween_property(movi, "position:x", 160.0, 1.6)
	t.tween_property(cam, "position:x", 120.0, 1.6)
	t.tween_property(cam, "zoom", Vector2(3, 3), 1.0)

func _title() -> void:
	banner("BOSS: KING SLIME", Color(1, 0.35, 0.3), 64, 230.0)
	shake(4.0, 0.4)
	AudioManager.play_sfx("stomp")
	var t := create_tween()
	t.tween_interval(0.9)
	t.tween_callback(fade.bind(1.0, 0.4))

func _on_finished() -> void:
	LevelManager.start_level(LevelManager.current_level, true)
