extends StaticBody2D
# "?" box: hit it 3 times (bump from below or any weapon). Every hit shakes and
# flashes it; the third hit bursts it into a coin prize.
@export var hits_needed := 3
@export var min_coins := 10
@export var max_coins := 30
var hits := 0
var cooldown := 0.0
var opened := false

func _ready() -> void:
	$Bump.body_entered.connect(_on_bump)
	# gentle float so players see it's special
	var bob := create_tween().set_loops()
	bob.tween_property($Sprite2D, "offset:y", -1.5, 0.7).set_trans(Tween.TRANS_SINE)
	bob.tween_property($Sprite2D, "offset:y", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	var sparkle := CPUParticles2D.new()
	sparkle.amount = 3
	sparkle.lifetime = 1.2
	sparkle.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	sparkle.emission_rect_extents = Vector2(9, 9)
	sparkle.gravity = Vector2(0, -10)
	sparkle.initial_velocity_max = 4.0
	sparkle.scale_amount_min = 1.0
	sparkle.scale_amount_max = 2.0
	sparkle.color = Color(1, 0.95, 0.6, 0.9)
	sparkle.name = "Sparkle"
	add_child(sparkle)

func _process(delta: float) -> void:
	cooldown -= delta

func _on_bump(body: Node2D) -> void:
	if body.has_method("die") and body.velocity.y <= 0.0:
		hurt()

func hurt() -> void:
	if opened or cooldown > 0.0:
		return
	cooldown = 0.18
	hits += 1
	AudioManager.play_sfx("tap")
	var spr: Sprite2D = $Sprite2D
	var t := create_tween()
	t.tween_property(spr, "modulate", Color(2.2, 2.2, 2.2), 0.04)          # white flash
	t.parallel().tween_property(spr, "position", Vector2(0, -7), 0.06)      # pops up
	t.parallel().tween_property(spr, "scale", Vector2(1.3, 0.75), 0.06)     # squash
	for i in 4:                                                           # shake + wobble
		t.tween_property(spr, "position", Vector2(3, -4), 0.03)
		t.parallel().tween_property(spr, "rotation", 0.15, 0.03)
		t.tween_property(spr, "position", Vector2(-3, -2), 0.03)
		t.parallel().tween_property(spr, "rotation", -0.15, 0.03)
	t.tween_property(spr, "rotation", 0.0, 0.03)
	t.tween_property(spr, "position", Vector2.ZERO, 0.03)
	t.parallel().tween_property(spr, "scale", Vector2.ONE, 0.08)
	t.parallel().tween_property(spr, "modulate", Color.WHITE, 0.08)
	_puff(Color(1, 0.85, 0.3), 6, 60.0)
	if hits >= hits_needed:
		t.tween_callback(_burst)

func _burst() -> void:
	opened = true
	var prize := randi_range(min_coins, max_coins)
	SaveData.total_coins += prize
	SaveData.save_game()
	AudioManager.play_sfx("coin")
	AudioManager.play_sfx("stomp")
	var coin := AtlasTexture.new()
	coin.atlas = load("res://assets/sprites/coin.png")
	coin.region = Rect2(0, 0, 16, 16)
	_puff(Color.WHITE, 14, 150.0, coin)
	_puff(Color(0.7, 0.45, 0.2), 16, 130.0)      # wooden bits
	$Sprite2D.hide()
	$Sparkle.emitting = false
	$CollisionShape2D.set_deferred("disabled", true)
	var label := Label.new()
	label.text = "+%d coins" % prize
	label.theme_type_variation = &"LightLabel"
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1, 0.86, 0.35))
	label.position = Vector2(-28, -30)
	label.scale = Vector2(0.6, 0.6)
	add_child(label)
	var f := create_tween().set_parallel()
	f.tween_property(label, "position:y", -60.0, 1.0)
	f.tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.6)

func _puff(color: Color, amount: int, speed: float, tex: Texture2D = null) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.8
	p.spread = 180.0
	p.direction = Vector2.UP
	p.gravity = Vector2(0, 400)
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.scale_amount_min = 1.5 if tex == null else 0.5
	p.scale_amount_max = 3.0 if tex == null else 0.8
	p.color = color
	p.texture = tex
	add_child(p)
	p.emitting = true
