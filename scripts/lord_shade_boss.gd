extends PhaseBoss
# BOSS 90 - LORD SHADE. Stage I: shadow lunges + string rain.
# Stage II: binding web (3 relay crystals, one by one, the team helps) + crossfire.
# Stage III: eclipse (darkness - Pip's lantern shows the safe lanes) + last command.
# At 0 HP the team finale: break the final anchor and the Sun Crystal does the rest.
var base_y := 0.0
var final_stage := false

func _ready() -> void:
	max_hp = 48
	t1 = 32
	t2 = 16
	reward = 200
	super()
	base_y = $AnimatedSprite2D.position.y

func _process(_delta: float) -> void:   # he floats
	$AnimatedSprite2D.position.y = base_y + sin(Time.get_ticks_msec() / 400.0) * 4.0
	var p := _player()
	if p and not busy:
		$AnimatedSprite2D.flip_h = p.global_position.x > global_position.x

func attacks() -> Array:
	match phase:
		1: return ["lunge", "rain"]
		2: return ["crossfire", "lunge", "rain"]
		_: return ["eclipse", "last", "rain", "lunge"]

func _lunge(speed := 250.0) -> void:
	var dir := -1.0 if px() < position.x else 1.0
	var to := position.x + dir * 14.0 * 16.0
	_marker(position.x, to, 0.85, Color(0.7, 0.35, 1.0, 0.7))
	$AnimatedSprite2D.frame = 1
	_flash(0.85, Color(1, 0.6, 1))
	await _wait(0.85)
	AudioManager.play_sfx("jump")
	await _dash_to(to, speed)
	$AnimatedSprite2D.frame = 0

func _rain(n := 4) -> void:   # falling string-bolts; two neighbouring lanes always stay safe
	var lane := 40.0
	var count := int((right_limit - left_limit) / lane)
	var safe := randi() % maxi(1, count - 1)
	var picks: Array = []
	var start := randi() % 2
	for i in range(start, count, 2):
		if i != safe and i != safe + 1:
			picks.append(left_limit + i * lane + lane / 2.0)
	picks.shuffle()
	picks = picks.slice(0, n)
	for x in picks:
		_marker(x - 12.0, x + 12.0, 0.9, Color(0.75, 0.4, 1.0, 0.85))
	await _wait(0.9)
	for x in picks:
		_bolt(x)

func run_attack(n: String) -> void:
	match n:
		"lunge":
			await _lunge()
			await _wait(2.0)
		"rain":
			await _rain()
			await _wait(2.1)
		"crossfire":
			var dir := -1.0 if px() < position.x else 1.0
			_marker(position.x, position.x + dir * 300.0, 0.75, Color(0.75, 0.4, 1.0, 0.7), floor_y - 7.0, 3.0)
			await _wait(0.75)
			for i in 3:
				_arrow(Vector2(position.x + dir * 20.0, floor_y - 10.0), Vector2(dir, 0), 230.0)
				await _wait(0.3)
			await _wait(0.5)
			await _lunge(240.0)
			await _wait(2.3)
		"eclipse":
			_tip("Pip: Stay in the light! The gold lanes are safe!", 2.0)
			var dark := CanvasModulate.new()
			dark.color = Color.WHITE
			get_parent().add_child(dark)
			var p := _player()
			var lamp := PointLight2D.new()
			lamp.texture = preload("res://scripts/dark_zone.gd").glow()
			lamp.texture_scale = 2.0
			lamp.color = Color(1, 0.9, 0.6)
			lamp.energy = 1.3
			if p:
				p.add_child(lamp)
			create_tween().tween_property(dark, "color", Color(0.08, 0.06, 0.12), 0.4)
			var safe_x := clampf(px() + randf_range(-80.0, 80.0), left_limit + 40.0, right_limit - 40.0)
			_marker(safe_x - 32.0, safe_x + 32.0, 3.0, Color(1, 0.85, 0.3, 0.9))
			await _wait(3.0)
			for k in 2:
				var x0 := left_limit
				_hazard(Rect2(x0, floor_y - 30.0, safe_x - 32.0 - x0, 30.0), 0.35, Color(0.5, 0.2, 0.7, 0.8))
				_hazard(Rect2(safe_x + 32.0, floor_y - 30.0, right_limit - safe_x - 32.0, 30.0), 0.35, Color(0.5, 0.2, 0.7, 0.8))
				_shake(3.0, 0.2)
				await _wait(0.8)
			create_tween().tween_property(dark, "color", Color.WHITE, 0.5)
			await _wait(0.5)
			dark.queue_free()
			if is_instance_valid(lamp):
				lamp.queue_free()
			await _wait(2.0)
		"last":
			await _lunge(260.0)
			await _wait(1.3)
			await _lunge(260.0)
			await _rain(3)
			await _wait(3.0)

func on_phase(p: int) -> void:
	if p == 2 and points.size() >= 3:
		_tip("Shade: My web holds this whole forest!", 2.2)
		var lines := ["Zara: Cable cut! Two more!", "DZ: Binding burned! One left!", "Lira: I'll hold the shield - strike him NOW!"]
		await _crystals([points[0], points[1], points[2]], true, func(i: int) -> void: _tip(lines[i], 2.4))
	elif p == 3:
		_tip("Shade: Then I will put out the light myself!", 2.2)

func _die() -> void:   # 0 HP: no more attacks - the team finale
	if final_stage:
		return
	final_stage = true
	dead = true
	%HealthBar.value = 0
	$BossBar.hide()
	$Hitbox.set_deferred("monitoring", false)
	$AnimatedSprite2D.frame = 0
	create_tween().tween_property($AnimatedSprite2D, "self_modulate", Color(0.6, 0.55, 0.7), 0.8)
	_tip("Lira: Everyone, hold the strings! " + "Strike the final anchor!", 3.0)
	var c := CRYSTAL.instantiate()
	c.link = -1
	c.position = points[3] if points.size() >= 4 else Vector2((left_limit + right_limit) / 2.0, floor_y)
	c.scale = Vector2(1.6, 1.6)
	get_parent().add_child(c)
	await c.broken
	_tip("Pip: LIGHT IS ON!", 2.0)
	var burst := CPUParticles2D.new()
	burst.one_shot = true
	burst.explosiveness = 0.8
	burst.amount = 120
	burst.spread = 180.0
	burst.initial_velocity_min = 80.0
	burst.initial_velocity_max = 220.0
	burst.scale_amount_max = 4.0
	burst.color = Color(1, 0.9, 0.5)
	burst.position = c.position
	get_parent().add_child(burst)
	burst.emitting = true
	_shake(6.0, 1.0)
	_reward()
	AudioManager.play_sfx("powerup")
	Engine.time_scale = 0.35
	var film := get_tree().create_tween().set_ignore_time_scale()
	film.tween_interval(1.8)
	film.tween_callback(LevelManager.boss_defeated)
