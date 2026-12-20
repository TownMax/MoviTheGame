extends EnemyBase
# THE PUPPET KING - a golden royal statue moved by Lord Shade's purple strings.
# He can't be hurt while the strings hold. Each string ends in a Shade crystal (on the perches):
# break one and the King collapses, dazed, for a few seconds - hit him then!
# When all three strings are cut, he stays vulnerable. Breaking him cuts one of Shade's links.
# Attacks: Sceptre Slam (shockwaves), Falling Stones, Royal Orbs, Puppet Leap.
@export var left_limit := 0.0
@export var right_limit := 400.0
const WAVE := preload("res://scenes/shockwave.tscn")
const STONE := preload("res://scenes/falling_stone.tscn")
const ORB := preload("res://scenes/arrow.tscn")
const ORB_TEX := preload("res://assets/sprites/candle_wisp.png")
const MAX_HP := 14
var busy := false
var stunned := false
var attack_timer := 2.0
var ground_y := 0.0
var last := ""
var strings: Array = []   # [crystal, Line2D]
@onready var spr: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	hp = MAX_HP
	super()
	ground_y = position.y
	%HealthBar.max_value = MAX_HP
	%HealthBar.value = hp
	await get_tree().process_frame
	for c in get_tree().get_nodes_in_group("shade_crystal"):
		if c.link < 0:
			var line := Line2D.new()
			line.width = 1.5
			line.default_color = Color(0.8, 0.45, 1.0, 0.8)
			line.z_index = 1   # in front of the backdrop
			get_parent().add_child(line)
			strings.append([c, line])
			c.broken.connect(_on_string_cut.bind(line))

func _player() -> Node2D:
	return (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D

func strings_left() -> int:
	return strings.filter(func(s): return is_instance_valid(s[0]) and not s[0].dead).size()

func spd() -> float:
	return 1.2 + 0.15 * (3 - strings_left())   # Frostpeak hard mode

func _process(_delta: float) -> void:
	for s in strings:
		if is_instance_valid(s[0]) and is_instance_valid(s[1]):
			s[1].points = PackedVector2Array([global_position + Vector2(0, -60), s[0].global_position + Vector2(0, -9)])

# He hurts on touch, unless you're stomping him while he's dazed.
func _on_hitbox_body_entered(body: Node2D) -> void:
	if dead or not body.has_method("die"):
		return
	if stunned and _is_stomping(body):
		_stomped(body)
	elif not stunned:
		body.die()

func _physics_process(delta: float) -> void:
	if dead or busy or stunned:
		return
	var p := _player()
	if p == null:
		return
	spr.flip_h = p.global_position.x < global_position.x
	spr.frame = 0
	attack_timer -= delta * spd()
	if attack_timer <= 0.0:
		attack_timer = 1.7
		var options := ["slam", "stones", "orbs", "leap"]
		options.erase(last)
		_attack(options[randi() % options.size()])

func _warn(time: float) -> Tween:
	var t := create_tween()
	t.tween_property(self, "modulate", Color(1.5, 1.0, 1.8), time / 2.0)
	t.tween_property(self, "modulate", Color.WHITE, time / 2.0)
	return t

func _attack(kind: String) -> void:
	busy = true
	last = kind
	var w := 0.8 / spd()
	var p := _player()
	match kind:
		"slam":
			spr.frame = 1
			var t := _warn(w)
			t.tween_callback(func() -> void:
				spr.frame = 0
				_shake(6.0)
				AudioManager.play_sfx("stomp")
				for d in [-1.0, 1.0]:
					var wv := WAVE.instantiate()
					wv.direction = d
					wv.speed = 140.0 * spd()
					wv.position = Vector2(position.x + d * 22.0, ground_y)
					get_parent().add_child(wv))
			t.tween_interval(0.7)
			t.tween_callback(func() -> void: busy = false)
		"stones":
			spr.frame = 1
			var t := _warn(w)
			t.tween_callback(func() -> void:
				_shake(4.0)
				var px := p.global_position.x if p else position.x
				for off in [0.0, -70.0, 70.0, randf_range(-140.0, 140.0)]:
					var s := STONE.instantiate()
					s.ground_y = ground_y
					s.position = Vector2(clampf(px + off, left_limit, right_limit), ground_y - 180.0)
					get_parent().add_child(s)
				spr.frame = 0)
			t.tween_interval(1.0)
			t.tween_callback(func() -> void: busy = false)
		"orbs":
			var t := _warn(w)
			t.tween_callback(func() -> void:
				var from := global_position + Vector2(0, -50)
				var aim := ((p.global_position if p else from + Vector2.LEFT) - from).normalized()
				for a in [-0.25, 0.0, 0.25]:
					var o := ORB.instantiate()
					o.dir = aim.rotated(a)
					o.speed = 105.0 * spd()
					o.position = from
					get_parent().add_child(o)
					var sp: Sprite2D = o.get_node("Sprite2D")
					var at := AtlasTexture.new()
					at.atlas = ORB_TEX
					at.region = Rect2(0, 0, 16, 16)
					sp.texture = at
				AudioManager.play_sfx("slash"))
			t.tween_interval(0.6)
			t.tween_callback(func() -> void: busy = false)
		"leap":
			var t := _warn(w)
			var tx := clampf(p.global_position.x if p else position.x, left_limit, right_limit)
			t.tween_property(self, "position", Vector2(lerpf(position.x, tx, 0.6), ground_y - 70.0), 0.4 / spd()).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			t.tween_property(self, "position:y", ground_y, 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			t.tween_callback(func() -> void:
				_shake(5.0)
				AudioManager.play_sfx("stomp"))
			t.tween_interval(0.5)
			t.tween_callback(func() -> void: busy = false)

func _on_string_cut(line: Line2D) -> void:
	if is_instance_valid(line):
		line.queue_free()
	if dead:
		return
	_say("The string snaps! The King collapses - hit him now!" if strings_left() > 0 else "All strings cut! He can't defend himself anymore!")
	if strings_left() > 0:
		_daze(4.5)
	else:
		_daze(99999.0)

func _daze(time: float) -> void:
	stunned = true
	busy = true
	spr.frame = 2
	$Dizzy.emitting = true
	get_tree().create_timer(time).timeout.connect(func() -> void:
		if dead:
			return
		stunned = false
		busy = false
		$Dizzy.emitting = false)

func hurt() -> void:
	if dead or invulnerable:
		return
	if not stunned:
		AudioManager.play_sfx("tap")   # CLANG - solid gold
		_say("He's held up by the purple strings! Break a crystal first!")
		return
	super()
	%HealthBar.value = hp
	if not dead and strings_left() > 0 and hp <= MAX_HP - 3 * (3 - strings_left()):
		stunned = false   # took this string's share of damage: he gets back up
		busy = false
		$Dizzy.emitting = false

func _shake(s: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(s, 0.3)

var _said := {}
func _say(text: String) -> void:
	if _said.get(text, 0.0) > Time.get_ticks_msec() / 1000.0:
		return
	_said[text] = Time.get_ticks_msec() / 1000.0 + 4.0
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text(text, self)
	get_tree().create_timer(2.2).timeout.connect(sky.hide_text.bind(self))

func _die() -> void:
	dead = true
	busy = true
	%HealthBar.value = 0
	$BossBar.hide()
	$Hitbox.set_deferred("monitoring", false)
	$Dizzy.emitting = false
	spr.frame = 2
	for n in get_parent().get_children():
		if n.get_script() and String(n.get_script().resource_path).get_file() in ["shockwave.gd", "falling_stone.gd"]:
			n.queue_free()
	var magic := CPUParticles2D.new()
	magic.position = Vector2(0, -40)
	magic.amount = 80
	magic.lifetime = 1.8
	magic.one_shot = true
	magic.explosiveness = 0.5
	magic.direction = Vector2.UP
	magic.spread = 30.0
	magic.gravity = Vector2(0, -90)
	magic.initial_velocity_max = 110.0
	magic.scale_amount_max = 3.0
	magic.color = Color(0.75, 0.4, 1.0)
	add_child(magic)
	magic.emitting = true
	_shake(7.0)
	AudioManager.play_sfx("powerup")
	Engine.time_scale = 0.4
	var film := get_tree().create_tween().set_ignore_time_scale()
	film.tween_interval(1.8)
	film.tween_callback(LevelManager.boss_defeated)
