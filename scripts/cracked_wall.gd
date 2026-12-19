extends StaticBody2D
# Cracked wall: hit it 3 times (sword, arrow, hammer, stomp-proof) and it crumbles, opening a tunnel.
var hp := 3
var last_hit := -1000

func _ready() -> void:
	if LevelManager.is_shortcut_open(self):
		_crumble(false)

func hurt() -> void:
	if hp <= 0 or Time.get_ticks_msec() - last_hit < 300:   # one hit per swing
		return
	last_hit = Time.get_ticks_msec()
	hp -= 1
	AudioManager.play_sfx("stomp")
	_dust(Vector2(8, -16))
	var t := create_tween()
	t.tween_property($Sprite2D, "position:x", 9.5, 0.04)
	t.tween_property($Sprite2D, "position:x", 8.0, 0.04)
	if hp == 1:
		$Sprite2D.frame = 1
	if hp <= 0:
		_crumble(true)

func _crumble(fx: bool) -> void:
	hp = 0
	$Sprite2D.frame = 2
	$CollisionShape2D.set_deferred("disabled", true)
	$Hitbox.set_deferred("monitorable", false)
	LevelManager.open_shortcut(self)
	if fx:
		_dust(Vector2(8, -12))
		AudioManager.play_sfx("powerup")
		var cam := get_viewport().get_camera_2d()
		if cam and cam.has_method("shake"):
			cam.shake(3.0, 0.25)
		_tip("A secret tunnel! This shortcut stays open.")

func _tip(text: String) -> void:
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text(text, self)
	get_tree().create_timer(2.2).timeout.connect(sky.hide_text.bind(self))

func _dust(at: Vector2, col := Color(0.6, 0.58, 0.7)) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 24
	p.spread = 180.0
	p.gravity = Vector2(0, 200)
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 90.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = col
	add_child(p)
	p.emitting = true
