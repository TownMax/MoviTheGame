class_name PhaseBoss
extends EnemyBase
# Shared rules for the Autumnwood bosses:
# - 3 phases. Every attack is announced by a warning (flash / floor marker) before it happens.
# - Only one attack at a time, never the same attack 3 times in a row.
# - Between phases: a 1.2 s breather (no attacks, can't be hurt) and a heart drops.
# - Max 5 damage per opening, so nobody skips a whole phase in one burst.
@export var left_limit := 0.0
@export var right_limit := 400.0
@export var floor_y := 16.0           # the arena floor (same space as the boss position)
@export var points := PackedVector2Array()   # spots for crystals (ledges), set by the level
const BALL := preload("res://scenes/slime_ball.tscn")
const ARROW := preload("res://scenes/arrow.tscn")
const HEART := preload("res://scenes/heart_pickup.tscn")
const CRYSTAL := preload("res://scenes/shade_crystal.tscn")
var max_hp := 30
var t1 := 20
var t2 := 10
var reward := 90
var phase := 1
var busy := false
var locked := false
var timer := 2.2
var last := ""
var repeats := 0
var opening_hits := 0

func _ready() -> void:
	hp = max_hp
	super()
	%HealthBar.max_value = hp
	%HealthBar.value = hp

func _player() -> Node2D:
	return get_tree().current_scene.get_node_or_null("Player") as Node2D

func px() -> float:
	var p := _player()
	return p.global_position.x if p else position.x

func _wait(t: float) -> void:
	await get_tree().create_timer(t, false).timeout

func attacks() -> Array:   # override: attack names for the current phase
	return []

func run_attack(_name: String) -> void:   # override: await the attack, including its recovery
	await _wait(1.0)

func _physics_process(delta: float) -> void:
	if dead or busy or locked:
		return
	timer -= delta
	if timer > 0.0:
		return
	var list := attacks()
	if list.is_empty():
		return
	var pick: String = list[randi() % list.size()]
	if pick == last:
		repeats += 1
		if repeats >= 2 and list.size() > 1:
			while pick == last:
				pick = list[randi() % list.size()]
			repeats = 0
	else:
		repeats = 0
	last = pick
	busy = true
	opening_hits = 0
	await run_attack(pick)
	busy = false
	timer = 0.35

func hurt() -> void:
	if dead:
		return
	if locked:   # shielded: a dull clank
		AudioManager.play_sfx("tap")
		return
	if invulnerable or opening_hits >= 5:
		return
	opening_hits += 1
	super()

func _on_damaged() -> void:
	super()
	%HealthBar.value = hp
	if phase == 1 and hp <= t1:
		_phase(2)
	elif phase == 2 and hp <= t2:
		_phase(3)

func _phase(p: int) -> void:
	phase = p
	locked = true
	_shake(5.0, 0.6)
	AudioManager.play_sfx("hurt")
	var heart := HEART.instantiate()
	heart.position = Vector2((left_limit + right_limit) / 2.0, floor_y - 12.0)
	get_parent().add_child.call_deferred(heart)
	await _wait(1.2)
	locked = false
	await on_phase(p)

func on_phase(_p: int) -> void:   # override: special phase starts (crystal shields...)
	pass

# --- building blocks ---
func _shake(s: float, t: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(s, t)

func _tip(text: String, time := 2.4) -> void:
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text(text, self)
	get_tree().create_timer(time).timeout.connect(func() -> void:
		if is_instance_valid(sky) and is_instance_valid(self):
			sky.hide_text(self))

func _flash(time: float, color: Color) -> void:   # the boss glows: something is coming
	var spr: CanvasItem = $AnimatedSprite2D
	var base := spr.self_modulate
	var t := create_tween()
	var steps := maxi(1, int(time / 0.2))
	for i in steps:
		t.tween_property(spr, "self_modulate", color, 0.1)
		t.tween_property(spr, "self_modulate", base, 0.1)

func _marker(x0: float, x1: float, time: float, color := Color(1, 0.55, 0.1, 0.75), y := -1.0, h := 6.0) -> void:
	var m := ColorRect.new()   # a flashing stripe that shows where an attack will land
	m.position = Vector2(minf(x0, x1), (floor_y if y < 0.0 else y) - h)
	m.size = Vector2(absf(x1 - x0), h)
	m.color = color
	m.z_index = 5
	get_parent().add_child(m)
	var t := m.create_tween().set_loops(maxi(1, int(time / 0.2)))
	t.tween_property(m, "modulate:a", 0.25, 0.1)
	t.tween_property(m, "modulate:a", 1.0, 0.1)
	get_tree().create_timer(time, false).timeout.connect(m.queue_free)

func _hazard(rect: Rect2, time: float, color: Color) -> Area2D:   # a short-lived area that hurts Movi
	var a := Area2D.new()
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = rect.size
	cs.shape = sh
	cs.position = rect.size / 2.0
	a.add_child(cs)
	var vis := ColorRect.new()
	vis.size = rect.size
	vis.color = color
	a.add_child(vis)
	a.position = rect.position
	a.z_index = 4
	a.body_entered.connect(func(b: Node2D) -> void:
		if b.has_method("die"):
			b.die())
	get_parent().add_child(a)
	if time > 0.0:
		get_tree().create_timer(time, false).timeout.connect(a.queue_free)
	return a

func _sweep(from_x: float, to_x: float, speed: float, color := Color(0.55, 0.3, 0.15)) -> void:
	# a root wave rolling along the floor: jump over it
	var a := _hazard(Rect2(from_x - 10.0, floor_y - 12.0, 20.0, 12.0), 0.0, color)
	var dust := CPUParticles2D.new()
	dust.amount = 16
	dust.lifetime = 0.5
	dust.gravity = Vector2(0, -60)
	dust.color = Color(1, 0.7, 0.3)
	dust.position = Vector2(10, 10)
	a.add_child(dust)
	var t := a.create_tween()
	t.tween_property(a, "position:x", to_x - 10.0, absf(to_x - from_x) / speed)
	t.tween_callback(a.queue_free)

func _bolt(x: float, color := Color(0.75, 0.4, 1.0)) -> void:   # falls from the sky onto the floor
	var b := BALL.instantiate()
	b.modulate = color
	b.position = Vector2(x, floor_y - 230.0)
	b.velocity = Vector2(0, 80)
	get_parent().add_child(b)

func _arrow(pos: Vector2, dir: Vector2, speed: float) -> void:
	var a := ARROW.instantiate()
	a.dir = dir
	a.speed = speed
	a.position = pos
	a.modulate = Color(0.85, 0.6, 1.0)
	get_parent().add_child(a)

func _dash_to(x: float, speed: float) -> void:
	x = clampf(x, left_limit, right_limit)
	var t := create_tween()
	t.tween_property(self, "position:x", x, maxf(0.05, absf(x - position.x) / speed))
	await t.finished

func _crystals(spots: Array, one_by_one: bool, on_break := Callable()) -> void:
	# a shield of Shade crystals: the boss can't be hurt until every one is broken
	locked = true
	var made: Array = []
	for i in spots.size():
		var c := CRYSTAL.instantiate()
		c.link = -1
		c.position = spots[i]
		get_parent().add_child(c)
		made.append(c)
		if one_by_one:
			await c.broken
			if on_break.is_valid():
				on_break.call(i)
	var done := 0
	while true:   # (all at once) wait until every crystal is gone
		var alive := made.filter(func(c) -> bool: return is_instance_valid(c) and not c.dead).size()
		while done < made.size() - alive:
			if on_break.is_valid() and not one_by_one:
				on_break.call(done)
			done += 1
		if alive == 0:
			break
		await _wait(0.2)
	locked = false

func _reward() -> void:   # bonus coins the first time only
	if not LevelManager.current_level in SaveData.beaten_bosses:
		SaveData.total_coins += reward

func _die() -> void:
	%HealthBar.value = 0
	_reward()
	super()
	$BossBar.hide()
	AudioManager.play_sfx("powerup")
	Engine.time_scale = 0.35
	var film := get_tree().create_tween().set_ignore_time_scale()
	film.tween_interval(1.4)
	film.tween_callback(LevelManager.boss_defeated)
