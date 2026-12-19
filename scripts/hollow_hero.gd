extends EnemyBase
# THE HOLLOW HERO (boss of level 60): Lord Shade's shadow copy of Movi.
# Dashes at you, leaps over you and throws shadow orbs. Faster when hurt.
@export var left_limit := 0.0
@export var right_limit := 400.0
const BALL := preload("res://scenes/slime_ball.tscn")
const DARK := Color(0.42, 0.26, 0.62)
const MAX_HP := 10
var timer := 2.0
var busy := false
var moves := 0

func _ready() -> void:
	hp = MAX_HP
	super()
	%HealthBar.max_value = hp
	%HealthBar.value = hp
	$AnimatedSprite2D.self_modulate = DARK
	$AnimatedSprite2D.play("idle")

func _player() -> Node2D:
	return get_tree().current_scene.get_node_or_null("Player") as Node2D

func _rage() -> float:   # 0 at full health, almost 1 at the end
	return float(MAX_HP - hp) / MAX_HP

func _physics_process(delta: float) -> void:
	if dead or busy:
		return
	var p := _player()
	if p == null:
		return
	$AnimatedSprite2D.flip_h = p.global_position.x < global_position.x
	timer -= delta
	if timer > 0.0:
		return
	timer = 1.5 - _rage() * 0.6
	moves += 1
	match moves % 3:
		1: _dash(p)
		2: _leap(p)
		_: _throw(p)

func _flash() -> Tween:   # a purple glint warns you what's coming
	var t := create_tween()
	t.tween_property($AnimatedSprite2D, "self_modulate", Color(1.0, 0.6, 1.0), 0.18)
	t.tween_property($AnimatedSprite2D, "self_modulate", DARK, 0.18)
	return t

func _dash(p: Node2D) -> void:
	busy = true
	var dir := -1.0 if p.global_position.x < global_position.x else 1.0
	var target := clampf(p.global_position.x + dir * 64.0, left_limit, right_limit)
	var t := _flash()
	t.tween_callback(func() -> void:
		$AnimatedSprite2D.play("run")
		AudioManager.play_sfx("jump"))
	t.tween_property(self, "position:x", target, maxf(0.05, absf(target - position.x) / (300.0 + 150.0 * _rage())))
	t.tween_callback(func() -> void:
		$AnimatedSprite2D.play("idle")
		busy = false)

func _leap(p: Node2D) -> void:
	busy = true
	var target := clampf(p.global_position.x, left_limit, right_limit)
	var t := _flash()
	t.tween_callback(func() -> void: $AnimatedSprite2D.play("jump"))
	t.tween_property(self, "position:x", target, 0.7)
	var spr: Node2D = $AnimatedSprite2D
	var base_y := spr.position.y
	var up := create_tween()
	up.tween_interval(0.36)
	up.tween_property(spr, "position:y", base_y - 80.0, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	up.tween_property(spr, "position:y", base_y, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	up.tween_callback(_land)

func _land() -> void:
	$AnimatedSprite2D.play("idle")
	busy = false
	AudioManager.play_sfx("stomp")
	var camera := get_viewport().get_camera_2d()
	if camera and camera.has_method("shake"):
		camera.shake(4.0, 0.3)
	if _rage() > 0.45:   # hurt: shadow orbs fly out both ways when he lands
		for dir in [-1.0, 1.0]:
			_orb(Vector2(dir * 150.0, -240.0))

func _throw(p: Node2D) -> void:
	busy = true
	var t := _flash()
	t.tween_callback(func() -> void:
		var n := 3 if _rage() < 0.5 else 4
		for i in n:
			_orb(Vector2((p.global_position.x - global_position.x) / (0.8 + i * 0.25), -220.0 + i * 40.0))
		AudioManager.play_sfx("hurt"))
	t.tween_interval(0.4)
	t.tween_callback(func() -> void: busy = false)

func _orb(v: Vector2) -> void:
	var ball := BALL.instantiate()
	ball.modulate = Color(0.6, 0.3, 1.0)
	ball.position = position + Vector2(0, -40)
	ball.velocity = v
	get_parent().add_child(ball)

func _on_damaged() -> void:
	super()
	%HealthBar.value = hp

func _die() -> void:
	%HealthBar.value = 0
	super()
	$BossBar.hide()
	AudioManager.play_sfx("powerup")
	Engine.time_scale = 0.35
	var film := get_tree().create_tween().set_ignore_time_scale()
	film.tween_interval(1.4)
	film.tween_callback(LevelManager.boss_defeated)
