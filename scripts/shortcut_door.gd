extends StaticBody2D
# One-way shortcut door: locked from this side. Reach the far side (the Opener zone) and it swings
# open behind you - after a death you can take the short way.
@export var opener_x := 296.0   # where the far-side trigger is, from the door

func _ready() -> void:
	$Opener/CollisionShape2D.position.x = opener_x
	if LevelManager.is_shortcut_open(self):
		_open(false)
	else:
		$Opener.body_entered.connect(func(b: Node2D) -> void:
			if b.has_method("die") and $Sprite2D.frame == 0:
				_open(true))

func _open(fx: bool) -> void:
	$Sprite2D.frame = 1
	$CollisionShape2D.set_deferred("disabled", true)
	LevelManager.open_shortcut(self)
	if fx:
		AudioManager.play_sfx("powerup")
		_tip("Click! A shortcut door opened behind you.")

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
