extends EnemyBase
# TOAD BARON (boss of level 20): leaps at Movi, puffs poison gas that releases slimes.
@export var left_limit := 0.0
@export var right_limit := 400.0
const GAS := preload("res://scenes/gas_cloud.tscn")
const SLIME := preload("res://scenes/slime.tscn")
const BALL := preload("res://scenes/slime_ball.tscn")
var leap_timer := 1.5
var gas_timer := 3.0
var busy := false
var puffs := 0

func _ready() -> void:
	hp = 8
	super()
	%HealthBar.max_value = hp
	%HealthBar.value = hp

func _player() -> Node2D:
	return get_tree().current_scene.get_node_or_null("Player") as Node2D

func _physics_process(delta: float) -> void:
	if dead or busy:
		return
	var p := _player()
	if p:
		$AnimatedSprite2D.flip_h = p.global_position.x < global_position.x
	leap_timer -= delta
	gas_timer -= delta
	if leap_timer <= 0.0 and p:
		leap_timer = 2.1 - (8 - hp) * 0.15
		_leap(clampf(p.global_position.x, left_limit, right_limit))
	elif gas_timer <= 0.0:
		gas_timer = 2.8 - (8 - hp) * 0.2
		_puff()

func _leap(target_x: float) -> void:
	busy = true
	$AnimatedSprite2D.frame = 0
	var t := create_tween()
	t.tween_property(self, "position:x", target_x, 0.7)
	var up := create_tween()
	up.tween_property($AnimatedSprite2D, "position:y", $AnimatedSprite2D.position.y - 70.0, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	up.tween_property($AnimatedSprite2D, "position:y", $AnimatedSprite2D.position.y, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	up.tween_callback(_land)

func _land() -> void:
	busy = false
	var p := _player()
	if p:   # spits two blobs every landing
		for i in 2:
			var ball := BALL.instantiate()
			ball.modulate = Color(0.8, 0.55, 1)
			ball.position = position + Vector2(0, -50)
			ball.velocity = Vector2((p.global_position.x - global_position.x) / (0.9 + i * 0.3), -230.0 + i * 50.0)
			get_parent().add_child(ball)
	AudioManager.play_sfx("stomp")
	var camera := get_viewport().get_camera_2d()
	if camera and camera.has_method("shake"):
		camera.shake(4.0, 0.3)

func _puff() -> void:
	$AnimatedSprite2D.frame = 1
	puffs += 1
	for i in 3:
		var gas := GAS.instantiate()
		gas.life = 3.0
		gas.position = position + Vector2((i - 1) * 34, -20)
		get_parent().add_child.call_deferred(gas)
	if puffs % 2 == 0:   # the gas spits out a slime
		var s := SLIME.instantiate()
		s.position = position + Vector2(-40 if randf() < 0.5 else 40, -11)
		get_parent().add_child.call_deferred(s)
	AudioManager.play_sfx("hurt")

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
