extends PhaseBoss
# THE HOLLOW HERO (boss of level 60): Lord Shade's shadow copy of Movi.
# P1 sword lunge + jump slash. P2 dash, fire burst and glide dive.
# P3 a shadow echo replays his dash. Every move shows a purple glint first.
const DARK := Color(0.42, 0.26, 0.62)
var echo: Node2D

func _ready() -> void:
	max_hp = 30
	t1 = 20
	t2 = 10
	reward = 100
	super()
	$AnimatedSprite2D.self_modulate = DARK
	$AnimatedSprite2D.play("idle")

func _process(_delta: float) -> void:
	var p := _player()
	if p and not busy:
		$AnimatedSprite2D.flip_h = p.global_position.x < global_position.x

func attacks() -> Array:
	match phase:
		1: return ["lunge", "slash"]
		2: return ["dash", "burst", "dive", "lunge"]
		_: return ["echo", "dash", "burst", "double"]

func _lunge(speed: float, pose := 0.85) -> void:
	var dir := -1.0 if px() < position.x else 1.0
	var to := position.x + dir * 12.0 * 16.0
	_marker(position.x, to, pose, Color(0.75, 0.4, 1.0, 0.7))
	_flash(pose, Color(1, 0.6, 1))
	await _wait(pose)
	$AnimatedSprite2D.play("run")
	AudioManager.play_sfx("jump")
	await _dash_to(to, speed)
	$AnimatedSprite2D.play("idle")

func _leap_to(x: float, h := 80.0, t := 0.7) -> void:
	x = clampf(x, left_limit, right_limit)
	$AnimatedSprite2D.play("jump")
	var spr: Node2D = $AnimatedSprite2D
	var base_y := spr.position.y
	create_tween().tween_property(self, "position:x", x, t)
	var up := create_tween()
	up.tween_property(spr, "position:y", base_y - h, t / 2.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	up.tween_property(spr, "position:y", base_y, t / 2.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await up.finished
	$AnimatedSprite2D.play("idle")
	_shake(4.0, 0.3)
	AudioManager.play_sfx("stomp")

func run_attack(n: String) -> void:
	match n:
		"lunge":
			await _lunge(210.0)
			await _wait(2.0)
		"slash":   # jump slash: an overhead marker shows where he lands
			var x := px()
			_marker(x - 20.0, x + 20.0, 0.9, Color(1, 0.5, 1, 0.8))
			await _wait(0.9)
			await _leap_to(x)
			_hazard(Rect2(position.x - 28.0, floor_y - 16.0, 56.0, 16.0), 0.25, Color(0.6, 0.3, 0.9, 0.6))
			await _wait(2.0)
		"dash":
			await _lunge(235.0, 0.8)
			await _wait(2.2)
		"burst":   # fire burst: 3 shadow bolts
			_flash(0.9, Color(1, 0.5, 0.3))
			await _wait(0.9)
			var dir := -1.0 if px() < position.x else 1.0
			for i in 3:
				_arrow(Vector2(position.x + dir * 16.0, floor_y - 10.0 - i * 14.0), Vector2(dir, 0), 200.0)
			await _wait(2.2)
		"dive":   # glide dive: a shadow on the floor shows where he comes down
			var x := px()
			_marker(x - 24.0, x + 24.0, 1.0, Color(0.2, 0.1, 0.3, 0.8))
			await _wait(1.0)
			await _leap_to(x, 140.0, 0.9)
			_hazard(Rect2(position.x - 32.0, floor_y - 18.0, 64.0, 18.0), 0.25, Color(0.6, 0.3, 0.9, 0.6))
			await _wait(2.2)
		"echo":   # a shadow copy replays a dash, then fades - the real one waits
			if is_instance_valid(echo):
				await _wait(0.5)
				return
			var x := clampf(px() + (120.0 if randf() < 0.5 else -120.0), left_limit, right_limit)
			_marker(x - 16.0, x + 16.0, 1.0, Color(0.75, 0.4, 1.0, 0.8))
			await _wait(1.0)
			echo = $AnimatedSprite2D.duplicate()
			echo.self_modulate = Color(0.6, 0.4, 0.9, 0.6)
			get_parent().add_child(echo)
			echo.position = Vector2(x, floor_y + $AnimatedSprite2D.position.y)
			var dir := -1.0 if px() < x else 1.0
			var h := _hazard(Rect2(x - 14.0, floor_y - 44.0, 28.0, 44.0), 0.0, Color(0, 0, 0, 0))
			var t := create_tween().set_parallel()
			t.tween_property(echo, "position:x", x + dir * 180.0, 0.9)
			t.tween_property(h, "position:x", x - 14.0 + dir * 180.0, 0.9)
			await t.finished
			h.queue_free()
			create_tween().tween_property(echo, "modulate:a", 0.0, 0.4)
			get_tree().create_timer(0.5).timeout.connect(echo.queue_free)
			await _wait(1.5)
		"double":
			await _lunge(220.0, 0.8)
			await _wait(1.3)
			await _lunge(220.0, 0.7)
			await _wait(2.5)

func on_phase(p: int) -> void:
	if p == 2:
		_tip("He fights like you now... dash, fire, glide!", 2.2)
	elif p == 3:
		_tip("Shadow echoes! Watch the marks on the ground.", 2.2)
