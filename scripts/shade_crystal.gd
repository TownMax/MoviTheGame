extends EnemyBase
# Shade crystal: feeds Lord Shade's magic. Two hits break it - and every barrier with the same link.
# It never hurts Movi. link = -1 is a Puppet King string crystal.
signal broken
@export var link := 0
var shown_tip := false

func _ready() -> void:
	hp = 2
	super()
	add_to_group("shade_crystal")

func _on_hitbox_body_entered(_body: Node2D) -> void:
	pass   # harmless to touch

func _die() -> void:
	dead = true
	$Hitbox.set_deferred("monitoring", false)
	$Hitbox.set_deferred("monitorable", false)
	AudioManager.play_sfx("powerup")
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(3.0, 0.25)
	var burst := CPUParticles2D.new()
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 40
	burst.spread = 180.0
	burst.gravity = Vector2(0, -60)
	burst.initial_velocity_min = 40.0
	burst.initial_velocity_max = 110.0
	burst.scale_amount_max = 3.0
	burst.color = Color(1, 0.95, 0.7)   # sunlight escapes
	burst.position = position + Vector2(0, -9)
	get_parent().add_child(burst)
	burst.emitting = true
	get_tree().create_timer(1.5).timeout.connect(burst.queue_free)
	if link >= 0:
		for b in get_tree().get_nodes_in_group("barrier_%d" % link):
			b.open()
	broken.emit()
	queue_free()
