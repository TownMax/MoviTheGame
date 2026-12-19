extends EnemyBase
# CAPTAIN CLUCK, Commander of the Royal Feather Guard - controlled by purple magic.
# Phase 1: his golden shield blocks hits from the front. Hit him from behind or while he
#          recovers (after a charge or a belly slam).
# Phase 2 (half HP): the shield breaks, he's 30% faster, and sometimes fights the magic (stunned).
# Attacks: Chicken Charge, Feather Fury, Royal Belly Slam (shockwaves), Egg Panic.
@export var left_limit := 0.0
@export var right_limit := 400.0
const FEATHER := preload("res://scenes/arrow.tscn")
const FEATHER_TEX := preload("res://assets/sprites/feather.png")
const EGG := preload("res://scenes/cluck_egg.tscn")
const WAVE := preload("res://scenes/shockwave.tscn")
const MAX_HP := 12
var phase := 1
var busy := false
var vulnerable := false
var attack_timer := 2.2
var stun_timer := 10.0
var facing := -1.0
var ground_y := 0.0
var last := ""
@onready var spr: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	hp = MAX_HP
	super()
	ground_y = position.y
	%HealthBar.max_value = MAX_HP
	%HealthBar.value = hp

func _player() -> Node2D:
	return (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D

func spd() -> float:
	return 1.0 if phase == 1 else 1.3

func _physics_process(delta: float) -> void:
	if dead or busy:
		return
	var p := _player()
	if p == null:
		return
	facing = 1.0 if p.global_position.x > global_position.x else -1.0
	spr.flip_h = facing < 0.0
	spr.frame = 0
	$Shield.position.x = 18.0 * facing
	$Shield.flip_h = facing < 0.0
	if phase == 2:
		stun_timer -= delta
		if stun_timer <= 0.0:
			stun_timer = randf_range(9.0, 13.0)
			_stun()
			return
	attack_timer -= delta * spd()
	if attack_timer <= 0.0:
		attack_timer = 1.5
		var options := ["charge", "feathers", "slam", "eggs"]
		options.erase(last)
		_attack(options[randi() % options.size()])

func _warn(time: float) -> Tween:   # flashes before every attack (0.6-0.9 s)
	var t := create_tween()
	t.tween_property(self, "modulate", Color(1.6, 1.4, 0.6), time / 2.0)
	t.tween_property(self, "modulate", Color.WHITE, time / 2.0)
	return t

func _attack(kind: String) -> void:
	busy = true
	last = kind
	var w := 0.8 / spd()
	var p := _player()
	match kind:
		"charge":
			var t := _warn(w)
			for i in 2:   # scrapes the ground twice
				t.parallel().tween_property(spr, "position:x", -4.0 * facing, w / 4.0)
				t.tween_property(spr, "position:x", 0.0, w / 4.0)
			var to := right_limit if facing > 0.0 else left_limit
			t.tween_callback(func() -> void: spr.frame = 2)
			t.tween_property(self, "position:x", to, absf(to - position.x) / (230.0 * spd())).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(func() -> void:
				_shake(4.0)
				_recover(1.5))
		"feathers":
			spr.frame = 1
			var t := _warn(w)
			t.tween_callback(func() -> void:
				for a in [0.0, -0.28, -0.56]:
					var f := FEATHER.instantiate()
					f.dir = Vector2(facing, 0).rotated(a * facing)
					f.speed = 165.0 * spd()
					f.position = position + Vector2(facing * 22.0, -14.0)
					get_parent().add_child(f)
					f.get_node("Sprite2D").texture = FEATHER_TEX
				AudioManager.play_sfx("slash"))
			t.tween_interval(0.5)
			t.tween_callback(func() -> void: busy = false)
		"slam":
			var t := _warn(w)
			var tx := clampf(p.global_position.x if p else position.x, left_limit, right_limit)
			t.tween_callback(func() -> void: spr.frame = 1)
			t.tween_property(self, "position", Vector2(lerpf(position.x, tx, 0.7), ground_y - 96.0), 0.45 / spd()).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_property(self, "position:y", ground_y, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(func() -> void:
				_shake(6.0)
				AudioManager.play_sfx("stomp")
				for d in [-1.0, 1.0]:
					var wv := WAVE.instantiate()
					wv.direction = d
					wv.speed = 150.0 * spd()
					wv.position = Vector2(position.x + d * 20.0, ground_y)
					get_parent().add_child(wv)
				_recover(1.5))
		"eggs":
			spr.frame = 1
			var t := _warn(w)
			t.tween_callback(func() -> void:
				var px := p.global_position.x if p else position.x
				for off in [0.0, -64.0, 64.0]:
					var e := EGG.instantiate()
					e.position = position + Vector2(0, -40)
					e.target = Vector2(clampf(px + off, left_limit, right_limit), ground_y - 5.0)
					get_parent().add_child(e)
				AudioManager.play_sfx("jump"))
			t.tween_interval(0.7)
			t.tween_callback(func() -> void: busy = false)

func _recover(time: float) -> void:   # dizzy: hit him now!
	vulnerable = true
	spr.frame = 0
	$Dizzy.emitting = true
	get_tree().create_timer(time).timeout.connect(func() -> void:
		vulnerable = false
		$Dizzy.emitting = false
		busy = false)

func _stun() -> void:   # phase 2: he fights the magic for a moment
	busy = true
	_say("Cluck: Get... OUT... of my head!")
	_recover(1.6)

func hurt() -> void:
	if dead or invulnerable:
		return
	if phase == 1 and not vulnerable:
		var p := _player()
		if p and (p.global_position.x > global_position.x) == (facing > 0.0):
			AudioManager.play_sfx("tap")   # CLANK: blocked by the shield
			var t := create_tween()
			t.tween_property($Shield, "modulate", Color(2, 2, 2), 0.06)
			t.tween_property($Shield, "modulate", Color.WHITE, 0.12)
			return
	super()
	%HealthBar.value = hp
	if phase == 1 and hp <= MAX_HP / 2 and not dead:
		_break_shield()

func _break_shield() -> void:
	phase = 2
	busy = true
	$Shield.hide()
	$Smoke.emitting = true
	_shake(5.0)
	AudioManager.play_sfx("stomp")
	_say("Cluck: Wait! Why am I fighting you?!")
	var t := create_tween()
	t.tween_interval(2.2)
	t.tween_callback(func() -> void:
		$Smoke.amount = 40
		_say("Cluck: OH NO! IT'S HAPPENING AGAIN!"))
	t.tween_interval(1.2)
	t.tween_callback(func() -> void: busy = false)

func _shake(s: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(s, 0.3)

func _say(text: String) -> void:
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text(text, self)
	get_tree().create_timer(2.0).timeout.connect(sky.hide_text.bind(self))

# Defeated = freed: the purple magic leaves him. He falls over, eyes clear.
func _die() -> void:
	dead = true
	busy = true
	%HealthBar.value = 0
	$BossBar.hide()
	$Hitbox.set_deferred("monitoring", false)
	$Shield.hide()
	$Dizzy.emitting = false
	$Smoke.emitting = false
	spr.frame = 3
	for n in get_parent().get_children():
		if n.get_script() and String(n.get_script().resource_path).get_file() in ["cluck_egg.gd", "shockwave.gd"]:
			n.queue_free()
	var magic := CPUParticles2D.new()
	magic.position = Vector2(0, -24)
	magic.amount = 60
	magic.lifetime = 1.6
	magic.one_shot = true
	magic.explosiveness = 0.6
	magic.direction = Vector2.UP
	magic.spread = 50.0
	magic.gravity = Vector2(0, -60)
	magic.initial_velocity_max = 80.0
	magic.scale_amount_max = 3.0
	magic.color = Color(0.75, 0.4, 1.0)
	add_child(magic)
	magic.emitting = true
	AudioManager.play_sfx("powerup")
	Engine.time_scale = 0.4
	var film := get_tree().create_tween().set_ignore_time_scale()
	film.tween_interval(1.8)
	film.tween_callback(LevelManager.boss_defeated)
