extends EnemyBase
# KRISHKU, THE WORLD CONQUEROR - final boss of the Greenlands.
# Attacks: lava balls, lava geysers under Movi, minions, bat swarms, charges.
# It WATCHES how you play (distance, time in the air, which attacks hurt you)
# and changes strategy every few seconds. It drops 3 apples now and then:
# each apple it eats heals it 15% (45% for all three) - grab them first!
@export var left_limit := 0.0
@export var right_limit := 400.0
const BALL := preload("res://scenes/slime_ball.tscn")
const LAVA_BALL := preload("res://assets/sprites/lava_ball.png")
const GEYSER := preload("res://scenes/geyser.tscn")
const APPLE := preload("res://scenes/heart_pickup.tscn")
const MINIONS := [preload("res://scenes/bomber.tscn"), preload("res://scenes/beetle.tscn"), preload("res://scenes/brute.tscn")]
const BAT := preload("res://scenes/bat.tscn")
const MAX_HP := 20

var weights := {"lava_ball": 1.0, "geyser": 1.0, "minions": 1.0, "bats": 1.0, "charge": 1.0}
var strategy := "probe"
var attack_timer := 2.0
var adapt_timer := 0.0
var apple_timer := 18.0
var busy := false
var target_x := 0.0
# what it has learned about the player
var dist_sum := 0.0
var air_time := 0.0
var samples := 0.0
var last_attack := ""
var lives_before := 0

func _ready() -> void:
	hp = MAX_HP
	super()
	%HealthBar.max_value = MAX_HP
	%HealthBar.value = hp
	target_x = position.x

func _player() -> Node2D:
	return (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D

func _physics_process(delta: float) -> void:
	if dead:
		return
	var p := _player()
	if p == null:
		return
	# --- watch the player ---
	samples += delta
	dist_sum += absf(p.global_position.x - global_position.x) * delta
	if not p.is_on_floor():
		air_time += delta
	adapt_timer += delta
	if adapt_timer > 7.0:
		_adapt()
	# --- apples ---
	apple_timer -= delta
	if apple_timer <= 0.0:
		apple_timer = 24.0 if hp > MAX_HP / 2 else 18.0
		_drop_apples()
	var apples := get_tree().get_nodes_in_group("boss_apple")
	if not apples.is_empty() and not busy:   # go and eat them
		var a: Node2D = apples[0]
		target_x = a.global_position.x
		if absf(a.global_position.x - global_position.x) < 26.0 and absf(a.global_position.y - global_position.y) < 70.0:
			a.queue_free()
			hp = mini(MAX_HP, hp + int(round(MAX_HP * 0.15)))
			%HealthBar.value = hp
			modulate = Color(0.6, 2.0, 0.6)
			create_tween().tween_property(self, "modulate", Color.WHITE, 0.5)
			AudioManager.play_sfx("powerup")
	elif not busy:
		# keep a distance that suits the current strategy
		var want := 150.0 if strategy == "pressure_far" else 60.0
		var side := 1.0 if global_position.x > p.global_position.x else -1.0
		target_x = clampf(p.global_position.x + side * want, left_limit, right_limit)
	if not busy:
		var speed := 45.0 if hp > MAX_HP / 2 else 70.0
		position.x = move_toward(position.x, target_x, speed * delta)
		$AnimatedSprite2D.flip_h = p.global_position.x < global_position.x
	# --- attacks ---
	attack_timer -= delta
	if attack_timer <= 0.0 and not busy:
		attack_timer = (2.2 if hp > MAX_HP / 2 else 1.5) + randf() * 0.6
		_check_last_attack()
		_attack(_pick())

func _pick() -> String:
	var total := 0.0
	for k in weights:
		total += weights[k]
	var r := randf() * total
	for k in weights:
		r -= weights[k]
		if r <= 0.0:
			return k
	return "lava_ball"

# Learn: did the last attack cost Movi a heart? Do it more. Dodged? Do it less.
func _check_last_attack() -> void:
	if last_attack == "":
		return
	if LevelManager.lives < lives_before:
		weights[last_attack] = minf(weights[last_attack] * 1.35, 4.0)
	else:
		weights[last_attack] = maxf(weights[last_attack] * 0.8, 0.3)

# Read the player's style and switch strategy.
func _adapt() -> void:
	var avg := dist_sum / maxf(samples, 0.01)
	var air := air_time / maxf(samples, 0.01)
	var new := "probe"
	if air > 0.45:
		new = "anti_air"        # jumping a lot / on platforms
		weights["bats"] += 0.8
		weights["geyser"] += 0.6
	elif avg > 140.0:
		new = "pressure_far"    # keeping away
		weights["lava_ball"] += 0.8
		weights["charge"] += 0.8
	else:
		new = "crowd"           # fighting up close
		weights["minions"] += 0.8
		weights["geyser"] += 0.4
	dist_sum = 0.0
	air_time = 0.0
	samples = 0.0
	adapt_timer = 0.0
	if new != strategy:
		strategy = new
		_announce({"anti_air": "Krishku adapts: no more hiding in the air!", "pressure_far": "Krishku adapts: you can't run forever!", "crowd": "Krishku adapts: calling the alliance!"}.get(new, ""))

func _announce(text: String) -> void:
	if text == "":
		return
	modulate = Color(2, 0.5, 0.5)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.6)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(3.0, 0.4)
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text(text, self)
	get_tree().create_timer(2.2).timeout.connect(sky.hide_text.bind(self))

func _attack(kind: String) -> void:
	last_attack = kind
	lives_before = LevelManager.lives
	var p := _player()
	match kind:
		"lava_ball":
			var n := 2 if hp > MAX_HP / 2 else 4
			for i in n:
				var b := BALL.instantiate()
				var spr: Sprite2D = b.get_node("Sprite2D")
				var at := AtlasTexture.new()
				at.atlas = LAVA_BALL
				at.region = Rect2(24 * (i % 2), 0, 24, 24)
				spr.texture = at
				spr.scale = Vector2(0.5, 0.5)
				b.position = position + Vector2(0, -80)
				var dx: float = p.global_position.x - global_position.x + (i - n / 2.0) * 22.0
				b.velocity = Vector2(dx / (1.0 + i * 0.15), -260.0)
				get_parent().add_child(b)
			AudioManager.play_sfx("jump")
		"geyser":
			for i in (1 if hp > MAX_HP / 2 else 3):
				var g := GEYSER.instantiate()
				g.one_shot = true
				g.height = 90.0
				g.position = Vector2(p.global_position.x + (i - 1) * 40.0, 16)
				get_parent().add_child(g)
		"minions":
			for i in 2:
				var m: Node2D = MINIONS[randi() % MINIONS.size()].instantiate()
				m.position = position + Vector2((i * 2 - 1) * 40.0, 0)
				m.scale = Vector2(0.8, 0.8)
				get_parent().add_child.call_deferred(m)
		"bats":
			for i in 4:
				var bt := BAT.instantiate()
				bt.chase = true
				bt.position = position + Vector2(randf_range(-50, 50), -100 - i * 10)
				get_parent().add_child.call_deferred(bt)
			AudioManager.play_sfx("hurt")
		"charge":
			busy = true
			var dir := 1.0 if p.global_position.x > global_position.x else -1.0
			var to := clampf(global_position.x + dir * 220.0, left_limit, right_limit)
			var t := create_tween()
			t.tween_property(self, "modulate", Color(2, 0.4, 0.4), 0.4)
			t.tween_property(self, "position:x", to, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(self, "modulate", Color.WHITE, 0.2)
			t.tween_callback(func() -> void: busy = false)

func _drop_apples() -> void:
	for i in 3:
		var a := APPLE.instantiate()
		a.add_to_group("boss_apple")
		a.position = Vector2(randf_range(left_limit + 20, right_limit - 20), -40)
		get_parent().add_child.call_deferred(a)
	_announce("Krishku drops apples - grab them before he eats them!")

func _on_damaged() -> void:
	super()
	%HealthBar.value = hp

func _die() -> void:
	%HealthBar.value = 0
	super()
	$BossBar.hide()
	for a in get_tree().get_nodes_in_group("boss_apple"):
		a.queue_free()
	AudioManager.play_sfx("powerup")
	Engine.time_scale = 0.35
	var film := get_tree().create_tween().set_ignore_time_scale()
	film.tween_interval(1.6)
	film.tween_callback(LevelManager.boss_defeated)
