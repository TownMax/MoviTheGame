extends Area2D
# A bomb blast: hurts Movi (and pops enemies) inside the radius, with a flash and shake.
func _ready() -> void:
	AudioManager.play_sfx("stomp")
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(5.0, 0.3)
	$Particles.emitting = true
	await get_tree().physics_frame
	await get_tree().physics_frame
	for b in get_overlapping_bodies():
		if b.has_method("die"):
			b.die()
	var t := create_tween()
	t.tween_property($Flash, "modulate:a", 0.0, 0.3)
	t.tween_interval(0.4)
	t.tween_callback(queue_free)
